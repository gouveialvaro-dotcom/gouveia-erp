// Julgamento das leituras de 15 minutos de cada inversor. PURO: sem banco, sem
// rede — roda no servidor da página e na rotina de alertas, com o mesmo
// resultado nas duas.
//
// Regras fixas (decididas com o usuário em 10/12/2026 e mantidas em 16/12):
//   - Tensão CA fase-neutro (sistema 380/220 V) pelas faixas do PRODIST:
//     adequada 202–231 V, precária 191–202 / 231–240 V, crítica fora disso.
//     De 231 a 240 V a fase só fica amarela no painel, sem virar ocorrência.
//     Vira ocorrência depois de 2 leituras seguidas fora (30 min); fase em 0 V
//     é ocorrência na hora. Tensão CA NÃO usa quartil.
//   - Falha/alarme do próprio inversor, offline (2 coletas sem dado novo) e
//     geração zero com sol (08h–16h).
//
// Regras novas (16/12/2026):
//   - Quartil histórico (ver monitoramento-quartis.ts) para potência, energia
//     do dia, corrente (fases, MPPT, strings) e tensão CC dos MPPTs: desvio
//     vira "Atenção". Substitui o corte de 70% da mediana de 14 dias.
//   - Entrada MPPT/string ATIVA em 0 A com sol (08h–16h), por 2 leituras
//     seguidas, enquanto outra entrada do mesmo inversor gera: crítico
//     (circuito aberto, fusível, disjuntor). Entrada marcada como em desuso no
//     cadastro não alerta.

import {
  CORRENTE_MINIMA_A,
  definicaoGrandeza,
  desvioDoQuartil,
  entradaDaGrandeza,
  type ConfiguracaoQuartil,
  type Desvio,
  type IdGrandeza,
  type LeituraGrandezas,
  type Quartis,
} from "@/lib/monitoramento-quartis";

export const TENSAO_ADEQUADA_MIN = 202;
export const TENSAO_ADEQUADA_MAX = 231;
export const TENSAO_PRECARIA_MIN = 191;
export const TENSAO_PRECARIA_MAX = 240;

/** dev_fault_status do iSolarCloud: 4 é o normal visto em toda a frota. */
const STATUS_FALHA = 1;
const STATUS_ALARME = 2;

/**
 * Quantos quartos de hora sem dado novo até o inversor contar como offline.
 * Um slot só pode ser atraso do datalogger; dois seguidos (30 min) não.
 */
const SLOTS_SEM_DADO_PARA_OFFLINE = 2;

/** "Sem geração" só se acusa com sol alto: 08:00 (slot 32) a 16:00 (slot 64). */
const SLOT_SOL_INICIO = 32;
const SLOT_SOL_FIM = 64;

/** "HH:MM" do início do quarto de hora (slot 0 = 00:00). */
export function horarioDoSlot(slot: number) {
  const minutos = slot * 15;
  return `${String(Math.floor(minutos / 60)).padStart(2, "0")}:${String(minutos % 60).padStart(2, "0")}`;
}

export type FaixaTensao = "adequada" | "precaria" | "critica";

export function faixaTensao(volts: number | null): FaixaTensao | null {
  if (volts === null) return null;
  if (volts >= TENSAO_ADEQUADA_MIN && volts <= TENSAO_ADEQUADA_MAX) return "adequada";
  if (volts >= TENSAO_PRECARIA_MIN && volts <= TENSAO_PRECARIA_MAX) return "precaria";
  return "critica";
}

export type LeituraParaAnalise = LeituraGrandezas & {
  slot: number;
  dadoNovo: boolean;
  horaDispositivo: string | null;
  statusFalha: number | null;
  statusOperacao: number | null;
};

/** "atencao" é o amarelo: alarme do inversor, tensão precária, desvio de quartil. */
export type StatusInversor = "normal" | "atencao" | "falha" | "offline";

export type Ocorrencia = {
  /** Identidade do problema entre coletas: mesma chave = mesmo alerta aberto. */
  chave: string;
  /** critico e falha deixam o inversor em falha; alerta, em atenção. */
  gravidade: "critico" | "falha" | "alerta" | "offline";
  texto: string;
  /** Slot em que o problema foi visto pela primeira vez na sequência atual. */
  desdeSlot: number | null;
  /** Para o offline: o relógio do inversor no último dado que ele mandou. */
  desdeHoraDispositivo?: string | null;
};

