// Alertas dos inversores e aviso de WhatsApp dos críticos. SERVER ONLY.
//
// Roda logo depois de cada coleta de 15 minutos (monitoramento-inversor.ts):
//   1. avalia os inversores com a MESMA função do painel;
//   2. abre AlertaInversor para ocorrência nova, atualiza "vistoEm" da que
//      continua e fecha a que sumiu há 30 minutos;
//   3. avisa por WhatsApp SÓ os críticos (decisão de 10/12/2026): quando abrem
//      e quando normalizam — este último só para quem recebeu a abertura —,
//      para os usuários marcados e os grupos cadastrados na aba Alertas
//      WhatsApp.
//
// Um aviso na abertura e um na normalização. Não há reaviso: o grupo de
// plantão não pode virar ruído, senão ninguém mais lê.
//
// Das 17:00 em diante nada abre nem fecha (os inversores se desligam com o
// fim do sol); os alertas abertos só são renovados e esperam a manhã seguinte.

import { supabase } from "@/lib/supabase";
import { avaliarInversoresDoDia } from "@/lib/monitoramento-avaliacao";
import { horarioDoSlot, type Ocorrencia } from "@/lib/monitoramento-analise";
import { elegivelParaColeta } from "@/lib/monitoramento";
import { enviarTexto, ehGrupo } from "@/lib/uazapi";
import { telefoneParaEnvio } from "@/lib/pos-venda-whatsapp";
import { formatarData } from "@/lib/format";

/** Ocorrência que sumiu há este tempo fecha o alerta (2 coletas sem ela). */
const MINUTOS_PARA_ENCERRAR = 29;

/**
 * Offline só vira alerta a partir das 07:00 (slot 28). Antes disso o inversor
 * ainda pode estar acordando, e "sem comunicação" seria o sol que não nasceu.
 */
const SLOT_MINIMO_ALERTA_OFFLINE = 28;

/**
 * A partir das 17:00 (slot 68) nenhum alerta abre nem fecha (decisão de
 * 11/12/2026): boa parte dos inversores se desliga sozinha nesse horário e só
 * volta com o sol do dia seguinte, então "offline", "sem tensão" ou "falha"
 * seriam o fim do dia, não um problema. O que estava aberto fica congelado e é
 * julgado de novo na manhã seguinte.
 */
const SLOT_LIMITE_ALERTAS = 68;

export type ResultadoAlertas = {
  abertos: number;
  resolvidos: number;
  criticosNovos: number;
  /** Críticos avisados que fecharam nesta coleta (mensagem de normalizado). */
  criticosNormalizados: number;
  enviados: number;
  falhasEnvio: number;
  /** Crítico novo sem nenhum destino cadastrado: ninguém foi avisado. */
  semDestino: boolean;
  erro: string | null;
};

type InversorComContexto = {
  id: string;
  nome: string;
  modelo: string | null;
  planta: string;
  cliente: string;
  ufv: string;
};

const SELECT_PLANTA =
  "id, psId, nomeIsolar, apelido, ativo, motivoInativacao, clienteId, cliente:Cliente(id, razaoSocial, ramo, manutencaoInicio, manutencaoFim), unidade:UnidadeConsumidora(apelido, numero)";

