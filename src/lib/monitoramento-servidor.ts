// Carga de dados do monitoramento de usinas. SERVER ONLY: importa
// lib/supabase.ts, que usa a service role key e ignora RLS — nunca pode ser
// importado por Client Component.
//
// O julgamento (o que é elegível, o que é normal, o que vira alerta) fica em
// lib/monitoramento.ts, que é puro e roda também na tela. Aqui só se busca e se
// monta o que a página precisa.

import { supabase } from "@/lib/supabase";
import { situacaoManutencao, type SituacaoManutencao } from "@/lib/clientes";
import {
  dataRefBrasil,
  dentroDaFaixaHoraria,
  HORA_INICIO_COLETA_HORARIA,
  HORA_MINIMA_ALERTA_OFFLINE,
  horaBrasil,
  mesmoMesAnoAnterior,
  ordenarAlertas,
  ROTULO_TIPO_ALERTA,
  percentualDaReferencia,
  referenciaDeNormalidade,
  comparativoMensal,
  type ComparativoMensal,
  type JanelaColetaUsina,
  type LeituraDeReferencia,
  type MotivoInativacaoUsina,
  type Referencia,
  type SituacaoAlertaUsina,
  type TipoAlertaUsina,
  TIPOS_QUE_INVALIDAM_REFERENCIA,
} from "@/lib/monitoramento";
import { somarDias } from "@/lib/pos-venda";

// Uma linha só, e não concatenação: o supabase-js infere o tipo do resultado a
// partir do LITERAL do select. Quebrar a string em partes com `+` faz o TS
// alargar para `string`, e o retorno inteiro vira GenericStringError.
const SELECT_USINA =
  "id, psId, nomeIsolar, apelido, potenciaIsolarKwp, ativo, motivoInativacao, inativadaEm, cliente:Cliente(id, razaoSocial, ramo, manutencaoInicio, manutencaoFim), unidade:UnidadeConsumidora(id, numero, apelido, potenciaKwp)";

/** Nome de exibição: o apelido interno manda sobre o nome que vem da API. */
function nomeDaUsina(usina: { apelido: string | null; nomeIsolar: string }) {
  return usina.apelido?.trim() || usina.nomeIsolar;
}

// --- Dias que não contam para a referência --------------------------------

/**
 * Conjunto de "usinaId|dia" que a mediana precisa ignorar.
 *
 * Sem isso, uma usina parada há uma semana faria da própria parada o novo
 * normal e o alerta se apagaria sozinho justamente quando o problema persiste.
 *
 * Os alertas de dia (sem geração, sem comunicação, potência baixa) carregam a
 * dataRef na própria `referencia`, então saem de graça. O de falha não — ele é
 * chaveado por código e dispositivo —, e por isso é expandido dia a dia entre a
 * abertura e a resolução.
 */
function diasInvalidos(
  alertas: {
    usinaMonitoradaId: string;
    tipo: TipoAlertaUsina;
    referencia: string;
    abertoEm: string;
    resolvidoEm: string | null;
  }[],
  ate: string
): Set<string> {
  const dias = new Set<string>();

  for (const alerta of alertas) {
    if (!TIPOS_QUE_INVALIDAM_REFERENCIA.includes(alerta.tipo)) continue;

    if (alerta.tipo !== "falha") {
      dias.add(`${alerta.usinaMonitoradaId}|${alerta.referencia.slice(0, 10)}`);
      continue;
    }

    // Falha ativa contamina todos os dias em que ficou aberta.
    const inicio = alerta.abertoEm.slice(0, 10);
    const fim = (alerta.resolvidoEm ?? `${ate}T00:00:00Z`).slice(0, 10);
    for (let dia = inicio; dia <= fim; dia = somarDias(dia, 1)) {
      dias.add(`${alerta.usinaMonitoradaId}|${dia}`);
      // Trava de segurança: alerta com data corrompida não pode virar laço
      // infinito numa página que roda a cada carregamento.
      if (dias.size > 20_000) break;
    }
  }

  return dias;
}

// --- Painel ---------------------------------------------------------------