/** Alerta aberto por desvio de quartil: tem regra própria de WhatsApp. */
export const PREFIXO_QUARTIL = "quartil_";

export type AvaliacaoInversor = {
  status: StatusInversor;
  ocorrencias: Ocorrencia[];
  /** Leitura mais recente com dado novo hoje — a que a tela mostra. */
  ultimaValida: LeituraParaAnalise | null;
  /** Relógio do inversor na última vez que mandou algo (pode ser de outro dia). */
  ultimaHoraDispositivo: string | null;
};

const FASES = [
  ["A", "tensaoFaseA"],
  ["B", "tensaoFaseB"],
  ["C", "tensaoFaseC"],
] as const;

const fmtV = (v: number) => v.toLocaleString("pt-BR", { maximumFractionDigits: 1 });
const fmt = (v: number) =>
  v.toLocaleString("pt-BR", { maximumFractionDigits: Math.abs(v) >= 100 ? 0 : 1 });

/** Rótulo curto da entrada: "mppt:3" → "MPPT 3". */
export function rotuloEntrada(entrada: string) {
  const [tipo, n] = entrada.split(":");
  return `${tipo === "mppt" ? "MPPT" : "String"} ${n}`;
}

/** Entradas (MPPT e string) que a leitura informa, com a corrente de cada uma. */
export function correntesPorEntrada(l: LeituraGrandezas) {
  const lista: { entrada: string; corrente: number }[] = [];
  (l.mpptCorrente ?? []).forEach((c, i) => {
    if (c !== null) lista.push({ entrada: `mppt:${i + 1}`, corrente: c });
  });
  (l.stringCorrente ?? []).forEach((c, i) => {
    if (c !== null) lista.push({ entrada: `string:${i + 1}`, corrente: c });
  });
  return lista;
}

/**
 * Avalia um inversor a partir das leituras de HOJE, em ordem de slot.
 *
 * `slotAtual` é o slot da coleta mais recente do sistema: um inversor cuja
 * última leitura é antiga em relação a ele também está sem mandar dado.
 * `quartis` é a base histórica do slot da leitura atual (mesmo horário, dias
 * anteriores); `entradasAtivas`, as entradas que já passaram de 0,5 A nesse
 * horário ou hoje — só elas podem acusar 0 A.
 */
