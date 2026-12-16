import { NextResponse } from "next/server";
import { supabase } from "@/lib/supabase";
import { exigirPermissao, respostaErroApi } from "@/lib/api-auth";
import { papeisSeguranca } from "@/lib/seguranca-auth";

// Anexo de uma tratativa (foto ou PDF). Bucket privado: cada pedido revalida
// quem vê — o autor do checklist, quem tem papel no módulo ou o admin — e
// gera link curto. ?baixar=1 força o download com o nome original.
export async function GET(request: Request, { params }: { params: Promise<{ id: string }> }) {
  try {
    const { usuarioId, perfil } = await exigirPermissao("seguranca", "leitura");
    const { id } = await params;

    const { data: anexo } = await supabase
      .from("AnexoTratativa")
      .select("caminho, nome, checklist:Checklist(autorId)")
      .eq("id", id)
      .maybeSingle();
    if (!anexo) return NextResponse.json({ erro: "Anexo não encontrado." }, { status: 404 });

    const podeVer =
      perfil === "admin" ||
      anexo.checklist?.autorId === usuarioId ||
      (await papeisSeguranca(usuarioId)).size > 0;
    if (!podeVer) return NextResponse.json({ erro: "Anexo não encontrado." }, { status: 404 });

    const baixar = new URL(request.url).searchParams.get("baixar") === "1";
    const { data, error } = await supabase.storage
      .from("seguranca")
      .createSignedUrl(anexo.caminho, 300, baixar ? { download: anexo.nome } : undefined);
    if (error || !data) return NextResponse.json({ erro: "Falha ao abrir o anexo." }, { status: 500 });
    return NextResponse.redirect(data.signedUrl);
  } catch (erro) {
    return respostaErroApi(erro);
  }
}
