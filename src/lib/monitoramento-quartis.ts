// Quartil histórico (IQR) das leituras de 15 minutos de cada inversor. PURO:
// sem banco, sem rede — a rotina de alertas, o painel e os gráficos usam as
// MESMAS funções, senão o boxplot mostraria um limite e o alerta usaria outro.
//
// Regra decidida com a diretoria em 16/12/2026:
//   - Base: últimos N dias corridos (40 por padrão, ajustável em Configurações)
//     do MESMO inversor, MESMA entrada/fase e MESMO quarto de hora. 10:30 de
//     hoje só se compara com 10:30 dos dias anteriores — misturar horários
//     compararia o meio-dia com o amanhecer.
//   - Q1 = percentil 25, Q3 = percentil 75, IQR = Q3 − Q1.
//     Limite inferior = max(0, Q1 − 1,5 × IQR); superior = Q3 + 1,5 × IQR.
//   - Filtro da base por grandeza, para não distorcer a curva solar:
//       potência > 0; corrente > 0,5 A; tensão CC só quando a corrente daquela
//       entrada passava de 0,5 A (tensão de circuito aberto do amanhecer fica
//       de fora); energia do dia acumulada > 0.
//   - Carência: sem pelo menos 10 dias válidos naquele horário, não alerta.
//   - Tensão CA NÃO usa quartil: segue as faixas do PRODIST.

/** Corrente abaixo disto não conta como "entrada gerando". */
export const CORRENTE_MINIMA_A = 0.5;

/** Valores padrão das Configurações do módulo (ver ConfiguracaoMonitoramento). */
export type ConfiguracaoQuartil = {
  diasQuartil: number;
  minDiasQuartil: number;
  fatorIqr: number;
  slotInicioQuartil: number;
  slotFimQuartil: number;
  atencaoWhatsapp: boolean;
  atencaoSeguidas: number;
  atencaoNoDia: number;
  coletasParaNormalizar: number;
};

export const CONFIGURACAO_PADRAO: ConfiguracaoQuartil = {
  diasQuartil: 40,
  minDiasQuartil: 10,
  fatorIqr: 1.5,
  slotInicioQuartil: 32,
  slotFimQuartil: 66,
  atencaoWhatsapp: true,
  atencaoSeguidas: 2,
  atencaoNoDia: 0,
  coletasParaNormalizar: 2,
};

// --- Grandezas -----------------------------------------------------------------

/** O que a leitura de 15 minutos traz, no formato que o quartil precisa. */
export type LeituraGrandezas = {
  tensaoFaseA: number | null;
  tensaoFaseB: number | null;
  tensaoFaseC: number | null;
  correnteFaseA: number | null;
  correnteFaseB: number | null;
  correnteFaseC: number | null;
  potenciaAtivaKw: number | null;
  potenciaReativaKvar: number | null;
  energiaDiaKwh: number | null;
  mpptTensao: (number | null)[] | null;
  mpptCorrente: (number | null)[] | null;
  stringTensao: (number | null)[] | null;
  stringCorrente: (number | null)[] | null;
  isolamentoKohm: number | null;
  temperaturaInternaC: number | null;
};

/**
 * Identificador de uma série medida: "potencia", "energia", "tensaoA",
 * "correnteB", "mpptV:2", "mpptI:2", "stringI:5", "stringV:5", "reativa",
 * "isolamento", "temperatura".
 */
export type IdGrandeza = string;

export type DefinicaoGrandeza = {
  id: IdGrandeza;
  rotulo: string;
  unidade: string;
  /** Se o quartil abre alerta, e em que sentido. Nulo = só exibição. */
  alerta: "abaixo" | "fora" | null;
};

const FASES = ["A", "B", "C"] as const;

