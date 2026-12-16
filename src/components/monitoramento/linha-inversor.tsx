"use client";

import { useState } from "react";
import Link from "next/link";
import { ChevronRight } from "lucide-react";
import { cn } from "@/lib/utils";
import { faixaTensao } from "@/lib/monitoramento-analise";
import type { EntradaNoPainel, InversorNoPainel } from "@/lib/monitoramento-painel";
import { ValorGrandeza } from "@/components/monitoramento/grafico-grandeza";
import { COR_BORDA, COR_TEXTO, Ponto, ROTULO_STATUS } from "@/components/monitoramento/status-visual";

// Uma linha por inversor no cartão da usina. Os 4 parâmetros principais ficam
// à vista (tensão CA por fase, potência, energia do dia); corrente por fase,
// MPPT/strings e o "% do normal" abrem na seta; potência reativa, isolamento e
// temperatura ficam um nível abaixo, em "Mais informações". Todo valor abre o
// gráfico (temporal ou boxplot) ao clicar.

function fmt(n: number) {
  return n.toLocaleString("pt-BR", { maximumFractionDigits: Math.abs(n) >= 100 ? 0 : 1 });
}

function fmtTensao(v: number) {
  return v.toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 1 });
}

function Vazio() {
  return <span className="text-muted-foreground">--</span>;
}

export function LinhaInversor({ inv }: { inv: InversorNoPainel }) {
  const [aberto, setAberto] = useState(false);
  const offline = inv.status === "offline";
  const titulo = [inv.nome, inv.modelo].filter(Boolean).join(" · ");
  const zeradas = inv.entradas.filter((e) => e.ativa && !e.ignorada && e.corrente === 0).length;
  const alertaZero = inv.ocorrencias.some((o) => o.chave.startsWith("entrada_zero"));

  const valor = (grandeza: string, rotulo: string, numero: number | null, formatar = fmt, className?: string) =>
    numero === null ? (
      <Vazio />
    ) : (
      <ValorGrandeza inversorId={inv.id} inversor={inv.rotulo} grandeza={grandeza} rotulo={rotulo} className={className}>
        {formatar(numero)}
      </ValorGrandeza>
    );

  return (
    <>
      <tr className={cn("border-b border-l-4 last:border-b-0", COR_BORDA[inv.status], aberto && "border-b-0")}>
        <td className="px-2 py-2">
          <div className="flex items-center gap-1">
            <button
              type="button"
              onClick={() => setAberto((v) => !v)}
              aria-expanded={aberto}
              aria-label={`${aberto ? "Fechar" : "Ver"} detalhes do ${inv.rotulo}`}
              className="rounded p-0.5 text-muted-foreground hover:bg-muted hover:text-foreground"
            >
              <ChevronRight className={cn("size-4 transition-transform", aberto && "rotate-90")} />
            </button>
            <Link
              href={`/monitoramento/${inv.plantaId}`}
              title={titulo}
              className={cn(
                "font-mono text-xs tracking-wide hover:underline",
                inv.status === "falha" ? "text-destructive" : "text-muted-foreground"
              )}
            >
              {inv.rotulo}
            </Link>
          </div>
        </td>
        <td className="px-3 py-2">
          <span className={cn("flex items-center gap-1.5", inv.status !== "normal" && COR_TEXTO[inv.status])}>
            <Ponto cor={inv.status} />
            {ROTULO_STATUS[inv.status]}
          </span>
        </td>
        <CelulaTensao inv={inv} fase="A" volts={inv.tensaoFaseA} offline={offline} />
        <CelulaTensao inv={inv} fase="B" volts={inv.tensaoFaseB} offline={offline} />
        <CelulaTensao inv={inv} fase="C" volts={inv.tensaoFaseC} offline={offline} />
        <td
          className={cn(
            "px-3 py-2 text-right tabular-nums",
            inv.potenciaKw === 0 && inv.status === "falha" && "font-semibold text-destructive"
          )}
        >
          {valor("potencia", "Potência ativa", inv.potenciaKw)}
        </td>
        <td className="px-3 py-2 text-right tabular-nums">
          {valor("energia", "Energia do dia", inv.energiaHojeKwh)}
        </td>
        <td className="px-3 py-2 text-right tabular-nums">
          {inv.entradas.length === 0 ? (
            <Vazio />
          ) : (
            <span
              className={cn(zeradas > 0 && "font-semibold", zeradas > 0 && (alertaZero ? "text-destructive" : COR_TEXTO.atencao))}
              title={
                zeradas > 0 && !alertaZero
                  ? "0 A na última leitura: vira alerta crítico se repetir na próxima coleta"
                  : "Entradas CC (MPPT/strings) gerando / em uso"
              }
            >
              {zeradas > 0 ? `${zeradas} em 0 A` : `${inv.entradas.filter((e) => (e.corrente ?? 0) > 0.5).length}/${inv.entradas.filter((e) => e.ativa && !e.ignorada).length}`}
            </span>
          )}
        </td>
      </tr>
      {aberto && (
        <tr className={cn("border-b border-l-4 last:border-b-0", COR_BORDA[inv.status])}>
          <td colSpan={8} className="bg-muted/30 px-4 pb-4 pt-1">
            <Detalhes inv={inv} valor={valor} />
          </td>
        </tr>
      )}
    </>
  );
}

