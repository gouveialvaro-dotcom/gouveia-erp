import Link from "next/link";
import { acessoModulo } from "@/lib/pagina-auth";
import {
  carregarPainel,
  type UsinaAgrupada,
  type UsinaDoPainel,
} from "@/lib/monitoramento-servidor";
import { ROTULO_SITUACAO_MANUTENCAO } from "@/lib/clientes";
import {
  dataRefBrasil,
  HORA_FIM_COLETA_HORARIA,
  HORA_INICIO_COLETA_HORARIA,
  horaBrasil,
} from "@/lib/monitoramento";
import { formatarData, formatarDataHora } from "@/lib/format";
import { tempoRelativo } from "@/lib/pos-venda";
import { Badge } from "@/components/ui/badge";
import { cn } from "@/lib/utils";

// Dashboard: o estado do parque num relance. Um card por USINA (unidade
// geradora), com os inversores dentro — no iSolarCloud cada inversor costuma
// ser uma planta própria. O que está errado e o que fazer com isso mora na aba
// Problemas; aqui o card só diz SE há problema.

const fmt1 = (n: number) => n.toLocaleString("pt-BR", { maximumFractionDigits: 1 });

export default async function PaginaMonitoramento() {
  await acessoModulo("monitoramento");
  const { usinas: inversores, grupos, atualizadoEm, hoje } = await carregarPainel();
  // Hora futura na curva fica em branco, e não tracejada como "sem coleta".
  const horaAtual = hoje === dataRefBrasil() ? horaBrasil() : 23;

  const online = inversores.filter((u) => u.agora?.online).length;
  const offline = inversores.filter((u) => u.agora && !u.agora.online).length;
  const semLeitura = inversores.filter((u) => !u.agora).length;
  const comProblema = grupos.filter((g) => g.problemas.length > 0).length;

  // Somas só do que foi medido: somar "sem dado" como zero esconderia o
  // inversor que a coleta não alcançou.
  const comPotencia = inversores.filter((u) => u.agora?.potenciaKw != null);
  const potenciaTotal = comPotencia.reduce((s, u) => s + (u.agora?.potenciaKw ?? 0), 0);
  const comEnergia = inversores.filter((u) => u.energiaHojeKwh !== null);
  const energiaTotal = comEnergia.reduce((s, u) => s + (u.energiaHojeKwh ?? 0), 0);

  // Problema primeiro, do mais grave; depois por nome.
  const ordenadas = [...grupos].sort((a, b) => {
    const ga = a.problemas[0]?.gravidade ?? 99;
    const gb = b.problemas[0]?.gravidade ?? 99;
    if (ga !== gb) return ga - gb;
    return a.nome.localeCompare(b.nome, "pt-BR");
  });

  return (
    <div className="flex flex-col gap-6">
      <div className="flex flex-wrap items-center justify-between gap-2 text-sm text-muted-foreground">
        <span>
          {grupos.length} usina(s) e {inversores.length} inversor(es) em monitoramento · dia solar
          de {formatarData(hoje)}
        </span>
        <span>
          {atualizadoEm
            ? `Última coleta: ${formatarDataHora(atualizadoEm)}`
            : "Nenhuma coleta registrada ainda"}
        </span>
      </div>

      {/* Indicadores ----------------------------------------------------------- */}
      <section className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
        <Indicador
          rotulo="Inversores online agora"
          valor={`${online} de ${inversores.length}`}
          rodape={`${offline} offline · ${semLeitura} sem leitura hoje`}
          alerta={offline > 0}
        />
        <Indicador
          rotulo="Usinas com problema"
          valor={`${comProblema} de ${grupos.length}`}
          rodape={comProblema > 0 ? "Ver na aba Problemas →" : "Nenhum problema em aberto"}
          href={comProblema > 0 ? "/monitoramento/problemas" : undefined}
          alerta={comProblema > 0}
        />
        <Indicador
          rotulo="Potência agora"
          valor={comPotencia.length ? `${fmt1(potenciaTotal)} kW` : "sem dado"}
          rodape={`soma de ${comPotencia.length} inversor(es) medido(s)`}
        />
        <Indicador
          rotulo="Gerado hoje"
          valor={comEnergia.length ? `${fmt1(energiaTotal)} kWh` : "sem dado"}
          rodape={`soma de ${comEnergia.length} inversor(es) medido(s)`}
        />
      </section>

      {/* Usinas ---------------------------------------------------------------- */}
      {grupos.length === 0 ? (
        <p className="rounded-md border bg-card px-4 py-8 text-center text-sm text-muted-foreground">
          Nenhuma usina em monitoramento. O vínculo com cliente e unidade geradora é feito na
          aba Cadastro de usinas.
        </p>
      ) : (
        <section className="grid gap-3 sm:grid-cols-2 xl:grid-cols-3">
          {ordenadas.map((grupo) => (
            <CardUsina key={grupo.unidadeId} grupo={grupo} horaAtual={horaAtual} />
          ))}
        </section>
      )}
    </div>
  );
}

