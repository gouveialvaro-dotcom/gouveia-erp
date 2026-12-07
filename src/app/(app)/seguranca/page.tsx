import Link from "next/link";
import { Smartphone } from "lucide-react";
import { supabase } from "@/lib/supabase";
import { contextoSeguranca } from "@/lib/seguranca-auth";
import { ROTULO_SITUACAO, codigoChecklist, type SituacaoChecklist } from "@/lib/seguranca";
import { hojeSaoPaulo, somarDiasIso } from "@/lib/suprimentos";
import { formatarData } from "@/lib/format";
import { cn } from "@/lib/utils";
import { Button } from "@/components/ui/button";
import { SelectNativo } from "@/components/ui/select-nativo";
import { CampoData } from "@/components/ui/campo-data";
import { BadgeSituacao } from "@/components/seguranca/marcadores";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";

export default async function PaginaChecklists({
  searchParams,
}: {
  searchParams: Promise<{ situacao?: string; modelo?: string; de?: string; ate?: string; escopo?: string }>;
}) {
  const { usuarioId, veTodos } = await contextoSeguranca();
  const f = await searchParams;
  const hoje = hojeSaoPaulo();
  const de = /^\d{4}-\d{2}-\d{2}$/.test(f.de ?? "") ? f.de! : somarDiasIso(hoje, -30);
  const ate = /^\d{4}-\d{2}-\d{2}$/.test(f.ate ?? "") ? f.ate! : hoje;
  const situacao = f.situacao && f.situacao in ROTULO_SITUACAO ? (f.situacao as SituacaoChecklist) : "";
  const escopo = veTodos && f.escopo !== "meus" ? "todos" : "meus";

  let consulta = supabase
    .from("Checklist")
    .select(
      "id, numero, modeloCodigo, modeloTitulo, dataReferencia, equipamentoDescricao, situacao, totalC, totalNc, totalNa, totalNi, cliente:Cliente(razaoSocial), autor:Usuario!Checklist_autorId_fkey(nome)"
    )
    .gte("dataReferencia", de)
    .lte("dataReferencia", ate)
    .order("dataReferencia", { ascending: false })
    .order("numero", { ascending: false })
    .limit(300);
  if (escopo === "meus") consulta = consulta.eq("autorId", usuarioId);
  if (f.modelo) consulta = consulta.eq("modeloId", f.modelo);

  const [{ data }, { data: modelos }, { count: abertasGeral }] = await Promise.all([
    consulta,
    supabase.from("ModeloChecklist").select("id, titulo").order("titulo"),
    veTodos
      ? supabase.from("Checklist").select("id", { count: "exact", head: true }).eq("situacao", "pendente")
      : Promise.resolve({ count: null }),
  ]);
  const todos = data ?? [];
  const lista = situacao ? todos.filter((c) => c.situacao === situacao) : todos;
  const resumo = {
    total: todos.length,
    pendentes: todos.filter((c) => c.situacao === "pendente").length,
    conformes: todos.filter((c) => c.situacao === "conforme").length,
    tratadas: todos.filter((c) => c.situacao === "tratada").length,
  };

  const link = (params: Record<string, string>) =>
    `/seguranca?${new URLSearchParams({ escopo, de, ate, situacao, modelo: f.modelo ?? "", ...params })}`;

  return (
    <div className="flex flex-col gap-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <p className="text-sm text-muted-foreground max-w-2xl">
          Os checklists são preenchidos pelo celular ou tablet, mesmo sem internet, e chegam aqui quando o
          aparelho conecta.
          {veTodos && abertasGeral ? (
            <>
              {" "}
              <Link href={link({ situacao: "pendente", de: "2000-01-01" })} className="font-medium text-destructive hover:underline">
                {abertasGeral} com não conformidade em aberto.
              </Link>
            </>
          ) : null}
        </p>
        <Button render={<Link href="/campo" target="_blank" />} nativeButton={false}>
          <Smartphone className="h-4 w-4" /> Abrir app de campo
        </Button>
      </div>

      <div className="grid gap-3 grid-cols-2 lg:grid-cols-4">
        {[
          { rotulo: "No período", valor: resumo.total, s: "" },
          { rotulo: "Não conformidade aberta", valor: resumo.pendentes, s: "pendente", destaque: resumo.pendentes > 0 },
          { rotulo: "Tratadas", valor: resumo.tratadas, s: "tratada" },
          { rotulo: "Conformes", valor: resumo.conformes, s: "conforme" },
        ].map((c) => (
          <Link
            key={c.rotulo}
            href={link({ situacao: c.s })}
            className={cn(
              "rounded-lg border bg-card p-4 hover:bg-muted/50",
              situacao === c.s && "ring-2 ring-primary",
              c.destaque && "border-destructive/50"
            )}
          >
            <div className="text-xs text-muted-foreground">{c.rotulo}</div>
            <div className={cn("text-2xl font-semibold", c.destaque && "text-destructive")}>{c.valor}</div>
          </Link>
        ))}
      </div>

      <form className="flex flex-wrap items-end gap-2">
        <input type="hidden" name="situacao" value={situacao} />
        {veTodos && (
          <SelectNativo name="escopo" defaultValue={escopo} className="w-36">
            <option value="todos">Todos</option>
            <option value="meus">Só os meus</option>
          </SelectNativo>
        )}
        <SelectNativo name="modelo" defaultValue={f.modelo ?? ""} className="w-64">
          <option value="">Todos os modelos</option>
          {(modelos ?? []).map((m) => (
            <option key={m.id} value={m.id}>
              {m.titulo}
            </option>
          ))}
        </SelectNativo>
        <div className="flex items-center gap-2 text-sm">
          <CampoData name="de" defaultValue={de} className="w-36" />
          até
          <CampoData name="ate" defaultValue={ate} className="w-36" />
        </div>
        <Button type="submit" variant="outline">
          Filtrar
        </Button>
      </form>

      <div className="rounded-md border bg-card overflow-x-auto">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Checklist</TableHead>
              <TableHead>Data</TableHead>
              <TableHead>Modelo</TableHead>
              <TableHead>Equipamento</TableHead>
              <TableHead>Cliente</TableHead>
              <TableHead>Preenchido por</TableHead>
              <TableHead className="text-center">C / NC / NA / NI</TableHead>
              <TableHead>Situação</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {lista.map((c) => (
              <TableRow key={c.id}>
                <TableCell className="font-medium">
                  <Link href={`/seguranca/checklists/${c.id}`} className="font-mono hover:underline">
                    {codigoChecklist(c.numero)}
                  </Link>
                </TableCell>
                <TableCell>{formatarData(c.dataReferencia)}</TableCell>
                <TableCell className="whitespace-normal">{c.modeloTitulo}</TableCell>
                <TableCell className="whitespace-normal">{c.equipamentoDescricao || "—"}</TableCell>
                <TableCell className="whitespace-normal">{c.cliente?.razaoSocial ?? "—"}</TableCell>
                <TableCell>{c.autor?.nome ?? "—"}</TableCell>
                <TableCell className="text-center font-mono text-xs">
                  {c.totalC} / <span className={cn(c.totalNc > 0 && "font-bold text-destructive")}>{c.totalNc}</span> /{" "}
                  {c.totalNa} / {c.totalNi}
                </TableCell>
                <TableCell>
                  <BadgeSituacao situacao={c.situacao} />
                </TableCell>
              </TableRow>
            ))}
            {lista.length === 0 && (
              <TableRow>
                <TableCell colSpan={8} className="text-center text-muted-foreground py-8">
                  Nenhum checklist neste período.
                </TableCell>
              </TableRow>
            )}
          </TableBody>
        </Table>
      </div>
    </div>
  );
}
