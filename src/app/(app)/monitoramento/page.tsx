import Link from "next/link";
import { acessoModulo } from "@/lib/pagina-auth";
import {
  carregarPainelInversores,
  type InversorNoPainel,
  type StatusUfv,
  type UfvNoPainel,
} from "@/lib/monitoramento-painel";
import {
  faixaTensao,
  TENSAO_ADEQUADA_MAX,
  TENSAO_ADEQUADA_MIN,
  TENSAO_PRECARIA_MAX,
  TENSAO_PRECARIA_MIN,
  type Ocorrencia,
  type StatusInversor,
} from "@/lib/monitoramento-analise";
import { horarioDoSlot } from "@/lib/monitoramento-inversor";
import { dataRefBrasil, minutosDoDiaBrasil } from "@/lib/monitoramento";
import { formatarData, formatarDataHora } from "@/lib/format";
import { cn } from "@/lib/utils";

// Painel: um cartão por UFV, com cada inversor numa linha (tensões por fase,
// potência, energia do dia) a partir da coleta de 15 em 15 minutos. Usinas com
// problema primeiro. Os indicadores do topo filtram (?filtro=).

const FILTROS: StatusUfv[] = ["normal", "falha", "offline"];

export default async function PaginaMonitoramento({
  searchParams,
}: {
  searchParams: Promise<{ filtro?: string }>;
}) {
  await acessoModulo("monitoramento");
  const { filtro: filtroCru } = await searchParams;
  const filtro = FILTROS.includes(filtroCru as StatusUfv) ? (filtroCru as StatusUfv) : null;

  const { ufvs, hoje, ultimaColetaEm } = await carregarPainelInversores();

  const normais = ufvs.filter((u) => u.status === "normal");
  const comFalha = ufvs.filter((u) => u.status === "falha");
  const offline = ufvs.filter((u) => u.status === "offline");
  const inversores = ufvs.reduce((s, u) => s + u.inversores.length, 0);
  const kwp = ufvs.reduce((s, u) => s + (u.potenciaInstaladaKwp ?? 0), 0);
  const alarmes = comFalha.reduce((s, u) => s + u.ocorrencias.length, 0);
  const criticos = comFalha.reduce((s, u) => s + u.criticos, 0);
  const offlineMaisAntigo = offline
    .flatMap((u) => u.inversores.map((i) => i.ultimaHoraDispositivo))
    .filter((h): h is string => !!h)
    .sort()[0];

  const visiveis = (filtro ? ufvs.filter((u) => u.status === filtro) : ufvs).sort(ordemDeCriticidade);

  return (
    <div className="flex flex-col gap-5">
      <section className="grid gap-3 sm:grid-cols-2 xl:grid-cols-4">
        <Indicador
          rotulo="Total monitoradas"
          valor={ufvs.length}
          rodape={`${fmtNum(kwp, 0)} kWp · ${inversores} inversores`}
          ativo={filtro === null}
          href="/monitoramento"
        />
        <Indicador
          rotulo="Normais"
          cor="normal"
          valor={normais.length}
          rodape={`${ufvs.length ? Math.round((normais.length / ufvs.length) * 100) : 0}% da frota · sem alarmes`}
          ativo={filtro === "normal"}
          href={filtro === "normal" ? "/monitoramento" : "/monitoramento?filtro=normal"}
        />
        <Indicador
          rotulo="Com falha"
          cor="falha"
          valor={comFalha.length}
          rodape={`${alarmes} alarme${alarmes === 1 ? "" : "s"} ativo${alarmes === 1 ? "" : "s"} · ${criticos} crítico${criticos === 1 ? "" : "s"}`}
          ativo={filtro === "falha"}
          href={filtro === "falha" ? "/monitoramento" : "/monitoramento?filtro=falha"}
        />
        <Indicador
          rotulo="Offline"
          cor="offline"
          valor={offline.length}
          rodape={
            offlineMaisAntigo
              ? `sem comunicação ${duracaoDesde(offlineMaisAntigo)}`
              : "todas comunicando"
          }
          ativo={filtro === "offline"}
          href={filtro === "offline" ? "/monitoramento" : "/monitoramento?filtro=offline"}
        />
      </section>

      <p className="text-xs text-muted-foreground">
        Clique num indicador para filtrar. Usinas ordenadas por criticidade. Tensões CA fase-neutro
        em V: faixa adequada {TENSAO_ADEQUADA_MIN} a {TENSAO_ADEQUADA_MAX} V (sistema 380/220 V);{" "}
        <span className="text-amber-600 dark:text-amber-400">precária</span> de{" "}
        {TENSAO_PRECARIA_MIN} a {TENSAO_ADEQUADA_MIN} ou {TENSAO_ADEQUADA_MAX} a{" "}
        {TENSAO_PRECARIA_MAX} V; <span className="text-destructive">crítica</span> fora disso.
        Coleta a cada 15 min · dia {formatarData(hoje)}
        {ultimaColetaEm ? ` · última coleta ${formatarDataHora(ultimaColetaEm)}` : " · nenhuma coleta hoje ainda"}.
      </p>

      {visiveis.length === 0 ? (
        <p className="rounded-xl border bg-card px-4 py-10 text-center text-sm text-muted-foreground">
          {ufvs.length === 0
            ? "Nenhuma usina em monitoramento. O vínculo com cliente e unidade geradora é feito na aba Cadastro de usinas."
            : "Nenhuma usina neste filtro."}
        </p>
      ) : (
        <section className="grid gap-4 lg:grid-cols-2">
          {visiveis.map((ufv) => (
            <CartaoUfv key={ufv.id} ufv={ufv} />
          ))}
        </section>
      )}
    </div>
  );
}

