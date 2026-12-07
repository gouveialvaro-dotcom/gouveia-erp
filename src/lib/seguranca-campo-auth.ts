import { createHmac, timingSafeEqual } from "node:crypto";
import { NextResponse } from "next/server";
import { supabase } from "@/lib/supabase";
import { podeEscrever, type Perfil } from "@/lib/permissoes";

// Acesso do app de campo (/campo). Server-only.
//
// O app de campo funciona sem internet e num aparelho compartilhado: várias
// pessoas entram no mesmo tablet e trocam de usuário por PIN, sem rede. Por
// isso ele não usa a sessão (cookie) do ERP. Cada pessoa, ao entrar no
// aparelho com e-mail e senha, recebe um token próprio, assinado com o
// AUTH_SECRET, que o aparelho guarda e usa para enviar os checklists DELA. Um
// checklist sempre sobe com o token de quem o preencheu, mesmo que outra
// pessoa esteja usando o app na hora em que a rede volta.
//
// A cada uso o token é conferido contra o banco: usuário desativado ou com o
// módulo escondido perde o acesso na hora.

const VALIDADE_DIAS = 60;

function segredo() {
  const s = process.env.AUTH_SECRET;
  if (!s) throw new Error("AUTH_SECRET não configurado.");
  return `${s}:seguranca-campo:v1`;
}

const b64 = (b: Buffer | string) => Buffer.from(b).toString("base64url");

export function emitirTokenCampo(usuarioId: string) {
  const expiraEm = Math.floor(Date.now() / 1000) + VALIDADE_DIAS * 86400;
  const corpo = b64(JSON.stringify({ u: usuarioId, e: expiraEm }));
  const assinatura = b64(createHmac("sha256", segredo()).update(corpo).digest());
  return { token: `${corpo}.${assinatura}`, expiraEm: expiraEm * 1000 };
}

function lerToken(token: string): string | null {
  const [corpo, assinatura] = token.split(".");
  if (!corpo || !assinatura) return null;
  const esperado = createHmac("sha256", segredo()).update(corpo).digest();
  const recebido = Buffer.from(assinatura, "base64url");
  if (recebido.length !== esperado.length || !timingSafeEqual(recebido, esperado)) return null;
  try {
    const { u, e } = JSON.parse(Buffer.from(corpo, "base64url").toString()) as { u: string; e: number };
    if (typeof u !== "string" || typeof e !== "number" || e * 1000 < Date.now()) return null;
    return u;
  } catch {
    return null;
  }
}

export class CampoAuthError extends Error {
  constructor(
    public status: number,
    message: string
  ) {
    super(message);
  }
}

/** Confere se a pessoa pode usar o app de campo agora. */
export async function usuarioDoCampo(usuarioId: string) {
  const { data: u } = await supabase
    .from("Usuario")
    .select("id, nome, email, perfil, ativo, modulosOcultos")
    .eq("id", usuarioId)
    .maybeSingle();
  if (!u || !u.ativo) throw new CampoAuthError(401, "Usuário inativo. Entre de novo.");
  if (!podeEscrever(u.perfil as Perfil, "seguranca") || (u.modulosOcultos ?? []).includes("seguranca")) {
    throw new CampoAuthError(403, "Segurança não está liberado para este usuário.");
  }
  return { id: u.id, nome: u.nome, email: u.email };
}

/** Lê o "Authorization: Bearer" e devolve o usuário (401/403 se não puder). */
export async function exigirUsuarioCampo(request: Request) {
  const cabecalho = request.headers.get("authorization") ?? "";
  const token = cabecalho.startsWith("Bearer ") ? cabecalho.slice(7) : "";
  const usuarioId = token ? lerToken(token) : null;
  if (!usuarioId) throw new CampoAuthError(401, "Acesso vencido. Entre de novo neste aparelho.");
  return usuarioDoCampo(usuarioId);
}

export function respostaErroCampo(erro: unknown) {
  if (erro instanceof CampoAuthError) {
    return NextResponse.json({ erro: erro.message }, { status: erro.status });
  }
  console.error(erro);
  return NextResponse.json({ erro: "Erro inesperado no servidor." }, { status: 500 });
}