export function avaliarInversor(dados: {
  leiturasHoje: LeituraParaAnalise[];
  slotAtual: number | null;
  quartis?: Map<IdGrandeza, Quartis>;
  configuracao?: ConfiguracaoQuartil;
  entradasAtivas?: Set<string>;
  entradasIgnoradas?: Set<string>;
}): AvaliacaoInversor {
  const leituras = [...dados.leiturasHoje].sort((a, b) => a.slot - b.slot);
  const validas = leituras.filter((l) => l.dadoNovo);
  const ultimaValida = validas.at(-1) ?? null;
  const ultimaHoraDispositivo =
    leituras.map((l) => l.horaDispositivo).filter((h): h is string => !!h).sort().at(-1) ?? null;
  const ignoradas = dados.entradasIgnoradas ?? new Set<string>();

  const ocorrencias: Ocorrencia[] = [];

  // --- Offline ------------------------------------------------------------
  const referenciaDeSlot = dados.slotAtual ?? leituras.at(-1)?.slot ?? null;
  const semDadoHaSlots =
    referenciaDeSlot === null
      ? null
      : ultimaValida === null
        ? Infinity
        : referenciaDeSlot - ultimaValida.slot;

  if (!leituras.length) {
    return {
      status: "offline",
      ocorrencias: [
        { chave: "offline", gravidade: "offline", texto: "Sem leitura hoje", desdeSlot: null, desdeHoraDispositivo: null },
      ],
      ultimaValida: null,
      ultimaHoraDispositivo: null,
    };
  }

  if (semDadoHaSlots !== null && semDadoHaSlots >= SLOTS_SEM_DADO_PARA_OFFLINE) {
    return {
      status: "offline",
      ocorrencias: [
        {
          chave: "offline",
          gravidade: "offline",
          texto: "Sem comunicação com o iSolarCloud",
          desdeSlot: ultimaValida?.slot ?? null,
          desdeHoraDispositivo: ultimaHoraDispositivo,
        },
      ],
      ultimaValida,
      ultimaHoraDispositivo,
    };
  }

  // A partir daqui ultimaValida existe: semDadoHaSlots < 2.
  const atual = ultimaValida!;
  const anterior = validas.at(-2) ?? null;
  // "2 leituras seguidas" = as duas últimas válidas, e em slots vizinhos.
  const parConsecutivo = anterior !== null && atual.slot - anterior.slot === 1 ? anterior : null;
  const comSol = atual.slot >= SLOT_SOL_INICIO && atual.slot <= SLOT_SOL_FIM;

  // --- Status do próprio inversor ----------------------------------------
  if (atual.statusFalha === STATUS_FALHA) {
    ocorrencias.push({
      chave: "falha_inversor",
      gravidade: "critico",
      texto: `Inversor em falha${atual.statusOperacao ? ` (código ${atual.statusOperacao})` : ""}`,
      desdeSlot: inicioDaSequencia(validas, (l) => l.statusFalha === STATUS_FALHA),
    });
  } else if (atual.statusFalha === STATUS_ALARME) {
    ocorrencias.push({
      chave: "alarme_inversor",
      gravidade: "alerta",
      texto: "Inversor sinalizando alarme",
      desdeSlot: inicioDaSequencia(validas, (l) => l.statusFalha === STATUS_ALARME),
    });
  }

  // --- Tensão CA por fase (PRODIST, sem quartil) ---------------------------
  for (const [fase, campo] of FASES) {
    const v = atual[campo];
    if (v === null) continue;

    if (v === 0) {
      ocorrencias.push({
        chave: `fase_sem_tensao_${fase}`,
        gravidade: "critico",
        texto: `Fase ${fase} sem tensão (0 V)`,
        desdeSlot: inicioDaSequencia(validas, (l) => l[campo] === 0),
      });
      continue;
    }

    const faixa = faixaTensao(v);
    if (faixa === "adequada" || !parConsecutivo) continue;
    // Sobretensão precária (231–240 V) só pinta a célula: alerta é acima de 240 V.
    if (faixa === "precaria" && v > TENSAO_ADEQUADA_MAX) continue;
    const faixaAnterior = faixaTensao(parConsecutivo[campo]);
    if (faixaAnterior === "adequada" || faixaAnterior === null) continue;

    const sentido = v > TENSAO_ADEQUADA_MAX ? "Sobretensão" : "Subtensão";
    ocorrencias.push({
      // A chave muda com a faixa: passar de precária a crítica abre outro
      // alerta, mais grave, e o da precária fecha sozinho.
      chave: `tensao_${faixa}_${fase}`,
      // Fase na faixa crítica vai para o WhatsApp (16/12/2026).
      gravidade: faixa === "critica" ? "critico" : "alerta",
      texto: `${sentido} na fase ${fase}: ${fmtV(v)} V (${faixa === "critica" ? "crítica" : "precária"})`,
      desdeSlot: inicioDaSequencia(validas, (l) => {
        const f = faixaTensao(l[campo]);
        return f !== null && f !== "adequada";
      }),
    });
  }

  // --- Geração --------------------------------------------------------------
  const temFalhaDeclarada = ocorrencias.some((o) => o.chave === "falha_inversor" || o.chave.startsWith("fase_sem_tensao"));
  const semGeracao =
    !temFalhaDeclarada &&
    comSol &&
    atual.potenciaAtivaKw === 0 &&
    parConsecutivo?.potenciaAtivaKw === 0;
  if (semGeracao) {
    ocorrencias.push({
      chave: "sem_geracao",
      gravidade: "falha",
      texto: "Sem geração em horário de sol",
      desdeSlot: inicioDaSequencia(validas, (l) => l.potenciaAtivaKw === 0),
    });
  }

  // --- Entrada MPPT/string em 0 A -------------------------------------------
  // Só com o inversor gerando: alguma outra entrada dele acima de 0,5 A prova
  // que há sol. Sem isso, nuvem pesada às 8h acusaria todas as entradas.
  const zeradas = new Set<string>();
  if (comSol && !temFalhaDeclarada && !semGeracao && parConsecutivo) {
    const correntes = correntesPorEntrada(atual);
    const haSol = correntes.some((c) => c.corrente > CORRENTE_MINIMA_A);
    const antes = new Map(correntesPorEntrada(parConsecutivo).map((c) => [c.entrada, c.corrente]));
    if (haSol) {
      for (const { entrada, corrente } of correntes) {
        if (corrente !== 0 || antes.get(entrada) !== 0) continue;
        if (ignoradas.has(entrada) || !dados.entradasAtivas?.has(entrada)) continue;
        zeradas.add(entrada);
        const [tipo, n] = entrada.split(":");
        const campo = tipo === "mppt" ? "mpptCorrente" : "stringCorrente";
        ocorrencias.push({
          chave: `entrada_zero_${entrada.replace(":", "_")}`,
          gravidade: "critico",
          texto: `${rotuloEntrada(entrada)} em 0 A com sol (circuito aberto, fusível ou disjuntor?)`,
          desdeSlot: inicioDaSequencia(validas, (l) => l[campo]?.[Number(n) - 1] === 0),
        });
      }
    }
  }

  // --- Quartil histórico ------------------------------------------------------
  const cfg = dados.configuracao;
  const quartis = dados.quartis;
  if (
    cfg &&
    quartis &&
    atual.slot >= cfg.slotInicioQuartil &&
    atual.slot <= cfg.slotFimQuartil &&
    !temFalhaDeclarada &&
    !semGeracao
  ) {
    const desvios: Desvio[] = [];
    for (const [id, q] of quartis) {
      const entrada = entradaDaGrandeza(id);
      if (entrada && (ignoradas.has(entrada) || zeradas.has(entrada))) continue;
      // Com entrada em 0 A já aberta como crítico, a queda de potência, de
      // energia e de corrente nas fases é consequência dela, não outro problema.
      if (zeradas.size && !entrada) continue;
      const desvio = desvioDoQuartil(atual, id, q, cfg.minDiasQuartil);
      if (desvio) desvios.push(desvio);
    }

    // Potência abaixo do normal é a causa que a manutenção precisa ver: uma
    // Atenção só, e não uma por fase, MPPT e string que caíram junto (sombra,
    // sujeira, nuvem — tudo cai ao mesmo tempo). Desvio de entrada isolado, com
    // a potência normal, continua abrindo o seu.
    const potencia = desvios.find((d) => d.id === "potencia" && d.sentido === "abaixo");
    const lista = potencia ? [potencia] : desvios;
    for (const desvio of lista) {
      const q = desvio.quartis;
      const def = definicaoGrandeza(desvio.id)!;
      const limite = desvio.sentido === "abaixo" ? q.limiteInferior : q.limiteSuperior;
      const junto = potencia ? desvios.length - 1 : 0;
      ocorrencias.push({
        chave: `${PREFIXO_QUARTIL}${desvio.id.replace(":", "_")}`,
        gravidade: "alerta",
        texto:
          `${def.rotulo} ${desvio.sentido === "abaixo" ? "abaixo" : "acima"} do normal do horário: ` +
          `${fmt(desvio.valor)} ${def.unidade} (limite ${fmt(limite)} ${def.unidade}, ${q.n} dias)` +
          (junto ? ` · mais ${junto} medida${junto === 1 ? "" : "s"} abaixo junto` : ""),
        desdeSlot: atual.slot,
      });
    }
  }

  const ordem = { critico: 0, falha: 1, alerta: 2, offline: 3 } as const;
  ocorrencias.sort((a, b) => ordem[a.gravidade] - ordem[b.gravidade]);

  const status: StatusInversor = ocorrencias.some(
    (o) => o.gravidade === "critico" || o.gravidade === "falha"
  )
    ? "falha"
    : ocorrencias.length
      ? "atencao"
      : "normal";

  return { status, ocorrencias, ultimaValida: atual, ultimaHoraDispositivo };
}

/** Slot da primeira leitura da sequência final em que a condição vale. */
function inicioDaSequencia(
  validas: LeituraParaAnalise[],
  condicao: (l: LeituraParaAnalise) => boolean
): number | null {
  let inicio: number | null = null;
  for (let i = validas.length - 1; i >= 0; i--) {
    if (!condicao(validas[i])) break;
    inicio = validas[i].slot;
  }
  return inicio;
}