// --- Ordenação e formatação --------------------------------------------------

const PESO_STATUS: Record<StatusUfv, number> = { falha: 0, offline: 1, normal: 2 };

function ordemDeCriticidade(a: UfvNoPainel, b: UfvNoPainel) {
  if (a.status !== b.status) return PESO_STATUS[a.status] - PESO_STATUS[b.status];
  if (a.criticos !== b.criticos) return b.criticos - a.criticos;
  if (a.ocorrencias.length !== b.ocorrencias.length) return b.ocorrencias.length - a.ocorrencias.length;
  return a.cliente.localeCompare(b.cliente, "pt-BR");
}

function fmtNum(n: number, casas: number) {
  return n.toLocaleString("pt-BR", { maximumFractionDigits: casas, minimumFractionDigits: 0 });
}

/** Potência e energia: inteiro a partir de 100, uma casa abaixo disso. */
function fmtGrandeza(n: number) {
  return fmtNum(n, Math.abs(n) >= 100 ? 0 : 1);
}

function fmtTensao(v: number) {
  return v.toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 1 });
}

/** Relógio de parede de Brasília agora, sem fuso — para comparar com device_time. */
function agoraLocalMs() {
  const agora = new Date();
  return Date.parse(`${dataRefBrasil(agora)}T00:00:00Z`) + minutosDoDiaBrasil(agora) * 60_000;
}

/** "há 3h22", "há 2 dias" ou "desde 09/04/2025". */
function duracaoDesde(horaDispositivo: string) {
  const ms = Date.parse(`${horaDispositivo.replace(" ", "T")}Z`);
  if (Number.isNaN(ms)) return "";
  const minutos = Math.max(0, Math.round((agoraLocalMs() - ms) / 60_000));
  if (minutos < 60) return `há ${minutos} min`;
  if (minutos < 48 * 60) {
    return `há ${Math.floor(minutos / 60)}h${String(minutos % 60).padStart(2, "0")}`;
  }
  if (minutos < 60 * 24 * 30) return `há ${Math.floor(minutos / 1440)} dias`;
  return `desde ${formatarData(horaDispositivo.slice(0, 10))}`;
}

function quandoOcorreu(o: Ocorrencia, hoje: string) {
  if (o.desdeHoraDispositivo) {
    const dia = o.desdeHoraDispositivo.slice(0, 10);
    return dia === hoje
      ? o.desdeHoraDispositivo.slice(11, 16)
      : formatarData(dia);
  }
  return o.desdeSlot === null ? "" : horarioDoSlot(o.desdeSlot);
}

