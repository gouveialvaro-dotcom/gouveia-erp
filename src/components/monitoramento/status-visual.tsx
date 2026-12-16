import { cn } from "@/lib/utils";
import type { Ocorrencia } from "@/lib/monitoramento-analise";

// Cores de status do painel de usinas. A cor nunca é o único sinal: todo
// status tem texto ao lado.

export type Cor = "normal" | "atencao" | "falha" | "offline";

export const COR_TEXTO: Record<Cor, string> = {
  normal: "text-emerald-700 dark:text-emerald-400",
  atencao: "text-amber-600 dark:text-amber-400",
  falha: "text-destructive",
  offline: "text-muted-foreground",
};

export const COR_PONTO: Record<Cor, string> = {
  normal: "bg-emerald-600",
  atencao: "bg-amber-500",
  falha: "bg-destructive",
  offline: "bg-muted-foreground",
};

export const COR_PILULA: Record<Cor, string> = {
  normal: "bg-emerald-50 text-emerald-700 dark:bg-emerald-950 dark:text-emerald-400",
  atencao: "bg-amber-50 text-amber-700 dark:bg-amber-950 dark:text-amber-400",
  falha: "bg-red-50 text-destructive dark:bg-red-950",
  offline: "bg-muted text-muted-foreground",
};

/** Faixa colorida à esquerda do cartão e da linha do inversor. */
export const COR_BORDA: Record<Cor, string> = {
  normal: "border-l-emerald-600",
  atencao: "border-l-amber-500",
  falha: "border-l-destructive",
  offline: "border-l-muted-foreground/60",
};

export const ROTULO_STATUS: Record<Cor, string> = {
  normal: "Normal",
  atencao: "Atenção",
  falha: "Falha",
  offline: "Offline",
};

export const COR_OCORRENCIA: Record<Ocorrencia["gravidade"], Cor> = {
  critico: "falha",
  falha: "falha",
  alerta: "atencao",
  offline: "offline",
};

export function Ponto({ cor }: { cor: Cor }) {
  return <span aria-hidden className={cn("inline-block size-2 shrink-0 rounded-full", COR_PONTO[cor])} />;
}
