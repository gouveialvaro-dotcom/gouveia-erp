import { supabase } from "@/lib/supabase";

/** Checklist completo para a tela de detalhe e a impressão. Server-only. */
export async function carregarChecklist(id: string) {
  const { data } = await supabase
    .from("Checklist")
    .select(
      "*, cliente:Cliente(razaoSocial), centroCusto:CentroCusto(nome, codigo), autor:Usuario!Checklist_autorId_fkey(nome), tratadoPor:Usuario!Checklist_tratadoPorId_fkey(nome), respostas:ChecklistResposta(id, ordem, secao, textoItem, resposta, motivos, observacao), assinaturas:ChecklistAssinatura(id, papel, nome, assinadoEm)"
    )
    .eq("id", id)
    .maybeSingle();
  if (!data) return null;
  data.respostas.sort((a, b) => a.ordem - b.ordem);
  return data;
}
