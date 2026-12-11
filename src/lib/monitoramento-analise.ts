// Julgamento das leituras de 15 minutos de cada inversor. PURO: sem banco, sem
// rede — roda no servidor da página e servirá também à rotina de alertas.
//
// Regras decididas com o usuário em 10/12/2026:
//   - Tensão CA fase-neutro (sistema 380/220 V) pelas faixas do PRODIST:
//     adequada 202–231 V, precária 191–202 / 231–240 V, crítica fora disso.
//     Sobretensão: o limite foi levado a 240 V em 11/12/2026; de 231 a 240 V
//     a fase só fica amarela no painel, sem virar ocorrência (alerta).
//     Vira ocorrência depois de 2 leituras seguidas fora (30 min); fase em 0 V
//     é ocorrência na hora.
//   - Potência contra o histórico do PRÓPRIO inversor: abaixo de 70% da mediana
//     do mesmo quarto de hora nos últimos 14 dias, por 2 leituras seguidas.

export const TENSAO_ADEQUADA_MIN = 202;
export const TENSAO_ADEQUADA_MAX = 231;
export const TENSAO_PRECARIA_MIN = 191;
export const TENSAO_PRECARIA_MAX = 240;

export const FATOR_POTENCIA_ABAIXO_DO_NORMAL = 0.7;
export const DIAS_REFERENCIA_POTENCIA = 14;
/** Menos amostras que isso no mesmo horário: ainda não há "normal" para comparar. */
export const MIN_AMOSTRAS_REFERENCIA_POTENCIA = 5;
/** Mediana abaixo disso (início/fim do dia): 70% de quase nada não diz nada. */
const POTENCIA_MINIMA_PARA_COMPARAR_KW = 1;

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

export type LeituraParaAnalise = {
  slot: number;
  dadoNovo: boolean;
  horaDispositivo: string | null;
  tensaoFaseA: number | null;
  tensaoFaseB: number | null;
  tensaoFaseC: number | null;
  potenciaAtivaKw: number | null;
  energiaDiaKwh: number | null;
  statusFalha: number | null;
  statusOperacao: number | null;
};

export type StatusInversor = "normal" | "alerta" | "falha" | "offline";

export type Ocorrencia = {
  /** critico e falha deixam o inversor em falha; alerta, em alerta. */
  /** Identidade do problema entre coletas: mesma chave = mesmo alerta aberto. */
  chave: string;
  gravidade: "critico" | "falha" | "alerta" | "offline";
  texto: string;
  /** Slot em que o problema foi visto pela primeira vez na sequência atual. */
  desdeSlot: number | null;
  /** Para o offline: o relógio do inversor no último dado que ele mandou. */
  desdeHoraDispositivo?: string | null;
};

export type AvaliacaoInversor = {
  status: StatusInversor;
  ocorrencias: Ocorrencia[];
  /** Leitura mais recente com dado novo hoje — a que a tela mostra. */
  ultimaValida: LeituraParaAnalise | null;
  /** Relógio do inversor na última vez que mandou algo (pode ser de outro dia). */
  ultimaHoraDispositivo: string | null;
};

export type ReferenciaPotencia = { mediana: number; amostras: number };

const FASES = [
  ["A", "tensaoFaseA"],
  ["B", "tensaoFaseB"],
  ["C", "tensaoFaseC"],
] as const;

const fmtV = (v: number) => v.toLocaleString("pt-BR", { maximumFractionDigits: 1 });

/**
 * Avalia um inversor a partir das leituras de HOJE, em ordem de slot.
 *
 * `slotAtual` é o slot da coleta mais recente do sistema: um inversor cuja
 * última leitura é antiga em relação a ele também está sem mandar dado.
 */
