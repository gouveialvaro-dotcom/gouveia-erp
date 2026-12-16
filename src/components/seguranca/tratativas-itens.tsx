"use client";

import { useActionState, useRef, useState } from "react";
import { FileText, ImageIcon, Paperclip, X } from "lucide-react";
import {
  registrarTratativaItem,
  type EstadoSeguranca,
} from "@/app/(app)/seguranca/actions";
import {
  ACCEPT_ANEXO,
  MAX_ANEXOS_POR_REGISTRO,
  MAX_BYTES_ENVIO_ANEXOS,
  ROTULO_SITUACAO_ITEM,
  type SituacaoItemNc,
} from "@/lib/seguranca";
import { formatarData, formatarDataHora } from "@/lib/format";
import { cn } from "@/lib/utils";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { CampoData } from "@/components/ui/campo-data";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";

// Tratativa POR ITEM não conforme: cada um tem o próprio histórico de
// andamentos, anexos (fotos e PDF) e fechamento.

export type AnexoTela = {
  id: string;
  nome: string;
  tipoMime: string;
  tamanho: number;
};
export type TratativaTela = {
  id: string;
  texto: string;
  situacao: SituacaoItemNc;
  prazo: string | null;
  criadoEm: string;
  autor: string | null;
  anexos: AnexoTela[];
};
export type ItemNcTela = {
  id: string;
  ordem: number;
  textoItem: string;
  motivos: string[];
  observacao: string | null;
  situacao: SituacaoItemNc;
  prazo: string | null;
  resolvidaEm: string | null;
  resolvidaPor: string | null;
  tratativas: TratativaTela[];
};

const VARIANTE: Record<
  SituacaoItemNc,
  "destructive" | "secondary" | "outline"
> = {
  aberta: "destructive",
  em_andamento: "secondary",
  resolvida: "outline",
};

export function BadgeSituacaoItem({ situacao }: { situacao: SituacaoItemNc }) {
  return (
    <Badge
      variant={VARIANTE[situacao]}
      className={cn(
        situacao === "resolvida" && "border-emerald-600 text-emerald-700",
      )}
    >
      {ROTULO_SITUACAO_ITEM[situacao]}
    </Badge>
  );
}

const tamanhoLegivel = (bytes: number) =>
  bytes < 1024 * 1024
    ? `${Math.max(1, Math.round(bytes / 1024))} KB`
    : `${(bytes / 1024 / 1024).toFixed(1)} MB`;

/** Foto de celular (3–6 MB) vira JPEG de até 1920 px, ~300–600 KB. PDF passa como está. */
async function reduzirFoto(arquivo: File): Promise<File> {
  if (!arquivo.type.startsWith("image/") || arquivo.size < 700 * 1024)
    return arquivo;
  try {
    const bitmap = await createImageBitmap(arquivo);
    const escala = Math.min(1, 1920 / Math.max(bitmap.width, bitmap.height));
    const canvas = document.createElement("canvas");
    canvas.width = Math.round(bitmap.width * escala);
    canvas.height = Math.round(bitmap.height * escala);
    canvas
      .getContext("2d")!
      .drawImage(bitmap, 0, 0, canvas.width, canvas.height);
    const blob = await new Promise<Blob | null>((ok) =>
      canvas.toBlob(ok, "image/jpeg", 0.82),
    );
    if (!blob || blob.size >= arquivo.size) return arquivo;
    return new File([blob], arquivo.name.replace(/\.\w+$/, "") + ".jpg", {
      type: "image/jpeg",
    });
  } catch {
    return arquivo;
  }
}

export function ListaAnexos({ anexos }: { anexos: AnexoTela[] }) {
  if (!anexos.length) return null;
  return (
    <div className="mt-2 flex flex-wrap gap-2">
      {anexos.map((a) =>
        a.tipoMime.startsWith("image/") ? (
          <a
            key={a.id}
            href={`/api/seguranca/anexos/${a.id}`}
            target="_blank"
            rel="noreferrer"
            title={a.nome}
            className="block overflow-hidden rounded-md border bg-muted"
          >
            {/* eslint-disable-next-line @next/next/no-img-element -- imagem privada via link assinado */}
            <img
              src={`/api/seguranca/anexos/${a.id}`}
              alt={a.nome}
              className="h-20 w-20 object-cover"
              loading="lazy"
            />
          </a>
        ) : (
          <a
            key={a.id}
            href={`/api/seguranca/anexos/${a.id}`}
            target="_blank"
            rel="noreferrer"
            className="flex h-20 max-w-48 items-center gap-2 rounded-md border bg-card px-3 text-xs hover:bg-muted"
          >
            <FileText className="h-6 w-6 shrink-0 text-red-600" />
            <span className="line-clamp-3 break-all">{a.nome}</span>
          </a>
        ),
      )}
    </div>
  );
}