export type AlertaDoPainel = {
  id: string;
  tipo: TipoAlertaUsina;
  situacao: SituacaoAlertaUsina;
  mensagem: string;
  abertoEm: string;
  valorObservado: number | null;
  valorReferencia: number | null;
  chamadoId: string | null;
  usinaId: string;
  usina: string;
  cliente: string;
  clienteId: string;
};

/**
 * Um INVERSOR: uma planta do iSolarCloud (ps_id). O nome do tipo ficou de antes
 * de uma UC poder ter vários — a usina, para a tela, é UsinaAgrupada.
 */
export type UsinaDoPainel = {
  id: string;
  nome: string;
  cliente: string;
  clienteId: string;
  unidade: string;
  unidadeId: string;
  /** Apelido da UC, quando cadastrado — nome preferido da usina agrupada. */
  unidadeApelido: string | null;
  potenciaInstaladaKwp: number | null;
  /** Divergência entre o cadastro e o que a API informa, quando existe. */
  potenciaIsolarKwp: number | null;
  situacaoPlano: SituacaoManutencao;
  /** null = a coleta do dia não aconteceu. É "sem dado", não "usina parada". */
  energiaHojeKwh: number | null;
  ultimaColetaEm: string | null;
  ultimaJanela: JanelaColetaUsina | null;
  potenciaKw: number | null;
  /** Data da potência exibida — fora do horário de sol é a do último meio-dia. */
  potenciaDataRef: string | null;
  referencia: Referencia | null;
  percentualDaReferencia: number | null;
  alertasAbertos: number;
  /** Leitura horária mais recente de HOJE. null = a coleta horária não rodou hoje. */
  agora: LeituraHoraria | null;
  /** Leituras horárias de hoje, da primeira para a última hora. */
  curvaHoje: LeituraHoraria[];
  falhasAtivas: FalhaAtiva[];
  /** Problemas atuais, do mais grave para o menos grave. Vazio = usina sem problema. */
  problemas: ProblemaDaUsina[];
};

export type FalhaAtiva = {
  id: string;
  codigo: string;
  descricao: string;
  dispositivo: string | null;
  severidade: string | null;
  detectadaEm: string;
};

export type ProblemaDaUsina = {
  /** Tipo do alerta, ou um problema de leitura que não vira alerta. */
  tipo: TipoAlertaUsina | "offline_agora" | "sem_leitura_hoje";
  /** 0 = mais grave. Mesma escala de ordenarAlertas, mais os de leitura. */
  gravidade: number;
  titulo: string;
  detalhe: string;
  desde: string | null;
  /** Presente quando o problema é um alerta aberto — permite agir sobre ele. */
  alerta: AlertaDoPainel | null;
  /** Inversor de onde veio, quando a usina tem mais de um. */
  inversor: string | null;
};

/** Uma USINA = uma unidade geradora, com um ou mais inversores. */
export type UsinaAgrupada = {
  unidadeId: string;
  nome: string;
  cliente: string;
  unidade: string;
  potenciaInstaladaKwp: number | null;
  situacaoPlano: SituacaoManutencao;
  inversores: UsinaDoPainel[];
  inversoresOnline: number;
  inversoresOffline: number;
  inversoresSemLeitura: number;
  /** Soma dos inversores com leitura; null se nenhum tem. */
  potenciaAgoraKw: number | null;
  energiaHojeKwh: number | null;
  /** Potência somada por hora, só nas horas com leitura de algum inversor. */
  curvaHoje: { hora: number; potenciaKw: number | null; offline: number; inversores: number }[];
  problemas: ProblemaDaUsina[];
  falhasAtivas: (FalhaAtiva & { inversor: string })[];
};

export type LeituraHoraria = {
  hora: number;
  online: boolean;
  potenciaKw: number | null;
  energiaDiaKwh: number | null;
  coletadoEm: string;
  atualizadoNaPlantaEm: string | null;
};

const SELECT_HORARIA =
  "usinaMonitoradaId, hora, online, potenciaInstantaneaKw, energiaDiaKwh, coletadoEm, atualizadoNaPlantaEm";

