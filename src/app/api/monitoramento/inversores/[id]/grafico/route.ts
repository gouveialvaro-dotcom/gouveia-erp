import { NextResponse } from "next/server";
import { supabase } from "@/lib/supabase";
import { exigirPermissao, respostaErroApi } from "@/lib/api-auth";
import { dataRefBrasil } from "@/lib/monitoramento";
import { somarDias } from "@/lib/pos-venda";
import { horarioDoSlot } from "@/lib/monitoramento-analise";
import { SELECT_GRANDEZAS } from "@/lib/monitoramento-avaliacao";
import { carregarConfiguracao } from "@/lib/monitoramento-configuracao";
import {
  calcularQuartis,
  definicaoGrandeza,
  entraNaBase,
  valorDaGrandeza,
  type LeituraGrandezas,
  type Quartis,
} from "@/lib/monitoramento-quartis";

// Dados dos gráficos de uma grandeza de um inversor, abertos sob demanda no
// painel (o usuário clica no valor e escolhe temporal ou boxplot).
//
//   ?g=potencia&tipo=temporal&dias=7  → série de 15 em 15 min do período
//   ?g=potencia&tipo=boxplot          → quartis de cada horário (base dos N
//                                       dias das Configurações) + hoje
//
// O boxplot usa as MESMAS funções do alerta (monitoramento-quartis.ts): o
// limite desenhado é o limite que o alerta usa.

export type PontoTemporal = { dataRef: string; slot: number; valor: number };

export type HorarioBoxplot = {
  slot: number;
  horario: string;
  quartis: Quartis | null;
  hoje: number | null;
};

export type RespostaGrafico =
  | {
      tipo: "temporal";
      rotulo: string;
      unidade: string;
      dias: number;
      pontos: PontoTemporal[];
    }
  | {
      tipo: "boxplot";
      rotulo: string;
      unidade: string;
      diasBase: number;
      minDias: number;
      fatorIqr: number;
      slotInicioQuartil: number;
      slotFimQuartil: number;
      /** A grandeza abre alerta por quartil? */
      alerta: "abaixo" | "fora" | null;
      horarios: HorarioBoxplot[];
    };

const PERIODOS = [1, 7, 15, 30, 40, 60, 90];
const SLOT_INICIO = 24;
const SLOT_FIM = 75;

type Linha = LeituraGrandezas & { dataRef: string; slot: number };

async function leituras(inversorId: string, desde: string, ate: string): Promise<Linha[]> {
  const todas: Linha[] = [];
  for (let inicio = 0; inicio < 20_000; inicio += 1000) {
    const { data, error } = await supabase
      .from("LeituraInversor")
      .select(`dataRef, slot, ${SELECT_GRANDEZAS}`)
      .eq("inversorMonitoradoId", inversorId)
      .eq("dadoNovo", true)
      .gte("dataRef", desde)
      .lte("dataRef", ate)
      .order("dataRef")
      .order("slot")
      .range(inicio, inicio + 999);
    if (error || !data?.length) break;
    todas.push(...(data as unknown as Linha[]));
    if (data.length < 1000) break;
  }
  return todas.map((l) => ({
    ...l,
    mpptTensao: l.mpptTensao?.map((v) => (v === null ? null : Number(v))) ?? null,
    mpptCorrente: l.mpptCorrente?.map((v) => (v === null ? null : Number(v))) ?? null,
    stringTensao: l.stringTensao?.map((v) => (v === null ? null : Number(v))) ?? null,
    stringCorrente: l.stringCorrente?.map((v) => (v === null ? null : Number(v))) ?? null,
  }));
}

export async function GET(request: Request, { params }: { params: Promise<{ id: string }> }) {
  try {
    await exigirPermissao("monitoramento", "leitura");
    const { id } = await params;
    const url = new URL(request.url);
    const g = url.searchParams.get("g") ?? "";
    const def = definicaoGrandeza(g);
    if (!def) return NextResponse.json({ erro: "Grandeza desconhecida." }, { status: 400 });

    const hoje = dataRefBrasil();

    if (url.searchParams.get("tipo") === "boxplot") {
      const cfg = await carregarConfiguracao();
      const linhas = await leituras(id, somarDias(hoje, -cfg.diasQuartil), hoje);
      const porSlot = new Map<number, number[]>();
      const deHoje = new Map<number, number>();
      for (const l of linhas) {
        const valor = valorDaGrandeza(l, g);
        if (valor === null) continue;
        if (l.dataRef === hoje) {
          deHoje.set(l.slot, valor);
          continue;
        }
        if (!entraNaBase(l, g)) continue;
        const lista = porSlot.get(l.slot) ?? [];
        lista.push(valor);
        porSlot.set(l.slot, lista);
      }
      const horarios: HorarioBoxplot[] = [];
      for (let slot = SLOT_INICIO; slot <= SLOT_FIM; slot++) {
        const quartis = calcularQuartis(porSlot.get(slot) ?? [], cfg.fatorIqr);
        const valorHoje = deHoje.get(slot) ?? null;
        if (!quartis && valorHoje === null) continue;
        horarios.push({ slot, horario: horarioDoSlot(slot), quartis, hoje: valorHoje });
      }
      const resposta: RespostaGrafico = {
        tipo: "boxplot",
        rotulo: def.rotulo,
        unidade: def.unidade,
        diasBase: cfg.diasQuartil,
        minDias: cfg.minDiasQuartil,
        fatorIqr: cfg.fatorIqr,
        slotInicioQuartil: cfg.slotInicioQuartil,
        slotFimQuartil: cfg.slotFimQuartil,
        alerta: def.alerta,
        horarios,
      };
      return NextResponse.json(resposta);
    }

    const pedido = Number(url.searchParams.get("dias") ?? 1);
    const dias = PERIODOS.includes(pedido) ? pedido : 1;
    const linhas = await leituras(id, somarDias(hoje, -(dias - 1)), hoje);
    const pontos: PontoTemporal[] = [];
    for (const l of linhas) {
      const valor = valorDaGrandeza(l, g);
      if (valor !== null) pontos.push({ dataRef: l.dataRef, slot: l.slot, valor });
    }
    const resposta: RespostaGrafico = {
      tipo: "temporal",
      rotulo: def.rotulo,
      unidade: def.unidade,
      dias,
      pontos,
    };
    return NextResponse.json(resposta);
  } catch (erro) {
    return respostaErroApi(erro);
  }
}
