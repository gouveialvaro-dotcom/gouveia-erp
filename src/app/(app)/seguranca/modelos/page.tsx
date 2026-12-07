import Link from "next/link";
import { redirect } from "next/navigation";
import { supabase } from "@/lib/supabase";
import { contextoSeguranca } from "@/lib/seguranca-auth";
import { ROTULO_PERIODICIDADE } from "@/lib/seguranca";
import { cn } from "@/lib/utils";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";

export default async function PaginaModelos() {
  const { gereCadastros } = await contextoSeguranca();
  if (!gereCadastros) redirect("/seguranca");

  const { data } = await supabase
    .from("ModeloChecklist")
    .select("id, codigo, titulo, categoria, revisao, periodicidade, ativo, itens:ModeloChecklistItem(ativo)")
    .order("ativo", { ascending: false })
    .order("titulo");
  const modelos = data ?? [];

  return (
    <div className="flex flex-col gap-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <p className="text-sm text-muted-foreground max-w-3xl">
          Cada modelo é um checklist do SGI. Mudar um item ou motivo não altera os checklists já preenchidos: eles
          guardam o texto do dia em que foram feitos.
        </p>
        <Button render={<Link href="/seguranca/modelos/novo" />} nativeButton={false}>
          + Novo modelo
        </Button>
      </div>
      <div className="rounded-md border bg-card overflow-x-auto">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Código</TableHead>
              <TableHead>Título</TableHead>
              <TableHead>Categoria</TableHead>
              <TableHead>Frequência</TableHead>
              <TableHead className="text-right">Itens</TableHead>
              <TableHead />
            </TableRow>
          </TableHeader>
          <TableBody>
            {modelos.map((m) => (
              <TableRow key={m.id} className={cn(!m.ativo && "opacity-50")}>
                <TableCell className="font-mono text-xs">
                  {m.codigo} <span className="text-muted-foreground">rev. {m.revisao}</span>
                </TableCell>
                <TableCell className="font-medium">
                  <Link href={`/seguranca/modelos/${m.id}`} className="hover:underline">
                    {m.titulo}
                  </Link>
                </TableCell>
                <TableCell>{m.categoria}</TableCell>
                <TableCell>{ROTULO_PERIODICIDADE[m.periodicidade]}</TableCell>
                <TableCell className="text-right">{m.itens.filter((i) => i.ativo).length}</TableCell>
                <TableCell>{!m.ativo && <Badge variant="outline">Inativo</Badge>}</TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </div>
    </div>
  );
}
