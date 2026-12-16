import { redirect } from "next/navigation";
import { supabase } from "@/lib/supabase";
import { contextoSeguranca } from "@/lib/seguranca-auth";
import { FormCategoria, LinhaCategoria } from "@/components/seguranca/cadastros-forms";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";

export default async function PaginaCategorias() {
  const { gereEquipamentos } = await contextoSeguranca();
  if (!gereEquipamentos) redirect("/seguranca");

  const [{ data: categorias }, { data: modelos }, { data: vinculos }] = await Promise.all([
    supabase.from("CategoriaChecklist").select("id, nome, ativo").order("ativo", { ascending: false }).order("nome"),
    supabase.from("ModeloChecklist").select("titulo, categoriaId").eq("ativo", true).order("titulo"),
    supabase.from("EquipamentoCategoriaChecklist").select("categoriaId"),
  ]);
  const linhas = (categorias ?? []).map((c) => ({
    ...c,
    modelos: (modelos ?? []).filter((m) => m.categoriaId === c.id).map((m) => m.titulo),
    equipamentos: (vinculos ?? []).filter((v) => v.categoriaId === c.id).length,
  }));

  return (
    <div className="flex flex-col gap-4">
      <p className="text-sm text-muted-foreground max-w-3xl">
        Cada modelo de checklist pertence a uma categoria, e cada equipamento diz a quais categorias se aplica. No
        app, o checklist só mostra os equipamentos da categoria dele.
      </p>
      <div className="rounded-lg border bg-card p-4">
        <FormCategoria />
      </div>
      <div className="rounded-md border bg-card overflow-x-auto">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Categoria</TableHead>
              <TableHead>Modelos de checklist</TableHead>
              <TableHead className="text-right">Equipamentos</TableHead>
              <TableHead />
            </TableRow>
          </TableHeader>
          <TableBody>
            {linhas.map((c) => (
              <LinhaCategoria key={c.id} categoria={c} />
            ))}
            {linhas.length === 0 && (
              <TableRow>
                <TableCell colSpan={4} className="py-8 text-center text-muted-foreground">
                  Nenhuma categoria cadastrada.
                </TableCell>
              </TableRow>
            )}
          </TableBody>
        </Table>
      </div>
    </div>
  );
}
