import type { Database } from "@/lib/database.types";

// Constantes do módulo Segurança, usadas no ERP e no app de campo. Sem nada de
// servidor aqui: o app de campo importa este arquivo e roda offline.

type Enums = Database["public"]["Enums"];
export type RespostaChecklist = Enums["RespostaChecklist"];
export type PapelSeguranca = Enums["PapelSeguranca"];
export type PeriodicidadeChecklist = Enums["PeriodicidadeChecklist"];
export type SituacaoChecklist = Enums["SituacaoChecklist"];

/** Ordem dos botões no preenchimento. */
export const RESPOSTAS: RespostaChecklist[] = ["c", "nc", "na", "ni"];

export const SIGLA_RESPOSTA: Record<RespostaChecklist, string> = {
  c: "C",
  nc: "NC",
  na: "NA",
  ni: "NI",
};

export const ROTULO_RESPOSTA: Record<RespostaChecklist, string> = {
  c: "Conforme",
  nc: "Não conforme",
  na: "Não se aplica",
  ni: "Não inspecionado",
};

/** Legenda mostrada no preenchimento e no PDF. */
export const EXPLICACAO_RESPOSTA: Record<RespostaChecklist, string> = {
  c: "O item foi verificado e está em ordem.",
  nc: "O item foi verificado e tem problema. Escolha o motivo e, se preciso, descreva.",
  na: "O item não existe neste equipamento ou não vale para esta atividade.",
  ni: "Não foi possível verificar o item. Explique o motivo na observação.",
};

export const PAPEIS_ASSINATURA = ["operador", "encarregado", "seguranca", "responsavel_obra"] as const;
export type PapelAssinatura = (typeof PAPEIS_ASSINATURA)[number];

export const ROTULO_ASSINATURA: Record<PapelAssinatura, string> = {
  operador: "Operador / verificador",
  encarregado: "Encarregado da obra",
  seguranca: "Segurança do trabalho",
  responsavel_obra: "Responsável da obra",
};

export const ROTULO_PERIODICIDADE: Record<PeriodicidadeChecklist, string> = {
  diaria: "Diário",
  semanal: "Semanal",
  eventual: "Quando necessário",
};

export const ROTULO_SITUACAO: Record<SituacaoChecklist, string> = {
  conforme: "Conforme",
  pendente: "Não conformidade aberta",
  tratada: "Não conformidade tratada",
};

export const PAPEIS_SEGURANCA: PapelSeguranca[] = ["responsavel_frota", "gestor_sms"];

export const ROTULO_PAPEL_SEGURANCA: Record<PapelSeguranca, string> = {
  responsavel_frota: "Responsável pela frota",
  gestor_sms: "Gestor de SMS",
};

export const DESCRICAO_PAPEL_SEGURANCA: Record<PapelSeguranca, string> = {
  responsavel_frota: "Recebe o alerta de cada item não conforme e registra a tratativa.",
  gestor_sms: "Mantém modelos, motivos e equipamentos, vê todos os checklists e também trata não conformidades.",
};

export const ROTULO_TIPO_VEICULO: Record<Enums["TipoVeiculo"], string> = {
  caminhonete: "Caminhonete",
  van: "Van",
  munck: "Caminhão Munck",
  caminhao: "Caminhão",
  carro_passeio: "Carro de passeio",
  outro: "Veículo",
};

export function codigoChecklist(numero: number | string) {
  return `CK-${String(numero).padStart(5, "0")}`;
}
