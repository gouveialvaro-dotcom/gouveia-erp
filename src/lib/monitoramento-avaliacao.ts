// Avaliação dos inversores no dia, a partir da LeituraInversor. SERVER ONLY.
//
// Uma só função para a tela e para a rotina de alertas: se cada uma buscasse e
// julgasse do seu jeito, o painel diria "normal" enquanto o WhatsApp avisava
// falha — ou o contrário.

import { supabase } from "@/lib/supabase";
import { somarDias } from "@/lib/pos-venda";
import {
  avaliarInversor,
  correntesPorEntrada,
  type AvaliacaoInversor,
  type LeituraParaAnalise,
} from "@/lib/monitoramento-analise";
import {
  CORRENTE_MINIMA_A,
  quartisDoHistorico,
  type ConfiguracaoQuartil,
  type IdGrandeza,
  type Quartis,
} from "@/lib/monitoramento-quartis";
import { carregarConfiguracao } from "@/lib/monitoramento-configuracao";

/** Grandezas de uma leitura — o mesmo recorte serve para hoje e para o histórico. */
export const SELECT_GRANDEZAS =
  "tensaoFaseA, tensaoFaseB, tensaoFaseC, correnteFaseA, correnteFaseB, correnteFaseC, potenciaAtivaKw, potenciaReativaKvar, energiaDiaKwh, mpptTensao, mpptCorrente, stringTensao, stringCorrente, isolamentoKohm, temperaturaInternaC";

const SELECT_LEITURA =
  "inversorMonitoradoId, slot, coletadoEm, dadoNovo, horaDispositivo, statusFalha, statusOperacao, tensaoFaseA, tensaoFaseB, tensaoFaseC, correnteFaseA, correnteFaseB, correnteFaseC, potenciaAtivaKw, potenciaReativaKvar, energiaDiaKwh, mpptTensao, mpptCorrente, stringTensao, stringCorrente, isolamentoKohm, temperaturaInternaC";

const SELECT_HISTORICO =
  "inversorMonitoradoId, slot, dataRef, tensaoFaseA, tensaoFaseB, tensaoFaseC, correnteFaseA, correnteFaseB, correnteFaseC, potenciaAtivaKw, potenciaReativaKvar, energiaDiaKwh, mpptTensao, mpptCorrente, stringTensao, stringCorrente, isolamentoKohm, temperaturaInternaC";

type LinhaLeitura = LeituraParaAnalise & { inversorMonitoradoId: string; coletadoEm: string };

/** O Postgres devolve numeric como número no supabase-js, mas arrays podem vir com texto. */
function numeros(serie: unknown): (number | null)[] | null {
  if (!Array.isArray(serie)) return null;
  return serie.map((v) => (v === null || v === undefined ? null : Number(v)));
}

function normalizar<T extends Record<string, unknown>>(l: T) {
  return {
    ...l,
    mpptTensao: numeros(l.mpptTensao),
    mpptCorrente: numeros(l.mpptCorrente),
    stringTensao: numeros(l.stringTensao),
    stringCorrente: numeros(l.stringCorrente),
  };
}

export type ContextoQuartil = {
  /** Base do horário da leitura atual do inversor. */
  quartis: Map<IdGrandeza, Quartis>;
  /** Slot a que os quartis se referem. */
  slot: number | null;
  /** Entradas que já passaram de 0,5 A nesse horário (histórico) ou hoje. */
  entradasAtivas: Set<string>;
  entradasIgnoradas: Set<string>;
};

export type AvaliacaoDoDia = {
  avaliacoes: Map<string, AvaliacaoInversor>;
  contextos: Map<string, ContextoQuartil>;
  configuracao: ConfiguracaoQuartil;
  /** Slot da coleta de inversores mais recente do dia. */
  slotAtual: number | null;
  ultimaColetaEm: string | null;
};

/**
 * O PostgREST do Supabase devolve no máximo 1000 linhas por pedido. Um dia de
 * 30 inversores já passa disso (~1.500 leituras), então pagina-se.
 */
async function leiturasDoDia(ids: string[], dataRef: string): Promise<LinhaLeitura[]> {
  const todas: LinhaLeitura[] = [];
  const pagina = 1000;
  for (let inicio = 0; inicio < 50_000; inicio += pagina) {
    const { data, error } = await supabase
      .from("LeituraInversor")
      .select(SELECT_LEITURA)
      .in("inversorMonitoradoId", ids)
      .eq("dataRef", dataRef)
      .order("id")
      .range(inicio, inicio + pagina - 1);
    if (error || !data?.length) break;
    todas.push(...data.map((l) => normalizar(l) as LinhaLeitura));
    if (data.length < pagina) break;
  }
  return todas;
}

type LinhaHistorico = ReturnType<typeof normalizar<Record<string, unknown>>> & {
  inversorMonitoradoId: string;
  slot: number;
  dataRef: string;
};

