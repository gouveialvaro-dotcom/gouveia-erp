import { NextResponse } from "next/server";
import bcrypt from "bcryptjs";
import { z } from "zod";
import { supabase } from "@/lib/supabase";
import { emitirTokenCampo, respostaErroCampo, usuarioDoCampo } from "@/lib/seguranca-campo-auth";

// Entrada de uma pessoa no aparelho de campo (precisa de internet). Confere
// e-mail e senha como o login do ERP e devolve o token do app de campo. O PIN
// de troca rápida é criado no próprio aparelho e nunca vem para cá.

const schema = z.object({ email: z.string().trim().toLowerCase().email(), senha: z.string().min(1) });

export async function POST(request: Request) {
  try {
    const corpo = schema.safeParse(await request.json().catch(() => null));
    if (!corpo.success) return NextResponse.json({ erro: "Informe e-mail e senha." }, { status: 400 });

    const { data: u } = await supabase
      .from("Usuario")
      .select("id, senhaHash, ativo")
      .eq("email", corpo.data.email)
      .maybeSingle();
    const valido = u?.ativo && (await bcrypt.compare(corpo.data.senha, u.senhaHash));
    if (!u || !valido) return NextResponse.json({ erro: "E-mail ou senha incorretos." }, { status: 401 });

    const usuario = await usuarioDoCampo(u.id);
    return NextResponse.json({ usuario, ...emitirTokenCampo(usuario.id) });
  } catch (erro) {
    return respostaErroCampo(erro);
  }
}