function paraLeituraHoraria(l: {
  hora: number;
  online: boolean;
  potenciaInstantaneaKw: number | null;
  energiaDiaKwh: number | null;
  coletadoEm: string;
  atualizadoNaPlantaEm: string | null;
}): LeituraHoraria {
  return {
    hora: l.hora,
    online: l.online,
    potenciaKw: l.potenciaInstantaneaKw,
    energiaDiaKwh: l.energiaDiaKwh,
    coletadoEm: l.coletadoEm,
    atualizadoNaPlantaEm: l.atualizadoNaPlantaEm,
  };
}

export type Painel = {
  /** Inversores (plantas do iSolarCloud), um por linha de UsinaMonitorada. */
  usinas: UsinaDoPainel[];
  /** Usinas (unidades geradoras), com os inversores dentro. */
  grupos: UsinaAgrupada[];
  alertas: AlertaDoPainel[];
  /** Coleta mais recente entre todas as usinas — o carimbo do topo da tela. */
  atualizadoEm: string | null;
  hoje: string;
};

export async function carregarPainel(hoje = dataRefBrasil()): Promise<Painel> {
  const { data: usinasData } = await supabase
    .from("UsinaMonitorada")
    .select(SELECT_USINA)
    .eq("ativo", true);

  const usinas = usinasData ?? [];
  if (!usinas.length) {
    return { usinas: [], grupos: [], alertas: [], atualizadoEm: null, hoje };
  }

  const ids = usinas.map((u) => u.id);
  // Uma folga além dos 7 dias da janela de referência: dias descartados por
  // alerta não contam, então buscar exatamente 7 devolveria menos que o mínimo
  // sempre que a usina tivesse tido um dia ruim.
  const desde = somarDias(hoje, -20);

  const [
    { data: leiturasData },
    { data: alertasData },
    { data: horariasData },
    { data: falhasData },
  ] = await Promise.all([
    supabase
      .from("LeituraUsina")
      .select(
        "usinaMonitoradaId, dataRef, janela, coletadoEm, comunicando, potenciaInstantaneaKw, energiaDiaKwh"
      )
      .in("usinaMonitoradaId", ids)
      .gte("dataRef", desde)
      .order("dataRef", { ascending: false }),
    supabase
      .from("AlertaUsina")
      .select(
        "id, usinaMonitoradaId, tipo, situacao, mensagem, referencia, valorObservado, valorReferencia, abertoEm, resolvidoEm, chamadoId"
      )
      .in("usinaMonitoradaId", ids)
      .gte("abertoEm", `${desde}T00:00:00Z`),
    supabase
      .from("LeituraHorariaUsina")
      .select(SELECT_HORARIA)
      .in("usinaMonitoradaId", ids)
      .eq("dataRef", hoje)
      .order("hora", { ascending: false }),
    supabase
      .from("FalhaUsina")
      .select("id, usinaMonitoradaId, codigo, descricao, dispositivo, severidade, detectadaEm")
      .in("usinaMonitoradaId", ids)
      .is("encerradaEm", null)
      .order("detectadaEm", { ascending: true }),
  ]);

  const leituras = leiturasData ?? [];
  const falhasAbertas = falhasData ?? [];
  // Vem ordenado da hora mais recente para a mais antiga.
  const curvas = new Map<string, LeituraHoraria[]>();
  for (const l of horariasData ?? []) {
    const lista = curvas.get(l.usinaMonitoradaId) ?? [];
    lista.push(paraLeituraHoraria(l));
    curvas.set(l.usinaMonitoradaId, lista);
  }
  const alertas = alertasData ?? [];
  const invalidos = diasInvalidos(alertas, hoje);

  const painelUsinas: UsinaDoPainel[] = usinas.map((usina) => {
    const minhas = leituras.filter((l) => l.usinaMonitoradaId === usina.id);

    // Geração do dia: a janela do fim de tarde é a que fecha o dia; antes dela,
    // vale a coleta mais recente de hoje, que ainda é parcial.
    const deHoje = minhas.filter((l) => l.dataRef === hoje);
    const fechamento = deHoje.find((l) => l.janela === "fim_tarde") ?? deHoje[0] ?? null;

    // Potência: só a de meio-dia significa alguma coisa. Fora do horário de sol
    // mostra-se a do último meio-dia COM a data, e nunca zero — zero passaria a
    // impressão de usina parada às 19h de um dia perfeitamente normal.
    const meioDia = minhas
      .filter((l) => l.janela === "meio_dia")
      .sort((a, b) => b.dataRef.localeCompare(a.dataRef));
    const potenciaAtual = meioDia[0] ?? null;

    const paraReferencia: LeituraDeReferencia[] = meioDia.map((l) => ({
      dataRef: l.dataRef,
      comunicando: l.comunicando,
      valor: l.potenciaInstantaneaKw,
      diaComAlerta: invalidos.has(`${usina.id}|${l.dataRef}`),
    }));
    const referencia = referenciaDeNormalidade(paraReferencia);

    const ultima = minhas.sort((a, b) => b.coletadoEm.localeCompare(a.coletadoEm))[0] ?? null;
    const curva = curvas.get(usina.id) ?? [];
    const agora = curva[0] ?? null;

    // Energia de hoje: a leitura mais recente entre janela e horária, porque o
    // valor é acumulado no dia — a mais nova é a mais completa.
    const energiaHoje =
      agora && agora.energiaDiaKwh !== null &&
      (!fechamento || agora.coletadoEm > fechamento.coletadoEm)
        ? agora.energiaDiaKwh
        : fechamento?.energiaDiaKwh ?? null;

    return {
      id: usina.id,
      nome: nomeDaUsina(usina),
      cliente: usina.cliente?.razaoSocial ?? "—",
      clienteId: usina.cliente?.id ?? "",
      unidade: usina.unidade?.apelido?.trim() || usina.unidade?.numero || "—",
      unidadeId: usina.unidade?.id ?? usina.id,
      unidadeApelido: usina.unidade?.apelido?.trim() || null,
      // A fonte de verdade da potência instalada é o cadastro da UC, não a API.
      potenciaInstaladaKwp: usina.unidade?.potenciaKwp ?? null,
      potenciaIsolarKwp: usina.potenciaIsolarKwp,
      situacaoPlano: usina.cliente
        ? situacaoManutencao(usina.cliente, hoje)
        : "sem_plano",
      energiaHojeKwh: energiaHoje,
      ultimaColetaEm:
        [ultima?.coletadoEm, agora?.coletadoEm].filter((v): v is string => !!v).sort().at(-1) ?? null,
      ultimaJanela: ultima?.janela ?? null,
      potenciaKw: potenciaAtual?.potenciaInstantaneaKw ?? null,
      potenciaDataRef: potenciaAtual?.dataRef ?? null,
      referencia,
      percentualDaReferencia: percentualDaReferencia(
        potenciaAtual?.potenciaInstantaneaKw ?? null,
        referencia
      ),
      alertasAbertos: alertas.filter(
        (a) => a.usinaMonitoradaId === usina.id && a.situacao === "aberto"
      ).length,
      agora,
      curvaHoje: [...curva].reverse(),
      falhasAtivas: falhasAbertas
        .filter((f) => f.usinaMonitoradaId === usina.id)
        .map((f) => ({
          id: f.id,
          codigo: f.codigo,
          descricao: f.descricao,
          dispositivo: f.dispositivo,
          severidade: f.severidade,
          detectadaEm: f.detectadaEm,
        })),
      problemas: [],
    };
  });

  const porId = new Map(usinas.map((u) => [u.id, u]));
  const abertos: AlertaDoPainel[] = alertas
    .filter((a) => a.situacao === "aberto")
    .map((a) => {
      const usina = porId.get(a.usinaMonitoradaId);
      return {
        id: a.id,
        tipo: a.tipo,
        situacao: a.situacao,
        mensagem: a.mensagem,
        abertoEm: a.abertoEm,
        valorObservado: a.valorObservado,
        valorReferencia: a.valorReferencia,
        chamadoId: a.chamadoId,
        usinaId: a.usinaMonitoradaId,
        usina: usina ? nomeDaUsina(usina) : "—",
        cliente: usina?.cliente?.razaoSocial ?? "—",
        clienteId: usina?.cliente?.id ?? "",
      };
    });

  for (const usina of painelUsinas) {
    usina.problemas = problemasDaUsina(
      usina,
      abertos.filter((a) => a.usinaId === usina.id),
      horaBrasil()
    );
  }

  const atualizadoEm =
    painelUsinas
      .map((u) => u.ultimaColetaEm)
      .filter((v): v is string => v !== null)
      .sort()
      .at(-1) ?? null;

  return {
    usinas: painelUsinas,
    grupos: agruparPorUsina(painelUsinas),
    alertas: abertos,
    atualizadoEm,
    hoje,
  };
}