function FormTratativaItem({
  item,
  aoConcluir,
}: {
  item: ItemNcTela;
  aoConcluir: (mensagem: string) => void;
}) {
  const [arquivos, setArquivos] = useState<File[]>([]);
  const [aviso, setAviso] = useState<string | null>(null);
  const [preparando, setPreparando] = useState(false);
  const [versao, setVersao] = useState(0);
  const entrada = useRef<HTMLInputElement>(null);

  const [estado, acao, pendente] = useActionState(
    async (anterior: EstadoSeguranca, dados: FormData) => {
      dados.delete("anexos");
      for (const a of arquivos) dados.append("anexos", a);
      const r = await registrarTratativaItem(item.id, anterior, dados);
      if (r?.ok) {
        aoConcluir(`Item ${item.ordem}: ${r.ok}`);
        setArquivos([]);
        setVersao((v) => v + 1);
      }
      return r;
    },
    undefined,
  );

  async function escolher(lista: FileList | null) {
    if (!lista?.length) return;
    setAviso(null);
    setPreparando(true);
    const novos = await Promise.all([...lista].map(reduzirFoto));
    setPreparando(false);
    const todos = [...arquivos, ...novos].slice(0, MAX_ANEXOS_POR_REGISTRO);
    if (arquivos.length + novos.length > MAX_ANEXOS_POR_REGISTRO) {
      setAviso(`No máximo ${MAX_ANEXOS_POR_REGISTRO} arquivos por registro.`);
    }
    if (todos.reduce((t, a) => t + a.size, 0) > MAX_BYTES_ENVIO_ANEXOS) {
      setAviso(
        "Os arquivos passam de 4 MB juntos. Envie parte agora e o resto num novo registro.",
      );
      return;
    }
    setArquivos(todos);
    if (entrada.current) entrada.current.value = "";
  }

  return (
    <form
      action={acao}
      className="mt-3 flex flex-col gap-3 rounded-md border bg-background p-3"
    >
      <div key={versao} className="flex flex-col gap-1.5">
        <Label htmlFor={`texto-${item.id}`}>O que foi feito</Label>
        <Textarea
          id={`texto-${item.id}`}
          name="texto"
          rows={2}
          required
          placeholder="Ex.: lâmpada trocada no local / caminhão enviado à oficina, OS nº 1234."
        />
      </div>

      <div className="flex flex-col gap-1.5">
        <span className="text-sm font-medium">Evidências (fotos ou PDF)</span>
        <div className="flex flex-wrap items-center gap-2">
          <Button
            type="button"
            variant="outline"
            size="sm"
            disabled={preparando || arquivos.length >= MAX_ANEXOS_POR_REGISTRO}
            onClick={() => entrada.current?.click()}
          >
            <Paperclip className="h-4 w-4" />{" "}
            {preparando ? "Preparando..." : "Anexar arquivos"}
          </Button>
          <input
            ref={entrada}
            type="file"
            accept={ACCEPT_ANEXO}
            multiple
            className="hidden"
            aria-label={`Anexos do item ${item.ordem}`}
            onChange={(e) => escolher(e.target.files)}
          />
          <span className="text-xs text-muted-foreground">
            Foto da correção, ordem de serviço da oficina, nota. Até{" "}
            {MAX_ANEXOS_POR_REGISTRO} arquivos e 4 MB por registro.
          </span>
        </div>
        {arquivos.length > 0 && (
          <ul className="flex flex-wrap gap-2">
            {arquivos.map((a, i) => (
              <li
                key={`${a.name}-${i}`}
                className="flex items-center gap-1.5 rounded-md border bg-muted/40 px-2 py-1 text-xs"
              >
                {a.type === "application/pdf" ? (
                  <FileText className="h-3.5 w-3.5" />
                ) : (
                  <ImageIcon className="h-3.5 w-3.5" />
                )}
                <span className="max-w-40 truncate">{a.name}</span>
                <span className="text-muted-foreground">
                  {tamanhoLegivel(a.size)}
                </span>
                <button
                  type="button"
                  aria-label={`Tirar ${a.name}`}
                  className="text-muted-foreground hover:text-foreground"
                  onClick={() =>
                    setArquivos((lista) => lista.filter((_, j) => j !== i))
                  }
                >
                  <X className="h-3.5 w-3.5" />
                </button>
              </li>
            ))}
          </ul>
        )}
        {aviso && <p className="text-xs text-destructive">{aviso}</p>}
      </div>

      <div className="flex flex-wrap items-end gap-3">
        <div className="flex flex-col gap-1.5">
          <Label htmlFor={`prazo-${item.id}`}>
            Previsão de solução (se ainda não resolveu)
          </Label>
          <CampoData
            key={`p${versao}`}
            id={`prazo-${item.id}`}
            name="prazo"
            defaultValue={item.prazo}
            className="w-40"
          />
        </div>
        <div className="ml-auto flex flex-wrap gap-2">
          <Button
            type="submit"
            name="situacao"
            value="em_andamento"
            variant="outline"
            disabled={pendente || preparando}
          >
            Registrar andamento
          </Button>
          <Button
            type="submit"
            name="situacao"
            value="resolvida"
            disabled={pendente || preparando}
          >
            {pendente ? "Salvando..." : "Resolver item"}
          </Button>
        </div>
      </div>
      {estado?.erro && (
        <p className="text-sm text-destructive">{estado.erro}</p>
      )}
    </form>
  );
}

