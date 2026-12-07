"use client";

import { useActionState, useState, useTransition } from "react";
import {
  alternarEquipamento,
  criarModelo,
  salvarEquipamento,
  salvarItensModelo,
  salvarModelo,
  salvarPapeisSeguranca,
  type EstadoSeguranca,
} from "@/app/(app)/seguranca/actions";
import {
  DESCRICAO_PAPEL_SEGURANCA,
  PAPEIS_ASSINATURA,
  PAPEIS_SEGURANCA,
  ROTULO_ASSINATURA,
  ROTULO_PAPEL_SEGURANCA,
  ROTULO_PERIODICIDADE,
  type PapelAssinatura,
  type PeriodicidadeChecklist,
} from "@/lib/seguranca";
import { cn } from "@/lib/utils";
import { Button } from "@/components/ui/button";
import { Checkbox } from "@/components/ui/checkbox";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { SelectNativo } from "@/components/ui/select-nativo";
import { Textarea } from "@/components/ui/textarea";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";

function Mensagem({ estado }: { estado: EstadoSeguranca }) {
  if (estado?.erro) return <p className="text-sm text-destructive">{estado.erro}</p>;
  if (estado?.ok) return <p className="text-sm text-emerald-600">{estado.ok}</p>;
  return null;
}

// ------------------------------------------------------------- equipamentos

type Equipamento = { id: string; descricao: string; categoria: string; identificacao: string | null; ativo: boolean };

export function FormEquipamento({
  equipamento,
  categorias,
  aoTerminar,
}: {
  equipamento?: Equipamento;
  categorias: string[];
  aoTerminar?: () => void;
}) {
  const [estado, acao, pendente] = useActionState(async (anterior: EstadoSeguranca, dados: FormData) => {
    const r = await salvarEquipamento(equipamento?.id ?? null, anterior, dados);
    if (r?.ok) aoTerminar?.();
    return r;
  }, undefined);

  return (
    <form action={acao} className="flex flex-wrap items-end gap-3">
      <div className="flex flex-col gap-1.5 min-w-56 flex-1">
        <Label>Descrição</Label>
        <Input name="descricao" defaultValue={equipamento?.descricao} placeholder="Ex.: Retroescavadeira JCB 3CX" required />
      </div>
      <div className="flex flex-col gap-1.5 w-56">
        <Label>Categoria</Label>
        <Input name="categoria" list="categorias-equip" defaultValue={equipamento?.categoria} placeholder="Ex.: Máquinas" required />
        <datalist id="categorias-equip">
          {categorias.map((c) => (
            <option key={c} value={c} />
          ))}
        </datalist>
      </div>
      <div className="flex flex-col gap-1.5 w-48">
        <Label>Placa / nº de série</Label>
        <Input name="identificacao" defaultValue={equipamento?.identificacao ?? ""} />
      </div>
      <Button type="submit" disabled={pendente}>
        {pendente ? "Salvando..." : equipamento ? "Salvar" : "Cadastrar"}
      </Button>
      {aoTerminar && (
        <Button type="button" variant="ghost" onClick={aoTerminar}>
          Cancelar
        </Button>
      )}
      <div className="basis-full">
        <Mensagem estado={estado} />
      </div>
    </form>
  );
}

export function LinhaEquipamento({ equipamento, categorias }: { equipamento: Equipamento; categorias: string[] }) {
  const [editando, setEditando] = useState(false);
  const [pendente, iniciar] = useTransition();
  if (editando) {
    return (
      <TableRow>
        <TableCell colSpan={4}>
          <FormEquipamento equipamento={equipamento} categorias={categorias} aoTerminar={() => setEditando(false)} />
        </TableCell>
      </TableRow>
    );
  }
  return (
    <TableRow className={cn(!equipamento.ativo && "opacity-50")}>
      <TableCell className="font-medium whitespace-normal">{equipamento.descricao}</TableCell>
      <TableCell>{equipamento.categoria}</TableCell>
      <TableCell>{equipamento.identificacao ?? "—"}</TableCell>
      <TableCell className="text-right whitespace-nowrap">
        <Button variant="ghost" size="sm" onClick={() => setEditando(true)}>
          Editar
        </Button>
        <Button
          variant="ghost"
          size="sm"
          disabled={pendente}
          onClick={() => iniciar(() => alternarEquipamento(equipamento.id, !equipamento.ativo))}
        >
          {equipamento.ativo ? "Desativar" : "Reativar"}
        </Button>
      </TableCell>
    </TableRow>
  );
}

