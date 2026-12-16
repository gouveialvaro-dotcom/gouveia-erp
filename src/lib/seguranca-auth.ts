import { redirect } from "next/navigation";
import { supabase } from "@/lib/supabase";
import { ApiAuthError, exigirPermissao } from "@/lib/api-auth";
import { acessoModulo, usuarioIdAtual } from "@/lib/pagina-auth";
import { podeLer } from "@/lib/permissoes";
import { modulosOcultosAtuais } from "@/lib/modulos-visiveis";
import type { PapelSeguranca } from "@/lib/seguranca";

// Autorização DENTRO do módulo Segurança, no mesmo desenho de Suprimentos: a
// matriz de permissoes.ts deixa todo mundo entrar (qualquer um preenche
// checklist); quem trata não conformidade e mantém modelos sai dos papéis em
// PapelUsuarioSeguranca. O admin passa em qualquer checagem de papel.

export async function papeisSeguranca(usuarioId: string) {
  const { data } = await supabase.from("PapelUsuarioSeguranca").select("papel").eq("usuarioId", usuarioId);
  return new Set((data ?? []).map((l) => l.papel));
}

function montar(papeis: Set<PapelSeguranca>, ehAdmin: boolean) {
  const tem = (...exigidos: PapelSeguranca[]) => ehAdmin || exigidos.some((p) => papeis.has(p));
  return {
    papeis,
    ehAdmin,
    tem,
    /** Vê os checklists de todo mundo; os demais veem só os que preencheram. */
    veTodos: tem("responsavel_frota", "gestor_sms"),
    podeTratar: tem("responsavel_frota", "gestor_sms"),
    /** Modelos de checklist e motivos. */
    gereCadastros: tem("gestor_sms"),
    /** Categorias e equipamentos (inclui as categorias dos veículos da frota). */
    gereEquipamentos: tem("responsavel_frota", "gestor_sms"),
  };
}

/** Para Server Components de página. */
export async function contextoSeguranca() {
  const { perfil, nome } = await acessoModulo("seguranca");
  if (!podeLer(perfil, "seguranca")) redirect("/");
  const usuarioId = await usuarioIdAtual();
  const papeis = await papeisSeguranca(usuarioId);
  return { usuarioId, nome, perfil, ...montar(papeis, perfil === "admin") };
}

/** Para Server Actions e rotas: 403 sem o papel. */
export async function exigirPapelSeguranca(...exigidos: PapelSeguranca[]) {
  const contexto = await exigirPermissao("seguranca", "escrita");
  if ((await modulosOcultosAtuais()).includes("seguranca")) {
    throw new ApiAuthError(403, "Segurança não está liberado para você.");
  }
  const papeis = await papeisSeguranca(contexto.usuarioId);
  const ctx = montar(papeis, contexto.perfil === "admin");
  if (exigidos.length > 0 && !ctx.tem(...exigidos)) {
    throw new ApiAuthError(403, "Sem permissão para esta ação em Segurança.");
  }
  return { ...contexto, ...ctx };
}

export function mensagemDeErro(erro: unknown) {
  if (erro instanceof ApiAuthError) return erro.message;
  console.error(erro);
  return "Erro inesperado. Tente novamente.";
}
