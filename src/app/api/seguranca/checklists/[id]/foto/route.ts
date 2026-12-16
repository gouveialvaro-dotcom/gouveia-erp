import { NextResponse } from "next/server";
import { supabase } from "@/lib/supabase";
import { exigirPermissao, respostaErroApi } from "@/lib/api-auth";
import { papeisSeguranca } from "@/lib/seguranca-auth";

// Foto de quem assinou o checklist. Bucket privado: mesma regra de quem vê
// das assinaturas (autor do checklist, quem tem papel no módulo ou o admin).
export async function GET(_request: Request, { params }: { params: Promise<{ id: string }> }) {
  try {
    const { usuarioId, perfil } = await exigirPermissao("seguranca", "leitura");
    const { id } = await params;

    const { data: checklist } = await supabase
      .from("Checklist")
      .select("autorId, fotoCaminho")
      .eq("id", id)
      .maybeSingle();
    if (!checklist?.fotoCaminho) return NextResponse.json({ erro: "Foto não encontrada." }, { status: 404 });

    const podeVer =
      perfil === "admin" || checklist.autorId === usuarioId || (await papeisSeguranca(usuarioId)).size > 0;
    if (!podeVer) return NextResponse.json({ erro: "Foto não encontrada." }, { status: 404 });

    const { data, error } = await supabase.storage.from("seguranca").createSignedUrl(checklist.fotoCaminho, 120);
    if (error || !data) return NextResponse.json({ erro: "Falha ao abrir a foto." }, { status: 500 });
    return NextResponse.redirect(data.signedUrl);
  } catch (erro) {
    return respostaErroApi(erro);
  }
}
