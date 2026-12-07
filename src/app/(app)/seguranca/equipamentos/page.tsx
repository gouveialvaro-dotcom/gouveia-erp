import { redirect } from "next/navigation";
import { supabase } from "@/lib/supabase";
import { contextoSeguranca } from "@/lib/seguranca-auth";
import { FormEquipamento, LinhaEquipamento } from "@/components/seguranca/cadastros-forms";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";

export default async function PaginaEquipamentos() {
  const { gereCadastros } = await contextoSeguranca();
  if (!gereCadastros) redirect("/seguranca");

  const [{ data }, { count: veiculos }] = await Promise.all([
    supabase
      .from("EquipamentoSeguranca")
      .select("id, descricao, categoria, identificacao, ativo")
      .order("ativo", { ascending: false })
      .order("categoria")
      .order("descricao"),
    supabase.from("Veiculo").select("id", { count: "exact", head: true }).eq("ativo", true),
  ]);
  const equipamentos = data ?? [];
  const categorias = [...new Set(equipamentos.map((e) => e.categoria))].sort();

  return (
    <div className="flex flex-col gap-4">
      <p className="text-sm text-muted-foreground max-w-3xl">
        Máquinas, cestos aéreos, cintos e talabartes que recebem checklist. Os {veiculos ?? 0} veículos ativos da
        frota já aparecem no app automaticamente — não precisa cadastrar de novo aqui.
      </p>
      <div className="rounded-lg border bg-card p-4">
        <FormEquipamento categorias={categorias} />
      </div>
      <div className="rounded-md border bg-card overflow-x-auto">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Descrição</TableHead>
              <TableHead>Categoria</TableHead>
              <TableHead>Placa / nº de série</TableHead>
              <TableHead />
            </TableRow>
          </TableHeader>
          <TableBody>
            {equipamentos.map((e) => (
              <LinhaEquipamento key={e.id} equipamento={e} categorias={categorias} />
            ))}
            {equipamentos.length === 0 && (
              <TableRow>
                <TableCell colSpan={4} className="py-8 text-center text-muted-foreground">
                  Nenhum equipamento cadastrado.
                </TableCell>
              </TableRow>
            )}
          </TableBody>
        </Table>
      </div>
    </div>
  );
}
