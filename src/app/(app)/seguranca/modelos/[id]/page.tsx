import Link from "next/link";
import { notFound, redirect } from "next/navigation";
import { supabase } from "@/lib/supabase";
import { contextoSeguranca } from "@/lib/seguranca-auth";
import { Button } from "@/components/ui/button";
import { EditorItens, FormModelo } from "@/components/seguranca/cadastros-forms";

export default async function PaginaModelo({ params }: { params: Promise<{ id: string }> }) {
  const { gereCadastros } = await contextoSeguranca();
  if (!gereCadastros) redirect("/seguranca");
  const { id } = await params;

  const [{ data: modelo }, { data: todos }] = await Promise.all([
    supabase
      .from("ModeloChecklist")
      .select(
        "id, codigo, titulo, categoria, revisao, periodicidade, exigeEquipamento, assinaturas, instrucoes, ativo, itens:ModeloChecklistItem(id, ordem, secao, texto, ativo, motivos:MotivoNaoConformidade(id, ordem, texto, ativo))"
      )
      .eq("id", id)
      .maybeSingle(),
    supabase.from("ModeloChecklist").select("categoria"),
  ]);
  if (!modelo) notFound();
  const categorias = [...new Set((todos ?? []).map((m) => m.categoria))].sort();
  const itens = [...modelo.itens]
    .sort((a, b) => a.ordem - b.ordem)
    .map((i) => ({ ...i, motivos: [...i.motivos].sort((a, b) => a.ordem - b.ordem) }));

  return (
    <div className="flex flex-col gap-8 max-w-5xl">
      <div className="flex items-center justify-between gap-3">
        <h2 className="text-lg font-semibold">{modelo.titulo}</h2>
        <Button variant="outline" render={<Link href="/seguranca/modelos" />} nativeButton={false}>
          Voltar
        </Button>
      </div>
      <section className="flex flex-col gap-3">
        <h3 className="font-semibold">Dados do modelo</h3>
        <FormModelo modelo={modelo} categorias={categorias} />
      </section>
      <section className="flex flex-col gap-3">
        <div>
          <h3 className="font-semibold">Itens e motivos de não conformidade</h3>
          <p className="text-sm text-muted-foreground">
            Item que sai do modelo fica desativado, não é apagado: os checklists antigos continuam mostrando o texto
            original.
          </p>
        </div>
        <EditorItens modeloId={modelo.id} itensIniciais={itens} />
      </section>
    </div>
  );
}