// ------------------------------------------------------------------ modelos

export type DadosModelo = {
  id?: string;
  codigo: string;
  titulo: string;
  categoria: string;
  revisao: string;
  periodicidade: PeriodicidadeChecklist;
  exigeEquipamento: boolean;
  assinaturas: string[];
  instrucoes: string | null;
  ativo: boolean;
};

export function FormModelo({ modelo, categorias }: { modelo?: DadosModelo; categorias: string[] }) {
  const [estado, acao, pendente] = useActionState(
    modelo?.id ? salvarModelo.bind(null, modelo.id) : criarModelo,
    undefined
  );
  const assinaturas = new Set(modelo?.assinaturas ?? ["operador", "encarregado"]);

  return (
    <form action={acao} className="flex flex-col gap-4">
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <div className="flex flex-col gap-1.5">
          <Label>Código do documento</Label>
          <Input name="codigo" defaultValue={modelo?.codigo} placeholder="FOR.CL.GOU.000" required />
        </div>
        <div className="flex flex-col gap-1.5 lg:col-span-2">
          <Label>Título</Label>
          <Input name="titulo" defaultValue={modelo?.titulo} placeholder="Ex.: Caminhão Munck" required />
        </div>
        <div className="flex flex-col gap-1.5">
          <Label>Revisão</Label>
          <Input name="revisao" defaultValue={modelo?.revisao ?? "00"} />
        </div>
        <div className="flex flex-col gap-1.5">
          <Label>Categoria</Label>
          <Input name="categoria" list="categorias-modelo" defaultValue={modelo?.categoria} required />
          <datalist id="categorias-modelo">
            {categorias.map((c) => (
              <option key={c} value={c} />
            ))}
          </datalist>
        </div>
        <div className="flex flex-col gap-1.5">
          <Label>Frequência</Label>
          <SelectNativo name="periodicidade" defaultValue={modelo?.periodicidade ?? "diaria"}>
            {(Object.keys(ROTULO_PERIODICIDADE) as PeriodicidadeChecklist[]).map((p) => (
              <option key={p} value={p}>
                {ROTULO_PERIODICIDADE[p]}
              </option>
            ))}
          </SelectNativo>
        </div>
        <label className="flex items-center gap-2 text-sm self-end pb-2">
          <Checkbox name="exigeEquipamento" defaultChecked={modelo?.exigeEquipamento ?? true} />
          Pede o equipamento
        </label>
        {modelo?.id && (
          <label className="flex items-center gap-2 text-sm self-end pb-2">
            <Checkbox name="ativo" defaultChecked={modelo.ativo} />
            Ativo (aparece no app)
          </label>
        )}
      </div>
      <fieldset className="flex flex-col gap-2">
        <legend className="text-sm font-medium mb-1">Quem assina</legend>
        <div className="flex flex-wrap gap-4">
          {PAPEIS_ASSINATURA.map((p) => (
            <label key={p} className="flex items-center gap-2 text-sm">
              <Checkbox name={`assinatura:${p}`} defaultChecked={assinaturas.has(p)} />
              {ROTULO_ASSINATURA[p as PapelAssinatura]}
            </label>
          ))}
        </div>
      </fieldset>
      <div className="flex flex-col gap-1.5">
        <Label>Orientação mostrada no preenchimento</Label>
        <Textarea
          name="instrucoes"
          rows={3}
          defaultValue={modelo?.instrucoes ?? ""}
          placeholder="Ex.: Qualquer item não conforme impede o uso do equipamento até a correção."
        />
      </div>
      <Mensagem estado={estado} />
      <div>
        <Button type="submit" disabled={pendente}>
          {pendente ? "Salvando..." : modelo?.id ? "Salvar dados do modelo" : "Criar e editar itens"}
        </Button>
      </div>
    </form>
  );
}