/** Categoria curta do alarme, para o rodapé do quadro "Alarmes". */
function categoria(o: Ocorrencia) {
  if (o.gravidade === "offline") return "comunicação";
  if (/tensão|Fase /i.test(o.texto)) return "qualidade de energia";
  if (o.texto.startsWith("Potência")) return "desempenho";
  return "inversor";
}

// --- Cores ---------------------------------------------------------------------
// A cor nunca é o único sinal: todo status tem texto ao lado.

type Cor = "normal" | "alerta" | "falha" | "offline";

const COR_TEXTO: Record<Cor, string> = {
  normal: "text-emerald-700 dark:text-emerald-400",
  alerta: "text-amber-600 dark:text-amber-400",
  falha: "text-destructive",
  offline: "text-muted-foreground",
};

const COR_PONTO: Record<Cor, string> = {
  normal: "bg-emerald-600",
  alerta: "bg-amber-500",
  falha: "bg-destructive",
  offline: "bg-muted-foreground",
};

const COR_PILULA: Record<Cor, string> = {
  normal: "bg-emerald-50 text-emerald-700 dark:bg-emerald-950 dark:text-emerald-400",
  alerta: "bg-amber-50 text-amber-700 dark:bg-amber-950 dark:text-amber-400",
  falha: "bg-red-50 text-destructive dark:bg-red-950",
  offline: "bg-muted text-muted-foreground",
};

const ROTULO_INVERSOR: Record<StatusInversor, string> = {
  normal: "Normal",
  alerta: "Alerta",
  falha: "Falha",
  offline: "Offline",
};

const ROTULO_UFV: Record<StatusUfv, string> = {
  normal: "Normal",
  falha: "Com falha",
  offline: "Offline",
};

const COR_OCORRENCIA: Record<Ocorrencia["gravidade"], Cor> = {
  critico: "falha",
  falha: "falha",
  alerta: "alerta",
  offline: "offline",
};

function Ponto({ cor }: { cor: Cor }) {
  return <span aria-hidden className={cn("inline-block size-2 shrink-0 rounded-full", COR_PONTO[cor])} />;
}

// --- Componentes -----------------------------------------------------------------

function Indicador({
  rotulo,
  valor,
  rodape,
  cor,
  ativo,
  href,
}: {
  rotulo: string;
  valor: number;
  rodape: string;
  cor?: Cor;
  ativo: boolean;
  href: string;
}) {
  return (
    <Link
      href={href}
      aria-current={ativo ? "true" : undefined}
      className={cn(
        "relative overflow-hidden rounded-xl border bg-card px-5 py-4 transition-colors hover:bg-muted/40",
        ativo && "ring-1 ring-foreground/10"
      )}
    >
      <p className="flex items-center gap-1.5 text-xs font-medium uppercase tracking-wide text-muted-foreground">
        {cor && <Ponto cor={cor} />}
        {rotulo}
      </p>
      <p className={cn("mt-1 text-4xl font-semibold tabular-nums", cor && cor !== "offline" && COR_TEXTO[cor])}>
        {valor}
      </p>
      <p className="mt-1 text-sm text-muted-foreground">{rodape}</p>
      {ativo && <span aria-hidden className="absolute inset-x-4 bottom-0 h-1 rounded-t bg-foreground" />}
    </Link>
  );
}