/**
 * Leituras dos últimos `dias` (sem hoje) dos inversores, só nos slots pedidos.
 * Usa o índice (inversor, slot, dataRef) da migração 027.
 */
export async function historicoNosSlots(
  ids: string[],
  slots: number[],
  hoje: string,
  dias: number
): Promise<LinhaHistorico[]> {
  if (!ids.length || !slots.length) return [];
  // Lotes que caibam numa página: inversores × slots × dias < 1000.
  const porLote = Math.max(1, Math.floor(900 / (slots.length * dias)));
  const lotes: string[][] = [];
  for (let i = 0; i < ids.length; i += porLote) lotes.push(ids.slice(i, i + porLote));

  const respostas = await Promise.all(
    lotes.map(async (lote) => {
      const linhas: LinhaHistorico[] = [];
      for (let inicio = 0; inicio < 20_000; inicio += 1000) {
        const { data, error } = await supabase
          .from("LeituraInversor")
          .select(SELECT_HISTORICO)
          .in("inversorMonitoradoId", lote)
          .in("slot", slots)
          .eq("dadoNovo", true)
          .gte("dataRef", somarDias(hoje, -dias))
          .lt("dataRef", hoje)
          .order("id")
          .range(inicio, inicio + 999);
        if (error || !data?.length) break;
        linhas.push(...data.map((l) => normalizar(l) as LinhaHistorico));
        if (data.length < 1000) break;
      }
      return linhas;
    })
  );
  return respostas.flat();
}

export async function avaliarInversoresDoDia(ids: string[], hoje: string): Promise<AvaliacaoDoDia> {
  const avaliacoes = new Map<string, AvaliacaoInversor>();
  const contextos = new Map<string, ContextoQuartil>();
  if (!ids.length) {
    return {
      avaliacoes,
      contextos,
      configuracao: await carregarConfiguracao(),
      slotAtual: null,
      ultimaColetaEm: null,
    };
  }

  const [configuracao, leiturasHoje, { data: inversoresData }] = await Promise.all([
    carregarConfiguracao(),
    leiturasDoDia(ids, hoje),
    supabase.from("InversorMonitorado").select("id, entradasIgnoradas").in("id", ids),
  ]);
  const slotAtual = leiturasHoje.reduce<number | null>(
    (maior, l) => (maior === null || l.slot > maior ? l.slot : maior),
    null
  );
  const ultimaColetaEm = leiturasHoje.map((l) => l.coletadoEm).sort().at(-1) ?? null;
  const ignoradasPorInversor = new Map(
    (inversoresData ?? []).map((i) => [i.id, new Set(i.entradasIgnoradas ?? [])])
  );

  // Histórico só dos slots julgados agora: o atual e o anterior (inversor que
  // perdeu a última coleta é julgado pela leitura de 15 minutos antes).
  const slotsJulgados = slotAtual === null ? [] : [slotAtual - 1, slotAtual];
  const historico = await historicoNosSlots(ids, slotsJulgados, hoje, configuracao.diasQuartil);

  const porInversor = agruparPor(leiturasHoje, (l) => l.inversorMonitoradoId);
  const historicoPorInversor = agruparPor(historico, (l) => l.inversorMonitoradoId);

  for (const id of ids) {
    const doDia = porInversor.get(id) ?? [];
    const slotDaLeitura = doDia.filter((l) => l.dadoNovo).map((l) => l.slot).sort((a, b) => a - b).at(-1) ?? null;
    const passado = historicoPorInversor.get(id) ?? [];
    const base = slotDaLeitura === null ? [] : passado.filter((l) => l.slot === slotDaLeitura);

    const entradasAtivas = new Set<string>();
    for (const l of [...passado, ...doDia.filter((x) => x.dadoNovo)]) {
      for (const { entrada, corrente } of correntesPorEntrada(l as LeituraParaAnalise)) {
        if (corrente > CORRENTE_MINIMA_A) entradasAtivas.add(entrada);
      }
    }

    const contexto: ContextoQuartil = {
      quartis: quartisDoHistorico(base as unknown as LeituraParaAnalise[], configuracao.fatorIqr),
      slot: slotDaLeitura,
      entradasAtivas,
      entradasIgnoradas: ignoradasPorInversor.get(id) ?? new Set(),
    };
    contextos.set(id, contexto);

    avaliacoes.set(
      id,
      avaliarInversor({
        leiturasHoje: doDia,
        slotAtual,
        quartis: contexto.quartis,
        configuracao,
        entradasAtivas: contexto.entradasAtivas,
        entradasIgnoradas: contexto.entradasIgnoradas,
      })
    );
  }

  return { avaliacoes, contextos, configuracao, slotAtual, ultimaColetaEm };
}

export function agruparPor<T>(itens: T[], chave: (item: T) => string) {
  const mapa = new Map<string, T[]>();
  for (const item of itens) {
    const k = chave(item);
    const lista = mapa.get(k) ?? [];
    lista.push(item);
    mapa.set(k, lista);
  }
  return mapa;
}
