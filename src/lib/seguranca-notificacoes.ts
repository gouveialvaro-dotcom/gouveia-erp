import { supabase } from "@/lib/supabase";
import type { Database } from "@/lib/database.types";
import type { PapelSeguranca } from "@/lib/seguranca";

// Avisos do módulo Segurança (sino próprio). Server-only. Como em Suprimentos,
// falha ao gravar aviso é logada e engolida: o checklist recebido vale mesmo
// que o aviso não saia.

type TipoNotificacao = Database["public"]["Enums"]["TipoNotificacaoSeguranca"];

export type AvisoSeguranca = {
  tipo: TipoNotificacao;
  titulo: string;
  detalhe?: string | null;
  checklistId?: string | null;
  referencia: string;
  geradaPorId?: string | null;
};

/** Usuários ativos com algum dos papéis; sem ninguém, os administradores. */
export async function usuariosComPapelSeguranca(...papeis: PapelSeguranca[]) {
  const { data, error } = await supabase
    .from("PapelUsuarioSeguranca")
    .select("usuarioId, usuario:Usuario!PapelUsuarioSeguranca_usuarioId_fkey!inner(ativo)")
    .in("papel", papeis)
    .eq("usuario.ativo", true);
  if (error) console.error("Falha ao buscar papéis de Segurança:", error.message);

  const ids = [...new Set((data ?? []).map((l) => l.usuarioId))];
  if (ids.length > 0) return ids;

  const { data: admins } = await supabase.from("Usuario").select("id").eq("perfil", "admin").eq("ativo", true);
  return (admins ?? []).map((a) => a.id);
}

export async function notificarSeguranca(usuarioIds: string[], aviso: AvisoSeguranca) {
  const destino = [...new Set(usuarioIds)].filter((id) => id !== aviso.geradaPorId);
  if (destino.length === 0) return;

  const { error } = await supabase.from("NotificacaoSeguranca").upsert(
    destino.map((usuarioId) => ({
      usuarioId,
      tipo: aviso.tipo,
      titulo: aviso.titulo,
      detalhe: aviso.detalhe ?? null,
      checklistId: aviso.checklistId ?? null,
      referencia: aviso.referencia,
      geradaPorId: aviso.geradaPorId ?? null,
    })),
    { onConflict: "usuarioId,tipo,referencia", ignoreDuplicates: true }
  );
  if (error) console.error("Falha ao gravar aviso de Segurança:", error.message);
}