export function avaliarInversor(dados: {
  leiturasHoje: LeituraParaAnalise[];
  slotAtual: number | null;
  referencias: Map<number, ReferenciaPotencia>;
}): AvaliacaoInversor {
  const leituras = [...dados.leiturasHoje].sort((a, b) => a.slot - b.slot);
  const validas = leituras.filter((l) => l.dadoNovo);
  const ultimaValida = validas.at(-1) ?? null;
  const ultimaHoraDispositivo =
    leituras.map((l) => l.horaDispositivo).filter((h): h is string => !!h).sort().at(-1) ?? null;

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

  // --- Tensão CA por fase -------------------------------------------------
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
      gravidade: faixa === "critica" ? "falha" : "alerta",
      texto: `${sentido} na fase ${fase}: ${fmtV(v)} V (${faixa === "critica" ? "crítica" : "precária"})`,
      desdeSlot: inicioDaSequencia(validas, (l) => {
        const f = faixaTensao(l[campo]);
        return f !== null && f !== "adequada";
      }),
    });
  }

  // --- Geração --------------------------------------------------------------
  const temFalhaDeclarada = ocorrencias.some((o) => o.gravidade === "critico");
  if (
    !temFalhaDeclarada &&
    atual.potenciaAtivaKw === 0 &&
    parConsecutivo?.potenciaAtivaKw === 0 &&
    atual.slot >= SLOT_SOL_INICIO &&
    atual.slot <= SLOT_SOL_FIM
  ) {
    ocorrencias.push({
      chave: "sem_geracao",
      gravidade: "falha",
      texto: "Sem geração em horário de sol",
      desdeSlot: inicioDaSequencia(validas, (l) => l.potenciaAtivaKw === 0),
    });
  }

  const abaixo = (l: LeituraParaAnalise | null) => {
    if (!l || l.potenciaAtivaKw === null) return null;
    const ref = dados.referencias.get(l.slot);
    if (!ref || ref.amostras < MIN_AMOSTRAS_REFERENCIA_POTENCIA) return null;
    if (ref.mediana < POTENCIA_MINIMA_PARA_COMPARAR_KW) return null;
    return l.potenciaAtivaKw < ref.mediana * FATOR_POTENCIA_ABAIXO_DO_NORMAL ? ref : null;
  };
  const refAtual = abaixo(atual);
  if (refAtual && abaixo(parConsecutivo) && !ocorrencias.some((o) => o.texto.startsWith("Sem geração"))) {
    const pct = Math.round(((atual.potenciaAtivaKw ?? 0) / refAtual.mediana) * 100);
    ocorrencias.push({
      chave: "potencia_baixa",
      gravidade: "alerta",
      texto: `Potência ${pct}% do normal para o horário (${fmtV(refAtual.mediana)} kW)`,
      desdeSlot: parConsecutivo!.slot,
    });
  }

  const ordem = { critico: 0, falha: 1, alerta: 2, offline: 3 } as const;
  ocorrencias.sort((a, b) => ordem[a.gravidade] - ordem[b.gravidade]);

  const status: StatusInversor = ocorrencias.some(
    (o) => o.gravidade === "critico" || o.gravidade === "falha"
  )
    ? "falha"
    : ocorrencias.length
      ? "alerta"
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

/** Mediana das potências do mesmo slot em dias anteriores. */
export function referenciasDePotencia(
  historico: { slot: number; potenciaAtivaKw: number | null }[]
): Map<number, ReferenciaPotencia> {
  const porSlot = new Map<number, number[]>();
  for (const l of historico) {
    if (l.potenciaAtivaKw === null) continue;
    const lista = porSlot.get(l.slot) ?? [];
    lista.push(l.potenciaAtivaKw);
    porSlot.set(l.slot, lista);
  }
  const referencias = new Map<number, ReferenciaPotencia>();
  for (const [slot, valores] of porSlot) {
    valores.sort((a, b) => a - b);
    const meio = Math.floor(valores.length / 2);
    const mediana =
      valores.length % 2 ? valores[meio] : (valores[meio - 1] + valores[meio]) / 2;
    referencias.set(slot, { mediana, amostras: valores.length });
  }
  return referencias;
}
