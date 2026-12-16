import { NextResponse } from "next/server";
import { z } from "zod";
import { supabase } from "@/lib/supabase";
import { exigirPermissao, respostaErroApi } from "@/lib/api-auth";

// Sino do monitoramento de usinas: alertas das usinas (coleta da planta) e dos
// inversores (coleta de 15 minutos). Mesmo desenho do sino de Segurança.

const LIMITE = 30;

export type AvisoMonitoramentoItem = {
  id: string;
  titulo: string;
  /** critico, falha, alerta (Atenção) ou o tipo do alerta da planta. */
  gravidade: string;
  /** Planta para o link de detalhe. */
  usinaId: string | null;
  lida: boolean;
  criadoEm: string;
};

export async function GET() {
  try {
    const { usuarioId } = await exigirPermissao("monitoramento", "leitura");
    const { data } = await supabase
      .from("NotificacaoMonitoramento")
      .select(
        "id, titulo, lidaEm, criadaEm, alertaUsina:AlertaUsina(tipo, usinaMonitoradaId), alertaInversor:AlertaInversor(gravidade, inversor:InversorMonitorado(usinaMonitoradaId))"
      )
      .eq("usuarioId", usuarioId)
      .order("criadaEm", { ascending: false })
      .limit(LIMITE);

    const itens: AvisoMonitoramentoItem[] = (data ?? []).map((n) => ({
      id: n.id,
      titulo: n.titulo,
      gravidade: n.alertaInversor?.gravidade ?? n.alertaUsina?.tipo ?? "alerta",
      usinaId: n.alertaInversor?.inversor?.usinaMonitoradaId ?? n.alertaUsina?.usinaMonitoradaId ?? null,
      lida: n.lidaEm !== null,
      criadoEm: n.criadaEm,
    }));
    return NextResponse.json({ itens, naoLidas: itens.filter((i) => !i.lida).length });
  } catch (erro) {
    return respostaErroApi(erro);
  }
}

const lerSchema = z.object({ id: z.string().optional(), todas: z.boolean().optional() });

export async function POST(request: Request) {
  try {
    const { usuarioId } = await exigirPermissao("monitoramento", "leitura");
    const corpo = lerSchema.safeParse(await request.json());
    if (!corpo.success || (!corpo.data.id && !corpo.data.todas)) {
      return NextResponse.json({ erro: "Requisição inválida." }, { status: 400 });
    }
    let query = supabase
      .from("NotificacaoMonitoramento")
      .update({ lidaEm: new Date().toISOString() })
      .eq("usuarioId", usuarioId)
      .is("lidaEm", null);
    if (corpo.data.id) query = query.eq("id", corpo.data.id);
    const { error } = await query;
    if (error) return NextResponse.json({ erro: "Falha ao marcar como lido." }, { status: 500 });
    return NextResponse.json({ ok: true });
  } catch (erro) {
    return respostaErroApi(erro);
  }
}
