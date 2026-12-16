"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { z } from "zod";
import { exigirPermissao } from "@/lib/api-auth";
import { supabase } from "@/lib/supabase";
import { chaveTelefone } from "@/lib/pos-venda-whatsapp";
import { avisarCriticos } from "@/lib/monitoramento-alertas";

// Quem recebe os alertas críticos de usina no WhatsApp. Mesma exigência do
// cadastro de usinas: escrita em "administracao".

const ROTA = "/monitoramento/alertas-whatsapp";

const esquemaUsuario = z.object({ usuarioId: z.string().min(1), receber: z.enum(["sim", "nao"]) });

export async function alternarUsuario(formData: FormData) {
  await exigirPermissao("administracao", "escrita");
  const { usuarioId, receber } = esquemaUsuario.parse({
    usuarioId: formData.get("usuarioId"),
    receber: formData.get("receber"),
  });
  await supabase
    .from("Usuario")
    .update({ recebeAlertaCritico: receber === "sim" })
    .eq("id", usuarioId);
  revalidatePath(ROTA);
}

/** Avisos no sino do sistema (Atenção, falha e crítico das usinas). */
export async function alternarSino(formData: FormData) {
  await exigirPermissao("administracao", "escrita");
  const { usuarioId, receber } = esquemaUsuario.parse({
    usuarioId: formData.get("usuarioId"),
    receber: formData.get("receber"),
  });
  await supabase
    .from("Usuario")
    .update({ notificaMonitoramento: receber === "sim" })
    .eq("id", usuarioId);
  revalidatePath(ROTA);
}

export async function salvarTelefone(formData: FormData) {
  await exigirPermissao("administracao", "escrita");
  const usuarioId = z.string().min(1).parse(formData.get("usuarioId"));
  const telefone = String(formData.get("telefone") ?? "").trim();

  // Mesma validação do cadastro de usuários (Administração).
  if (telefone && !chaveTelefone(telefone)) {
    redirect(`${ROTA}?erro=${encodeURIComponent("Telefone inválido: informe DDD + número.")}`);
  }
  await supabase
    .from("Usuario")
    .update({ telefone: telefone || null })
    .eq("id", usuarioId);
  revalidatePath(ROTA);
}

const esquemaGrupo = z.object({
  jid: z.string().regex(/@g\.us$/, "Identificador de grupo inválido."),
  nome: z.string().trim().min(1),
});

export async function adicionarGrupo(formData: FormData) {
  await exigirPermissao("administracao", "escrita");
  const dados = esquemaGrupo.parse({ jid: formData.get("jid"), nome: formData.get("nome") });
  await supabase
    .from("GrupoAlertaWhatsapp")
    .upsert({ jid: dados.jid, nome: dados.nome, ativo: true }, { onConflict: "jid" });
  revalidatePath(ROTA);
}

export async function alternarGrupo(formData: FormData) {
  await exigirPermissao("administracao", "escrita");
  const id = z.string().min(1).parse(formData.get("grupoId"));
  const ativo = formData.get("ativo") === "sim";
  await supabase.from("GrupoAlertaWhatsapp").update({ ativo }).eq("id", id);
  revalidatePath(ROTA);
}

export async function removerGrupo(formData: FormData) {
  await exigirPermissao("administracao", "escrita");
  const id = z.string().min(1).parse(formData.get("grupoId"));
  await supabase.from("GrupoAlertaWhatsapp").delete().eq("id", id);
  revalidatePath(ROTA);
}

/**
 * Manda uma mensagem de teste para todos os destinos marcados — é o jeito de
 * confirmar que o número corporativo está mesmo no grupo antes de um alerta de
 * verdade depender disso. Conta no teto diário como qualquer envio.
 */
export async function enviarTeste() {
  await exigirPermissao("administracao", "escrita");
  const texto = [
    "🧪 *Teste — alertas críticos de usina*",
    "",
    "Esta é uma mensagem de teste do sistema da Gouveia. Daqui em diante, os alertas",
    "críticos das usinas monitoradas (inversor em falha, fase sem tensão) chegam por aqui.",
  ].join("\n");

  const r = await avisarCriticos(texto, null);
  const params = new URLSearchParams();
  if (r.semDestino) params.set("erro", "Nenhum destino marcado: escolha usuários ou grupos antes do teste.");
  else if (r.erro) params.set("erro", r.erro);
  else params.set("teste", `${r.enviados}|${r.falhas}`);
  revalidatePath(ROTA);
  redirect(`${ROTA}?${params.toString()}`);
}