export async function processarAlertasInversores(
  hoje: string,
  agora: Date = new Date()
): Promise<ResultadoAlertas> {
  const resultado: ResultadoAlertas = {
    abertos: 0,
    resolvidos: 0,
    criticosNovos: 0,
    criticosNormalizados: 0,
    enviados: 0,
    falhasEnvio: 0,
    semDestino: false,
    erro: null,
  };

  // --- Quem está sob monitoramento -----------------------------------------
  const { data: plantasData, error: erroPlantas } = await supabase
    .from("UsinaMonitorada")
    .select(SELECT_PLANTA)
    .eq("ativo", true);
  if (erroPlantas) return { ...resultado, erro: `Falha ao ler as usinas: ${erroPlantas.message}` };

  const plantas = (plantasData ?? []).filter(
    (p) => p.cliente && elegivelParaColeta(p, p.cliente, hoje)
  );
  if (!plantas.length) return resultado;
  const plantaPorId = new Map(plantas.map((p) => [p.id, p]));

  const { data: inversoresData } = await supabase
    .from("InversorMonitorado")
    .select("id, usinaMonitoradaId, nome, modelo, psKey")
    .in("usinaMonitoradaId", [...plantaPorId.keys()])
    .eq("ativo", true);

  const contexto = new Map<string, InversorComContexto>();
  for (const inv of inversoresData ?? []) {
    const planta = plantaPorId.get(inv.usinaMonitoradaId);
    if (!planta) continue;
    const nomePlanta = planta.apelido?.trim() || planta.nomeIsolar;
    contexto.set(inv.id, {
      id: inv.id,
      nome: inv.nome ?? inv.psKey,
      modelo: inv.modelo,
      planta: nomePlanta,
      cliente: planta.cliente?.razaoSocial ?? "—",
      ufv: planta.unidade?.apelido?.trim() || nomePlanta,
    });
  }
  const ids = [...contexto.keys()];
  if (!ids.length) return resultado;

  // --- Avaliação e alertas abertos -------------------------------------------
  const [{ avaliacoes, slotAtual }, { data: abertosData, error: erroAbertos }] = await Promise.all([
    avaliarInversoresDoDia(ids, hoje),
    supabase
      .from("AlertaInversor")
      .select("id, inversorMonitoradoId, chave, gravidade, mensagem, abertoEm, vistoEm, notificadoEm")
      .in("inversorMonitoradoId", ids)
      .is("resolvidoEm", null),
  ]);
  if (erroAbertos) return { ...resultado, erro: `Falha ao ler os alertas: ${erroAbertos.message}` };

  const abertos = new Map(
    (abertosData ?? []).map((a) => [`${a.inversorMonitoradoId}|${a.chave}`, a])
  );
  const agoraIso = agora.toISOString();
  const slot = slotAtual ?? 0;
  /** 17:00 em diante: não abre nem fecha nada (inversores desligando). */
  const foraDoHorario = slot >= SLOT_LIMITE_ALERTAS;
  /** Antes das 07:00 o offline não é julgado, então também não se dá por resolvido. */
  const offlineNaoJulgado = slot < SLOT_MINIMO_ALERTA_OFFLINE;
  const vistos = new Set<string>();
  const novos: { inversorMonitoradoId: string; ocorrencia: Ocorrencia }[] = [];
  /** Inversores offline: os demais alertas deles ficam como estão — sem dado, não se sabe. */
  const offline = new Set<string>();

  for (const id of ids) {
    const avaliacao = avaliacoes.get(id);
    if (!avaliacao) continue;
    if (avaliacao.status === "offline") offline.add(id);

    for (const o of avaliacao.ocorrencias) {
      if (o.chave === "offline" && offlineNaoJulgado) continue;
      const chave = `${id}|${o.chave}`;
      vistos.add(chave);
      if (!abertos.has(chave)) novos.push({ inversorMonitoradoId: id, ocorrencia: o });
    }
  }

  // Continua aparecendo: só renova o "visto".
  const continuam = (abertosData ?? [])
    .filter((a) => vistos.has(`${a.inversorMonitoradoId}|${a.chave}`))
    .map((a) => a.id);
  if (continuam.length) {
    await supabase.from("AlertaInversor").update({ vistoEm: agoraIso }).in("id", continuam);
  }

  // Depois das 17:00 nada abre nem fecha: nem alerta, nem "normalizado".
  if (foraDoHorario) return resultado;

  // Sumiu há 30 minutos: fecha. Offline fecha quando volta o dado; os outros
  // de um inversor offline ficam abertos até ele voltar a falar. Antes das
  // 07:00 o offline aberto na véspera fica como está: ele não é julgado nesse
  // horário, e fechá-lo mandaria um "normalizado" falso de madrugada.
  const limite = agora.getTime() - MINUTOS_PARA_ENCERRAR * 60_000;
  const resolvidos = (abertosData ?? [])
    .filter((a) => !vistos.has(`${a.inversorMonitoradoId}|${a.chave}`))
    .filter((a) => !(a.chave === "offline" && offlineNaoJulgado))
    .filter((a) => a.chave === "offline" || !offline.has(a.inversorMonitoradoId))
    .filter((a) => Date.parse(a.vistoEm) <= limite);
  if (resolvidos.length) {
    const { error } = await supabase
      .from("AlertaInversor")
      .update({ resolvidoEm: agoraIso })
      .in(
        "id",
        resolvidos.map((a) => a.id)
      );
    if (!error) {
      resultado.resolvidos = resolvidos.length;

      // Normalizado: só o crítico cuja abertura foi de fato avisada. Avisar o
      // fim de um problema que ninguém soube que começou só confunde.
      const normalizados = resolvidos.filter(
        (a) => a.gravidade === "critico" && a.notificadoEm !== null && contexto.has(a.inversorMonitoradoId)
      );
      if (normalizados.length) {
        resultado.criticosNormalizados = normalizados.length;
        const envio = await avisarCriticos(
          mensagemNormalizados(
            normalizados.map((a) => ({
              ...contexto.get(a.inversorMonitoradoId)!,
              problema: a.mensagem,
              abertoEm: a.abertoEm,
            })),
            agora,
            slotAtual,
            hoje
          ),
          normalizados[0].id
        );
        resultado.enviados += envio.enviados;
        resultado.falhasEnvio += envio.falhas;
        if (envio.erro) resultado.erro = envio.erro;
      }
    }
  }

  if (!novos.length) return resultado;

  const { data: inseridos, error: erroInsercao } = await supabase
    .from("AlertaInversor")
    .insert(
      novos.map((n) => ({
        inversorMonitoradoId: n.inversorMonitoradoId,
        chave: n.ocorrencia.chave,
        gravidade: n.ocorrencia.gravidade,
        mensagem: n.ocorrencia.texto,
        abertoEm: agoraIso,
        vistoEm: agoraIso,
      }))
    )
    .select("id, inversorMonitoradoId, gravidade, mensagem");
  if (erroInsercao) {
    return { ...resultado, erro: `Falha ao abrir alertas: ${erroInsercao.message}` };
  }
  resultado.abertos = inseridos?.length ?? 0;

  // --- WhatsApp: só os críticos -----------------------------------------------
  const criticos = (inseridos ?? []).filter((a) => a.gravidade === "critico");
  resultado.criticosNovos = criticos.length;
  if (!criticos.length) return resultado;

  const texto = mensagemCriticos(
    criticos.map((a) => ({ ...contexto.get(a.inversorMonitoradoId)!, problema: a.mensagem })),
    slotAtual,
    hoje
  );
  const envio = await avisarCriticos(texto, criticos[0].id);
  resultado.enviados += envio.enviados;
  resultado.falhasEnvio += envio.falhas;
  resultado.semDestino = envio.semDestino;
  if (envio.erro) resultado.erro = envio.erro;

  // notificadoEm = a abertura chegou a ser despachada para alguém. Sem destino
  // fica nulo, e por isso o "normalizado" desse alerta também não sai. Não há
  // reenvio da abertura: quem for cadastrado depois não recebe alerta antigo.
  if (!envio.semDestino) {
    await supabase
      .from("AlertaInversor")
      .update({ notificadoEm: agoraIso })
      .in(
        "id",
        criticos.map((a) => a.id)
      );
  }

  return resultado;
}