function Indicador({
  rotulo,
  valor,
  rodape,
  href,
  alerta = false,
}: {
  rotulo: string;
  valor: string;
  rodape: string;
  href?: string;
  alerta?: boolean;
}) {
  const conteudo = (
    <>
      <p className="text-sm text-muted-foreground">{rotulo}</p>
      <p className={cn("mt-1 text-2xl font-semibold tabular-nums", alerta && "text-destructive")}>
        {valor}
      </p>
      <p className="mt-1 text-xs text-muted-foreground">{rodape}</p>
    </>
  );
  const classe = "rounded-md border bg-card p-4";
  return href ? (
    <Link href={href} className={cn(classe, "transition-colors hover:bg-muted/40")}>
      {conteudo}
    </Link>
  ) : (
    <div className={classe}>{conteudo}</div>
  );
}

function CardUsina({ grupo, horaAtual }: { grupo: UsinaAgrupada; horaAtual: number }) {
  const plano = ROTULO_SITUACAO_MANUTENCAO[grupo.situacaoPlano];
  const problemas = grupo.problemas.length;
  const unico = grupo.inversores.length === 1 ? grupo.inversores[0] : null;

  return (
    <article
      className={cn(
        "flex flex-col gap-3 rounded-md border bg-card p-4",
        grupo.problemas[0] !== undefined &&
          grupo.problemas[0].gravidade <= 1 &&
          "border-destructive/50"
      )}
    >
      <header className="flex items-start justify-between gap-2">
        <div className="min-w-0">
          {unico ? (
            <Link
              href={`/monitoramento/${unico.id}`}
              className="block truncate font-medium hover:underline"
            >
              {grupo.nome}
            </Link>
          ) : (
            <p className="truncate font-medium">{grupo.nome}</p>
          )}
          <p className="truncate text-xs text-muted-foreground">
            {grupo.cliente}
            {grupo.potenciaInstaladaKwp !== null && ` · ${fmt1(grupo.potenciaInstaladaKwp)} kWp`}
          </p>
        </div>
        {unico ? <StatusInversor inversor={unico} /> : <StatusGrupo grupo={grupo} />}
      </header>

      <dl className="grid grid-cols-3 gap-2 text-sm">
        <Metrica rotulo="Potência agora">
          {grupo.potenciaAgoraKw === null ? null : `${fmt1(grupo.potenciaAgoraKw)} kW`}
        </Metrica>
        <Metrica rotulo="Gerado hoje">
          {grupo.energiaHojeKwh === null ? null : `${fmt1(grupo.energiaHojeKwh)} kWh`}
        </Metrica>
        {unico ? (
          <PercentualPadrao inversor={unico} />
        ) : (
          <Metrica rotulo="Inversores">{grupo.inversores.length}</Metrica>
        )}
      </dl>

      <CurvaDoDia grupo={grupo} horaAtual={horaAtual} />

      {!unico && (
        <ul className="flex flex-col divide-y rounded-md border text-xs">
          {grupo.inversores.map((inv) => (
            <li key={inv.id} className="flex items-center gap-2 px-2 py-1.5">
              <PontoStatus inversor={inv} />
              <Link
                href={`/monitoramento/${inv.id}`}
                className="min-w-0 flex-1 truncate hover:underline"
                title={inv.nome}
              >
                {nomeCurto(inv.nome, grupo.nome)}
              </Link>
              <span className="w-16 text-right tabular-nums">
                {inv.agora?.potenciaKw == null ? "—" : `${fmt1(inv.agora.potenciaKw)} kW`}
              </span>
              <span className="w-20 text-right tabular-nums text-muted-foreground">
                {inv.energiaHojeKwh === null ? "—" : `${fmt1(inv.energiaHojeKwh)} kWh`}
              </span>
            </li>
          ))}
        </ul>
      )}

      <footer className="flex items-center justify-between gap-2 border-t pt-3 text-xs">
        {problemas > 0 ? (
          <Link
            href={`/monitoramento/problemas#${grupo.unidadeId}`}
            className="font-medium text-destructive hover:underline"
          >
            {problemas} problema(s): {grupo.problemas[0].titulo.toLowerCase()}
            {problemas > 1 ? " e mais" : ""} →
          </Link>
        ) : (
          <span className="text-muted-foreground">Sem problemas</span>
        )}
        <Badge variant={plano.variant}>{plano.texto}</Badge>
      </footer>
    </article>
  );
}

