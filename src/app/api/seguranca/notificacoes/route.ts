import { NextResponse } from "next/server";
import { z } from "zod";
import { supabase } from "@/lib/supabase";
import { exigirPermissao, respostaErroApi } from "@/lib/api-auth";

// Sino do módulo Segurança. Mesmo desenho do sino de Suprimentos.

const LIMITE = 30;

export type AvisoSegurancaItem = {
  id: string;
  tipo: string;
  titulo: string;
  detalhe: string | null;
  checklistId: string | null;
  lida: boolean;
  criadoEm: string;
  autor: string | null;
};

export async function GET() {
  try {
    const { usuarioId } = await exigirPermissao("seguranca", "leitura");
    const { data } = await supabase
      .from("NotificacaoSeguranca")
      .select("*, autor:Usuario!NotificacaoSeguranca_geradaPorId_fkey(nome)")
      .eq("usuarioId", usuarioId)
      .order("criadoEm", { ascending: false })
      .limit(LIMITE);

    const itens: AvisoSegurancaItem[] = (data ?? []).map((n) => ({
      id: n.id,
      tipo: n.tipo,
      titulo: n.titulo,
      detalhe: n.detalhe,
      checklistId: n.checklistId,
      lida: n.lidaEm !== null,
      criadoEm: n.criadoEm,
      autor: n.autor?.nome ?? null,
    }));
    return NextResponse.json({ itens, naoLidas: itens.filter((i) => !i.lida).length });
  } catch (erro) {
    return respostaErroApi(erro);
  }
}

const lerSchema = z.object({ id: z.string().optional(), todas: z.boolean().optional() });

export async function POST(request: Request) {
  try {
    const { usuarioId } = await exigirPermissao("seguranca", "leitura");
    const corpo = lerSchema.safeParse(await request.json());
    if (!corpo.success || (!corpo.data.id && !corpo.data.todas)) {
      return NextResponse.json({ erro: "Requisição inválida." }, { status: 400 });
    }
    let query = supabase
      .from("NotificacaoSeguranca")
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
