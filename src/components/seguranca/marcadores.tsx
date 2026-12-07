import { cn } from "@/lib/utils";
import { Badge } from "@/components/ui/badge";
import {
  EXPLICACAO_RESPOSTA,
  RESPOSTAS,
  ROTULO_RESPOSTA,
  ROTULO_SITUACAO,
  SIGLA_RESPOSTA,
  type RespostaChecklist,
  type SituacaoChecklist,
} from "@/lib/seguranca";

// Peças visuais do módulo Segurança usadas no ERP e na impressão.

export const COR_RESPOSTA: Record<RespostaChecklist, string> = {
  c: "bg-emerald-600 text-white border-emerald-600",
  nc: "bg-red-600 text-white border-red-600",
  na: "bg-slate-500 text-white border-slate-500",
  ni: "bg-amber-500 text-white border-amber-500",
};

export function SiglaResposta({ resposta, className }: { resposta: RespostaChecklist; className?: string }) {
  return (
    <span
      title={ROTULO_RESPOSTA[resposta]}
      className={cn(
        "inline-flex h-6 min-w-9 items-center justify-center rounded border px-1.5 text-xs font-semibold print:border-black print:bg-transparent print:text-black",
        COR_RESPOSTA[resposta],
        className
      )}
    >
      {SIGLA_RESPOSTA[resposta]}
    </span>
  );
}

const VARIANTE_SITUACAO: Record<SituacaoChecklist, "outline" | "destructive" | "secondary"> = {
  conforme: "outline",
  pendente: "destructive",
  tratada: "secondary",
};

export function BadgeSituacao({ situacao }: { situacao: SituacaoChecklist }) {
  return <Badge variant={VARIANTE_SITUACAO[situacao]}>{ROTULO_SITUACAO[situacao]}</Badge>;
}

/** O que cada sigla quer dizer — pedido explícito do cliente. */
export function LegendaRespostas({ className }: { className?: string }) {
  return (
    <dl className={cn("grid gap-x-4 gap-y-1.5 text-sm sm:grid-cols-2", className)}>
      {RESPOSTAS.map((r) => (
        <div key={r} className="flex items-start gap-2">
          <dt className="shrink-0">
            <SiglaResposta resposta={r} />
          </dt>
          <dd>
            <span className="font-medium">{ROTULO_RESPOSTA[r]}:</span>{" "}
            <span className="text-muted-foreground print:text-black">{EXPLICACAO_RESPOSTA[r]}</span>
          </dd>
        </div>
      ))}
    </dl>
  );
}
