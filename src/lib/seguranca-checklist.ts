import { supabase } from "@/lib/supabase";

/** Checklist completo para a tela de detalhe e a impressão. Server-only. */
export async function carregarChecklist(id: string) {
  const { data } = await supabase
    .from("Checklist")
    .select(
      "*, cliente:Cliente(razaoSocial), centroCusto:CentroCusto(nome, codigo), autor:Usuario!Checklist_autorId_fkey(nome), tratadoPor:Usuario!Checklist_tratadoPorId_fkey(nome), respostas:ChecklistResposta(id, ordem, secao, textoItem, resposta, motivos, observacao, ncSituacao, ncPrazo, ncResolvidaEm, resolvidaPor:Usuario!ChecklistResposta_ncResolvidaPorId_fkey(nome), tratativas:TratativaItem(id, texto, situacao, prazo, criadoEm, autor:Usuario!TratativaItem_autorId_fkey(nome), anexos:AnexoTratativa(id, nome, tipoMime, tamanho))), assinaturas:ChecklistAssinatura(id, papel, nome, assinadoEm)"
    )
    .eq("id", id)
    .maybeSingle();
  if (!data) return null;
  data.respostas.sort((a, b) => a.ordem - b.ordem);
  for (const r of data.respostas) r.tratativas.sort((a, b) => a.criadoEm.localeCompare(b.criadoEm));
  return data;
}

export type ChecklistCompleto = NonNullable<Awaited<ReturnType<typeof carregarChecklist>>>;
export type RespostaCompleta = ChecklistCompleto["respostas"][number];
