"use client";

import { startTransition, useActionState, useState } from "react";
import { Check, CornerUpLeft, X } from "lucide-react";
import { decidirAprovacao, type EstadoDecisao } from "@/app/(app)/suprimentos/aprovacoes/actions";
import { ROTULO_NIVEL } from "@/lib/suprimentos";
import { moeda } from "@/lib/suprimentos-cotacao";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";

// Decisão de um aprovador sobre a compra: aprovar (inteira ou sem alguns
// itens), devolver para o comprador refazer a cotação, ou recusar de vez.
// Devolver, recusar e tirar itens pedem o motivo. Item tirado sai da compra de
// vez: não entra nos pedidos nem volta em uma nova cotação.

export function PainelDecisao({
  requisicaoId,
  niveis,
  valorTotal,
  valorCliente,
  proprioRequisitante,
  exigeDuasAprovacoes,
  itens,
}: {
  requisicaoId: string;
  /**
   * Níveis em que este usuário pode decidir agora. Quem acumula Gerência e
   * Diretoria escolhe; o padrão é o mais alto.
   */
  niveis: ("gerencia" | "diretoria")[];
  valorTotal: number;
  /** Parte faturada em nome do cliente (não sai do caixa da empresa). */
  valorCliente: number;
  proprioRequisitante: boolean;
  /** Alçada da diretoria: o pedido só sai com Gerência e Diretoria. */
  exigeDuasAprovacoes: boolean;
  /** Itens ainda na compra, para a aprovação parcial. */
  itens: { id: string; ordem: number; descricao: string; valor: number }[];
}) {
  const [estado, acao, pendente] = useActionState<EstadoDecisao, FormData>(decidirAprovacao, undefined);
  const [comentario, setComentario] = useState("");
  const [nivel, setNivel] = useState(niveis[niveis.length - 1]);
  const [parcial, setParcial] = useState(false);
  const [tirados, setTirados] = useState<Set<string>>(new Set());
  const valorTirado = itens.filter((i) => tirados.has(i.id)).reduce((s, i) => s + i.valor, 0);
  const todosTirados = tirados.size > 0 && tirados.size === itens.length;

  function alternar(id: string, marcado: boolean) {
    setTirados((atual) => {
      const novo = new Set(atual);
      if (marcado) novo.add(id);
      else novo.delete(id);
      return novo;
    });
  }

  return (
    <form
      // Envio manual (com o botão que submeteu): com action={} o React limparia
      // o comentário depois de um erro.
      onSubmit={(evento) => {
        evento.preventDefault();
        const dados = new FormData(evento.currentTarget, (evento.nativeEvent as SubmitEvent).submitter);
        startTransition(() => acao(dados));
      }}
      className="flex flex-col gap-4 rounded-md border-2 border-primary/40 bg-card p-4"
    >
      <input type="hidden" name="requisicaoId" value={requisicaoId} />
      <input type="hidden" name="nivel" value={nivel} />

      <div className="flex flex-wrap items-baseline justify-between gap-2">
        <h3 className="text-sm font-semibold">Sua aprovação · {ROTULO_NIVEL[nivel]}</h3>
        <span className="text-lg font-semibold tabular-nums">{moeda(valorTotal)}</span>
      </div>

      {proprioRequisitante && (
        <p className="rounded-md border border-amber-300 bg-amber-50 p-2 text-sm text-amber-900 dark:border-amber-700 dark:bg-amber-950 dark:text-amber-200">
          Você também é o requisitante desta compra. Pode aprovar, mas a decisão fica marcada.
        </p>
      )}
      {valorCliente > 0 && (
        <p className="rounded-md border border-sky-300 bg-sky-50 p-2 text-sm text-sky-900 dark:border-sky-700 dark:bg-sky-950 dark:text-sky-200">
          {moeda(valorCliente)} {valorCliente < valorTotal ? "deste total são faturados" : "faturados"} em nome do
          cliente. Se houver autorização anexada, ela está nas cotações abaixo.
        </p>
      )}
      {niveis.length > 1 && (
        <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-sm">
          <span className="text-muted-foreground">Decidir como:</span>
          {niveis.map((n) => (
            <label key={n} className="flex items-center gap-1.5">
              <input type="radio" name="nivelEscolhido" checked={nivel === n} onChange={() => setNivel(n)} />
              {ROTULO_NIVEL[n]}
            </label>
          ))}
        </div>
      )}
      {exigeDuasAprovacoes && (
        <p className="text-xs text-muted-foreground">
          Esta compra pede Gerência e Diretoria, de pessoas diferentes. O pedido só sai com as duas.
        </p>
      )}

      <div className="flex flex-col gap-1.5">
        <Label htmlFor="comentario">Comentário</Label>
        <Textarea
          id="comentario"
          name="comentario"
          rows={2}
          placeholder={
            tirados.size > 0 ? "Obrigatório: por que estes itens saem da compra" : "Obrigatório para devolver ou recusar"
          }
          value={comentario}
          onChange={(e) => setComentario(e.target.value)}
        />
      </div>

      {itens.length > 1 && (
        <div className="flex flex-col gap-2 rounded-md border p-3">
          <label className="flex items-center gap-2 text-sm font-medium">
            <input
              type="checkbox"
              checked={parcial}
              onChange={(e) => {
                setParcial(e.target.checked);
                if (!e.target.checked) setTirados(new Set());
              }}
            />
            Aprovar sem alguns itens
          </label>
          {parcial && (
            <>
              <p className="text-xs text-muted-foreground">
                Marque os itens recusados. Eles saem desta compra de vez (não viram pedido nem voltam
                para cotação); o resto segue para aprovação com o valor recalculado.
              </p>
              <div className="flex flex-col gap-1">
                {itens.map((i) => (
                  <label key={i.id} className="flex items-start gap-2 text-sm">
                    <input
                      type="checkbox"
                      name="itemRecusado"
                      value={i.id}
                      checked={tirados.has(i.id)}
                      onChange={(e) => alternar(i.id, e.target.checked)}
                      className="mt-1"
                    />
                    <span className="flex-1">
                      <span className="text-muted-foreground">{i.ordem}.</span> {i.descricao}
                    </span>
                    <span className="tabular-nums text-muted-foreground">{moeda(i.valor)}</span>
                  </label>
                ))}
              </div>
              {tirados.size > 0 && !todosTirados && (
                <p className="text-xs">
                  Saem {tirados.size} item(ns), cerca de {moeda(valorTirado)} antes de frete e desconto.
                </p>
              )}
              {todosTirados && (
                <p className="text-xs text-destructive">Para recusar todos os itens, use Recusar.</p>
              )}
            </>
          )}
        </div>
      )}

      <div className="flex flex-col gap-1.5">
        <Label htmlFor="anexo">Documento assinado (opcional)</Label>
        <Input id="anexo" name="anexo" type="file" accept=".pdf,image/*" />
        <span className="text-xs text-muted-foreground">PDF assinado no Gov.br ou foto, até 10 MB.</span>
      </div>

      {estado?.erro && <p className="text-sm text-destructive">{estado.erro}</p>}

      <div className="flex flex-wrap gap-2">
        <Button type="submit" name="decisao" value="aprovada" disabled={pendente || todosTirados}>
          <Check className="h-4 w-4" />{" "}
          {pendente ? "Enviando..." : tirados.size > 0 ? `Aprovar sem ${tirados.size} item(ns)` : "Aprovar"}
        </Button>
        <Button type="submit" name="decisao" value="devolvida" variant="outline" disabled={pendente}>
          <CornerUpLeft className="h-4 w-4" /> Devolver para cotação
        </Button>
        <Button type="submit" name="decisao" value="recusada" variant="destructive" disabled={pendente}>
          <X className="h-4 w-4" /> Recusar
        </Button>
      </div>
    </form>
  );
}