function CartaoUfv({ ufv }: { ufv: UfvNoPainel }) {
  const corUfv: Cor = ufv.status;
  const hoje = dataRefBrasil();
  const percentual =
    ufv.potenciaKw !== null && ufv.potenciaInstaladaKwp
      ? Math.round((ufv.potenciaKw / ufv.potenciaInstaladaKwp) * 100)
      : null;
  const primeira = ufv.ocorrencias[0];

  return (
    <article className="flex flex-col gap-4 rounded-xl border bg-card p-5">
      <header className="flex items-start justify-between gap-3">
        <div className="min-w-0">
          <h2 className="truncate text-lg font-semibold">{ufv.cliente}</h2>
          <p className="truncate text-sm text-muted-foreground">
            {ufv.nome}
            {ufv.potenciaInstaladaKwp !== null && ` · ${fmtNum(ufv.potenciaInstaladaKwp, 1)} kWp`}
            {` · ${ufv.inversores.length} inversor${ufv.inversores.length === 1 ? "" : "es"}`}
          </p>
        </div>
        <span
          className={cn(
            "flex shrink-0 items-center gap-1.5 rounded-full px-2.5 py-1 text-sm font-medium",
            COR_PILULA[corUfv]
          )}
        >
          <Ponto cor={corUfv} />
          {ROTULO_UFV[ufv.status]}
        </span>
      </header>

      <dl className="grid grid-cols-2 gap-2 sm:grid-cols-4">
        <Quadro
          rotulo="Potência ativa"
          valor={ufv.potenciaKw === null ? null : fmtGrandeza(ufv.potenciaKw)}
          unidade="kW"
          rodape={ufv.potenciaKw === null ? "sem leitura" : percentual !== null ? `${percentual}% da instalada` : "kWp não cadastrado"}
        />
        <Quadro
          rotulo="Energia hoje"
          valor={ufv.energiaHojeKwh === null ? null : fmtGrandeza(ufv.energiaHojeKwh)}
          unidade="kWh"
          rodape={ufv.ultimoSlot === null ? "sem leitura" : `até ${horarioDoSlot(ufv.ultimoSlot)}`}
        />
        <Quadro
          rotulo="Média diária"
          valor={ufv.mediaDiariaKwh === null ? null : fmtGrandeza(ufv.mediaDiariaKwh)}
          unidade="kWh"
          rodape={
            ufv.mediaDiariaKwh === null
              ? "sem histórico"
              : ufv.diasNaMedia >= 30
                ? "últimos 30 dias"
                : `últimos ${ufv.diasNaMedia} dia${ufv.diasNaMedia === 1 ? "" : "s"}`
          }
        />
        <Quadro
          rotulo="Alarmes"
          valor={String(ufv.ocorrencias.length)}
          corValor={ufv.ocorrencias.length ? (ufv.criticos ? "falha" : COR_OCORRENCIA[primeira.gravidade]) : "normal"}
          rodape={
            !primeira
              ? "nenhum ativo"
              : ufv.criticos
                ? `${ufv.criticos} crítico${ufv.criticos === 1 ? "" : "s"}`
                : categoria(primeira)
          }
        />
      </dl>

      {ufv.inversores.length > 0 ? (
        <div className="overflow-x-auto">
          <table className="w-full min-w-[560px] text-sm">
            <thead>
              <tr className="border-b bg-muted/50 text-left text-xs font-medium uppercase tracking-wide text-muted-foreground">
                <th className="px-3 py-2">Inversor</th>
                <th className="px-3 py-2">Status</th>
                <th className="px-3 py-2 text-right">VA</th>
                <th className="px-3 py-2 text-right">VB</th>
                <th className="px-3 py-2 text-right">VC</th>
                <th className="px-3 py-2 text-right">P (kW)</th>
                <th className="px-3 py-2 text-right">Hoje (kWh)</th>
              </tr>
            </thead>
            <tbody>
              {ufv.inversores.map((inv) => (
                <LinhaInversor key={inv.id} inv={inv} />
              ))}
            </tbody>
          </table>
        </div>
      ) : (
        <p className="rounded-md border border-dashed px-3 py-4 text-center text-sm text-muted-foreground">
          Inversores ainda não identificados — a próxima coleta busca a lista no iSolarCloud.
        </p>
      )}

      {ufv.ocorrencias.length > 0 ? (
        <ul className="flex flex-col gap-1.5 text-sm">
          {ufv.ocorrencias.map((o, i) => {
            const cor = COR_OCORRENCIA[o.gravidade];
            return (
              <li key={i} className="flex items-center gap-2">
                <Ponto cor={cor} />
                <span className="min-w-0 flex-1">
                  <span className="font-semibold">{o.inversor}</span> · {o.texto}
                  {o.gravidade === "critico" && (
                    <span className="font-semibold text-destructive"> · crítico</span>
                  )}
                </span>
                <span className="shrink-0 tabular-nums text-muted-foreground">
                  {quandoOcorreu(o, hoje)}
                </span>
              </li>
            );
          })}
        </ul>
      ) : (
        ufv.inversores.length > 0 && (
          <p className={cn("flex items-center gap-2 text-sm", COR_TEXTO.normal)}>
            <Ponto cor="normal" />
            Nenhum alarme ativo
          </p>
        )
      )}

      {ufv.plantasSemInversor > 0 && ufv.inversores.length > 0 && (
        <p className="text-xs text-muted-foreground">
          {ufv.plantasSemInversor} planta(s) desta UFV ainda sem inversores identificados.
        </p>
      )}
    </article>
  );
}

