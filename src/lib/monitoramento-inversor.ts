// Coleta de 15 em 15 minutos de cada inversor das usinas monitoradas. SERVER ONLY.
//
// Roda das 06h00 às 18h45 (Brasil) e grava, por inversor, tensão CA por fase,
// potência ativa, energia do dia/mês, tensão e corrente de MPPT e de string,
// isolamento e códigos de status (ver LeituraInversor, scripts/sql/023).
//
// Depois de gravar, processa os alertas (monitoramento-alertas.ts): regras
// fixas, quartil histórico e entrada MPPT/string em 0 A.
//
// Convive com a coleta das janelas e a horária, que seguem lendo a PLANTA.

import { supabase } from "@/lib/supabase";
import {
  lerTempoRealInversores,
  listarDispositivos,
  PONTO,
  PONTOS_MPPT_CORRENTE,
  PONTOS_MPPT_TENSAO,
  PONTOS_STRING_CORRENTE,
  PONTOS_STRING_TENSAO,
  type LeituraTempoReal,
} from "@/lib/isolarcloud";
import { SELECT_USINA_COLETA } from "@/lib/monitoramento-coleta";
import { dataRefBrasil, elegivelParaColeta, minutosDoDiaBrasil } from "@/lib/monitoramento";
import { horarioDoSlot } from "@/lib/monitoramento-analise";
import { processarAlertasInversores, type ResultadoAlertas } from "@/lib/monitoramento-alertas";

export { horarioDoSlot };

/** Faixa da coleta: slot 24 (06:00) a 75 (18:45). */
export const SLOT_INICIO = 24;
export const SLOT_FIM = 75;

/** device_type do inversor no getDeviceList. */
const TIPO_INVERSOR = 1;

/**
 * De quanto em quanto tempo a lista de inversores de cada planta é conferida.
 * Inversor trocado é raro; conferir a cada coleta seria uma chamada por planta
 * a cada 15 minutos sem motivo.
 */
const HORAS_ENTRE_VERIFICACOES = 20;

/** Teto de plantas conferidas por execução, para a coleta nunca demorar. */
const MAX_VERIFICACOES_POR_EXECUCAO = 40;

/**
 * Tolerância do relógio do inversor em relação ao horário de Brasília.
 *
 * O iSolarCloud recebe dado de 5 em 5 minutos, então o normal é device_time
 * até ~10 minutos atrás. Até 60 minutos de atraso ainda é dado de agora (fila
 * do datalogger). E há inversores com relógio 1h ADIANTADO (fuso configurado
 * errado na instalação) — por isso o limite para frente é 75 minutos.
 */
const ATRASO_MAXIMO_MIN = 60;
const ADIANTAMENTO_MAXIMO_MIN = 75;

export type ResultadoColetaInversores = {
  dataRef: string;
  slot: number;
  /** "HH:MM" do slot, para o log ficar legível. */
  horario: string;
  foraDaFaixa: boolean;
  usinas: number;
  inversores: number;
  /** Plantas cuja lista de inversores foi conferida nesta execução. */
  plantasVerificadas: number;
  gravadas: number;
  dadosNovos: number;
  /** Inversores que devolveram dado velho: fora do ar ou datalogger parado. */
  semDadoNovo: number;
  /** ps_keys que a API não devolveu. */
  semRetorno: string[];
  /** Falha de COLETA (API, rede, banco) — nunca é inversor em falha. */
  erro: string | null;
  /** Alertas abertos/fechados e avisos de WhatsApp desta coleta. */
  alertas: ResultadoAlertas | null;
};

export function slotBrasil(instante: Date = new Date()) {
  return Math.floor(minutosDoDiaBrasil(instante) / 15);
}


