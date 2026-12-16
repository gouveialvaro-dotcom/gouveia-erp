"use server";

import { redirect } from "next/navigation";
import { revalidatePath } from "next/cache";
import { z } from "zod";
import { exigirPermissao } from "@/lib/api-auth";
import { supabase } from "@/lib/supabase";

const inteiro = (min: number, max: number) => z.coerce.number().int().min(min).max(max);

const esquema = z
  .object({
    diasQuartil: inteiro(7, 180),
    minDiasQuartil: inteiro(3, 180),
    fatorIqr: z.coerce.number().gt(0).max(5),
    slotInicioQuartil: inteiro(24, 75),
    slotFimQuartil: inteiro(24, 75),
    atencaoWhatsapp: z.boolean(),
    atencaoSeguidas: inteiro(1, 20),
    atencaoNoDia: inteiro(0, 60),
    coletasParaNormalizar: inteiro(1, 8),
  })
  .refine((c) => c.minDiasQuartil <= c.diasQuartil, {
    message: "A carência não pode ser maior que a janela de dias.",
  })
  .refine((c) => c.slotInicioQuartil <= c.slotFimQuartil, {
    message: "O início da checagem precisa ser antes do fim.",
  });

export async function salvarConfiguracao(formData: FormData) {
  await exigirPermissao("administracao", "escrita");
  const lido = esquema.safeParse({
    diasQuartil: formData.get("diasQuartil"),
    minDiasQuartil: formData.get("minDiasQuartil"),
    fatorIqr: String(formData.get("fatorIqr") ?? "").replace(",", "."),
    slotInicioQuartil: formData.get("slotInicioQuartil"),
    slotFimQuartil: formData.get("slotFimQuartil"),
    atencaoWhatsapp: formData.get("atencaoWhatsapp") === "on",
    atencaoSeguidas: formData.get("atencaoSeguidas"),
    atencaoNoDia: formData.get("atencaoNoDia") || 0,
    coletasParaNormalizar: formData.get("coletasParaNormalizar"),
  });
  if (!lido.success) {
    const mensagem = lido.error.issues[0]?.message ?? "Valores inválidos.";
    redirect(`/monitoramento/configuracoes?erro=${encodeURIComponent(mensagem)}`);
  }

  const { error } = await supabase
    .from("ConfiguracaoMonitoramento")
    .upsert({ id: true, ...lido.data, atualizadoEm: new Date().toISOString() });
  if (error) {
    redirect(`/monitoramento/configuracoes?erro=${encodeURIComponent(`Falha ao salvar: ${error.message}`)}`);
  }

  revalidatePath("/monitoramento", "layout");
  redirect("/monitoramento/configuracoes?ok=1");
}
