// Dados do painel de usinas por inversor. SERVER ONLY (usa lib/supabase.ts).
//
// Um cartão por UFV (unidade geradora), com cada inversor numa linha: status,
// tensões por fase, potência e energia do dia — a partir da LeituraInversor de
// 15 em 15 minutos. O julgamento mora em monitoramento-analise.ts.

import { supabase } from "@/lib/supabase";
import { carregarPainel, type UsinaAgrupada } from "@/lib/monitoramento-servidor";
import { dataRefBrasil } from "@/lib/monitoramento";
import { somarDias } from "@/lib/pos-venda";
import type { AvaliacaoInversor, Ocorrencia, StatusInversor } from "@/lib/monitoramento-analise";
import { agruparPor, avaliarInversoresDoDia } from "@/lib/monitoramento-avaliacao";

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
  /** Energia de hoje: vale mesmo offline — é o que gerou até cair. */
  energiaHojeKwh: number | null;
  /** Slot da última leitura válida de hoje. */
  ultimoSlot: number | null;
  ultimaHoraDispositivo: string | null;
};

export type StatusUfv = "normal" | "falha" | "offline";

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

  const [{ data: inversoresData }, { data: leiturasUsinaData }] = await Promise.all([
    supabase
      .from("InversorMonitorado")
      .select("id, usinaMonitoradaId, psKey, nome, modelo")
      .in("usinaMonitoradaId", plantaIds)
      .eq("ativo", true),
    // Média diária: a LeituraUsina tem histórico desde antes da coleta por
    // inversor, e o valor do dia já é o total da planta.
    supabase
      .from("LeituraUsina")
      .select("usinaMonitoradaId, dataRef, energiaDiaKwh")
      .in("usinaMonitoradaId", plantaIds)
      .gte("dataRef", somarDias(hoje, -DIAS_MEDIA_DIARIA))
      .lt("dataRef", hoje),
  ]);

  const inversores = inversoresData ?? [];
  const idsInversores = inversores.map((i) => i.id);
  const { avaliacoes, slotAtual, ultimaColetaEm } = await avaliarInversoresDoDia(
    idsInversores,
    hoje
  );

  const inversoresPorPlanta = agruparPor(inversores, (i) => i.usinaMonitoradaId);
  const mediaPorPlanta = mediaDiariaPorPlanta(leiturasUsinaData ?? []);

  const ufvs = grupos.map((grupo) =>
    montarUfv(grupo, {
      inversoresPorPlanta,
      avaliacoes,
      mediaPorPlanta,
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
    mediaPorPlanta: Map<string, { media: number; dias: number }>;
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

  const medias = grupo.inversores
    .map((p) => ctx.mediaPorPlanta.get(p.id))
    .filter((m): m is { media: number; dias: number } => !!m);

  const ocorrencias = lista.flatMap((inv) =>
    inv.ocorrencias.map((o) => ({ ...o, inversor: inv.rotulo }))
  );

  const status: StatusUfv =
    lista.length > 0 && lista.every((i) => i.status === "offline")
      ? "offline"
      : lista.some((i) => i.status !== "normal")
        ? "falha"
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
    mediaDiariaKwh: medias.length ? medias.reduce((s, m) => s + m.media, 0) : null,
    diasNaMedia: medias.reduce((m, x) => Math.max(m, x.dias), 0),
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

/**
 * Média da geração diária de cada planta nos dias com dado. Um dia tem até três
 * leituras (manhã, meio-dia, fim de tarde): vale a maior, que é a mais completa
 * porque a energia do dia só cresce.
 */
function mediaDiariaPorPlanta(
  leituras: { usinaMonitoradaId: string; dataRef: string; energiaDiaKwh: number | null }[]
) {
  const maiorDoDia = new Map<string, Map<string, number>>();
  for (const l of leituras) {
    if (l.energiaDiaKwh === null) continue;
    const dias = maiorDoDia.get(l.usinaMonitoradaId) ?? new Map<string, number>();
    dias.set(l.dataRef, Math.max(dias.get(l.dataRef) ?? 0, l.energiaDiaKwh));
    maiorDoDia.set(l.usinaMonitoradaId, dias);
  }
  const medias = new Map<string, { media: number; dias: number }>();
  for (const [planta, dias] of maiorDoDia) {
    const valores = [...dias.values()];
    medias.set(planta, {
      media: valores.reduce((s, x) => s + x, 0) / valores.length,
      dias: valores.length,
    });
  }
  return medias;
}