export async function coletarInversores(
  opcoes: { agora?: Date; forcar?: boolean } = {}
): Promise<ResultadoColetaInversores> {
  const agora = opcoes.agora ?? new Date();
  const hoje = dataRefBrasil(agora);
  const slot = slotBrasil(agora);

  const resultado: ResultadoColetaInversores = {
    dataRef: hoje,
    slot,
    horario: horarioDoSlot(slot),
    foraDaFaixa: false,
    usinas: 0,
    inversores: 0,
    plantasVerificadas: 0,
    gravadas: 0,
    dadosNovos: 0,
    semDadoNovo: 0,
    semRetorno: [],
    erro: null,
    alertas: null,
  };

  // À noite todo inversor dorme e devolve dado velho: gravar isso só encheria
  // o histórico de linhas vazias.
  if (!opcoes.forcar && (slot < SLOT_INICIO || slot > SLOT_FIM)) {
    resultado.foraDaFaixa = true;
    return resultado;
  }

  const { data: cadastradas, error: erroCadastro } = await supabase
    .from("UsinaMonitorada")
    .select(SELECT_USINA_COLETA)
    .eq("ativo", true);
  if (erroCadastro) {
    resultado.erro = `Falha ao ler as usinas: ${erroCadastro.message}`;
    return resultado;
  }

  const usinas = (cadastradas ?? []).filter(
    (u) => u.cliente && elegivelParaColeta(u, u.cliente, hoje)
  );
  resultado.usinas = usinas.length;
  if (!usinas.length) return resultado;

  const verificacao = await verificarInversores(usinas, agora);
  resultado.plantasVerificadas = verificacao.verificadas;
  if (verificacao.erro) resultado.erro = verificacao.erro;

  const { data: inversoresData, error: erroInversores } = await supabase
    .from("InversorMonitorado")
    .select("id, psKey")
    .in(
      "usinaMonitoradaId",
      usinas.map((u) => u.id)
    )
    .eq("ativo", true);
  if (erroInversores) {
    resultado.erro = `Falha ao ler os inversores: ${erroInversores.message}`;
    return resultado;
  }
  const inversores = inversoresData ?? [];
  resultado.inversores = inversores.length;
  if (!inversores.length) return resultado;

  const resposta = await lerTempoRealInversores(inversores.map((i) => i.psKey));
  if (!resposta.ok) {
    resultado.erro = resposta.erro;
    return resultado;
  }
  const porPsKey = new Map(resposta.dados.leituras.map((l) => [l.psKey, l]));

  // Último device_time gravado HOJE antes deste slot: se não mudou, o inversor
  // não mandou nada novo nesses 15 minutos, mesmo que o carimbo pareça recente.
  const { data: anterioresData } = await supabase
    .from("LeituraInversor")
    .select("inversorMonitoradoId, slot, horaDispositivo")
    .in(
      "inversorMonitoradoId",
      inversores.map((i) => i.id)
    )
    .eq("dataRef", hoje)
    .lt("slot", slot)
    .order("slot", { ascending: false });
  const horaAnterior = new Map<string, string | null>();
  for (const l of anterioresData ?? []) {
    if (!horaAnterior.has(l.inversorMonitoradoId)) {
      horaAnterior.set(l.inversorMonitoradoId, l.horaDispositivo);
    }
  }

  const coletadoEm = agora.toISOString();
  const linhas = [];

  for (const inversor of inversores) {
    const leitura = porPsKey.get(inversor.psKey);
    if (!leitura) {
      resultado.semRetorno.push(inversor.psKey);
      continue;
    }

    const horaDispositivo = horaDispositivoIso(leitura.horaDispositivo);
    const dadoNovo = ehDadoNovo({
      horaDispositivo,
      horaAnterior: horaAnterior.get(inversor.id) ?? null,
      agora,
    });

    if (dadoNovo) resultado.dadosNovos++;
    else resultado.semDadoNovo++;

    linhas.push({
      inversorMonitoradoId: inversor.id,
      dataRef: hoje,
      slot,
      coletadoEm,
      horaDispositivo,
      dadoNovo,
      ...(dadoNovo ? grandezas(leitura) : GRANDEZAS_VAZIAS),
    });
  }

  if (linhas.length) {
    const { error } = await supabase
      .from("LeituraInversor")
      .upsert(linhas, { onConflict: "inversorMonitoradoId,dataRef,slot" });
    if (error) {
      resultado.erro = `Falha ao gravar as leituras dos inversores: ${error.message}`;
      return resultado;
    }
    resultado.gravadas = linhas.length;
  }

  // Só com a coleta gravada: julgar sem as leituras desta rodada fecharia
  // alertas por falta de dado, não por o problema ter passado.
  if (resultado.gravadas) {
    try {
      resultado.alertas = await processarAlertasInversores(hoje, agora);
    } catch (erro) {
      // A leitura já está salva; erro nos alertas não pode derrubar a coleta.
      resultado.erro = `Falha ao processar alertas: ${erro instanceof Error ? erro.message : String(erro)}`;
    }
  }

  return resultado;
}