type MotivoEditor = { id: string | null; texto: string; ativo: boolean; chave: string };
type ItemEditor = { id: string | null; secao: string; texto: string; ativo: boolean; motivos: MotivoEditor[]; chave: string };

let contador = 0;
const novaChave = () => `n${++contador}`;

export function EditorItens({
  modeloId,
  itensIniciais,
}: {
  modeloId: string;
  itensIniciais: { id: string; secao: string | null; texto: string; ativo: boolean; motivos: { id: string; texto: string; ativo: boolean }[] }[];
}) {
  const [itens, setItens] = useState<ItemEditor[]>(() =>
    itensIniciais.map((i) => ({
      ...i,
      secao: i.secao ?? "",
      chave: i.id,
      motivos: i.motivos.map((m) => ({ ...m, chave: m.id })),
    }))
  );
  const [aberto, setAberto] = useState<string | null>(null);
  const [estado, setEstado] = useState<EstadoSeguranca>();
  const [pendente, iniciar] = useTransition();

  const mudar = (chave: string, f: (i: ItemEditor) => ItemEditor) =>
    setItens((lista) => lista.map((i) => (i.chave === chave ? f(i) : i)));
  const mover = (indice: number, delta: number) =>
    setItens((lista) => {
      const alvo = indice + delta;
      if (alvo < 0 || alvo >= lista.length) return lista;
      const nova = [...lista];
      [nova[indice], nova[alvo]] = [nova[alvo], nova[indice]];
      return nova;
    });

  const salvar = () =>
    iniciar(async () => {
      setEstado(
        await salvarItensModelo(
          modeloId,
          JSON.stringify(
            itens.map(({ id, secao, texto, ativo, motivos }) => ({
              id,
              secao,
              texto,
              ativo,
              motivos: motivos.map(({ id, texto, ativo }) => ({ id, texto, ativo })),
            }))
          )
        )
      );
    });

  return (
    <div className="flex flex-col gap-3">
      <ol className="flex flex-col divide-y rounded-lg border bg-card">
        {itens.map((item, indice) => (
          <li key={item.chave} className={cn("flex flex-col gap-2 p-3", !item.ativo && "opacity-50")}>
            <div className="flex flex-wrap items-start gap-2">
              <span className="w-6 pt-2 text-right text-sm text-muted-foreground">{indice + 1}</span>
              <Input
                value={item.secao}
                onChange={(e) => mudar(item.chave, (i) => ({ ...i, secao: e.target.value }))}
                placeholder="Seção (opcional)"
                className="w-44"
              />
              <Textarea
                value={item.texto}
                onChange={(e) => mudar(item.chave, (i) => ({ ...i, texto: e.target.value }))}
                rows={1}
                className="min-h-9 flex-1 min-w-64"
              />
              <div className="flex gap-1">
                <Button type="button" variant="ghost" size="sm" onClick={() => mover(indice, -1)} aria-label="Subir">
                  ↑
                </Button>
                <Button type="button" variant="ghost" size="sm" onClick={() => mover(indice, 1)} aria-label="Descer">
                  ↓
                </Button>
                <Button
                  type="button"
                  variant="ghost"
                  size="sm"
                  onClick={() => setAberto(aberto === item.chave ? null : item.chave)}
                >
                  Motivos ({item.motivos.filter((m) => m.ativo).length})
                </Button>
                <Button
                  type="button"
                  variant="ghost"
                  size="sm"
                  onClick={() =>
                    item.id
                      ? mudar(item.chave, (i) => ({ ...i, ativo: !i.ativo }))
                      : setItens((lista) => lista.filter((i) => i.chave !== item.chave))
                  }
                >
                  {item.id ? (item.ativo ? "Desativar" : "Reativar") : "Remover"}
                </Button>
              </div>
            </div>
            {aberto === item.chave && (
              <div className="ml-8 flex flex-col gap-2 rounded-md bg-muted/40 p-3">
                <p className="text-xs text-muted-foreground">
                  Motivos que aparecem para escolher quando o item é marcado como NC (não conforme).
                </p>
                {item.motivos.map((m) => (
                  <div key={m.chave} className={cn("flex gap-2", !m.ativo && "opacity-50")}>
                    <Input
                      value={m.texto}
                      onChange={(e) =>
                        mudar(item.chave, (i) => ({
                          ...i,
                          motivos: i.motivos.map((x) => (x.chave === m.chave ? { ...x, texto: e.target.value } : x)),
                        }))
                      }
                    />
                    <Button
                      type="button"
                      variant="ghost"
                      size="sm"
                      onClick={() =>
                        mudar(item.chave, (i) => ({
                          ...i,
                          motivos: m.id
                            ? i.motivos.map((x) => (x.chave === m.chave ? { ...x, ativo: !x.ativo } : x))
                            : i.motivos.filter((x) => x.chave !== m.chave),
                        }))
                      }
                    >
                      {m.id ? (m.ativo ? "Desativar" : "Reativar") : "Remover"}
                    </Button>
                  </div>
                ))}
                <div>
                  <Button
                    type="button"
                    variant="outline"
                    size="sm"
                    onClick={() =>
                      mudar(item.chave, (i) => ({
                        ...i,
                        motivos: [...i.motivos, { id: null, texto: "", ativo: true, chave: novaChave() }],
                      }))
                    }
                  >
                    + Motivo
                  </Button>
                </div>
              </div>
            )}
          </li>
        ))}
      </ol>
      <div className="flex flex-wrap items-center gap-2">
        <Button
          type="button"
          variant="outline"
          onClick={() => {
            const chave = novaChave();
            setItens((lista) => [
              ...lista,
              { id: null, secao: lista.at(-1)?.secao ?? "", texto: "", ativo: true, motivos: [], chave },
            ]);
            setAberto(chave);
          }}
        >
          + Item
        </Button>
        <Button type="button" onClick={salvar} disabled={pendente}>
          {pendente ? "Salvando..." : "Salvar itens e motivos"}
        </Button>
        <Mensagem estado={estado} />
      </div>
    </div>
  );
}

