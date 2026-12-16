// Dados do painel de usinas por inversor. SERVER ONLY (usa lib/supabase.ts).
//
// Um cartão por UFV (unidade geradora), com cada inversor numa linha: status,
// tensões por fase, potência e energia do dia — a partir da LeituraInversor de
// 15 em 15 minutos. O julgamento mora em monitoramento-analise.ts.
//
// Tudo aqui é saída do inversor (o que ele entrega à rede): potência ativa,
// energia do dia e média diária vêm da LeituraInversor, e não da planta do
// iSolarCloud, que pode misturar medidor de consumo do cliente.

import { supabase } from "@/lib/supabase";
import { carregarPainel, type UsinaAgrupada } from "@/lib/monitoramento-servidor";
import { dataRefBrasil } from "@/lib/monitoramento";
import {
  correntesPorEntrada,
  type AvaliacaoInversor,
  type Ocorrencia,
  type StatusInversor,
} from "@/lib/monitoramento-analise";
import {
  agruparPor,
  avaliarInversoresDoDia,
  historicoNosSlots,
  type ContextoQuartil,
} from "@/lib/monitoramento-avaliacao";
import { CORRENTE_MINIMA_A, percentualDaMediana } from "@/lib/monitoramento-quartis";

/** Dias da média diária de geração. */
export const DIAS_MEDIA_DIARIA = 30;

export type InversorNoPainel = {
  id: string;
  /** "INV-01": numeração dentro da UFV, na ordem do nome da planta. */
  rotulo: string;
  nome: string;
  modelo: string | null;
  /** UsinaMonitorada (planta do iSolarCloud): destino do link de detalhe. */
  plantaId: string;
  status: StatusInversor;
  ocorrencias: Ocorrencia[];
  /** Valores da última leitura com dado novo; nulos se offline. */
  tensaoFaseA: number | null;
  tensaoFaseB: number | null;
  tensaoFaseC: number | null;
  potenciaKw: number | null;
  correnteFaseA: number | null;
  correnteFaseB: number | null;
  correnteFaseC: number | null;
  potenciaReativaKvar: number | null;
  isolamentoKohm: number | null;
  temperaturaInternaC: number | null;
  /** Entradas CC (MPPT e strings) da última leitura. */
  entradas: EntradaNoPainel[];
  /** Potência atual em % da mediana do mesmo horário (base do quartil). */
  percentualDoNormal: number | null;
  medianaPotenciaKw: number | null;
  limiteInferiorPotenciaKw: number | null;
  /** Dias na base do quartil de potência (carência: ver Configurações). */
  diasBasePotencia: number;
  /** Energia de hoje: vale mesmo offline — é o que gerou até cair. */
  energiaHojeKwh: number | null;
  /** Slot da última leitura válida de hoje. */
  ultimoSlot: number | null;
  ultimaHoraDispositivo: string | null;
};

export type EntradaNoPainel = {
  /** "mppt:2", "string:5". */
  entrada: string;
  tipo: "mppt" | "string";
  numero: number;
  tensao: number | null;
  corrente: number | null;
  ignorada: boolean;
  /** Já passou de 0,5 A neste horário (histórico) ou hoje. */
  ativa: boolean;
};

export type StatusUfv = "normal" | "atencao" | "falha" | "offline";

export type UfvNoPainel = {
  id: string;
  cliente: string;
  nome: string;
  potenciaInstaladaKwp: number | null;
  status: StatusUfv;
  inversores: InversorNoPainel[];
  potenciaKw: number | null;
  energiaHojeKwh: number | null;
  /** Slot mais recente com dado entre os inversores ("até HH:MM"). */
  ultimoSlot: number | null;
  mediaDiariaKwh: number | null;
  diasNaMedia: number;
  ocorrencias: (Ocorrencia & { inversor: string })[];
  criticos: number;
  /** Plantas sem inversor descoberto ainda (getDeviceList não rodou). */
  plantasSemInversor: number;
};

export type PainelInversores = {
  hoje: string;
  ufvs: UfvNoPainel[];
  /** Slot da coleta de inversores mais recente do dia. */
  slotAtual: number | null;
  ultimaColetaEm: string | null;
};

export async function carregarPainelInversores(hoje = dataRefBrasil()): Promise<PainelInversores> {
  const { grupos } = await carregarPainel(hoje);
  const vazio: PainelInversores = { hoje, ufvs: [], slotAtual: null, ultimaColetaEm: null };
  if (!grupos.length) return vazio;

  const plantaIds = grupos.flatMap((g) => g.inversores.map((i) => i.id));

  const { data: inversoresData } = await supabase
    .from("InversorMonitorado")
    .select("id, usinaMonitoradaId, psKey, nome, modelo")
    .in("usinaMonitoradaId", plantaIds)
    .eq("ativo", true);

  const inversores = inversoresData ?? [];
  const idsInversores = inversores.map((i) => i.id);
  const [{ avaliacoes, contextos, slotAtual, ultimaColetaEm }, fechamentos] = await Promise.all([
    avaliarInversoresDoDia(idsInversores, hoje),
    // Média diária: a maior energia do dia de cada inversor, lida no fim da
    // tarde (16:30–18:45), quando o acumulado do dia já está completo.
    historicoNosSlots(idsInversores, SLOTS_FECHAMENTO, hoje, DIAS_MEDIA_DIARIA),
  ]);

  const inversoresPorPlanta = agruparPor(inversores, (i) => i.usinaMonitoradaId);
  const mediaPorInversor = mediaDiariaPorInversor(fechamentos);

  const ufvs = grupos.map((grupo) =>
    montarUfv(grupo, {
      inversoresPorPlanta,
      avaliacoes,
      contextos,
      mediaPorInversor,
      slotAtual,
    })
  );

  return { hoje, ufvs, slotAtual, ultimaColetaEm };
}