// --- Mensagem ----------------------------------------------------------------

type ItemCritico = InversorComContexto & { problema: string };

/** Uma mensagem com todos os críticos novos da coleta, agrupados por usina. */
export function mensagemCriticos(itens: ItemCritico[], slot: number | null, hoje: string) {
  const porUfv = new Map<string, ItemCritico[]>();
  for (const item of itens) {
    const chave = `${item.cliente}|${item.ufv}`;
    const lista = porUfv.get(chave) ?? [];
    lista.push(item);
    porUfv.set(chave, lista);
  }

  const blocos = [...porUfv.values()].map((lista) => {
    const { cliente, ufv } = lista[0];
    // O nome do dispositivo no iSolarCloud é genérico ("Inverter1"); quem
    // identifica o inversor em campo é o nome da planta e o modelo.
    const linhas = lista.map((i) => {
      const inversor = i.planta === ufv ? "Inversor" : i.planta;
      return `• ${inversor}${i.modelo ? ` (${i.modelo})` : ""}: ${i.problema}`;
    });
    return [`*${cliente}*`, `UFV ${ufv}`, ...linhas].join("\n");
  });

  const quando = `${slot === null ? "" : `${horarioDoSlot(slot)} de `}${formatarData(hoje)}`;
  const dominio = process.env.VERCEL_PROJECT_PRODUCTION_URL;

  return [
    "🔴 *ALERTA CRÍTICO — USINA*",
    "",
    blocos.join("\n\n"),
    "",
    `Detectado na coleta das ${quando}.`,
    dominio ? `Painel: https://${dominio}/monitoramento` : null,
  ]
    .filter((l) => l !== null)
    .join("\n");
}