function Detalhes({
  inv,
  valor,
}: {
  inv: InversorNoPainel;
  valor: (grandeza: string, rotulo: string, numero: number | null, formatar?: (n: number) => string, className?: string) => React.ReactNode;
}) {
  const fases = (["A", "B", "C"] as const).filter(
    (f) => inv[`tensaoFase${f}`] !== null || inv[`correnteFase${f}`] !== null
  );
  const mppts = inv.entradas.filter((e) => e.tipo === "mppt");
  const strings = inv.entradas.filter((e) => e.tipo === "string");

  return (
    <div className="flex flex-col gap-4 text-sm">
      <p className="text-xs text-muted-foreground">
        {[inv.nome, inv.modelo].filter(Boolean).join(" · ")}. Clique em qualquer valor para ver o gráfico.
      </p>

      <div className="grid gap-4 md:grid-cols-2">
        <section>
          <h3 className="mb-1 text-xs font-medium uppercase tracking-wide text-muted-foreground">
            Desempenho no horário
          </h3>
          {inv.potenciaKw === null ? (
            <p className="text-muted-foreground">Sem leitura de potência.</p>
          ) : inv.percentualDoNormal === null ? (
            <p className="text-muted-foreground">
              Ainda sem base para comparar ({inv.diasBasePotencia} dia{inv.diasBasePotencia === 1 ? "" : "s"} com
              leitura neste horário).
            </p>
          ) : (
            <dl className="grid grid-cols-[auto_1fr] gap-x-3 gap-y-0.5 tabular-nums">
              <dt className="text-muted-foreground">Potência agora</dt>
              <dd>
                {fmt(inv.potenciaKw)} kW ·{" "}
                <strong
                  className={cn(
                    inv.limiteInferiorPotenciaKw !== null && inv.potenciaKw < inv.limiteInferiorPotenciaKw && COR_TEXTO.atencao
                  )}
                >
                  {inv.percentualDoNormal}% do normal do horário
                </strong>
              </dd>
              <dt className="text-muted-foreground">Mediana do horário</dt>
              <dd>{inv.medianaPotenciaKw === null ? "—" : `${fmt(inv.medianaPotenciaKw)} kW`}</dd>
              <dt className="text-muted-foreground">Limite inferior</dt>
              <dd>{inv.limiteInferiorPotenciaKw === null ? "—" : `${fmt(inv.limiteInferiorPotenciaKw)} kW`}</dd>
              <dt className="text-muted-foreground">Dias na base</dt>
              <dd>{inv.diasBasePotencia}</dd>
            </dl>
          )}
        </section>

        {fases.length > 0 && (
          <section>
            <h3 className="mb-1 text-xs font-medium uppercase tracking-wide text-muted-foreground">Saída CA</h3>
            <table className="w-full max-w-xs tabular-nums">
              <thead>
                <tr className="text-left text-xs text-muted-foreground">
                  <th className="py-0.5 pr-3 font-normal">Fase</th>
                  <th className="py-0.5 pr-3 text-right font-normal">Tensão (V)</th>
                  <th className="py-0.5 text-right font-normal">Corrente (A)</th>
                </tr>
              </thead>
              <tbody>
                {fases.map((f) => (
                  <tr key={f}>
                    <td className="py-0.5 pr-3">{f}</td>
                    <td className="py-0.5 pr-3 text-right">{valor(`tensao${f}`, `Tensão CA fase ${f}`, inv[`tensaoFase${f}`], fmtTensao)}</td>
                    <td className="py-0.5 text-right">{valor(`corrente${f}`, `Corrente CA fase ${f}`, inv[`correnteFase${f}`])}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </section>
        )}
      </div>

      {inv.entradas.length > 0 && (
        <section>
          <h3 className="mb-1 text-xs font-medium uppercase tracking-wide text-muted-foreground">
            Entradas CC (MPPT e strings)
          </h3>
          <div className="grid gap-4 md:grid-cols-2">
            {mppts.length > 0 && <TabelaEntradas titulo="MPPT" itens={mppts} valor={valor} />}
            {strings.length > 0 && <TabelaEntradas titulo="String" itens={strings} valor={valor} />}
          </div>
        </section>
      )}

      <details className="group">
        <summary className="cursor-pointer text-xs font-medium uppercase tracking-wide text-muted-foreground">
          Mais informações
        </summary>
        <dl className="mt-2 grid max-w-md grid-cols-[auto_1fr] gap-x-3 gap-y-0.5 tabular-nums">
          <dt className="text-muted-foreground">Potência reativa</dt>
          <dd>{valor("reativa", "Potência reativa", inv.potenciaReativaKvar)} {inv.potenciaReativaKvar !== null && "kvar"}</dd>
          <dt className="text-muted-foreground">Resistência de isolamento</dt>
          <dd>{valor("isolamento", "Resistência de isolamento", inv.isolamentoKohm)} {inv.isolamentoKohm !== null && "kΩ"}</dd>
          <dt className="text-muted-foreground">Temperatura interna</dt>
          <dd>{valor("temperatura", "Temperatura interna", inv.temperaturaInternaC)} {inv.temperaturaInternaC !== null && "°C"}</dd>
        </dl>
        <p className="mt-1 text-xs text-muted-foreground">
          &quot;--&quot; = o modelo não informa a grandeza ao iSolarCloud.
        </p>
      </details>
    </div>
  );
}

function TabelaEntradas({
  titulo,
  itens,
  valor,
}: {
  titulo: string;
  itens: EntradaNoPainel[];
  valor: (grandeza: string, rotulo: string, numero: number | null, formatar?: (n: number) => string, className?: string) => React.ReactNode;
}) {
  const prefixo = titulo === "MPPT" ? "mppt" : "string";
  return (
    <table className="h-fit w-full self-start tabular-nums">
      <thead>
        <tr className="text-left text-xs text-muted-foreground">
          <th className="py-0.5 pr-3 font-normal">{titulo}</th>
          <th className="py-0.5 pr-3 text-right font-normal">Tensão (V)</th>
          <th className="py-0.5 pr-3 text-right font-normal">Corrente (A)</th>
          <th className="py-0.5 font-normal" />
        </tr>
      </thead>
      <tbody>
        {itens.map((e) => {
          const zerada = e.ativa && !e.ignorada && e.corrente === 0;
          return (
            <tr key={e.entrada} className={cn(e.ignorada && "text-muted-foreground")}>
              <td className="py-0.5 pr-3">{e.numero}</td>
              <td className="py-0.5 pr-3 text-right">
                {valor(`${prefixo}V:${e.numero}`, `Tensão CC ${titulo} ${e.numero}`, e.tensao)}
              </td>
              <td className={cn("py-0.5 pr-3 text-right", zerada && "font-semibold text-destructive")}>
                {valor(`${prefixo}I:${e.numero}`, `Corrente ${titulo} ${e.numero}`, e.corrente)}
              </td>
              <td className="py-0.5 text-xs">
                {e.ignorada ? "em desuso" : zerada ? <span className="text-destructive">0 A com sol</span> : !e.ativa ? "sem uso visto" : ""}
              </td>
            </tr>
          );
        })}
      </tbody>
    </table>
  );
}

/**
 * Tensão com a cor da faixa do PRODIST. Fase que o modelo não tem
 * (monofásico) fica com "—"; inversor offline, com "--".
 */
function CelulaTensao({
  inv,
  fase,
  volts,
  offline,
}: {
  inv: InversorNoPainel;
  fase: "A" | "B" | "C";
  volts: number | null;
  offline: boolean;
}) {
  const faixa = faixaTensao(volts);
  return (
    <td
      className={cn(
        "px-3 py-2 text-right tabular-nums",
        faixa === "precaria" && "font-semibold text-amber-600 dark:text-amber-400",
        faixa === "critica" && "font-semibold text-destructive"
      )}
      title={faixa === "precaria" ? "Faixa precária (PRODIST)" : faixa === "critica" ? "Faixa crítica (PRODIST)" : undefined}
    >
      {volts === null ? (
        offline ? <Vazio /> : <span className="text-muted-foreground">—</span>
      ) : (
        <ValorGrandeza inversorId={inv.id} inversor={inv.rotulo} grandeza={`tensao${fase}`} rotulo={`Tensão CA fase ${fase}`}>
          {fmtTensao(volts)}
        </ValorGrandeza>
      )}
    </td>
  );
}