function montarUfv(
  grupo: UsinaAgrupada,
  ctx: {
    inversoresPorPlanta: Map<string, { id: string; psKey: string; nome: string | null; modelo: string | null }[]>;
    avaliacoes: Map<string, AvaliacaoInversor>;
    contextos: Map<string, ContextoQuartil>;
    mediaPorInversor: Map<string, Map<string, number>>;
    slotAtual: number | null;
  }
): UfvNoPainel {
  const lista: InversorNoPainel[] = [];
  let plantasSemInversor = 0;

  // grupo.inversores são as PLANTAS (UsinaMonitorada), já em ordem de nome.
  for (const planta of grupo.inversores) {
    const doPlanta = [...(ctx.inversoresPorPlanta.get(planta.id) ?? [])].sort((a, b) =>
      a.psKey.localeCompare(b.psKey, "pt-BR", { numeric: true })
    );
    if (!doPlanta.length) plantasSemInversor++;

    for (const inv of doPlanta) {
      const avaliacao = ctx.avaliacoes.get(inv.id);
      if (!avaliacao) continue;
      const v = avaliacao.ultimaValida;
      const offline = avaliacao.status === "offline";
      const contexto = ctx.contextos.get(inv.id);
      const qPotencia = contexto?.quartis.get("potencia");
      lista.push({
        id: inv.id,
        rotulo: "",
        nome: doPlanta.length > 1 ? `${planta.nome} · ${inv.nome ?? inv.psKey}` : planta.nome,
        modelo: inv.modelo,
        plantaId: planta.id,
        status: avaliacao.status,
        ocorrencias: avaliacao.ocorrencias,
        tensaoFaseA: offline ? null : (v?.tensaoFaseA ?? null),
        tensaoFaseB: offline ? null : (v?.tensaoFaseB ?? null),
        tensaoFaseC: offline ? null : (v?.tensaoFaseC ?? null),
        potenciaKw: offline ? null : (v?.potenciaAtivaKw ?? null),
        correnteFaseA: offline ? null : (v?.correnteFaseA ?? null),
        correnteFaseB: offline ? null : (v?.correnteFaseB ?? null),
        correnteFaseC: offline ? null : (v?.correnteFaseC ?? null),
        potenciaReativaKvar: offline ? null : (v?.potenciaReativaKvar ?? null),
        isolamentoKohm: offline ? null : (v?.isolamentoKohm ?? null),
        temperaturaInternaC: offline ? null : (v?.temperaturaInternaC ?? null),
        entradas: offline || !v ? [] : entradasDaLeitura(v, contexto),
        percentualDoNormal: offline ? null : percentualDaMediana(v?.potenciaAtivaKw ?? null, qPotencia),
        medianaPotenciaKw: qPotencia?.mediana ?? null,
        limiteInferiorPotenciaKw: qPotencia?.limiteInferior ?? null,
        diasBasePotencia: qPotencia?.n ?? 0,
        energiaHojeKwh: v?.energiaDiaKwh ?? null,
        ultimoSlot: v?.slot ?? null,
        ultimaHoraDispositivo: avaliacao.ultimaHoraDispositivo,
      });
    }
  }

  numerarInversores(lista);

  const somar = (valores: (number | null)[]) => {
    const medidos = valores.filter((x): x is number => x !== null);
    return medidos.length ? medidos.reduce((s, x) => s + x, 0) : null;
  };

  const media = mediaDaUfv(lista.map((i) => ctx.mediaPorInversor.get(i.id)));

  const ocorrencias = lista.flatMap((inv) =>
    inv.ocorrencias.map((o) => ({ ...o, inversor: inv.rotulo }))
  );

  // Todos offline = usina offline. Um inversor só offline numa usina que
  // segue gerando é falha (pode estar parado de fato).
  const status: StatusUfv =
    lista.length > 0 && lista.every((i) => i.status === "offline")
      ? "offline"
      : lista.some((i) => i.status === "falha" || i.status === "offline")
        ? "falha"
        : lista.some((i) => i.status === "atencao")
          ? "atencao"
          : "normal";

  // A fonte de verdade é o kWp cadastrado na UC; sem ele, vale a soma do que o
  // iSolarCloud informa por planta — melhor que deixar "% da instalada" vazio.
  const kwpIsolar = somar(grupo.inversores.map((p) => p.potenciaIsolarKwp));

  return {
    id: grupo.unidadeId,
    cliente: grupo.cliente,
    nome: grupo.nome,
    potenciaInstaladaKwp: grupo.potenciaInstaladaKwp ?? kwpIsolar,
    status,
    inversores: lista,
    potenciaKw: somar(lista.map((i) => i.potenciaKw)),
    energiaHojeKwh: somar(lista.map((i) => i.energiaHojeKwh)),
    ultimoSlot: lista.reduce<number | null>(
      (m, i) => (i.ultimoSlot !== null && (m === null || i.ultimoSlot > m) ? i.ultimoSlot : m),
      null
    ),
    mediaDiariaKwh: media?.media ?? null,
    diasNaMedia: media?.dias ?? 0,
    ocorrencias,
    criticos: ocorrencias.filter((o) => o.gravidade === "critico").length,
    plantasSemInversor,
  };
}