function Quadro({
  rotulo,
  valor,
  unidade,
  rodape,
  corValor,
}: {
  rotulo: string;
  valor: string | null;
  unidade?: string;
  rodape: string;
  corValor?: Cor;
}) {
  return (
    <div className="rounded-lg bg-muted/50 px-3 py-2.5">
      <dt className="text-xs font-medium uppercase tracking-wide text-muted-foreground">{rotulo}</dt>
      <dd className={cn("mt-0.5 text-2xl font-semibold tabular-nums", corValor && COR_TEXTO[corValor])}>
        {valor ?? <span className="text-muted-foreground">--</span>}
        {valor !== null && unidade && (
          <span className="ml-1 text-sm font-normal text-muted-foreground">{unidade}</span>
        )}
      </dd>
      <dd className="text-xs text-muted-foreground">{rodape}</dd>
    </div>
  );
}

function LinhaInversor({ inv }: { inv: InversorNoPainel }) {
  const cor: Cor = inv.status;
  const tituloInversor = [inv.nome, inv.modelo].filter(Boolean).join(" · ");

  return (
    <tr className="border-b last:border-0">
      <td className="px-3 py-2">
        <Link
          href={`/monitoramento/${inv.plantaId}`}
          title={tituloInversor}
          className={cn(
            "font-mono text-xs tracking-wide hover:underline",
            inv.status === "falha" ? "text-destructive" : "text-muted-foreground"
          )}
        >
          {inv.rotulo}
        </Link>
      </td>
      <td className="px-3 py-2">
        <span className={cn("flex items-center gap-1.5", inv.status === "falha" && COR_TEXTO.falha)}>
          <Ponto cor={cor} />
          {ROTULO_INVERSOR[inv.status]}
        </span>
      </td>
      <CelulaTensao volts={inv.tensaoFaseA} offline={inv.status === "offline"} />
      <CelulaTensao volts={inv.tensaoFaseB} offline={inv.status === "offline"} />
      <CelulaTensao volts={inv.tensaoFaseC} offline={inv.status === "offline"} />
      <td
        className={cn(
          "px-3 py-2 text-right tabular-nums",
          inv.potenciaKw === 0 && inv.status === "falha" && "font-semibold text-destructive"
        )}
      >
        {inv.potenciaKw === null ? <Vazio /> : fmtGrandeza(inv.potenciaKw)}
      </td>
      <td className="px-3 py-2 text-right tabular-nums">
        {inv.energiaHojeKwh === null ? <Vazio /> : fmtGrandeza(inv.energiaHojeKwh)}
      </td>
    </tr>
  );
}

/**
 * Tensão com a cor da faixa do PRODIST. Fase que o modelo não tem
 * (monofásico) fica com "—"; inversor offline, com "--".
 */
function CelulaTensao({ volts, offline }: { volts: number | null; offline: boolean }) {
  const faixa = faixaTensao(volts);
  return (
    <td
      className={cn(
        "px-3 py-2 text-right tabular-nums",
        faixa === "precaria" && "font-semibold text-amber-600 dark:text-amber-400",
        faixa === "critica" && "font-semibold text-destructive"
      )}
      title={
        faixa === "precaria"
          ? "Faixa precária (PRODIST)"
          : faixa === "critica"
            ? "Faixa crítica (PRODIST)"
            : undefined
      }
    >
      {volts === null ? offline ? <Vazio /> : <span className="text-muted-foreground">—</span> : fmtTensao(volts)}
    </td>
  );
}

function Vazio() {
  return <span className="text-muted-foreground">--</span>;
}
