import type { PapelAssinatura, PeriodicidadeChecklist, RespostaChecklist } from "@/lib/seguranca";

// Formatos trocados entre o app de campo e as rotas /api/seguranca/campo.

export type ItemPacote = {
  id: string;
  ordem: number;
  secao: string | null;
  texto: string;
  motivos: { id: string; texto: string }[];
};

export type ModeloPacote = {
  id: string;
  codigo: string;
  titulo: string;
  categoria: string;
  /** Ausente em pacote antigo: sem filtro de equipamento. */
  categoriaId?: string | null;
  revisao: string;
  periodicidade: PeriodicidadeChecklist;
  exigeEquipamento: boolean;
  assinaturas: PapelAssinatura[];
  instrucoes: string | null;
  itens: ItemPacote[];
};

export type EquipamentoPacote = {
  /** "v:<id>" para veículo da frota, "e:<id>" para equipamento. */
  chave: string;
  descricao: string;
  /** Nomes das categorias, para mostrar e buscar. */
  categoria: string;
  /** Vazio = aparece em todos os checklists. Ausente em pacote antigo. */
  categoriaIds?: string[];
  identificacao: string | null;
};

/** Tudo o que o aparelho precisa para preencher sem internet. */
export type PacoteCampo = {
  geradoEm: string;
  modelos: ModeloPacote[];
  clientes: { id: string; nome: string }[];
  centrosCusto: { id: string; nome: string; codigo: string | null }[];
  equipamentos: EquipamentoPacote[];
  funcionarios: { id: string; nome: string; cargo: string }[];
};

export type RespostaEnvio = {
  itemId: string;
  resposta: RespostaChecklist;
  motivoIds: string[];
  observacao: string;
};

export type AssinaturaEnvio = {
  papel: PapelAssinatura;
  nome: string;
  funcionarioId: string | null;
  /** PNG em data URL. */
  imagem: string;
  assinadoEm: string;
};

/** Foto tirada ao final, depois das assinaturas, para comprovar quem assinou. */
export type FotoEnvio = {
  /** JPEG em data URL. */
  imagem: string;
  tiradaEm: string;
};

export type ChecklistEnvio = {
  id: string;
  modeloId: string;
  dataReferencia: string;
  clienteId: string | null;
  centroCustoId: string | null;
  /** Chave do pacote ("v:" ou "e:"), ou null com descrição livre. */
  equipamentoChave: string | null;
  equipamentoDescricao: string;
  preenchidoEm: string;
  observacoes: string;
  dispositivo: string;
  respostas: RespostaEnvio[];
  assinaturas: AssinaturaEnvio[];
  /** Ausente em versão antiga do app. */
  foto?: FotoEnvio | null;
};