export function definicaoGrandeza(id: IdGrandeza): DefinicaoGrandeza | null {
  const [base, indice] = id.split(":");
  const n = Number(indice);
  switch (base) {
    case "potencia":
      return { id, rotulo: "Potência ativa", unidade: "kW", alerta: "abaixo" };
    case "energia":
      return { id, rotulo: "Energia do dia (acumulada)", unidade: "kWh", alerta: "abaixo" };
    case "reativa":
      return { id, rotulo: "Potência reativa", unidade: "kvar", alerta: null };
    case "isolamento":
      return { id, rotulo: "Resistência de isolamento", unidade: "kΩ", alerta: null };
    case "temperatura":
      return { id, rotulo: "Temperatura interna", unidade: "°C", alerta: null };
    case "tensaoA":
    case "tensaoB":
    case "tensaoC":
      return { id, rotulo: `Tensão CA fase ${base.slice(-1)}`, unidade: "V", alerta: null };
    case "correnteA":
    case "correnteB":
    case "correnteC":
      return { id, rotulo: `Corrente CA fase ${base.slice(-1)}`, unidade: "A", alerta: "abaixo" };
    case "mpptV":
      return n > 0 ? { id, rotulo: `Tensão CC MPPT ${n}`, unidade: "V", alerta: "fora" } : null;
    case "mpptI":
      return n > 0 ? { id, rotulo: `Corrente MPPT ${n}`, unidade: "A", alerta: "abaixo" } : null;
    case "stringV":
      return n > 0 ? { id, rotulo: `Tensão string ${n}`, unidade: "V", alerta: null } : null;
    case "stringI":
      return n > 0 ? { id, rotulo: `Corrente string ${n}`, unidade: "A", alerta: "abaixo" } : null;
    default:
      return null;
  }
}

function posicao(serie: (number | null)[] | null, indice: number) {
  return serie?.[indice - 1] ?? null;
}

/** Valor da grandeza na leitura (nulo se o modelo não manda o ponto). */
export function valorDaGrandeza(l: LeituraGrandezas, id: IdGrandeza): number | null {
  const [base, indice] = id.split(":");
  const n = Number(indice);
  switch (base) {
    case "potencia":
      return l.potenciaAtivaKw;
    case "energia":
      return l.energiaDiaKwh;
    case "reativa":
      return l.potenciaReativaKvar;
    case "isolamento":
      return l.isolamentoKohm;
    case "temperatura":
      return l.temperaturaInternaC;
    case "tensaoA":
      return l.tensaoFaseA;
    case "tensaoB":
      return l.tensaoFaseB;
    case "tensaoC":
      return l.tensaoFaseC;
    case "correnteA":
      return l.correnteFaseA;
    case "correnteB":
      return l.correnteFaseB;
    case "correnteC":
      return l.correnteFaseC;
    case "mpptV":
      return posicao(l.mpptTensao, n);
    case "mpptI":
      return posicao(l.mpptCorrente, n);
    case "stringV":
      return posicao(l.stringTensao, n);
    case "stringI":
      return posicao(l.stringCorrente, n);
    default:
      return null;
  }
}

/**
 * A leitura entra na base histórica desta grandeza? É o filtro que impede o
 * amanhecer, a noite e a entrada desligada de puxarem o "normal" para baixo.
 */
export function entraNaBase(l: LeituraGrandezas, id: IdGrandeza): boolean {
  const valor = valorDaGrandeza(l, id);
  if (valor === null) return false;
  const [base, indice] = id.split(":");
  const n = Number(indice);
  switch (base) {
    case "potencia":
    case "energia":
      return valor > 0;
    case "correnteA":
    case "correnteB":
    case "correnteC":
    case "mpptI":
    case "stringI":
      return valor > CORRENTE_MINIMA_A;
    case "mpptV":
      return (posicao(l.mpptCorrente, n) ?? 0) > CORRENTE_MINIMA_A;
    case "stringV":
      return (posicao(l.stringCorrente, n) ?? 0) > CORRENTE_MINIMA_A;
    case "tensaoA":
    case "tensaoB":
    case "tensaoC":
      return valor > 0;
    default:
      return true;
  }
}

/** Todas as grandezas que a leitura traz (para montar a base de cada uma). */
export function grandezasDaLeitura(l: LeituraGrandezas): IdGrandeza[] {
  const ids: IdGrandeza[] = [];
  const se = (id: IdGrandeza) => {
    if (valorDaGrandeza(l, id) !== null) ids.push(id);
  };
  se("potencia");
  se("energia");
  for (const f of FASES) se(`tensao${f}`);
  for (const f of FASES) se(`corrente${f}`);
  (l.mpptTensao ?? []).forEach((_, i) => se(`mpptV:${i + 1}`));
  (l.mpptCorrente ?? []).forEach((_, i) => se(`mpptI:${i + 1}`));
  (l.stringTensao ?? []).forEach((_, i) => se(`stringV:${i + 1}`));
  (l.stringCorrente ?? []).forEach((_, i) => se(`stringI:${i + 1}`));
  se("reativa");
  se("isolamento");
  se("temperatura");
  return ids;
}