const GRAVIDADE_PROBLEMA: Record<ProblemaDaUsina["tipo"], number> = {
  falha: 0,
  sem_comunicacao: 1,
  offline_agora: 1,
  sem_geracao: 2,
  potencia_baixa: 3,
  sem_leitura_hoje: 4,
  plano_a_vencer: 5,
};

/**
 * Junta, para uma usina, os alertas abertos e o que a leitura horária mostra
 * mas ainda não virou alerta (offline antes das 07h, coleta que não chegou).
 */
function problemasDaUsina(
  usina: UsinaDoPainel,
  alertas: AlertaDoPainel[],
  horaAtual: number
): ProblemaDaUsina[] {
  const problemas: ProblemaDaUsina[] = ordenarAlertas(alertas).map((a) => ({
    tipo: a.tipo,
    gravidade: GRAVIDADE_PROBLEMA[a.tipo],
    titulo: ROTULO_TIPO_ALERTA[a.tipo].texto,
    detalhe: a.mensagem,
    desde: a.abertoEm,
    alerta: a,
    inversor: null,
  }));

  const temAlertaDeComunicacao = alertas.some((a) => a.tipo === "sem_comunicacao");
  if (usina.agora && !usina.agora.online && !temAlertaDeComunicacao) {
    problemas.push({
      tipo: "offline_agora",
      gravidade: GRAVIDADE_PROBLEMA.offline_agora,
      titulo: "Offline agora",
      detalhe: `Sem atualizar no iSolarCloud na coleta das ${usina.agora.hora}h. Vira alerta a partir das ${HORA_MINIMA_ALERTA_OFFLINE}h se continuar assim.`,
      desde: usina.agora.atualizadoNaPlantaEm,
      alerta: null,
      inversor: null,
    });
  }

  // Só acusa depois da primeira coleta do dia ter tido tempo de rodar.
  if (!usina.agora && dentroDaFaixaHoraria(horaAtual) && horaAtual > HORA_INICIO_COLETA_HORARIA) {
    problemas.push({
      tipo: "sem_leitura_hoje",
      gravidade: GRAVIDADE_PROBLEMA.sem_leitura_hoje,
      titulo: "Sem leitura hoje",
      detalhe:
        "Nenhuma coleta horária gravada hoje. Pode ser falha da coleta (API, cron) ou a usina não estar na conta do iSolarCloud — não é, por si só, usina parada.",
      desde: null,
      alerta: null,
      inversor: null,
    });
  }

  return problemas.sort((a, b) => a.gravidade - b.gravidade);
}