// --- Inventário de inversores ----------------------------------------------

type UsinaComPsId = { id: string; psId: string };

/**
 * Confere no getDeviceList os inversores das plantas que nunca foram
 * conferidas ou que estão há mais de HORAS_ENTRE_VERIFICACOES sem conferir.
 *
 * Inversor que sumiu da lista vira inativo (não é apagado: as leituras dele
 * são histórico). Falha ao listar uma planta não desativa nada — sem resposta
 * não se sabe se o inversor saiu.
 */
async function verificarInversores(usinas: UsinaComPsId[], agora: Date) {
  const { data: existentes, error } = await supabase
    .from("InversorMonitorado")
    .select("id, usinaMonitoradaId, psKey, verificadoEm")
    .in(
      "usinaMonitoradaId",
      usinas.map((u) => u.id)
    );
  if (error) return { verificadas: 0, erro: `Falha ao ler os inversores: ${error.message}` };

  const ultimaVerificacao = new Map<string, number>();
  for (const inv of existentes ?? []) {
    const instante = Date.parse(inv.verificadoEm);
    const atual = ultimaVerificacao.get(inv.usinaMonitoradaId) ?? 0;
    if (instante > atual) ultimaVerificacao.set(inv.usinaMonitoradaId, instante);
  }

  const limite = agora.getTime() - HORAS_ENTRE_VERIFICACOES * 3_600_000;
  const pendentes = usinas
    .filter((u) => (ultimaVerificacao.get(u.id) ?? 0) < limite)
    // Nunca conferidas primeiro: sem inventário a usina não tem leitura nenhuma.
    .sort((a, b) => (ultimaVerificacao.get(a.id) ?? 0) - (ultimaVerificacao.get(b.id) ?? 0))
    .slice(0, MAX_VERIFICACOES_POR_EXECUCAO);

  let verificadas = 0;
  let erro: string | null = null;
  const verificadoEm = agora.toISOString();

  for (const usina of pendentes) {
    const resposta = await listarDispositivos(usina.psId);
    if (!resposta.ok) {
      erro = `Falha ao listar os inversores da planta ${usina.psId}: ${resposta.erro}`;
      continue;
    }

    const encontrados = resposta.dados.filter((d) => d.tipo === TIPO_INVERSOR && d.psKey);
    if (encontrados.length) {
      const { error: erroUpsert } = await supabase.from("InversorMonitorado").upsert(
        encontrados.map((d) => ({
          usinaMonitoradaId: usina.id,
          psKey: d.psKey!,
          numeroSerie: d.numeroSerie,
          nome: d.nome,
          modelo: d.modelo,
          ativo: true,
          verificadoEm,
        })),
        { onConflict: "psKey" }
      );
      if (erroUpsert) {
        erro = `Falha ao gravar os inversores da planta ${usina.psId}: ${erroUpsert.message}`;
        continue;
      }
    }

    const chaves = new Set(encontrados.map((d) => d.psKey));
    const sumiram = (existentes ?? [])
      .filter((i) => i.usinaMonitoradaId === usina.id && !chaves.has(i.psKey))
      .map((i) => i.id);
    if (sumiram.length) {
      await supabase
        .from("InversorMonitorado")
        .update({ ativo: false, verificadoEm })
        .in("id", sumiram);
    }
    verificadas++;
  }

  return { verificadas, erro };
}

// --- Frescor do dado -------------------------------------------------------

/** "20261210145000" → "2026-12-10T14:50:00" (sem fuso), ou nulo se ilegível. */
export function horaDispositivoIso(valor: string | null) {
  if (!valor) return null;
  const m = /^(\d{4})(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})$/.exec(valor);
  if (!m) return null;
  return `${m[1]}-${m[2]}-${m[3]}T${m[4]}:${m[5]}:${m[6]}`;
}

/**
 * O dado devolvido é de agora, ou é o último valor que o inversor mandou antes
 * de sair do ar?
 *
 * Duas condições: o relógio do inversor está perto do horário de Brasília, e
 * ele mudou desde a leitura anterior de hoje. Só a primeira deixaria passar
 * datalogger congelado com carimbo recente; só a segunda aceitaria, na primeira
 * leitura do dia, o valor de meses atrás.
 */