/** "Gouveia Eng Parnamirim - 04" dentro da usina "Gouveia Eng Parnamirim" vira "04". */
function nomeCurto(nome: string, nomeDaUsina: string) {
  if (!nome.toLowerCase().startsWith(nomeDaUsina.toLowerCase())) return nome;
  const resto = nome.slice(nomeDaUsina.length).replace(/^[\s\-–_.#]+/, "").trim();
  return resto ? `Inversor ${resto}` : nome;
}

function PercentualPadrao({ inversor }: { inversor: UsinaDoPainel }) {
  return (
    <Metrica
      rotulo="% do padrão"
      dica={
        inversor.referencia
          ? `Potência do último meio-dia contra a mediana de ${fmt1(inversor.referencia.mediana)} kW da própria usina`
          : "Menos de 5 leituras válidas de meio-dia: ainda sem padrão"
      }
    >
      {inversor.percentualDaReferencia === null ? null : (
        <span className={inversor.percentualDaReferencia <= 50 ? "text-destructive" : undefined}>
          {inversor.percentualDaReferencia}%
        </span>
      )}
    </Metrica>
  );
}

/** Status com texto sempre — a cor nunca é o único sinal. */
function StatusInversor({ inversor }: { inversor: UsinaDoPainel }) {
  if (!inversor.agora) {
    return (
      <span className="shrink-0 text-xs italic text-muted-foreground">sem leitura hoje</span>
    );
  }
  const { online, atualizadoNaPlantaEm, hora } = inversor.agora;
  return (
    <span
      className="flex shrink-0 flex-col items-end"
      title={
        atualizadoNaPlantaEm
          ? `Atualizou no iSolarCloud ${tempoRelativo(atualizadoNaPlantaEm)}`
          : `Coleta das ${hora}h`
      }
    >
      <Badge variant={online ? "secondary" : "destructive"}>
        <span
          aria-hidden
          className={cn("size-1.5 rounded-full", online ? "bg-emerald-500" : "bg-destructive")}
        />
        {online ? "Online" : "Offline"}
      </Badge>
      <span className="mt-0.5 text-[10px] text-muted-foreground">às {hora}h</span>
    </span>
  );
}

function StatusGrupo({ grupo }: { grupo: UsinaAgrupada }) {
  const total = grupo.inversores.length;
  if (grupo.inversoresSemLeitura === total) {
    return (
      <span className="shrink-0 text-xs italic text-muted-foreground">sem leitura hoje</span>
    );
  }
  const todosOnline = grupo.inversoresOnline === total;
  return (
    <span className="flex shrink-0 flex-col items-end">
      <Badge variant={todosOnline ? "secondary" : "destructive"}>
        <span
          aria-hidden
          className={cn("size-1.5 rounded-full", todosOnline ? "bg-emerald-500" : "bg-destructive")}
        />
        {grupo.inversoresOnline}/{total} online
      </Badge>
      {grupo.inversoresOffline > 0 && (
        <span className="mt-0.5 text-[10px] text-destructive">
          {grupo.inversoresOffline} offline
        </span>
      )}
    </span>
  );
}

function PontoStatus({ inversor }: { inversor: UsinaDoPainel }) {
  const texto = !inversor.agora ? "sem leitura" : inversor.agora.online ? "online" : "offline";
  return (
    <span
      title={texto}
      className={cn(
        "size-2 shrink-0 rounded-full",
        !inversor.agora
          ? "border border-muted-foreground/50"
          : inversor.agora.online
            ? "bg-emerald-500"
            : "bg-destructive"
      )}
    >
      <span className="sr-only">{texto}</span>
    </span>
  );
}

function Metrica({
  rotulo,
  dica,
  children,
}: {
  rotulo: string;
  dica?: string;
  children: React.ReactNode;
}) {
  return (
    <div title={dica}>
      <dt className="text-xs text-muted-foreground">{rotulo}</dt>
      <dd className="font-medium tabular-nums">
        {children ?? <span className="font-normal italic text-muted-foreground">sem dado</span>}
      </dd>
    </div>
  );
}

/**
 * Potência da usina (soma dos inversores) hora a hora, das 06h às 18h. Hora sem
 * coleta fica tracejada, nunca em zero: zero seria lido como usina parada. Hora
 * com algum inversor offline fica em vermelho.
 */
function CurvaDoDia({ grupo, horaAtual }: { grupo: UsinaAgrupada; horaAtual: number }) {
  const porHora = new Map(grupo.curvaHoje.map((l) => [l.hora, l]));
  const maior = Math.max(0.1, ...grupo.curvaHoje.map((l) => l.potenciaKw ?? 0));
  const horas: number[] = [];
  for (let h = HORA_INICIO_COLETA_HORARIA; h <= HORA_FIM_COLETA_HORARIA; h++) horas.push(h);

  return (
    <div>
      <div className="flex h-10 items-end gap-0.5" aria-label="Potência hora a hora hoje">
        {horas.map((h) => {
          const l = porHora.get(h);
          if (!l && h > horaAtual) {
            return <div key={h} className="flex-1" title={`${h}h: ainda não chegou`} />;
          }
          const valor = l?.potenciaKw ?? null;
          const altura = valor === null ? 0 : Math.max(4, Math.round((valor / maior) * 100));
          return (
            <div
              key={h}
              className="flex h-full flex-1 items-end"
              title={
                !l
                  ? `${h}h: sem coleta`
                  : `${h}h · ` +
                    (valor === null ? "sem dado" : `${fmt1(valor)} kW`) +
                    (l.offline ? ` · ${l.offline} de ${l.inversores} inversor(es) offline` : "")
              }
            >
              <div
                className={cn(
                  "w-full rounded-t-[2px]",
                  !l || valor === null
                    ? "h-full border border-dashed border-muted-foreground/25"
                    : l.offline
                      ? "bg-destructive"
                      : "bg-primary"
                )}
                style={l && valor !== null ? { height: `${altura}%` } : undefined}
              />
            </div>
          );
        })}
      </div>
      <div className="mt-0.5 flex justify-between text-[10px] text-muted-foreground">
        <span>{HORA_INICIO_COLETA_HORARIA}h</span>
        <span>{HORA_FIM_COLETA_HORARIA}h</span>
      </div>
    </div>
  );
}
