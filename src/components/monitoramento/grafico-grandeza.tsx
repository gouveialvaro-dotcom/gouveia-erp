"use client";

import { useEffect, useState } from "react";
import {
  CartesianGrid,
  Line,
  LineChart,
  ReferenceLine,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";
import { BoxSelect, LineChart as IconeLinha } from "lucide-react";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import type { HorarioBoxplot, RespostaGrafico } from "@/app/api/monitoramento/inversores/[id]/grafico/route";

// Gráficos sob demanda de uma grandeza do inversor. Nada é buscado até o
// usuário clicar no valor e escolher o tipo — o painel continua leve.

const PERIODOS = [
  { dias: 1, rotulo: "Hoje" },
  { dias: 7, rotulo: "7 dias" },
  { dias: 15, rotulo: "15 dias" },
  { dias: 30, rotulo: "30 dias" },
  { dias: 40, rotulo: "40 dias" },
];

/** Série única: azul da paleta de referência, um passo mais claro no escuro. */
const COR_SERIE = "stroke-[#257de0] dark:stroke-[#338ced]";
const COR_SERIE_FILL = "fill-[#257de0]/25 dark:fill-[#338ced]/30";

function fmt(v: number) {
  return v.toLocaleString("pt-BR", { maximumFractionDigits: Math.abs(v) >= 100 ? 0 : Math.abs(v) >= 10 ? 1 : 2 });
}

function horario(slot: number) {
  const m = slot * 15;
  return `${String(Math.floor(m / 60)).padStart(2, "0")}:${String(m % 60).padStart(2, "0")}`;
}

export function ValorGrandeza({
  inversorId,
  inversor,
  grandeza,
  rotulo,
  className,
  children,
}: {
  inversorId: string;
  /** "INV-01", para o título. */
  inversor: string;
  /** Id da grandeza (ver monitoramento-quartis.ts). */
  grandeza: string;
  rotulo: string;
  className?: string;
  children: React.ReactNode;
}) {
  const [aberto, setAberto] = useState(false);
  const [modo, setModo] = useState<"temporal" | "boxplot" | null>(null);
  const [dias, setDias] = useState(1);
  const [dados, setDados] = useState<RespostaGrafico | null>(null);
  const [erro, setErro] = useState<string | null>(null);
  const [carregando, setCarregando] = useState(false);

  useEffect(() => {
    if (!aberto || !modo) return;
    let cancelado = false;
    const parametros = new URLSearchParams({ g: grandeza, tipo: modo, dias: String(dias) });
    const iniciar = setTimeout(() => {
      setCarregando(true);
      setErro(null);
    }, 0);
    fetch(`/api/monitoramento/inversores/${inversorId}/grafico?${parametros}`, { cache: "no-store" })
      .then(async (r) => {
        if (!r.ok) throw new Error((await r.json().catch(() => null))?.erro ?? "Falha ao carregar.");
        return r.json();
      })
      .then((d: RespostaGrafico) => {
        if (!cancelado) setDados(d);
      })
      .catch((e: Error) => {
        if (!cancelado) setErro(e.message);
      })
      .finally(() => {
        if (!cancelado) setCarregando(false);
      });
    return () => {
      cancelado = true;
      clearTimeout(iniciar);
    };
  }, [aberto, modo, dias, grandeza, inversorId]);

  function aoMudarAbertura(valor: boolean) {
    setAberto(valor);
    if (!valor) {
      setModo(null);
      setDados(null);
      setDias(1);
    }
  }

  return (
    <>
      <button
        type="button"
        onClick={() => setAberto(true)}
        title={`Ver gráfico de ${rotulo.toLowerCase()}`}
        className={cn(
          "cursor-pointer rounded px-1 tabular-nums underline decoration-dotted decoration-muted-foreground/50 underline-offset-4 hover:bg-muted hover:decoration-foreground",
          className
        )}
      >
        {children}
      </button>
      <Dialog open={aberto} onOpenChange={aoMudarAbertura}>
        <DialogContent className="sm:max-w-3xl">
          <DialogHeader>
            <DialogTitle>
              {rotulo} · {inversor}
            </DialogTitle>
            <DialogDescription>
              {modo === null
                ? "Qual gráfico você quer ver?"
                : modo === "temporal"
                  ? "Valores de 15 em 15 minutos no período escolhido."
                  : "Distribuição de cada horário nos dias da base do quartil, com o valor de hoje por cima."}
            </DialogDescription>
          </DialogHeader>

          {modo === null ? (
            <div className="grid gap-3 sm:grid-cols-2">
              <button
                type="button"
                onClick={() => setModo("temporal")}
                className="flex flex-col items-start gap-1 rounded-lg border p-4 text-left hover:bg-muted"
              >
                <IconeLinha className="size-5 text-muted-foreground" />
                <span className="font-medium">Gráfico temporal</span>
                <span className="text-xs text-muted-foreground">
                  A linha do valor ao longo do tempo. Período de hoje até 40 dias.
                </span>
              </button>
              <button
                type="button"
                onClick={() => setModo("boxplot")}
                className="flex flex-col items-start gap-1 rounded-lg border p-4 text-left hover:bg-muted"
              >
                <BoxSelect className="size-5 text-muted-foreground" />
                <span className="font-medium">Boxplot por horário</span>
                <span className="text-xs text-muted-foreground">
                  Q1, mediana, Q3 e os limites do alerta em cada quarto de hora.
                </span>
              </button>
            </div>
          ) : (
            <div className="flex flex-col gap-3">
              <div className="flex flex-wrap items-center gap-2">
                <Button type="button" variant="ghost" size="sm" onClick={() => { setModo(null); setDados(null); }}>
                  ← Trocar gráfico
                </Button>
                {modo === "temporal" && (
                  <div className="ml-auto flex flex-wrap gap-1" role="group" aria-label="Período">
                    {PERIODOS.map((p) => (
                      <Button
                        key={p.dias}
                        type="button"
                        size="sm"
                        variant={dias === p.dias ? "default" : "outline"}
                        aria-pressed={dias === p.dias}
                        onClick={() => setDias(p.dias)}
                      >
                        {p.rotulo}
                      </Button>
                    ))}
                  </div>
                )}
              </div>

              {erro ? (
                <p className="py-10 text-center text-destructive">{erro}</p>
              ) : carregando || !dados || dados.tipo !== modo ? (
                <p className="py-10 text-center text-muted-foreground">Carregando…</p>
              ) : dados.tipo === "temporal" ? (
                <GraficoTemporal dados={dados} grandeza={grandeza} />
              ) : (
                <GraficoBoxplot dados={dados} />
              )}
            </div>
          )}
        </DialogContent>
      </Dialog>
    </>
  );
}

// --- Temporal ------------------------------------------------------------------

function GraficoTemporal({
  dados,
  grandeza,
}: {
  dados: Extract<RespostaGrafico, { tipo: "temporal" }>;
  grandeza: string;
}) {
  if (!dados.pontos.length) {
    return <p className="py-10 text-center text-muted-foreground">Sem leitura no período.</p>;
  }
  const variosDias = dados.dias > 1;
  // Uma quebra (valor nulo) entre um dia e outro: ligar 18:45 às 06:00 do dia
  // seguinte desenharia uma rampa que não aconteceu.
  const serie: { rotulo: string; valor: number | null }[] = [];
  let diaAnterior: string | null = null;
  for (const p of dados.pontos) {
    if (diaAnterior && p.dataRef !== diaAnterior) serie.push({ rotulo: "", valor: null });
    diaAnterior = p.dataRef;
    const dia = `${p.dataRef.slice(8, 10)}/${p.dataRef.slice(5, 7)}`;
    serie.push({ rotulo: variosDias ? `${dia} ${horario(p.slot)}` : horario(p.slot), valor: p.valor });
  }
  const ehTensaoCa = /^tensao[ABC]$/.test(grandeza);

  return (
    <div className="h-72 w-full [--cor-serie-monitoramento:#257de0] dark:[--cor-serie-monitoramento:#338ced]">
      <ResponsiveContainer width="100%" height="100%">
        <LineChart data={serie} margin={{ top: 8, right: 16, bottom: 4, left: 0 }}>
          <CartesianGrid vertical={false} stroke="var(--border)" />
          <XAxis
            dataKey="rotulo"
            tick={{ fill: "var(--muted-foreground)", fontSize: 11 }}
            tickLine={false}
            axisLine={{ stroke: "var(--border)" }}
            minTickGap={40}
          />
          <YAxis
            width={56}
            tick={{ fill: "var(--muted-foreground)", fontSize: 11 }}
            tickLine={false}
            axisLine={false}
            tickFormatter={(v: number) => fmt(v)}
            domain={ehTensaoCa ? [180, 250] : ["auto", "auto"]}
            label={{ value: dados.unidade, angle: -90, position: "insideLeft", fill: "var(--muted-foreground)", fontSize: 11 }}
          />
          {ehTensaoCa && (
            <>
              <ReferenceLine y={202} stroke="var(--muted-foreground)" strokeDasharray="4 4" label={{ value: "202 V", fill: "var(--muted-foreground)", fontSize: 10, position: "insideBottomRight" }} />
              <ReferenceLine y={231} stroke="var(--muted-foreground)" strokeDasharray="4 4" label={{ value: "231 V", fill: "var(--muted-foreground)", fontSize: 10, position: "insideTopRight" }} />
            </>
          )}
          <Tooltip
            cursor={{ stroke: "var(--muted-foreground)", strokeWidth: 1 }}
            content={({ active, payload }) => {
              const item = payload?.[0]?.payload as { rotulo: string; valor: number | null } | undefined;
              if (!active || !item || item.valor === null) return null;
              return (
                <div className="rounded-md border bg-popover px-3 py-2 text-xs shadow-md">
                  <p className="text-muted-foreground">{item.rotulo}</p>
                  <p className="font-medium tabular-nums">
                    {fmt(item.valor)} {dados.unidade}
                  </p>
                </div>
              );
            }}
          />
          <Line
            type="linear"
            dataKey="valor"
            stroke="var(--cor-serie-monitoramento)"
            strokeWidth={2}
            dot={false}
            activeDot={{ r: 4 }}
            connectNulls={false}
            isAnimationActive={false}
          />
        </LineChart>
      </ResponsiveContainer>
    </div>
  );
}

// --- Boxplot ----------------------------------------------------------------------

/**
 * Boxplot desenhado à mão em SVG: o recharts não tem a marca, e montar caixa e
 * bigodes com barras empilhadas esconde a conta que o usuário quer conferir.
 * Bigodes vão até os LIMITES do alerta (Q1 − 1,5·IQR e Q3 + 1,5·IQR), não até
 * o mínimo e o máximo: é a régua que o alerta usa.
 */
function GraficoBoxplot({ dados }: { dados: Extract<RespostaGrafico, { tipo: "boxplot" }> }) {
  const [foco, setFoco] = useState<HorarioBoxplot | null>(null);
  const horarios = dados.horarios;
  if (!horarios.length) {
    return <p className="py-10 text-center text-muted-foreground">Ainda não há histórico para esta grandeza.</p>;
  }

  const L = 760;
  const A = 280;
  const m = { topo: 12, dir: 12, base: 28, esq: 56 };
  const largura = L - m.esq - m.dir;
  const altura = A - m.topo - m.base;

  const valores = horarios.flatMap((h) =>
    [h.hoje, h.quartis?.limiteInferior, h.quartis?.limiteSuperior, h.quartis?.minimo, h.quartis?.maximo].filter(
      (v): v is number => typeof v === "number"
    )
  );
  const max = Math.max(...valores, 0) * 1.05 || 1;
  const min = Math.min(0, ...valores);
  const y = (v: number) => m.topo + altura - ((v - min) / (max - min)) * altura;
  const passo = largura / horarios.length;
  const x = (i: number) => m.esq + passo * i + passo / 2;
  const caixa = Math.max(3, Math.min(14, passo * 0.6));
  const ticksY = Array.from({ length: 5 }, (_, i) => min + ((max - min) * i) / 4);

  const fora = (h: HorarioBoxplot) => {
    if (h.hoje === null || !h.quartis || h.quartis.n < dados.minDias) return false;
    if (dados.alerta === null) return false;
    if (h.hoje < h.quartis.limiteInferior) return true;
    return dados.alerta === "fora" && h.hoje > h.quartis.limiteSuperior;
  };

  return (
    <div className="flex flex-col gap-2">
      <div className="relative">
        <svg viewBox={`0 0 ${L} ${A}`} className="w-full" role="img" aria-label={`Boxplot de ${dados.rotulo} por horário`}>
          {ticksY.map((t) => (
            <g key={t}>
              <line x1={m.esq} x2={L - m.dir} y1={y(t)} y2={y(t)} className="stroke-border" strokeWidth={1} />
              <text x={m.esq - 6} y={y(t) + 4} textAnchor="end" className="fill-muted-foreground text-[11px]">
                {fmt(t)}
              </text>
            </g>
          ))}
          {/* Faixa do dia em que o quartil é checado. */}
          {(() => {
            const i0 = horarios.findIndex((h) => h.slot >= dados.slotInicioQuartil);
            const i1 = horarios.findLastIndex((h) => h.slot <= dados.slotFimQuartil);
            if (i0 < 0 || i1 < i0) return null;
            return (
              <rect
                x={x(i0) - passo / 2}
                width={passo * (i1 - i0 + 1)}
                y={m.topo}
                height={altura}
                className="fill-muted/60"
              />
            );
          })()}
          {horarios.map((h, i) => {
            const q = h.quartis;
            const valido = q && q.n >= dados.minDias;
            return (
              <g key={h.slot} opacity={valido ? 1 : 0.35}>
                {q && (
                  <>
                    <line x1={x(i)} x2={x(i)} y1={y(q.limiteSuperior)} y2={y(q.q3)} className="stroke-muted-foreground" strokeWidth={1} />
                    <line x1={x(i)} x2={x(i)} y1={y(q.q1)} y2={y(q.limiteInferior)} className="stroke-muted-foreground" strokeWidth={1} />
                    <line x1={x(i) - caixa / 3} x2={x(i) + caixa / 3} y1={y(q.limiteSuperior)} y2={y(q.limiteSuperior)} className="stroke-muted-foreground" strokeWidth={1} />
                    <line x1={x(i) - caixa / 3} x2={x(i) + caixa / 3} y1={y(q.limiteInferior)} y2={y(q.limiteInferior)} className="stroke-muted-foreground" strokeWidth={1} />
                    <rect
                      x={x(i) - caixa / 2}
                      width={caixa}
                      y={y(q.q3)}
                      height={Math.max(1, y(q.q1) - y(q.q3))}
                      rx={2}
                      className={cn(COR_SERIE_FILL, COR_SERIE)}
                      strokeWidth={1}
                    />
                    <line x1={x(i) - caixa / 2} x2={x(i) + caixa / 2} y1={y(q.mediana)} y2={y(q.mediana)} className={COR_SERIE} strokeWidth={2} />
                  </>
                )}
                {h.hoje !== null && (
                  <circle
                    cx={x(i)}
                    cy={y(h.hoje)}
                    r={4}
                    className={cn(
                      "stroke-background",
                      fora(h) ? "fill-destructive" : "fill-foreground"
                    )}
                    strokeWidth={2}
                  />
                )}
                {/* Alvo de hover maior que a marca. */}
                <rect
                  x={x(i) - passo / 2}
                  width={passo}
                  y={m.topo}
                  height={altura}
                  fill="transparent"
                  onMouseEnter={() => setFoco(h)}
                  onMouseLeave={() => setFoco(null)}
                />
              </g>
            );
          })}
          {horarios.map((h, i) =>
            h.slot % 8 === 0 ? (
              <text key={h.slot} x={x(i)} y={A - 8} textAnchor="middle" className="fill-muted-foreground text-[11px]">
                {h.horario}
              </text>
            ) : null
          )}
          <text x={12} y={m.topo + altura / 2} transform={`rotate(-90 12 ${m.topo + altura / 2})`} textAnchor="middle" className="fill-muted-foreground text-[11px]">
            {dados.unidade}
          </text>
        </svg>
        {foco && (
          <div className="pointer-events-none absolute top-2 right-2 rounded-md border bg-popover px-3 py-2 text-xs shadow-md">
            <p className="font-medium">{foco.horario}</p>
            {foco.quartis ? (
              <dl className="grid grid-cols-[auto_auto] gap-x-3 tabular-nums">
                <dt className="text-muted-foreground">Limite sup.</dt><dd>{fmt(foco.quartis.limiteSuperior)}</dd>
                <dt className="text-muted-foreground">Q3</dt><dd>{fmt(foco.quartis.q3)}</dd>
                <dt className="text-muted-foreground">Mediana</dt><dd>{fmt(foco.quartis.mediana)}</dd>
                <dt className="text-muted-foreground">Q1</dt><dd>{fmt(foco.quartis.q1)}</dd>
                <dt className="text-muted-foreground">Limite inf.</dt><dd>{fmt(foco.quartis.limiteInferior)}</dd>
                <dt className="text-muted-foreground">Dias na base</dt><dd>{foco.quartis.n}</dd>
              </dl>
            ) : (
              <p className="text-muted-foreground">Sem base histórica</p>
            )}
            <p className={cn("mt-1 font-medium tabular-nums", fora(foco) && "text-destructive")}>
              Hoje: {foco.hoje === null ? "—" : `${fmt(foco.hoje)} ${dados.unidade}`}
              {fora(foco) && " · fora do limite"}
            </p>
          </div>
        )}
      </div>

      <ul className="flex flex-wrap gap-x-4 gap-y-1 text-xs text-muted-foreground">
        <li className="flex items-center gap-1.5">
          <span aria-hidden className={cn("inline-block h-3 w-2.5 rounded-sm border", "border-[#257de0] bg-[#257de0]/25 dark:border-[#338ced]")} />
          Q1 a Q3 (traço: mediana)
        </li>
        <li>Bigodes: limites do alerta (±{String(dados.fatorIqr).replace(".", ",")} × IQR)</li>
        <li className="flex items-center gap-1.5">
          <span aria-hidden className="inline-block size-2.5 rounded-full bg-foreground" /> Hoje
        </li>
        <li className="flex items-center gap-1.5">
          <span aria-hidden className="inline-block size-2.5 rounded-full bg-destructive" /> Hoje, fora do limite
        </li>
        <li>Fundo cinza: horário em que o quartil é checado. Apagado: menos de {dados.minDias} dias na base.</li>
      </ul>
      <p className="text-xs text-muted-foreground">
        Base: últimos {dados.diasBase} dias, mesmo horário
        {dados.alerta === null ? ". Esta grandeza é só para consulta: não abre alerta por quartil." : "."}
      </p>

      <details className="text-xs">
        <summary className="cursor-pointer text-muted-foreground">Ver em tabela</summary>
        <div className="mt-2 max-h-56 overflow-y-auto">
          <table className="w-full tabular-nums">
            <thead className="sticky top-0 bg-popover text-left text-muted-foreground">
              <tr>
                <th className="py-1 pr-2">Horário</th>
                <th className="py-1 pr-2 text-right">Lim. inf.</th>
                <th className="py-1 pr-2 text-right">Q1</th>
                <th className="py-1 pr-2 text-right">Mediana</th>
                <th className="py-1 pr-2 text-right">Q3</th>
                <th className="py-1 pr-2 text-right">Lim. sup.</th>
                <th className="py-1 pr-2 text-right">Dias</th>
                <th className="py-1 text-right">Hoje</th>
              </tr>
            </thead>
            <tbody>
              {horarios.map((h) => (
                <tr key={h.slot} className="border-t">
                  <td className="py-1 pr-2">{h.horario}</td>
                  <td className="py-1 pr-2 text-right">{h.quartis ? fmt(h.quartis.limiteInferior) : "—"}</td>
                  <td className="py-1 pr-2 text-right">{h.quartis ? fmt(h.quartis.q1) : "—"}</td>
                  <td className="py-1 pr-2 text-right">{h.quartis ? fmt(h.quartis.mediana) : "—"}</td>
                  <td className="py-1 pr-2 text-right">{h.quartis ? fmt(h.quartis.q3) : "—"}</td>
                  <td className="py-1 pr-2 text-right">{h.quartis ? fmt(h.quartis.limiteSuperior) : "—"}</td>
                  <td className="py-1 pr-2 text-right">{h.quartis?.n ?? 0}</td>
                  <td className={cn("py-1 text-right", fora(h) && "font-medium text-destructive")}>
                    {h.hoje === null ? "—" : fmt(h.hoje)}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </details>
    </div>
  );
}
