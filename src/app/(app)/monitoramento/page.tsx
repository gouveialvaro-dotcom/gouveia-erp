import Link from "next/link";
import { acessoModulo } from "@/lib/pagina-auth";
import { carregarPainel, type UsinaDoPainel } from "@/lib/monitoramento-servidor";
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

// Dashboard: o estado do parque num relance. O que está errado e o que fazer
// com isso mora na aba Problemas — aqui cada card só diz SE há problema.

const fmt1 = (n: number) => n.toLocaleString("pt-BR", { maximumFractionDigits: 1 });

export default async function PaginaMonitoramento() {
  await acessoModulo("monitoramento");
  const { usinas, atualizadoEm, hoje } = await carregarPainel();
  // Página carregada depois da meia-noite com dados de ontem não existe: o
  // painel é sempre do dia de hoje. Hora futura na curva fica em branco.
  const horaAtual = hoje === dataRefBrasil() ? horaBrasil() : 23;

  const online = usinas.filter((u) => u.agora?.online).length;
  const offline = usinas.filter((u) => u.agora && !u.agora.online).length;
  const semLeitura = usinas.filter((u) => !u.agora).length;
  const comProblema = usinas.filter((u) => u.problemas.length > 0).length;

  // Somas só do que foi medido. Usina sem leitura fica de fora, e o rodapé do
  // card diz de quantas usinas é o número — somar "sem dado" como zero
  // esconderia a usina que a coleta não alcançou.
  const comPotencia = usinas.filter((u) => u.agora?.potenciaKw != null);
  const potenciaTotal = comPotencia.reduce((s, u) => s + (u.agora?.potenciaKw ?? 0), 0);
  const comEnergia = usinas.filter((u) => u.energiaHojeKwh !== null);
  const energiaTotal = comEnergia.reduce((s, u) => s + (u.energiaHojeKwh ?? 0), 0);

  // Problema primeiro, do mais grave; depois por nome.
  const ordenadas = [...usinas].sort((a, b) => {
    const ga = a.problemas[0]?.gravidade ?? 99;
    const gb = b.problemas[0]?.gravidade ?? 99;
    if (ga !== gb) return ga - gb;
    return a.nome.localeCompare(b.nome, "pt-BR");
  });

  return (
    <div className="flex flex-col gap-6">
      <div className="flex flex-wrap items-center justify-between gap-2 text-sm text-muted-foreground">
        <span>
          {usinas.length} usina(s) em monitoramento · dia solar de {formatarData(hoje)}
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
          rotulo="Online agora"
          valor={`${online} de ${usinas.length}`}
          rodape={`${offline} offline · ${semLeitura} sem leitura hoje`}
          alerta={offline > 0}
        />
        <Indicador
          rotulo="Usinas com problema"
          valor={String(comProblema)}
          rodape={comProblema > 0 ? "Ver na aba Problemas →" : "Nenhum problema em aberto"}
          href={comProblema > 0 ? "/monitoramento/problemas" : undefined}
          alerta={comProblema > 0}
        />
        <Indicador
          rotulo="Potência agora"
          valor={comPotencia.length ? `${fmt1(potenciaTotal)} kW` : "sem dado"}
          rodape={`soma de ${comPotencia.length} usina(s) medida(s)`}
        />
        <Indicador
          rotulo="Gerado hoje"
          valor={comEnergia.length ? `${fmt1(energiaTotal)} kWh` : "sem dado"}
          rodape={`soma de ${comEnergia.length} usina(s) medida(s)`}
        />
      </section>

      {/* Usinas ---------------------------------------------------------------- */}
      {usinas.length === 0 ? (
        <p className="rounded-md border bg-card px-4 py-8 text-center text-sm text-muted-foreground">
          Nenhuma usina em monitoramento. O vínculo com cliente e unidade geradora é feito na
          aba Cadastro de usinas.
        </p>
      ) : (
        <section className="grid gap-3 sm:grid-cols-2 xl:grid-cols-3">
          {ordenadas.map((usina) => (
            <CardUsina key={usina.id} usina={usina} horaAtual={horaAtual} />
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

function CardUsina({ usina, horaAtual }: { usina: UsinaDoPainel; horaAtual: number }) {
  const plano = ROTULO_SITUACAO_MANUTENCAO[usina.situacaoPlano];
  const problemas = usina.problemas.length;

  return (
    <article
      className={cn(
        "flex flex-col gap-3 rounded-md border bg-card p-4",
        usina.problemas[0]?.gravidade !== undefined &&
          usina.problemas[0].gravidade <= 1 &&
          "border-destructive/50"
      )}
    >
      <header className="flex items-start justify-between gap-2">
        <div className="min-w-0">
          <Link
            href={`/monitoramento/${usina.id}`}
            className="block truncate font-medium hover:underline"
          >
            {usina.nome}
          </Link>
          <p className="truncate text-xs text-muted-foreground">
            {usina.cliente}
            {usina.potenciaInstaladaKwp !== null && ` · ${fmt1(usina.potenciaInstaladaKwp)} kWp`}
          </p>
        </div>
        <Status usina={usina} />
      </header>

      <dl className="grid grid-cols-3 gap-2 text-sm">
        <Metrica rotulo="Potência agora">
          {usina.agora?.potenciaKw == null ? null : `${fmt1(usina.agora.potenciaKw)} kW`}
        </Metrica>
        <Metrica rotulo="Gerado hoje">
          {usina.energiaHojeKwh === null ? null : `${fmt1(usina.energiaHojeKwh)} kWh`}
        </Metrica>
        <Metrica
          rotulo="% do padrão"
          dica={
            usina.referencia
              ? `Potência do último meio-dia contra a mediana de ${fmt1(usina.referencia.mediana)} kW da própria usina`
              : "Menos de 5 leituras válidas de meio-dia: ainda sem padrão"
          }
        >
          {usina.percentualDaReferencia === null ? null : (
            <span className={usina.percentualDaReferencia <= 50 ? "text-destructive" : undefined}>
              {usina.percentualDaReferencia}%
            </span>
          )}
        </Metrica>
      </dl>

      <CurvaDoDia usina={usina} horaAtual={horaAtual} />

      <footer className="flex items-center justify-between gap-2 border-t pt-3 text-xs">
        {problemas > 0 ? (
          <Link
            href={`/monitoramento/problemas#${usina.id}`}
            className="font-medium text-destructive hover:underline"
          >
            {problemas} problema(s): {usina.problemas[0].titulo.toLowerCase()}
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

/** Status com texto sempre — a cor nunca é o único sinal. */
function Status({ usina }: { usina: UsinaDoPainel }) {
  if (!usina.agora) {
    return (
      <span className="shrink-0 text-xs italic text-muted-foreground">sem leitura hoje</span>
    );
  }
  const { online, atualizadoNaPlantaEm, hora } = usina.agora;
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
 * Potência hora a hora, das 06h às 18h. Hora sem coleta fica vazia (tracejada),
 * nunca em zero: zero seria lido como usina parada. Offline em vermelho.
 */
function CurvaDoDia({ usina, horaAtual }: { usina: UsinaDoPainel; horaAtual: number }) {
  const porHora = new Map(usina.curvaHoje.map((l) => [l.hora, l]));
  const maior = Math.max(0.1, ...usina.curvaHoje.map((l) => l.potenciaKw ?? 0));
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
                  : `${h}h · ${l.online ? "online" : "offline"} · ` +
                    (valor === null ? "sem dado" : `${fmt1(valor)} kW`)
              }
            >
              <div
                className={cn(
                  "w-full rounded-t-[2px]",
                  !l || valor === null
                    ? "h-full border border-dashed border-muted-foreground/25"
                    : l.online
                      ? "bg-primary"
                      : "bg-destructive"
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