type ItemNormalizado = ItemCritico & { abertoEm: string };

const FUSO = "America/Sao_Paulo";

/** "14:45" se foi hoje, "09/12 14:45" se foi antes. */
function momento(iso: string, hoje: string) {
  const d = new Date(iso);
  const dia = d.toLocaleDateString("sv-SE", { timeZone: FUSO });
  const hora = d.toLocaleTimeString("pt-BR", { timeZone: FUSO, hour: "2-digit", minute: "2-digit" });
  return dia === hoje ? hora : `${dia.slice(8, 10)}/${dia.slice(5, 7)} ${hora}`;
}

function duracao(minutos: number) {
  if (minutos < 60) return `${minutos} min`;
  const horas = Math.floor(minutos / 60);
  if (horas < 48) return `${horas}h${String(minutos % 60).padStart(2, "0")}`;
  return `${Math.floor(horas / 24)} dias`;
}

/** Fim dos críticos avisados, agrupados por usina, com quanto tempo duraram. */
export function mensagemNormalizados(
  itens: ItemNormalizado[],
  agora: Date,
  slot: number | null,
  hoje: string
) {
  const porUfv = new Map<string, ItemNormalizado[]>();
  for (const item of itens) {
    const chave = `${item.cliente}|${item.ufv}`;
    const lista = porUfv.get(chave) ?? [];
    lista.push(item);
    porUfv.set(chave, lista);
  }

  const blocos = [...porUfv.values()].map((lista) => {
    const { cliente, ufv } = lista[0];
    const linhas = lista.map((i) => {
      const inversor = i.planta === ufv ? "Inversor" : i.planta;
      const minutos = Math.max(0, Math.round((agora.getTime() - Date.parse(i.abertoEm)) / 60_000));
      return `• ${inversor}${i.modelo ? ` (${i.modelo})` : ""}: ${i.problema} — desde ${momento(i.abertoEm, hoje)}, durou ${duracao(minutos)}`;
    });
    return [`*${cliente}*`, `UFV ${ufv}`, ...linhas].join("\n");
  });

  const quando = `${slot === null ? "" : `${horarioDoSlot(slot)} de `}${formatarData(hoje)}`;
  return [
    "✅ *NORMALIZADO — USINA*",
    "",
    blocos.join("\n\n"),
    "",
    `Sem o problema desde a coleta das ${quando}.`,
  ].join("\n");
}

// --- Envio -------------------------------------------------------------------