// --- Agrupamento por usina ----------------------------------------------

/**
 * Junta os inversores da mesma unidade geradora. No iSolarCloud cada inversor
 * costuma ser uma planta própria; para quem olha o painel, a usina é a UC.
 */
export function agruparPorUsina(inversores: UsinaDoPainel[]): UsinaAgrupada[] {
  const porUc = new Map<string, UsinaDoPainel[]>();
  for (const inv of inversores) {
    const lista = porUc.get(inv.unidadeId) ?? [];
    lista.push(inv);
    porUc.set(inv.unidadeId, lista);
  }

  return [...porUc.values()].map((lista) => {
    lista.sort((a, b) => a.nome.localeCompare(b.nome, "pt-BR", { numeric: true }));
    const primeiro = lista[0];
    const varios = lista.length > 1;

    const comPotencia = lista.filter((i) => i.agora?.potenciaKw != null);
    const comEnergia = lista.filter((i) => i.energiaHojeKwh !== null);

    const horas = new Map<number, { soma: number; medidos: number; offline: number; inversores: number }>();
    for (const inv of lista) {
      for (const l of inv.curvaHoje) {
        const h = horas.get(l.hora) ?? { soma: 0, medidos: 0, offline: 0, inversores: 0 };
        h.inversores++;
        if (!l.online) h.offline++;
        if (l.potenciaKw !== null) {
          h.soma += l.potenciaKw;
          h.medidos++;
        }
        horas.set(l.hora, h);
      }
    }

    // Plano a vencer é do cliente, não do inversor: aparece uma vez só.
    const problemas: ProblemaDaUsina[] = [];
    let planoJaListado = false;
    for (const inv of lista) {
      for (const p of inv.problemas) {
        if (p.tipo === "plano_a_vencer") {
          if (planoJaListado) continue;
          planoJaListado = true;
          problemas.push(p);
          continue;
        }
        problemas.push({ ...p, inversor: varios ? inv.nome : null });
      }
    }
    problemas.sort((a, b) => a.gravidade - b.gravidade);

    return {
      unidadeId: primeiro.unidadeId,
      nome: primeiro.unidadeApelido ?? (varios ? nomeComum(lista.map((i) => i.nome)) : primeiro.nome),
      cliente: primeiro.cliente,
      unidade: primeiro.unidade,
      potenciaInstaladaKwp: primeiro.potenciaInstaladaKwp,
      situacaoPlano: primeiro.situacaoPlano,
      inversores: lista,
      inversoresOnline: lista.filter((i) => i.agora?.online).length,
      inversoresOffline: lista.filter((i) => i.agora && !i.agora.online).length,
      inversoresSemLeitura: lista.filter((i) => !i.agora).length,
      potenciaAgoraKw: comPotencia.length
        ? comPotencia.reduce((s, i) => s + (i.agora?.potenciaKw ?? 0), 0)
        : null,
      energiaHojeKwh: comEnergia.length
        ? comEnergia.reduce((s, i) => s + (i.energiaHojeKwh ?? 0), 0)
        : null,
      curvaHoje: [...horas.entries()]
        .sort((a, b) => a[0] - b[0])
        .map(([hora, h]) => ({
          hora,
          potenciaKw: h.medidos ? h.soma : null,
          offline: h.offline,
          inversores: h.inversores,
        })),
      problemas,
      falhasAtivas: lista.flatMap((inv) => inv.falhasAtivas.map((f) => ({ ...f, inversor: inv.nome }))),
    };
  });
}