// ------------------------------------------------------------------- papéis

export function FormPapeisSeguranca({
  usuarios,
  marcados,
}: {
  usuarios: { id: string; nome: string; email: string; perfil: string }[];
  marcados: string[];
}) {
  const [estado, acao, pendente] = useActionState(salvarPapeisSeguranca, undefined);
  const conjunto = new Set(marcados);
  return (
    <form action={acao} className="flex flex-col gap-4">
      <div key={[...marcados].sort().join()} className="rounded-md border bg-card overflow-x-auto">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Usuário</TableHead>
              {PAPEIS_SEGURANCA.map((papel) => (
                <TableHead key={papel} className="text-center" title={DESCRICAO_PAPEL_SEGURANCA[papel]}>
                  {ROTULO_PAPEL_SEGURANCA[papel]}
                </TableHead>
              ))}
            </TableRow>
          </TableHeader>
          <TableBody>
            {usuarios.map((u) => (
              <TableRow key={u.id}>
                <TableCell>
                  <div className="font-medium">{u.nome}</div>
                  <div className="text-xs text-muted-foreground">
                    {u.perfil} · {u.email}
                  </div>
                </TableCell>
                {PAPEIS_SEGURANCA.map((papel) => (
                  <TableCell key={papel} className="text-center">
                    <Checkbox
                      name={`papel:${u.id}:${papel}`}
                      defaultChecked={conjunto.has(`${u.id}:${papel}`)}
                      aria-label={`${ROTULO_PAPEL_SEGURANCA[papel]} — ${u.nome}`}
                    />
                  </TableCell>
                ))}
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </div>
      <Mensagem estado={estado} />
      <div>
        <Button type="submit" disabled={pendente}>
          {pendente ? "Salvando..." : "Salvar papéis"}
        </Button>
      </div>
    </form>
  );
}
