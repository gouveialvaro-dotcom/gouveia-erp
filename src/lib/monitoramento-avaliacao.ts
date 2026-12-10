// Avaliação dos inversores no dia, a partir da LeituraInversor. SERVER ONLY.
//
// Uma só função para a tela e para a rotina de alertas: se cada uma buscasse e
// julgasse do seu jeito, o painel diria "normal" enquanto o WhatsApp avisava
// falha — ou o contrário.

import { supabase } from "@/lib/supabase";
import { somarDias } from "@/lib/pos-venda";
import {
  avaliarInversor,
  DIAS_REFERENCIA_POTENCIA,
  referenciasDePotencia,
  type AvaliacaoInversor,
  type LeituraParaAnalise,
} from "@/lib/monitoramento-analise";

const SELECT_LEITURA =
  "inversorMonitoradoId, slot, coletadoEm, dadoNovo, horaDispositivo, tensaoFaseA, tensaoFaseB, tensaoFaseC, potenciaAtivaKw, energiaDiaKwh, statusFalha, statusOperacao";

type LinhaLeitura = LeituraParaAnalise & { inversorMonitoradoId: string; coletadoEm: string };

export type AvaliacaoDoDia = {
  avaliacoes: Map<string, AvaliacaoInversor>;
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
    todas.push(...data);
    if (data.length < pagina) break;
  }
  return todas;
}

export async function avaliarInversoresDoDia(ids: string[], hoje: string): Promise<AvaliacaoDoDia> {
  const avaliacoes = new Map<string, AvaliacaoInversor>();
  if (!ids.length) return { avaliacoes, slotAtual: null, ultimaColetaEm: null };

  const leiturasHoje = await leiturasDoDia(ids, hoje);
  const slotAtual = leiturasHoje.reduce<number | null>(
    (maior, l) => (maior === null || l.slot > maior ? l.slot : maior),
    null
  );
  const ultimaColetaEm = leiturasHoje.map((l) => l.coletadoEm).sort().at(-1) ?? null;

  // Referência de potência só para os slots julgados agora (os dois últimos):
  // buscar 14 dias inteiros seria ~20 mil linhas sem necessidade. Em lotes de
  // 30 inversores: 30 × 2 slots × 14 dias = 840 linhas, abaixo do teto de 1000.
  const slotsJulgados = slotAtual === null ? [] : [slotAtual - 1, slotAtual];
  const historico: { inversorMonitoradoId: string; slot: number; potenciaAtivaKw: number | null }[] = [];
  if (slotsJulgados.length) {
    const lotes = [];
    for (let i = 0; i < ids.length; i += 30) lotes.push(ids.slice(i, i + 30));
    const respostas = await Promise.all(
      lotes.map((lote) =>
        supabase
          .from("LeituraInversor")
          .select("inversorMonitoradoId, slot, potenciaAtivaKw")
          .in("inversorMonitoradoId", lote)
          .in("slot", slotsJulgados)
          .eq("dadoNovo", true)
          .gte("dataRef", somarDias(hoje, -DIAS_REFERENCIA_POTENCIA))
          .lt("dataRef", hoje)
      )
    );
    for (const r of respostas) historico.push(...(r.data ?? []));
  }

  const porInversor = agruparPor(leiturasHoje, (l) => l.inversorMonitoradoId);
  const historicoPorInversor = agruparPor(historico, (l) => l.inversorMonitoradoId);

  for (const id of ids) {
    avaliacoes.set(
      id,
      avaliarInversor({
        leiturasHoje: porInversor.get(id) ?? [],
        slotAtual,
        referencias: referenciasDePotencia(historicoPorInversor.get(id) ?? []),
      })
    );
  }

  return { avaliacoes, slotAtual, ultimaColetaEm };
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