/** "mpptI:3" e "mpptV:3" são a entrada "mppt:3"; "stringI:5" é "string:5". */
export function entradaDaGrandeza(id: IdGrandeza): string | null {
  const [base, indice] = id.split(":");
  if (base === "mpptI" || base === "mpptV") return `mppt:${indice}`;
  if (base === "stringI" || base === "stringV") return `string:${indice}`;
  return null;
}

// --- Estatística -----------------------------------------------------------------

export type Quartis = {
  n: number;
  minimo: number;
  q1: number;
  mediana: number;
  q3: number;
  maximo: number;
  iqr: number;
  limiteInferior: number;
  limiteSuperior: number;
};

/**
 * Percentil com interpolação linear entre as posições vizinhas (o mesmo
 * método do PERCENTIL / PERCENTILE.INC do Excel), para a equipe poder conferir
 * a conta numa planilha.
 */
export function percentil(ordenados: number[], p: number) {
  if (!ordenados.length) return NaN;
  const pos = (ordenados.length - 1) * p;
  const baixo = Math.floor(pos);
  const alto = Math.ceil(pos);
  return ordenados[baixo] + (ordenados[alto] - ordenados[baixo]) * (pos - baixo);
}

export function calcularQuartis(valores: number[], fatorIqr: number): Quartis | null {
  if (!valores.length) return null;
  const v = [...valores].sort((a, b) => a - b);
  const q1 = percentil(v, 0.25);
  const q3 = percentil(v, 0.75);
  const iqr = q3 - q1;
  return {
    n: v.length,
    minimo: v[0],
    q1,
    mediana: percentil(v, 0.5),
    q3,
    maximo: v[v.length - 1],
    iqr,
    limiteInferior: Math.max(0, q1 - fatorIqr * iqr),
    limiteSuperior: q3 + fatorIqr * iqr,
  };
}

/**
 * Quartis de cada grandeza a partir das leituras de dias ANTERIORES do mesmo
 * horário. Um valor por dia (a unique do banco já garante isso por slot).
 */
export function quartisDoHistorico(
  historico: LeituraGrandezas[],
  fatorIqr: number,
  somente?: IdGrandeza[]
): Map<IdGrandeza, Quartis> {
  const valores = new Map<IdGrandeza, number[]>();
  for (const l of historico) {
    const ids = somente ?? grandezasDaLeitura(l);
    for (const id of ids) {
      if (!entraNaBase(l, id)) continue;
      const lista = valores.get(id) ?? [];
      lista.push(valorDaGrandeza(l, id)!);
      valores.set(id, lista);
    }
  }
  const resultado = new Map<IdGrandeza, Quartis>();
  for (const [id, lista] of valores) {
    const q = calcularQuartis(lista, fatorIqr);
    if (q) resultado.set(id, q);
  }
  return resultado;
}

export type Desvio = {
  id: IdGrandeza;
  sentido: "abaixo" | "acima";
  valor: number;
  quartis: Quartis;
};

/**
 * Desvio do valor atual contra o quartil, se a grandeza alerta e a base tem
 * a carência mínima. A leitura atual passa pelo mesmo filtro da base nos casos
 * em que o filtro diz se a medida faz sentido agora (tensão CC só com corrente
 * na entrada); potência e corrente zeradas têm regras próprias (sem geração,
 * entrada em 0 A) e não são julgadas aqui.
 */
export function desvioDoQuartil(
  atual: LeituraGrandezas,
  id: IdGrandeza,
  quartis: Quartis | undefined,
  minDias: number
): Desvio | null {
  const def = definicaoGrandeza(id);
  if (!def?.alerta || !quartis || quartis.n < minDias) return null;
  const valor = valorDaGrandeza(atual, id);
  if (valor === null) return null;

  const [base] = id.split(":");
  if (base === "mpptV" || base === "stringV") {
    if (!entraNaBase(atual, id)) return null;
  } else if (valor <= 0) {
    return null;
  }

  if (valor < quartis.limiteInferior) return { id, sentido: "abaixo", valor, quartis };
  if (def.alerta === "fora" && valor > quartis.limiteSuperior) {
    return { id, sentido: "acima", valor, quartis };
  }
  return null;
}

/** % do valor contra a mediana do horário (o "quanto do normal"). */
export function percentualDaMediana(valor: number | null, quartis: Quartis | undefined) {
  if (valor === null || !quartis || quartis.mediana <= 0) return null;
  return Math.round((valor / quartis.mediana) * 100);
}
