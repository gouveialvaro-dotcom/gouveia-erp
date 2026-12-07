import { NextResponse } from "next/server";
import { supabase } from "@/lib/supabase";
import { exigirPermissao, respostaErroApi } from "@/lib/api-auth";
import { papeisSeguranca } from "@/lib/seguranca-auth";

// Imagem de uma assinatura. O bucket é privado: cada pedido revalida quem vê
// (autor do checklist, quem tem papel no módulo ou o admin) e gera link curto.
export async function GET(_request: Request, { params }: { params: Promise<{ id: string }> }) {
  try {
    const { usuarioId, perfil } = await exigirPermissao("seguranca", "leitura");
    const { id } = await params;

    const { data: assinatura } = await supabase
      .from("ChecklistAssinatura")
      .select("caminho, checklist:Checklist(autorId)")
      .eq("id", id)
      .maybeSingle();
    if (!assinatura) return NextResponse.json({ erro: "Assinatura não encontrada." }, { status: 404 });

    const podeVer =
      perfil === "admin" ||
      assinatura.checklist?.autorId === usuarioId ||
      (await papeisSeguranca(usuarioId)).size > 0;
    if (!podeVer) return NextResponse.json({ erro: "Assinatura não encontrada." }, { status: 404 });

    const { data, error } = await supabase.storage.from("seguranca").createSignedUrl(assinatura.caminho, 120);
    if (error || !data) return NextResponse.json({ erro: "Falha ao abrir a assinatura." }, { status: 500 });
    return NextResponse.redirect(data.signedUrl);
  } catch (erro) {
    return respostaErroApi(erro);
  }
}