/**
 * Nome da usina a partir dos nomes dos inversores quando a UC não tem apelido:
 * "Gouveia Eng Parnamirim - 01" e "- 04" viram "Gouveia Eng Parnamirim".
 */
export function nomeComum(nomes: string[]) {
  let prefixo = nomes[0];
  for (const n of nomes.slice(1)) {
    let i = 0;
    while (i < prefixo.length && i < n.length && prefixo[i].toLowerCase() === n[i].toLowerCase()) i++;
    prefixo = prefixo.slice(0, i);
  }
  const limpo = prefixo.replace(/[\s\-–_.#0-9]+$/, "").trim();
  return limpo.length >= 4 ? limpo : nomes[0];
}

// --- Usinas inativas ------------------------------------------------------

export type UsinaInativa = {
  id: string;
  nome: string;
  cliente: string;
  unidade: string;
  motivoInativacao: MotivoInativacaoUsina | null;
  inativadaEm: string | null;
};

export async function carregarInativas(): Promise<UsinaInativa[]> {
  const { data } = await supabase
    .from("UsinaMonitorada")
    .select(SELECT_USINA)
    .eq("ativo", false)
    .order("inativadaEm", { ascending: false });

  return (data ?? []).map((usina) => ({
    id: usina.id,
    nome: nomeDaUsina(usina),
    cliente: usina.cliente?.razaoSocial ?? "—",
    unidade: usina.unidade?.apelido?.trim() || usina.unidade?.numero || "—",
    motivoInativacao: usina.motivoInativacao,
    inativadaEm: usina.inativadaEm,
  }));
}

// --- Detalhe --------------------------------------------------------------

export type DiaDeGeracao = { dataRef: string; energiaDiaKwh: number | null };

export type DetalheUsina = {
  id: string;
  nome: string;
  nomeIsolar: string;
  psId: string;
  cliente: string;
  clienteId: string;
  unidade: string;
  unidadeId: string;
  potenciaInstaladaKwp: number | null;
  potenciaIsolarKwp: number | null;
  ativo: boolean;
  motivoInativacao: MotivoInativacaoUsina | null;
  situacaoPlano: SituacaoManutencao;
  manutencaoInicio: string | null;
  manutencaoFim: string | null;
  geracao30Dias: DiaDeGeracao[];
  referenciaMeioDia: Referencia | null;
  comparativo: ComparativoMensal | null;
  energiaMesKwh: number | null;
  energiaMesAnoAnteriorKwh: number | null;
  falhas: {
    id: string;
    codigo: string;
    descricao: string;
    dispositivo: string | null;
    severidade: string | null;
    detectadaEm: string;
    encerradaEm: string | null;
  }[];
  alertas: AlertaDoPainel[];
  /** Leituras horárias de hoje, da primeira para a última hora. */
  curvaHoje: LeituraHoraria[];
  /** Outros inversores (plantas) da mesma unidade geradora. */
  outrosInversores: { id: string; nome: string; ativo: boolean }[];
};

export async function carregarDetalheUsina(
  id: string,
  hoje = dataRefBrasil()
): Promise<DetalheUsina | null> {
  const { data: usina } = await supabase
    .from("UsinaMonitorada")
    .select(SELECT_USINA)
    .eq("id", id)
    .maybeSingle();

  if (!usina) return null;

  const desde = somarDias(hoje, -30);
  const mesAtual = hoje.slice(0, 7);
  const mesAnterior = mesmoMesAnoAnterior(hoje);

  const [
    { data: leiturasData },
    { data: falhasData },
    { data: alertasData },
    { data: anoPassado },
    { data: curvaData },
    { data: irmaosData },
  ] =
    await Promise.all([
      supabase
        .from("LeituraUsina")
        .select("dataRef, janela, comunicando, potenciaInstantaneaKw, energiaDiaKwh, energiaMesKwh")
        .eq("usinaMonitoradaId", id)
        .gte("dataRef", desde)
        .order("dataRef", { ascending: false }),
      supabase
        .from("FalhaUsina")
        .select("id, codigo, descricao, dispositivo, severidade, detectadaEm, encerradaEm")
        .eq("usinaMonitoradaId", id)
        .order("detectadaEm", { ascending: false })
        .limit(50),
      supabase
        .from("AlertaUsina")
        .select(
          "id, usinaMonitoradaId, tipo, situacao, mensagem, referencia, valorObservado, valorReferencia, abertoEm, resolvidoEm, chamadoId"
        )
        .eq("usinaMonitoradaId", id)
        .order("abertoEm", { ascending: false })
        .limit(100),
      // O acumulado do mesmo mês no ano anterior. Pega-se a MAIOR leitura do
      // mês porque energiaMesKwh é acumulada: a última do mês é o total, e
      // ordenar por data devolveria a mesma coisa com mais chance de erro se
      // faltar a coleta do último dia.
      supabase
        .from("LeituraUsina")
        .select("energiaMesKwh")
        .eq("usinaMonitoradaId", id)
        .gte("dataRef", `${mesAnterior}-01`)
        .lte("dataRef", `${mesAnterior}-31`)
        .order("energiaMesKwh", { ascending: false, nullsFirst: false })
        .limit(1),
      supabase
        .from("LeituraHorariaUsina")
        .select(SELECT_HORARIA)
        .eq("usinaMonitoradaId", id)
        .eq("dataRef", hoje)
        .order("hora", { ascending: true }),
      supabase
        .from("UsinaMonitorada")
        .select("id, apelido, nomeIsolar, ativo")
        .eq("unidadeConsumidoraId", usina.unidade?.id ?? "")
        .neq("id", id),
    ]);

  const leituras = leiturasData ?? [];
  const alertas = alertasData ?? [];
  const invalidos = diasInvalidos(alertas, hoje);

  const meioDia = leituras.filter((l) => l.janela === "meio_dia");
  const referenciaMeioDia = referenciaDeNormalidade(
    meioDia.map((l) => ({
      dataRef: l.dataRef,
      comunicando: l.comunicando,
      valor: l.potenciaInstantaneaKw,
      diaComAlerta: invalidos.has(`${id}|${l.dataRef}`),
    }))
  );

  // Um ponto por dia: o fechamento do fim de tarde, ou a coleta mais recente
  // que houver do dia.
  const porDia = new Map<string, DiaDeGeracao>();
  for (const leitura of leituras) {
    const atual = porDia.get(leitura.dataRef);
    if (!atual || leitura.janela === "fim_tarde") {
      porDia.set(leitura.dataRef, {
        dataRef: leitura.dataRef,
        energiaDiaKwh: leitura.energiaDiaKwh,
      });
    }
  }

  const energiaMesKwh =
    leituras
      .filter((l) => l.dataRef.startsWith(mesAtual) && l.energiaMesKwh !== null)
      .map((l) => l.energiaMesKwh as number)
      .sort((a, b) => b - a)[0] ?? null;
  const energiaMesAnoAnteriorKwh = anoPassado?.[0]?.energiaMesKwh ?? null;

  return {
    id: usina.id,
    nome: nomeDaUsina(usina),
    nomeIsolar: usina.nomeIsolar,
    psId: usina.psId,
    cliente: usina.cliente?.razaoSocial ?? "—",
    clienteId: usina.cliente?.id ?? "",
    unidade: usina.unidade?.apelido?.trim() || usina.unidade?.numero || "—",
    unidadeId: usina.unidade?.id ?? "",
    potenciaInstaladaKwp: usina.unidade?.potenciaKwp ?? null,
    potenciaIsolarKwp: usina.potenciaIsolarKwp,
    ativo: usina.ativo,
    motivoInativacao: usina.motivoInativacao,
    situacaoPlano: usina.cliente ? situacaoManutencao(usina.cliente, hoje) : "sem_plano",
    manutencaoInicio: usina.cliente?.manutencaoInicio ?? null,
    manutencaoFim: usina.cliente?.manutencaoFim ?? null,
    geracao30Dias: [...porDia.values()].sort((a, b) => a.dataRef.localeCompare(b.dataRef)),
    referenciaMeioDia,
    comparativo: comparativoMensal(energiaMesKwh, energiaMesAnoAnteriorKwh),
    energiaMesKwh,
    energiaMesAnoAnteriorKwh,
    falhas: falhasData ?? [],
    curvaHoje: (curvaData ?? []).map(paraLeituraHoraria),
    outrosInversores: (irmaosData ?? [])
      .map((i) => ({ id: i.id, nome: nomeDaUsina(i), ativo: i.ativo }))
      .sort((a, b) => a.nome.localeCompare(b.nome, "pt-BR", { numeric: true })),
    alertas: alertas.map((a) => ({
      id: a.id,
      tipo: a.tipo,
      situacao: a.situacao,
      mensagem: a.mensagem,
      abertoEm: a.abertoEm,
      valorObservado: a.valorObservado,
      valorReferencia: a.valorReferencia,
      chamadoId: a.chamadoId,
      usinaId: a.usinaMonitoradaId,
      usina: nomeDaUsina(usina),
      cliente: usina.cliente?.razaoSocial ?? "—",
      clienteId: usina.cliente?.id ?? "",
    })),
  };
}