export function TratativasItens({
  itens,
  podeTratar,
}: {
  itens: ItemNcTela[];
  podeTratar: boolean;
}) {
  // Fica aqui, e não no formulário, porque o formulário some quando o item é resolvido.
  const [aviso, setAviso] = useState<string | null>(null);
  return (
    <>
      <p
        role="status"
        className={cn(
          "rounded-md border border-emerald-600/40 bg-emerald-50 px-3 py-2 text-sm text-emerald-800",
          !aviso && "hidden",
        )}
      >
        {aviso}
      </p>
      <ol className="flex flex-col gap-3">
        {itens.map((item) => (
          <li
            key={item.id}
            id={`nc-${item.id}`}
            className={cn(
              "rounded-lg border bg-card p-4",
              item.situacao === "aberta" && "border-destructive/50",
              item.situacao === "em_andamento" && "border-amber-400",
            )}
          >
            <div className="flex flex-wrap items-start justify-between gap-2">
              <div className="min-w-0 flex-1">
                <p className="font-medium">
                  <span className="mr-1 text-muted-foreground">
                    {item.ordem}.
                  </span>
                  {item.textoItem}
                </p>
                {item.motivos.length > 0 && (
                  <p className="text-sm text-destructive">
                    Motivo: {item.motivos.join("; ")}
                  </p>
                )}
                {item.observacao && (
                  <p className="text-sm text-muted-foreground">
                    Obs.: {item.observacao}
                  </p>
                )}
              </div>
              <div className="flex flex-col items-end gap-1 text-xs text-muted-foreground">
                <BadgeSituacaoItem situacao={item.situacao} />
                {item.situacao === "em_andamento" && item.prazo && (
                  <span>Previsão: {formatarData(item.prazo)}</span>
                )}
                {item.situacao === "resolvida" && item.resolvidaEm && (
                  <span>
                    {item.resolvidaPor ?? "—"} ·{" "}
                    {formatarDataHora(item.resolvidaEm)}
                  </span>
                )}
              </div>
            </div>

            {item.tratativas.length > 0 && (
              <ol className="mt-3 flex flex-col gap-3 border-l-2 pl-3">
                {item.tratativas.map((t) => (
                  <li key={t.id} className="text-sm">
                    <div className="flex flex-wrap items-center gap-2 text-xs text-muted-foreground">
                      <span className="font-medium text-foreground">
                        {t.autor ?? "—"}
                      </span>
                      <span>{formatarDataHora(t.criadoEm)}</span>
                      <span>·</span>
                      <span>
                        {t.situacao === "resolvida"
                          ? "Resolveu o item"
                          : "Andamento"}
                      </span>
                      {t.prazo && (
                        <span>· previsão {formatarData(t.prazo)}</span>
                      )}
                    </div>
                    <p className="whitespace-pre-wrap">{t.texto}</p>
                    <ListaAnexos anexos={t.anexos} />
                  </li>
                ))}
              </ol>
            )}

            {item.situacao !== "resolvida" &&
              (podeTratar ? (
                <FormTratativaItem item={item} aoConcluir={setAviso} />
              ) : (
                <p className="mt-2 text-sm text-muted-foreground">
                  Aguardando o responsável pela frota ou o gestor de SMS.
                </p>
              ))}
          </li>
        ))}
      </ol>
    </>
  );
}