/**
 * "INV-NN" de cada inversor da UFV.
 *
 * Quando cada planta tem um inversor e o nome dela termina num número único
 * ("Gouveia Eng Parnamirim - 03", "Parnamirim-02"), o rótulo segue esse número
 * — que é como a equipe chama o inversor em campo. A ordem alfabética não
 * serve: "Parnamirim-02" cai depois de "Parnamirim - 04". Senão, numera na
 * ordem em que vieram.
 */
function numerarInversores(lista: InversorNoPainel[]) {
  const numeros = lista.map((inv) => {
    const m = /(\d+)\s*$/.exec(inv.nome);
    return m ? Number(m[1]) : null;
  });
  const usaNomes =
    numeros.every((n) => n !== null && n > 0) && new Set(numeros).size === numeros.length;

  if (usaNomes) {
    const ordem = lista.map((inv, i) => ({ inv, n: numeros[i]! })).sort((a, b) => a.n - b.n);
    lista.splice(0, lista.length, ...ordem.map((o) => o.inv));
    for (const { inv, n } of ordem) inv.rotulo = `INV-${String(n).padStart(2, "0")}`;
    return;
  }
  lista.forEach((inv, i) => {
    inv.rotulo = `INV-${String(i + 1).padStart(2, "0")}`;
  });
}

/** 16:30 a 18:45: o acumulado do dia já está completo. */
const SLOTS_FECHAMENTO = Array.from({ length: 10 }, (_, i) => 66 + i);

/** Maior energia do dia de cada inversor, por dia (a energia do dia só cresce). */
function mediaDiariaPorInversor(
  leituras: { inversorMonitoradoId: string; dataRef: string; energiaDiaKwh?: unknown }[]
) {
  const porInversor = new Map<string, Map<string, number>>();
  for (const l of leituras) {
    if (l.energiaDiaKwh === null || l.energiaDiaKwh === undefined) continue;
    const valor = Number(l.energiaDiaKwh);
    const dias = porInversor.get(l.inversorMonitoradoId) ?? new Map<string, number>();
    dias.set(l.dataRef, Math.max(dias.get(l.dataRef) ?? 0, valor));
    porInversor.set(l.inversorMonitoradoId, dias);
  }
  return porInversor;
}

/** Soma dos inversores dia a dia; média só dos dias em que algum mediu. */
function mediaDaUfv(dias: (Map<string, number> | undefined)[]) {
  const total = new Map<string, number>();
  for (const mapa of dias) {
    for (const [dia, kwh] of mapa ?? []) total.set(dia, (total.get(dia) ?? 0) + kwh);
  }
  if (!total.size) return null;
  const valores = [...total.values()];
  return { media: valores.reduce((s, x) => s + x, 0) / valores.length, dias: valores.length };
}

/** MPPTs e strings da leitura, com tensão, corrente e a marcação do cadastro. */
function entradasDaLeitura(
  v: NonNullable<AvaliacaoInversor["ultimaValida"]>,
  contexto: ContextoQuartil | undefined
): EntradaNoPainel[] {
  const correntes = new Map(correntesPorEntrada(v).map((c) => [c.entrada, c.corrente]));
  const lista: EntradaNoPainel[] = [];
  const montar = (tipo: "mppt" | "string", tensoes: (number | null)[] | null, n: number) => {
    const entrada = `${tipo}:${n}`;
    const corrente = correntes.get(entrada) ?? null;
    const tensao = tensoes?.[n - 1] ?? null;
    if (corrente === null && tensao === null) return;
    lista.push({
      entrada,
      tipo,
      numero: n,
      tensao,
      corrente,
      ignorada: contexto?.entradasIgnoradas.has(entrada) ?? false,
      ativa: (contexto?.entradasAtivas.has(entrada) ?? false) || (corrente ?? 0) > CORRENTE_MINIMA_A,
    });
  };
  const nMppt = Math.max(v.mpptTensao?.length ?? 0, v.mpptCorrente?.length ?? 0);
  for (let n = 1; n <= nMppt; n++) montar("mppt", v.mpptTensao, n);
  const nString = Math.max(v.stringTensao?.length ?? 0, v.stringCorrente?.length ?? 0);
  for (let n = 1; n <= nString; n++) montar("string", v.stringTensao, n);
  return lista;
}
