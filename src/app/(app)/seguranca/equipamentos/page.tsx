import { redirect } from "next/navigation";
import { supabase } from "@/lib/supabase";
import { contextoSeguranca } from "@/lib/seguranca-auth";
import { ROTULO_TIPO_VEICULO } from "@/lib/seguranca";
import { FormEquipamento, LinhaEquipamento, LinhaVeiculo } from "@/components/seguranca/cadastros-forms";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";

export default async function PaginaEquipamentos() {
  const { gereEquipamentos } = await contextoSeguranca();
  if (!gereEquipamentos) redirect("/seguranca");

  const [{ data: equipamentos }, { data: veiculos }, { data: categorias }, { data: vinculos }] = await Promise.all([
    supabase
      .from("EquipamentoSeguranca")
      .select("id, descricao, identificacao, ativo")
      .order("ativo", { ascending: false })
      .order("descricao"),
    supabase.from("Veiculo").select("id, placa, modelo, tipo, identificacao").eq("ativo", true).order("modelo"),
    supabase.from("CategoriaChecklist").select("id, nome, ativo").order("nome"),
    supabase.from("EquipamentoCategoriaChecklist").select("categoriaId, equipamentoId, veiculoId"),
  ]);
  const doEquipamento = (id: string) => (vinculos ?? []).filter((v) => v.equipamentoId === id).map((v) => v.categoriaId);
  const doVeiculo = (id: string) => (vinculos ?? []).filter((v) => v.veiculoId === id).map((v) => v.categoriaId);
  const listaCategorias = categorias ?? [];
  const proprios = (equipamentos ?? []).map((e) => ({ ...e, categoriaIds: doEquipamento(e.id) }));
  const frota = (veiculos ?? []).map((v) => ({
    id: v.id,
    descricao: `${v.identificacao ? `${v.modelo} (${v.identificacao})` : v.modelo} · ${ROTULO_TIPO_VEICULO[v.tipo]}`,
    placa: v.placa,
    categoriaIds: doVeiculo(v.id),
  }));
  const semCategoria =
    proprios.filter((e) => e.ativo && e.categoriaIds.length === 0).length +
    frota.filter((v) => v.categoriaIds.length === 0).length;

  return (
    <div className="flex flex-col gap-6">
      <p className="text-sm text-muted-foreground max-w-3xl">
        Marque em que checklists cada equipamento aparece. No app, quem preenche o checklist de uma categoria só vê
        os equipamentos dela. Equipamento sem categoria aparece em todos.
        {semCategoria > 0 && (
          <span className="font-medium text-amber-700"> {semCategoria} ainda sem categoria.</span>
        )}
      </p>

      <section className="flex flex-col gap-3">
        <h3 className="font-semibold">Equipamentos</h3>
        <div className="rounded-lg border bg-card p-4">
          <FormEquipamento categorias={listaCategorias} />
        </div>
        <div className="rounded-md border bg-card overflow-x-auto">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Descrição</TableHead>
                <TableHead>Placa / nº de série</TableHead>
                <TableHead>Checklists</TableHead>
                <TableHead />
              </TableRow>
            </TableHeader>
            <TableBody>
              {proprios.map((e) => (
                <LinhaEquipamento key={e.id} equipamento={e} categorias={listaCategorias} />
              ))}
              {proprios.length === 0 && (
                <TableRow>
                  <TableCell colSpan={4} className="py-8 text-center text-muted-foreground">
                    Nenhum equipamento cadastrado.
                  </TableCell>
                </TableRow>
              )}
            </TableBody>
          </Table>
        </div>
      </section>

      <section className="flex flex-col gap-3">
        <div>
          <h3 className="font-semibold">Veículos da frota</h3>
          <p className="text-sm text-muted-foreground">
            O cadastro do veículo continua na Frota; aqui só se diz em que checklists ele aparece.
          </p>
        </div>
        <div className="rounded-md border bg-card overflow-x-auto">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Veículo</TableHead>
                <TableHead>Placa</TableHead>
                <TableHead>Checklists</TableHead>
                <TableHead />
              </TableRow>
            </TableHeader>
            <TableBody>
              {frota.map((v) => (
                <LinhaVeiculo key={v.id} veiculo={v} categorias={listaCategorias} />
              ))}
              {frota.length === 0 && (
                <TableRow>
                  <TableCell colSpan={4} className="py-8 text-center text-muted-foreground">
                    Nenhum veículo ativo na frota.
                  </TableCell>
                </TableRow>
              )}
            </TableBody>
          </Table>
        </div>
      </section>
    </div>
  );
}