/** Início do dia de hoje em Brasília, em ISO — recorte do teto diário. */
function inicioDoDiaBrasilia() {
  const hoje = new Date().toLocaleDateString("sv-SE", { timeZone: "America/Sao_Paulo" });
  return `${hoje}T00:00:00-03:00`;
}

export type Destino = { telefone: string; usuarioId: string | null; nome: string };

/** Usuários marcados (com telefone) e grupos ativos. */
export async function destinosDeAlertaCritico(): Promise<Destino[]> {
  const [{ data: usuarios }, { data: grupos }] = await Promise.all([
    supabase
      .from("Usuario")
      .select("id, nome, telefone")
      .eq("ativo", true)
      .eq("recebeAlertaCritico", true)
      .not("telefone", "is", null),
    supabase.from("GrupoAlertaWhatsapp").select("jid, nome").eq("ativo", true),
  ]);

  return [
    ...(usuarios ?? [])
      .filter((u) => u.telefone?.trim())
      .map((u) => ({ telefone: u.telefone!.trim(), usuarioId: u.id, nome: u.nome })),
    ...(grupos ?? []).map((g) => ({ telefone: g.jid, usuarioId: null, nome: g.nome })),
  ];
}

/**
 * Registra e envia a mensagem para cada destino.
 *
 * Mesmas regras da fila da Programação, que divide o número com isto: a linha
 * de EnvioWhatsapp nasce ANTES da tentativa (o que falhar aparece em
 * /programacao/envios com reenvio), um envio por vez, e o teto diário de
 * Parâmetros vale para a soma das duas coisas.
 */
export async function avisarCriticos(
  texto: string,
  alertaInversorId: string | null
): Promise<{ enviados: number; falhas: number; semDestino: boolean; erro: string | null }> {
  const destinos = await destinosDeAlertaCritico();
  if (!destinos.length) return { enviados: 0, falhas: 0, semDestino: true, erro: null };

  const [{ data: parametros }, { count: enviadasHoje }] = await Promise.all([
    supabase.from("ParametroGeral").select("tetoDiarioAvisosProgramacao").limit(1).maybeSingle(),
    supabase
      .from("EnvioWhatsapp")
      .select("id", { count: "exact", head: true })
      .gte("criadoEm", inicioDoDiaBrasilia()),
  ]);
  const teto = parametros?.tetoDiarioAvisosProgramacao ?? 0;
  const estoura = (enviadasHoje ?? 0) + destinos.length > teto;

  const { data: envios, error } = await supabase
    .from("EnvioWhatsapp")
    .insert(
      destinos.map((d) => ({
        telefone: d.telefone,
        usuarioId: d.usuarioId,
        papel: "alerta_usina" as const,
        mensagem: texto,
        urgente: true,
        alertaInversorId,
        status: estoura ? "falha" : "pendente",
        erro: estoura
          ? `Teto diário de ${teto} mensagens atingido (Parâmetros). Reenvie em /programacao/envios.`
          : null,
      }))
    )
    .select("id, telefone, mensagem");
  if (error) return { enviados: 0, falhas: 0, semDestino: false, erro: `Falha ao registrar o envio: ${error.message}` };
  if (estoura) return { enviados: 0, falhas: envios?.length ?? 0, semDestino: false, erro: null };

  let enviados = 0;
  let falhas = 0;
  for (const envio of envios ?? []) {
    const destino = ehGrupo(envio.telefone) ? envio.telefone : telefoneParaEnvio(envio.telefone);
    const r = await enviarTexto(destino, envio.mensagem);
    if (r.ok) enviados++;
    else falhas++;
    await supabase
      .from("EnvioWhatsapp")
      .update({
        status: r.ok ? "enviado" : "falha",
        erro: r.ok ? null : r.erro,
        tentativas: 1,
        enviadoEm: r.ok ? new Date().toISOString() : null,
      })
      .eq("id", envio.id);
  }

  return { enviados, falhas, semDestino: false, erro: null };
}