export function ehDadoNovo(dados: {
  horaDispositivo: string | null;
  horaAnterior: string | null;
  agora: Date;
}) {
  if (!dados.horaDispositivo) return false;
  if (dados.horaAnterior && mesmoInstante(dados.horaAnterior, dados.horaDispositivo)) return false;

  // Os dois lados como relógio de parede de Brasília, sem fuso, comparados
  // como se fossem UTC: o que importa é só a diferença.
  const agoraLocal =
    Date.parse(`${dataRefBrasil(dados.agora)}T00:00:00Z`) +
    minutosDoDiaBrasil(dados.agora) * 60_000;
  const dispositivo = Date.parse(`${dados.horaDispositivo}Z`);
  if (Number.isNaN(dispositivo)) return false;

  const atrasoMin = (agoraLocal - dispositivo) / 60_000;
  return atrasoMin <= ATRASO_MAXIMO_MIN && atrasoMin >= -ADIANTAMENTO_MAXIMO_MIN;
}

/** O Postgres devolve "2026-12-10T14:50:00" e às vezes com espaço; compara o instante. */
function mesmoInstante(a: string, b: string) {
  return Date.parse(`${a.replace(" ", "T")}Z`) === Date.parse(`${b.replace(" ", "T")}Z`);
}

// --- Grandezas -------------------------------------------------------------

const GRANDEZAS_VAZIAS = {
  tensaoFaseA: null,
  tensaoFaseB: null,
  tensaoFaseC: null,
  correnteFaseA: null,
  correnteFaseB: null,
  correnteFaseC: null,
  potenciaAtivaKw: null,
  potenciaReativaKvar: null,
  energiaDiaKwh: null,
  energiaMesKwh: null,
  energiaTotalKwh: null,
  mpptTensao: null,
  mpptCorrente: null,
  stringTensao: null,
  stringCorrente: null,
  isolamentoKohm: null,
  temperaturaInternaC: null,
  statusOperacao: null,
  statusFalha: null,
};

function grandezas(leitura: LeituraTempoReal) {
  const p = (ponto: number) => leitura.pontos.get(ponto) ?? null;
  const milesimo = (ponto: number) => {
    const valor = p(ponto);
    return valor === null ? null : valor / 1000;
  };
  const statusOperacao = p(PONTO.statusOperacao);

  return {
    tensaoFaseA: p(PONTO.tensaoFaseA),
    tensaoFaseB: p(PONTO.tensaoFaseB),
    tensaoFaseC: p(PONTO.tensaoFaseC),
    correnteFaseA: p(PONTO.correnteFaseA),
    correnteFaseB: p(PONTO.correnteFaseB),
    correnteFaseC: p(PONTO.correnteFaseC),
    // Catálogo: potência em W e energia em Wh. Gravado em kW e kWh, como o
    // resto do módulo.
    potenciaAtivaKw: milesimo(PONTO.potenciaAtivaW),
    potenciaReativaKvar: milesimo(PONTO.potenciaReativaVar),
    energiaDiaKwh: milesimo(PONTO.energiaDiaWh),
    energiaMesKwh: milesimo(PONTO.energiaMesWh),
    energiaTotalKwh: milesimo(PONTO.energiaTotalWh),
    mpptTensao: serie(leitura, PONTOS_MPPT_TENSAO),
    mpptCorrente: serie(leitura, PONTOS_MPPT_CORRENTE),
    stringTensao: serie(leitura, PONTOS_STRING_TENSAO),
    stringCorrente: serie(leitura, PONTOS_STRING_CORRENTE),
    isolamentoKohm: p(PONTO.isolamentoKohm),
    temperaturaInternaC: p(PONTO.temperaturaInternaC),
    statusOperacao: statusOperacao === null ? null : Math.trunc(statusOperacao),
    statusFalha: leitura.statusFalha,
  };
}

/**
 * Valores na ordem dos pontos (MPPT 1, 2, … / String 1, 2, …), com nulo onde o
 * modelo não mandou. Os nulos do FIM são cortados: um inversor de 2 MPPTs fica
 * com 2 posições, não 10. Nenhum ponto → nulo.
 */
function serie(leitura: LeituraTempoReal, pontos: number[]) {
  const valores = pontos.map((ponto) => leitura.pontos.get(ponto) ?? null);
  while (valores.length && valores[valores.length - 1] === null) valores.pop();
  return valores.length ? valores : null;
}
