export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "14.5"
  }
  public: {
    Tables: {
      ConfiguracaoMonitoramento: {
        Row: {
          atencaoNoDia: number
          atencaoSeguidas: number
          atencaoWhatsapp: boolean
          atualizadoEm: string
          coletasParaNormalizar: number
          diasQuartil: number
          fatorIqr: number
          id: boolean
          minDiasQuartil: number
          slotFimQuartil: number
          slotInicioQuartil: number
        }
        Insert: {
          atencaoNoDia?: number
          atencaoSeguidas?: number
          atencaoWhatsapp?: boolean
          atualizadoEm?: string
          coletasParaNormalizar?: number
          diasQuartil?: number
          fatorIqr?: number
          id?: boolean
          minDiasQuartil?: number
          slotFimQuartil?: number
          slotInicioQuartil?: number
        }
        Update: {
          atencaoNoDia?: number
          atencaoSeguidas?: number
          atencaoWhatsapp?: boolean
          atualizadoEm?: string
          coletasParaNormalizar?: number
          diasQuartil?: number
          fatorIqr?: number
          id?: boolean
          minDiasQuartil?: number
          slotFimQuartil?: number
          slotInicioQuartil?: number
        }
        Relationships: [
        ]
      }
      EquipamentoCategoriaChecklist: {
        Row: {
          categoriaId: string
          equipamentoId: string | null
          id: string
          veiculoId: string | null
        }
        Insert: {
          categoriaId: string
          equipamentoId?: string | null
          id?: string
          veiculoId?: string | null
        }
        Update: {
          categoriaId?: string
          equipamentoId?: string | null
          id?: string
          veiculoId?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "EquipamentoCategoriaChecklist_categoriaId_fkey"
            columns: ["categoriaId"]
            isOneToOne: false
            referencedRelation: "CategoriaChecklist"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "EquipamentoCategoriaChecklist_equipamentoId_fkey"
            columns: ["equipamentoId"]
            isOneToOne: false
            referencedRelation: "EquipamentoSeguranca"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "EquipamentoCategoriaChecklist_veiculoId_fkey"
            columns: ["veiculoId"]
            isOneToOne: false
            referencedRelation: "Veiculo"
            referencedColumns: ["id"]
          },
        ]
      }
      CategoriaChecklist: {
        Row: {
          ativo: boolean
          criadoEm: string
          id: string
          nome: string
        }
        Insert: {
          ativo?: boolean
          criadoEm?: string
          id?: string
          nome: string
        }
        Update: {
          ativo?: boolean
          criadoEm?: string
          id?: string
          nome?: string
        }
        Relationships: [
        ]
      }
      AnexoTratativa: {
        Row: {
          caminho: string
          checklistId: string
          criadoEm: string
          id: string
          nome: string
          tamanho: number
          tipoMime: string
          tratativaId: string
        }
        Insert: {
          caminho: string
          checklistId: string
          criadoEm?: string
          id?: string
          nome: string
          tamanho: number
          tipoMime: string
          tratativaId: string
        }
        Update: {
          caminho?: string
          checklistId?: string
          criadoEm?: string
          id?: string
          nome?: string
          tamanho?: number
          tipoMime?: string
          tratativaId?: string
        }
        Relationships: [
          {
            foreignKeyName: "AnexoTratativa_checklistId_fkey"
            columns: ["checklistId"]
            isOneToOne: false
            referencedRelation: "Checklist"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "AnexoTratativa_tratativaId_fkey"
            columns: ["tratativaId"]
            isOneToOne: false
            referencedRelation: "TratativaItem"
            referencedColumns: ["id"]
          },
        ]
      }
      TratativaItem: {
        Row: {
          autorId: string | null
          checklistId: string
          criadoEm: string
          id: string
          prazo: string | null
          respostaId: string
          situacao: Database["public"]["Enums"]["SituacaoItemNc"]
          texto: string
        }
        Insert: {
          autorId?: string | null
          checklistId: string
          criadoEm?: string
          id?: string
          prazo?: string | null
          respostaId: string
          situacao: Database["public"]["Enums"]["SituacaoItemNc"]
          texto: string
        }
        Update: {
          autorId?: string | null
          checklistId?: string
          criadoEm?: string
          id?: string
          prazo?: string | null
          respostaId?: string
          situacao?: Database["public"]["Enums"]["SituacaoItemNc"]
          texto?: string
        }
        Relationships: [
          {
            foreignKeyName: "TratativaItem_autorId_fkey"
            columns: ["autorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "TratativaItem_checklistId_fkey"
            columns: ["checklistId"]
            isOneToOne: false
            referencedRelation: "Checklist"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "TratativaItem_respostaId_fkey"
            columns: ["respostaId"]
            isOneToOne: false
            referencedRelation: "ChecklistResposta"
            referencedColumns: ["id"]
          },
        ]
      }
      Checklist: {
        Row: {
          autorId: string
          centroCustoId: string | null
          clienteId: string | null
          dataReferencia: string
          dispositivo: string | null
          equipamentoDescricao: string | null
          equipamentoId: string | null
          fotoCaminho: string | null
          fotoEm: string | null
          id: string
          modeloCodigo: string
          modeloId: string
          modeloRevisao: string
          modeloTitulo: string
          numero: number
          observacoes: string | null
          preenchidoEm: string
          recebidoEm: string
          situacao: Database["public"]["Enums"]["SituacaoChecklist"]
          totalC: number
          totalNa: number
          totalNc: number
          totalNi: number
          tratadoEm: string | null
          tratadoPorId: string | null
          tratativa: string | null
          veiculoId: string | null
        }
        Insert: {
          autorId: string
          centroCustoId?: string | null
          clienteId?: string | null
          dataReferencia: string
          dispositivo?: string | null
          equipamentoDescricao?: string | null
          equipamentoId?: string | null
          fotoCaminho?: string | null
          fotoEm?: string | null
          id: string
          modeloCodigo: string
          modeloId: string
          modeloRevisao: string
          modeloTitulo: string
          numero?: never
          observacoes?: string | null
          preenchidoEm: string
          recebidoEm?: string
          situacao: Database["public"]["Enums"]["SituacaoChecklist"]
          totalC?: number
          totalNa?: number
          totalNc?: number
          totalNi?: number
          tratadoEm?: string | null
          tratadoPorId?: string | null
          tratativa?: string | null
          veiculoId?: string | null
        }
        Update: {
          autorId?: string
          centroCustoId?: string | null
          clienteId?: string | null
          dataReferencia?: string
          dispositivo?: string | null
          equipamentoDescricao?: string | null
          equipamentoId?: string | null
          fotoCaminho?: string | null
          fotoEm?: string | null
          id?: string
          modeloCodigo?: string
          modeloId?: string
          modeloRevisao?: string
          modeloTitulo?: string
          numero?: never
          observacoes?: string | null
          preenchidoEm?: string
          recebidoEm?: string
          situacao?: Database["public"]["Enums"]["SituacaoChecklist"]
          totalC?: number
          totalNa?: number
          totalNc?: number
          totalNi?: number
          tratadoEm?: string | null
          tratadoPorId?: string | null
          tratativa?: string | null
          veiculoId?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "Checklist_autorId_fkey"
            columns: ["autorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Checklist_centroCustoId_fkey"
            columns: ["centroCustoId"]
            isOneToOne: false
            referencedRelation: "CentroCusto"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Checklist_clienteId_fkey"
            columns: ["clienteId"]
            isOneToOne: false
            referencedRelation: "Cliente"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Checklist_equipamentoId_fkey"
            columns: ["equipamentoId"]
            isOneToOne: false
            referencedRelation: "EquipamentoSeguranca"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Checklist_modeloId_fkey"
            columns: ["modeloId"]
            isOneToOne: false
            referencedRelation: "ModeloChecklist"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Checklist_tratadoPorId_fkey"
            columns: ["tratadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Checklist_veiculoId_fkey"
            columns: ["veiculoId"]
            isOneToOne: false
            referencedRelation: "Veiculo"
            referencedColumns: ["id"]
          },
        ]
      }
      ChecklistAssinatura: {
        Row: {
          assinadoEm: string
          caminho: string
          checklistId: string
          funcionarioId: string | null
          id: string
          nome: string
          papel: string
        }
        Insert: {
          assinadoEm: string
          caminho: string
          checklistId: string
          funcionarioId?: string | null
          id?: string
          nome: string
          papel: string
        }
        Update: {
          assinadoEm?: string
          caminho?: string
          checklistId?: string
          funcionarioId?: string | null
          id?: string
          nome?: string
          papel?: string
        }
        Relationships: [
          {
            foreignKeyName: "ChecklistAssinatura_checklistId_fkey"
            columns: ["checklistId"]
            isOneToOne: false
            referencedRelation: "Checklist"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ChecklistAssinatura_funcionarioId_fkey"
            columns: ["funcionarioId"]
            isOneToOne: false
            referencedRelation: "Funcionario"
            referencedColumns: ["id"]
          },
        ]
      }
      ChecklistResposta: {
        Row: {
          checklistId: string
          id: string
          itemId: string | null
          motivos: string[]
          ncPrazo: string | null
          ncResolvidaEm: string | null
          ncResolvidaPorId: string | null
          ncSituacao: Database["public"]["Enums"]["SituacaoItemNc"] | null
          observacao: string | null
          ordem: number
          resposta: Database["public"]["Enums"]["RespostaChecklist"]
          secao: string | null
          textoItem: string
        }
        Insert: {
          checklistId: string
          id?: string
          itemId?: string | null
          motivos?: string[]
          ncPrazo?: string | null
          ncResolvidaEm?: string | null
          ncResolvidaPorId?: string | null
          ncSituacao?: Database["public"]["Enums"]["SituacaoItemNc"] | null
          observacao?: string | null
          ordem: number
          resposta: Database["public"]["Enums"]["RespostaChecklist"]
          secao?: string | null
          textoItem: string
        }
        Update: {
          checklistId?: string
          id?: string
          itemId?: string | null
          motivos?: string[]
          ncPrazo?: string | null
          ncResolvidaEm?: string | null
          ncResolvidaPorId?: string | null
          ncSituacao?: Database["public"]["Enums"]["SituacaoItemNc"] | null
          observacao?: string | null
          ordem?: number
          resposta?: Database["public"]["Enums"]["RespostaChecklist"]
          secao?: string | null
          textoItem?: string
        }
        Relationships: [
          {
            foreignKeyName: "ChecklistResposta_checklistId_fkey"
            columns: ["checklistId"]
            isOneToOne: false
            referencedRelation: "Checklist"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ChecklistResposta_itemId_fkey"
            columns: ["itemId"]
            isOneToOne: false
            referencedRelation: "ModeloChecklistItem"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ChecklistResposta_ncResolvidaPorId_fkey"
            columns: ["ncResolvidaPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      EquipamentoSeguranca: {
        Row: {
          ativo: boolean
          categoria: string | null
          criadoEm: string
          criadoPorId: string | null
          descricao: string
          id: string
          identificacao: string | null
        }
        Insert: {
          ativo?: boolean
          categoria?: string | null
          criadoEm?: string
          criadoPorId?: string | null
          descricao: string
          id?: string
          identificacao?: string | null
        }
        Update: {
          ativo?: boolean
          categoria?: string | null
          criadoEm?: string
          criadoPorId?: string | null
          descricao?: string
          id?: string
          identificacao?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "EquipamentoSeguranca_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      ModeloChecklist: {
        Row: {
          assinaturas: string[]
          ativo: boolean
          atualizadoEm: string
          categoria: string
          categoriaId: string | null
          codigo: string
          criadoEm: string
          exigeEquipamento: boolean
          id: string
          instrucoes: string | null
          periodicidade: Database["public"]["Enums"]["PeriodicidadeChecklist"]
          revisao: string
          tipo: Database["public"]["Enums"]["TipoFormularioSeguranca"]
          titulo: string
        }
        Insert: {
          assinaturas?: string[]
          ativo?: boolean
          atualizadoEm?: string
          categoria: string
          categoriaId?: string | null
          codigo: string
          criadoEm?: string
          exigeEquipamento?: boolean
          id?: string
          instrucoes?: string | null
          periodicidade?: Database["public"]["Enums"]["PeriodicidadeChecklist"]
          revisao?: string
          tipo?: Database["public"]["Enums"]["TipoFormularioSeguranca"]
          titulo: string
        }
        Update: {
          assinaturas?: string[]
          ativo?: boolean
          atualizadoEm?: string
          categoria?: string
          categoriaId?: string | null
          codigo?: string
          criadoEm?: string
          exigeEquipamento?: boolean
          id?: string
          instrucoes?: string | null
          periodicidade?: Database["public"]["Enums"]["PeriodicidadeChecklist"]
          revisao?: string
          tipo?: Database["public"]["Enums"]["TipoFormularioSeguranca"]
          titulo?: string
        }
        Relationships: [
          {
            foreignKeyName: "ModeloChecklist_categoriaId_fkey"
            columns: ["categoriaId"]
            isOneToOne: false
            referencedRelation: "CategoriaChecklist"
            referencedColumns: ["id"]
          },
        ]
      }
      ModeloChecklistItem: {
        Row: {
          ativo: boolean
          criadoEm: string
          id: string
          modeloId: string
          ordem: number
          secao: string | null
          texto: string
        }
        Insert: {
          ativo?: boolean
          criadoEm?: string
          id?: string
          modeloId: string
          ordem: number
          secao?: string | null
          texto: string
        }
        Update: {
          ativo?: boolean
          criadoEm?: string
          id?: string
          modeloId?: string
          ordem?: number
          secao?: string | null
          texto?: string
        }
        Relationships: [
          {
            foreignKeyName: "ModeloChecklistItem_modeloId_fkey"
            columns: ["modeloId"]
            isOneToOne: false
            referencedRelation: "ModeloChecklist"
            referencedColumns: ["id"]
          },
        ]
      }
      MotivoNaoConformidade: {
        Row: {
          ativo: boolean
          criadoEm: string
          id: string
          itemId: string
          ordem: number
          texto: string
        }
        Insert: {
          ativo?: boolean
          criadoEm?: string
          id?: string
          itemId: string
          ordem?: number
          texto: string
        }
        Update: {
          ativo?: boolean
          criadoEm?: string
          id?: string
          itemId?: string
          ordem?: number
          texto?: string
        }
        Relationships: [
          {
            foreignKeyName: "MotivoNaoConformidade_itemId_fkey"
            columns: ["itemId"]
            isOneToOne: false
            referencedRelation: "ModeloChecklistItem"
            referencedColumns: ["id"]
          },
        ]
      }
      NotificacaoSeguranca: {
        Row: {
          checklistId: string | null
          criadoEm: string
          detalhe: string | null
          geradaPorId: string | null
          id: string
          lidaEm: string | null
          referencia: string
          tipo: Database["public"]["Enums"]["TipoNotificacaoSeguranca"]
          titulo: string
          usuarioId: string
        }
        Insert: {
          checklistId?: string | null
          criadoEm?: string
          detalhe?: string | null
          geradaPorId?: string | null
          id?: string
          lidaEm?: string | null
          referencia: string
          tipo: Database["public"]["Enums"]["TipoNotificacaoSeguranca"]
          titulo: string
          usuarioId: string
        }
        Update: {
          checklistId?: string | null
          criadoEm?: string
          detalhe?: string | null
          geradaPorId?: string | null
          id?: string
          lidaEm?: string | null
          referencia?: string
          tipo?: Database["public"]["Enums"]["TipoNotificacaoSeguranca"]
          titulo?: string
          usuarioId?: string
        }
        Relationships: [
          {
            foreignKeyName: "NotificacaoSeguranca_checklistId_fkey"
            columns: ["checklistId"]
            isOneToOne: false
            referencedRelation: "Checklist"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "NotificacaoSeguranca_geradaPorId_fkey"
            columns: ["geradaPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "NotificacaoSeguranca_usuarioId_fkey"
            columns: ["usuarioId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      PapelUsuarioSeguranca: {
        Row: {
          criadoEm: string
          criadoPorId: string | null
          id: string
          papel: Database["public"]["Enums"]["PapelSeguranca"]
          usuarioId: string
        }
        Insert: {
          criadoEm?: string
          criadoPorId?: string | null
          id?: string
          papel: Database["public"]["Enums"]["PapelSeguranca"]
          usuarioId: string
        }
        Update: {
          criadoEm?: string
          criadoPorId?: string | null
          id?: string
          papel?: Database["public"]["Enums"]["PapelSeguranca"]
          usuarioId?: string
        }
        Relationships: [
          {
            foreignKeyName: "PapelUsuarioSeguranca_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "PapelUsuarioSeguranca_usuarioId_fkey"
            columns: ["usuarioId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      AlertaInversor: {
        Row: {
          abertoEm: string
          chave: string
          gravidade: string
          id: string
          inversorMonitoradoId: string
          mensagem: string
          notificadoEm: string | null
          resolvidoEm: string | null
          seguidas: number
          vezes: number
          vistoEm: string
        }
        Insert: {
          abertoEm?: string
          chave: string
          gravidade: string
          id?: string
          inversorMonitoradoId: string
          mensagem: string
          notificadoEm?: string | null
          resolvidoEm?: string | null
          seguidas?: number
          vezes?: number
          vistoEm?: string
        }
        Update: {
          abertoEm?: string
          chave?: string
          gravidade?: string
          id?: string
          inversorMonitoradoId?: string
          mensagem?: string
          notificadoEm?: string | null
          resolvidoEm?: string | null
          seguidas?: number
          vezes?: number
          vistoEm?: string
        }
        Relationships: [
          {
            foreignKeyName: "AlertaInversor_inversorMonitoradoId_fkey"
            columns: ["inversorMonitoradoId"]
            isOneToOne: false
            referencedRelation: "InversorMonitorado"
            referencedColumns: ["id"]
          },
        ]
      }
      AlertaUsina: {
        Row: {
          abertoEm: string
          chamadoId: string | null
          id: string
          mensagem: string
          referencia: string
          resolvidoEm: string | null
          situacao: Database["public"]["Enums"]["SituacaoAlertaUsina"]
          tipo: Database["public"]["Enums"]["TipoAlertaUsina"]
          ultimaNotificacaoEm: string | null
          usinaMonitoradaId: string
          valorObservado: number | null
          valorReferencia: number | null
        }
        Insert: {
          abertoEm?: string
          chamadoId?: string | null
          id?: string
          mensagem: string
          referencia: string
          resolvidoEm?: string | null
          situacao?: Database["public"]["Enums"]["SituacaoAlertaUsina"]
          tipo: Database["public"]["Enums"]["TipoAlertaUsina"]
          ultimaNotificacaoEm?: string | null
          usinaMonitoradaId: string
          valorObservado?: number | null
          valorReferencia?: number | null
        }
        Update: {
          abertoEm?: string
          chamadoId?: string | null
          id?: string
          mensagem?: string
          referencia?: string
          resolvidoEm?: string | null
          situacao?: Database["public"]["Enums"]["SituacaoAlertaUsina"]
          tipo?: Database["public"]["Enums"]["TipoAlertaUsina"]
          ultimaNotificacaoEm?: string | null
          usinaMonitoradaId?: string
          valorObservado?: number | null
          valorReferencia?: number | null
        }
        Relationships: [
          {
            foreignKeyName: "AlertaUsina_chamadoId_fkey"
            columns: ["chamadoId"]
            isOneToOne: false
            referencedRelation: "Chamado"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "AlertaUsina_usinaMonitoradaId_fkey"
            columns: ["usinaMonitoradaId"]
            isOneToOne: false
            referencedRelation: "UsinaMonitorada"
            referencedColumns: ["id"]
          },
        ]
      }
      AlteracaoProgramacao: {
        Row: {
          alteradoEm: string
          alteradoPorId: string | null
          campo: string
          id: string
          motoristaAnteriorId: string | null
          programacaoId: string
          publicadaEm: string | null
          valorAnterior: string | null
          valorNovo: string | null
        }
        Insert: {
          alteradoEm?: string
          alteradoPorId?: string | null
          campo: string
          id?: string
          motoristaAnteriorId?: string | null
          programacaoId: string
          publicadaEm?: string | null
          valorAnterior?: string | null
          valorNovo?: string | null
        }
        Update: {
          alteradoEm?: string
          alteradoPorId?: string | null
          campo?: string
          id?: string
          motoristaAnteriorId?: string | null
          programacaoId?: string
          publicadaEm?: string | null
          valorAnterior?: string | null
          valorNovo?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "AlteracaoProgramacao_alteradoPorId_fkey"
            columns: ["alteradoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "AlteracaoProgramacao_motoristaAnteriorId_fkey"
            columns: ["motoristaAnteriorId"]
            isOneToOne: false
            referencedRelation: "Funcionario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "AlteracaoProgramacao_programacaoId_fkey"
            columns: ["programacaoId"]
            isOneToOne: false
            referencedRelation: "ProgramacaoDiaria"
            referencedColumns: ["id"]
          },
        ]
      }
      Anexo: {
        Row: {
          criadoEm: string
          enviadoPorId: string
          id: string
          nomeArquivo: string
          oportunidadeId: string
          tipo: string | null
          url: string
        }
        Insert: {
          criadoEm?: string
          enviadoPorId: string
          id?: string
          nomeArquivo: string
          oportunidadeId: string
          tipo?: string | null
          url: string
        }
        Update: {
          criadoEm?: string
          enviadoPorId?: string
          id?: string
          nomeArquivo?: string
          oportunidadeId?: string
          tipo?: string | null
          url?: string
        }
        Relationships: [
          {
            foreignKeyName: "Anexo_enviadoPorId_fkey"
            columns: ["enviadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Anexo_oportunidadeId_fkey"
            columns: ["oportunidadeId"]
            isOneToOne: false
            referencedRelation: "Oportunidade"
            referencedColumns: ["id"]
          },
        ]
      }
      AnexoChamado: {
        Row: {
          caminho: string
          chamadoId: string
          criadoEm: string
          enviadoPorId: string
          id: string
          nomeArquivo: string
          tamanho: number | null
          tipoMime: string | null
        }
        Insert: {
          caminho: string
          chamadoId: string
          criadoEm?: string
          enviadoPorId: string
          id?: string
          nomeArquivo: string
          tamanho?: number | null
          tipoMime?: string | null
        }
        Update: {
          caminho?: string
          chamadoId?: string
          criadoEm?: string
          enviadoPorId?: string
          id?: string
          nomeArquivo?: string
          tamanho?: number | null
          tipoMime?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "AnexoChamado_chamadoId_fkey"
            columns: ["chamadoId"]
            isOneToOne: false
            referencedRelation: "Chamado"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "AnexoChamado_enviadoPorId_fkey"
            columns: ["enviadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      AnexoMensagem: {
        Row: {
          caminho: string
          criadoEm: string
          id: string
          mensagemId: string
          nomeArquivo: string
          tamanho: number | null
          tipoMime: string | null
        }
        Insert: {
          caminho: string
          criadoEm?: string
          id?: string
          mensagemId: string
          nomeArquivo: string
          tamanho?: number | null
          tipoMime?: string | null
        }
        Update: {
          caminho?: string
          criadoEm?: string
          id?: string
          mensagemId?: string
          nomeArquivo?: string
          tamanho?: number | null
          tipoMime?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "AnexoMensagem_mensagemId_fkey"
            columns: ["mensagemId"]
            isOneToOne: false
            referencedRelation: "Mensagem"
            referencedColumns: ["id"]
          },
        ]
      }
      Aprovacao: {
        Row: {
          anexoCaminho: string | null
          anexoNome: string | null
          itensRecusados: string[]
          aprovadorId: string
          comentario: string | null
          decididoEm: string
          decisao: Database["public"]["Enums"]["DecisaoAprovacao"]
          id: string
          nivel: Database["public"]["Enums"]["NivelAlcada"]
          proprioRequisitante: boolean
          requisicaoId: string
          rodada: number
          valorTotal: number
        }
        Insert: {
          anexoCaminho?: string | null
          anexoNome?: string | null
          itensRecusados?: string[]
          aprovadorId: string
          comentario?: string | null
          decididoEm?: string
          decisao: Database["public"]["Enums"]["DecisaoAprovacao"]
          id?: string
          nivel: Database["public"]["Enums"]["NivelAlcada"]
          proprioRequisitante?: boolean
          requisicaoId: string
          rodada: number
          valorTotal: number
        }
        Update: {
          anexoCaminho?: string | null
          anexoNome?: string | null
          itensRecusados?: string[]
          aprovadorId?: string
          comentario?: string | null
          decididoEm?: string
          decisao?: Database["public"]["Enums"]["DecisaoAprovacao"]
          id?: string
          nivel?: Database["public"]["Enums"]["NivelAlcada"]
          proprioRequisitante?: boolean
          requisicaoId?: string
          rodada?: number
          valorTotal?: number
        }
        Relationships: [
          {
            foreignKeyName: "Aprovacao_aprovadorId_fkey"
            columns: ["aprovadorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Aprovacao_requisicaoId_fkey"
            columns: ["requisicaoId"]
            isOneToOne: false
            referencedRelation: "Requisicao"
            referencedColumns: ["id"]
          },
        ]
      }
      Chamado: {
        Row: {
          abertoEm: string
          atualizadoEm: string
          clienteId: string
          concluidoEm: string | null
          criadoEm: string
          criadoPorId: string | null
          descricao: string | null
          estagio: Database["public"]["Enums"]["EstagioChamado"]
          id: string
          numero: number
          obraId: string | null
          prazoLimite: string
          primeiraAcaoResponsavelEm: string | null
          prioridade: Database["public"]["Enums"]["PrioridadeChamado"]
          protocoloConcessionaria: string | null
          responsavelId: string
          solucao: string | null
          tipoProblemaId: string
          titulo: string
          ultimaAcaoResponsavelEm: string | null
          unidadeConsumidoraId: string | null
        }
        Insert: {
          abertoEm?: string
          atualizadoEm?: string
          clienteId: string
          concluidoEm?: string | null
          criadoEm?: string
          criadoPorId?: string | null
          descricao?: string | null
          estagio?: Database["public"]["Enums"]["EstagioChamado"]
          id?: string
          numero?: number
          obraId?: string | null
          prazoLimite: string
          primeiraAcaoResponsavelEm?: string | null
          prioridade?: Database["public"]["Enums"]["PrioridadeChamado"]
          protocoloConcessionaria?: string | null
          responsavelId: string
          solucao?: string | null
          tipoProblemaId: string
          titulo: string
          ultimaAcaoResponsavelEm?: string | null
          unidadeConsumidoraId?: string | null
        }
        Update: {
          abertoEm?: string
          atualizadoEm?: string
          clienteId?: string
          concluidoEm?: string | null
          criadoEm?: string
          criadoPorId?: string | null
          descricao?: string | null
          estagio?: Database["public"]["Enums"]["EstagioChamado"]
          id?: string
          numero?: number
          obraId?: string | null
          prazoLimite?: string
          primeiraAcaoResponsavelEm?: string | null
          prioridade?: Database["public"]["Enums"]["PrioridadeChamado"]
          protocoloConcessionaria?: string | null
          responsavelId?: string
          solucao?: string | null
          tipoProblemaId?: string
          titulo?: string
          ultimaAcaoResponsavelEm?: string | null
          unidadeConsumidoraId?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "Chamado_clienteId_fkey"
            columns: ["clienteId"]
            isOneToOne: false
            referencedRelation: "Cliente"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Chamado_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Chamado_obraId_fkey"
            columns: ["obraId"]
            isOneToOne: false
            referencedRelation: "Obra"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Chamado_responsavelId_fkey"
            columns: ["responsavelId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Chamado_tipoProblemaId_fkey"
            columns: ["tipoProblemaId"]
            isOneToOne: false
            referencedRelation: "TipoProblemaPosVenda"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Chamado_unidadeConsumidoraId_fkey"
            columns: ["unidadeConsumidoraId"]
            isOneToOne: false
            referencedRelation: "UnidadeConsumidora"
            referencedColumns: ["id"]
          },
        ]
      }
      Cliente: {
        Row: {
          atualizadoEm: string
          cidade: string | null
          cnpj: string
          contato: string | null
          criadoEm: string
          criadoPorId: string | null
          email: string | null
          endereco: string | null
          id: string
          manutencaoFim: string | null
          manutencaoInicio: string | null
          observacoes: string | null
          ramo: Database["public"]["Enums"]["RamoCliente"]
          razaoSocial: string
          telefone: string | null
          uf: string | null
        }
        Insert: {
          atualizadoEm?: string
          cidade?: string | null
          cnpj: string
          contato?: string | null
          criadoEm?: string
          criadoPorId?: string | null
          email?: string | null
          endereco?: string | null
          id?: string
          manutencaoFim?: string | null
          manutencaoInicio?: string | null
          observacoes?: string | null
          ramo?: Database["public"]["Enums"]["RamoCliente"]
          razaoSocial: string
          telefone?: string | null
          uf?: string | null
        }
        Update: {
          atualizadoEm?: string
          cidade?: string | null
          cnpj?: string
          contato?: string | null
          criadoEm?: string
          criadoPorId?: string | null
          email?: string | null
          endereco?: string | null
          id?: string
          manutencaoFim?: string | null
          manutencaoInicio?: string | null
          observacoes?: string | null
          ramo?: Database["public"]["Enums"]["RamoCliente"]
          razaoSocial?: string
          telefone?: string | null
          uf?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "Cliente_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      Concessionaria: {
        Row: {
          ativo: boolean
          criadoEm: string
          id: string
          nome: string
          sigla: string | null
          uf: string | null
        }
        Insert: {
          ativo?: boolean
          criadoEm?: string
          id?: string
          nome: string
          sigla?: string | null
          uf?: string | null
        }
        Update: {
          ativo?: boolean
          criadoEm?: string
          id?: string
          nome?: string
          sigla?: string | null
          uf?: string | null
        }
        Relationships: []
      }
      ContatoCliente: {
        Row: {
          cargo: string | null
          clienteId: string
          email: string | null
          id: string
          nome: string
          telefone: string | null
        }
        Insert: {
          cargo?: string | null
          clienteId: string
          email?: string | null
          id?: string
          nome: string
          telefone?: string | null
        }
        Update: {
          cargo?: string | null
          clienteId?: string
          email?: string | null
          id?: string
          nome?: string
          telefone?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "ContatoCliente_clienteId_fkey"
            columns: ["clienteId"]
            isOneToOne: false
            referencedRelation: "Cliente"
            referencedColumns: ["id"]
          },
        ]
      }
      Conversa: {
        Row: {
          criadaEm: string
          criadaPorId: string
          id: string
          obraId: string | null
          tipo: Database["public"]["Enums"]["TipoConversa"]
          titulo: string | null
        }
        Insert: {
          criadaEm?: string
          criadaPorId: string
          id?: string
          obraId?: string | null
          tipo: Database["public"]["Enums"]["TipoConversa"]
          titulo?: string | null
        }
        Update: {
          criadaEm?: string
          criadaPorId?: string
          id?: string
          obraId?: string | null
          tipo?: Database["public"]["Enums"]["TipoConversa"]
          titulo?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "Conversa_criadaPorId_fkey"
            columns: ["criadaPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Conversa_obraId_fkey"
            columns: ["obraId"]
            isOneToOne: false
            referencedRelation: "Obra"
            referencedColumns: ["id"]
          },
        ]
      }
      ConversaWhatsapp: {
        Row: {
          arquivadaEm: string | null
          arquivadaPorId: string | null
          atualizadoEm: string
          chamadoAtivoId: string | null
          clienteId: string | null
          contatoClienteId: string | null
          criadoEm: string
          donoId: string | null
          id: string
          iniciadaAtivamenteEm: string | null
          nomePerfil: string | null
          pendente: boolean
          telefone: string
          telefoneExibicao: string
          ultimaMensagemDirecao:
            | Database["public"]["Enums"]["DirecaoMensagemWhatsapp"]
            | null
          ultimaMensagemEm: string | null
        }
        Insert: {
          arquivadaEm?: string | null
          arquivadaPorId?: string | null
          atualizadoEm?: string
          chamadoAtivoId?: string | null
          clienteId?: string | null
          contatoClienteId?: string | null
          criadoEm?: string
          donoId?: string | null
          id?: string
          iniciadaAtivamenteEm?: string | null
          nomePerfil?: string | null
          pendente?: boolean
          telefone: string
          telefoneExibicao: string
          ultimaMensagemDirecao?:
            | Database["public"]["Enums"]["DirecaoMensagemWhatsapp"]
            | null
          ultimaMensagemEm?: string | null
        }
        Update: {
          arquivadaEm?: string | null
          arquivadaPorId?: string | null
          atualizadoEm?: string
          chamadoAtivoId?: string | null
          clienteId?: string | null
          contatoClienteId?: string | null
          criadoEm?: string
          donoId?: string | null
          id?: string
          iniciadaAtivamenteEm?: string | null
          nomePerfil?: string | null
          pendente?: boolean
          telefone?: string
          telefoneExibicao?: string
          ultimaMensagemDirecao?:
            | Database["public"]["Enums"]["DirecaoMensagemWhatsapp"]
            | null
          ultimaMensagemEm?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "ConversaWhatsapp_arquivadaPorId_fkey"
            columns: ["arquivadaPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ConversaWhatsapp_chamadoAtivoId_fkey"
            columns: ["chamadoAtivoId"]
            isOneToOne: false
            referencedRelation: "Chamado"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ConversaWhatsapp_clienteId_fkey"
            columns: ["clienteId"]
            isOneToOne: false
            referencedRelation: "Cliente"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ConversaWhatsapp_contatoClienteId_fkey"
            columns: ["contatoClienteId"]
            isOneToOne: false
            referencedRelation: "ContatoCliente"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ConversaWhatsapp_donoId_fkey"
            columns: ["donoId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      CentroCusto: {
        Row: {
          ativo: boolean
          codigo: string | null
          criadoEm: string
          criadoPorId: string | null
          descricao: string | null
          id: string
          nome: string
        }
        Insert: {
          ativo?: boolean
          codigo?: string | null
          criadoEm?: string
          criadoPorId?: string | null
          descricao?: string | null
          id?: string
          nome: string
        }
        Update: {
          ativo?: boolean
          codigo?: string | null
          criadoEm?: string
          criadoPorId?: string | null
          descricao?: string | null
          id?: string
          nome?: string
        }
        Relationships: [
          {
            foreignKeyName: "CentroCusto_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      Cotacao: {
        Row: {
          clienteId: string | null
          empresaId: string | null
          faturadoCliente: boolean
          autorizacaoCaminho: string | null
          autorizacaoNome: string | null
          formaPagamento: Database["public"]["Enums"]["FormaPagamento"] | null
          prazoPagamentoDias: number | null
          parcelas: number | null
          aliquotaDifal: number | null
          coletaPropria: boolean
          condicaoPagamento: string
          criadoEm: string
          criadoPorId: string | null
          fornecedorId: string
          frete: Database["public"]["Enums"]["ModalidadeFrete"]
          id: string
          incideDifal: boolean
          observacoes: string | null
          prazoEntregaDias: number | null
          requisicaoId: string
          ufOrigem: string | null
          valorDesconto: number
          valorDifal: number
          valorFrete: number
          vendedor: string | null
        }
        Insert: {
          clienteId?: string | null
          empresaId?: string | null
          faturadoCliente?: boolean
          autorizacaoCaminho?: string | null
          autorizacaoNome?: string | null
          formaPagamento?: Database["public"]["Enums"]["FormaPagamento"] | null
          prazoPagamentoDias?: number | null
          parcelas?: number | null
          aliquotaDifal?: number | null
          coletaPropria?: boolean
          condicaoPagamento: string
          criadoEm?: string
          criadoPorId?: string | null
          fornecedorId: string
          frete?: Database["public"]["Enums"]["ModalidadeFrete"]
          id?: string
          incideDifal?: boolean
          observacoes?: string | null
          prazoEntregaDias?: number | null
          requisicaoId: string
          ufOrigem?: string | null
          valorDesconto?: number
          valorDifal?: number
          valorFrete?: number
          vendedor?: string | null
        }
        Update: {
          clienteId?: string | null
          empresaId?: string | null
          faturadoCliente?: boolean
          autorizacaoCaminho?: string | null
          autorizacaoNome?: string | null
          formaPagamento?: Database["public"]["Enums"]["FormaPagamento"] | null
          prazoPagamentoDias?: number | null
          parcelas?: number | null
          aliquotaDifal?: number | null
          coletaPropria?: boolean
          condicaoPagamento?: string
          criadoEm?: string
          criadoPorId?: string | null
          fornecedorId?: string
          frete?: Database["public"]["Enums"]["ModalidadeFrete"]
          id?: string
          incideDifal?: boolean
          observacoes?: string | null
          prazoEntregaDias?: number | null
          requisicaoId?: string
          ufOrigem?: string | null
          valorDesconto?: number
          valorDifal?: number
          valorFrete?: number
          vendedor?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "Cotacao_clienteId_fkey"
            columns: ["clienteId"]
            isOneToOne: false
            referencedRelation: "Cliente"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Cotacao_empresaId_fkey"
            columns: ["empresaId"]
            isOneToOne: false
            referencedRelation: "EmpresaGrupo"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Cotacao_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Cotacao_fornecedorId_fkey"
            columns: ["fornecedorId"]
            isOneToOne: false
            referencedRelation: "Fornecedor"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Cotacao_requisicaoId_fkey"
            columns: ["requisicaoId"]
            isOneToOne: false
            referencedRelation: "Requisicao"
            referencedColumns: ["id"]
          },
        ]
      }
      CotacaoItem: {
        Row: {
          cotacaoId: string
          id: string
          precoUnitario: number
          requisicaoItemId: string
        }
        Insert: {
          cotacaoId: string
          id?: string
          precoUnitario: number
          requisicaoItemId: string
        }
        Update: {
          cotacaoId?: string
          id?: string
          precoUnitario?: number
          requisicaoItemId?: string
        }
        Relationships: [
          {
            foreignKeyName: "CotacaoItem_cotacaoId_fkey"
            columns: ["cotacaoId"]
            isOneToOne: false
            referencedRelation: "Cotacao"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "CotacaoItem_requisicaoItemId_fkey"
            columns: ["requisicaoItemId"]
            isOneToOne: false
            referencedRelation: "RequisicaoItem"
            referencedColumns: ["id"]
          },
        ]
      }
      DescricaoPadrao: {
        Row: {
          atualizadoEm: string
          criadoEm: string
          criadoPorId: string | null
          id: string
          nome: string
          texto: string
          tipoProposta: Database["public"]["Enums"]["TipoProposta"]
        }
        Insert: {
          atualizadoEm?: string
          criadoEm?: string
          criadoPorId?: string | null
          id?: string
          nome: string
          texto: string
          tipoProposta: Database["public"]["Enums"]["TipoProposta"]
        }
        Update: {
          atualizadoEm?: string
          criadoEm?: string
          criadoPorId?: string | null
          id?: string
          nome?: string
          texto?: string
          tipoProposta?: Database["public"]["Enums"]["TipoProposta"]
        }
        Relationships: [
          {
            foreignKeyName: "DescricaoPadrao_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      EmpresaGrupo: {
        Row: {
          ativo: boolean
          cnpj: string
          criadoEm: string
          criadoPorId: string | null
          id: string
          nomeFantasia: string | null
          razaoSocial: string
          uf: string | null
        }
        Insert: {
          ativo?: boolean
          cnpj: string
          criadoEm?: string
          criadoPorId?: string | null
          id?: string
          nomeFantasia?: string | null
          razaoSocial: string
          uf?: string | null
        }
        Update: {
          ativo?: boolean
          cnpj?: string
          criadoEm?: string
          criadoPorId?: string | null
          id?: string
          nomeFantasia?: string | null
          razaoSocial?: string
          uf?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "EmpresaGrupo_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      EnvioWhatsapp: {
        Row: {
          alertaInversorId: string | null
          alertaUsinaId: string | null
          criadoEm: string
          enviadoEm: string | null
          erro: string | null
          funcionarioId: string | null
          id: string
          mensagem: string
          papel: Database["public"]["Enums"]["PapelDestinatario"]
          status: string
          telefone: string
          tentativas: number
          urgente: boolean
          usuarioId: string | null
        }
        Insert: {
          alertaInversorId?: string | null
          alertaUsinaId?: string | null
          criadoEm?: string
          enviadoEm?: string | null
          erro?: string | null
          funcionarioId?: string | null
          id?: string
          mensagem: string
          papel: Database["public"]["Enums"]["PapelDestinatario"]
          status?: string
          telefone: string
          tentativas?: number
          urgente?: boolean
          usuarioId?: string | null
        }
        Update: {
          alertaInversorId?: string | null
          alertaUsinaId?: string | null
          criadoEm?: string
          enviadoEm?: string | null
          erro?: string | null
          funcionarioId?: string | null
          id?: string
          mensagem?: string
          papel?: Database["public"]["Enums"]["PapelDestinatario"]
          status?: string
          telefone?: string
          tentativas?: number
          urgente?: boolean
          usuarioId?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "EnvioWhatsapp_alertaUsinaId_fkey"
            columns: ["alertaUsinaId"]
            isOneToOne: false
            referencedRelation: "AlertaUsina"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "EnvioWhatsapp_funcionarioId_fkey"
            columns: ["funcionarioId"]
            isOneToOne: false
            referencedRelation: "Funcionario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "EnvioWhatsapp_usuarioId_fkey"
            columns: ["usuarioId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      FalhaUsina: {
        Row: {
          codigo: string
          coletasSemAlarme: number
          descricao: string
          detectadaEm: string
          dispositivo: string | null
          encerradaEm: string | null
          id: string
          severidade: string | null
          usinaMonitoradaId: string
        }
        Insert: {
          codigo: string
          coletasSemAlarme?: number
          descricao: string
          detectadaEm: string
          dispositivo?: string | null
          encerradaEm?: string | null
          id?: string
          severidade?: string | null
          usinaMonitoradaId: string
        }
        Update: {
          codigo?: string
          coletasSemAlarme?: number
          descricao?: string
          detectadaEm?: string
          dispositivo?: string | null
          encerradaEm?: string | null
          id?: string
          severidade?: string | null
          usinaMonitoradaId?: string
        }
        Relationships: [
          {
            foreignKeyName: "FalhaUsina_usinaMonitoradaId_fkey"
            columns: ["usinaMonitoradaId"]
            isOneToOne: false
            referencedRelation: "UsinaMonitorada"
            referencedColumns: ["id"]
          },
        ]
      }
      Fornecedor: {
        Row: {
          ativo: boolean
          cidade: string | null
          cnpj: string | null
          criadoEm: string
          criadoPorId: string | null
          email: string | null
          id: string
          nomeFantasia: string | null
          observacoes: string | null
          razaoSocial: string
          telefone: string | null
          uf: string | null
          vendedor: string | null
        }
        Insert: {
          ativo?: boolean
          cidade?: string | null
          cnpj?: string | null
          criadoEm?: string
          criadoPorId?: string | null
          email?: string | null
          id?: string
          nomeFantasia?: string | null
          observacoes?: string | null
          razaoSocial: string
          telefone?: string | null
          uf?: string | null
          vendedor?: string | null
        }
        Update: {
          ativo?: boolean
          cidade?: string | null
          cnpj?: string | null
          criadoEm?: string
          criadoPorId?: string | null
          email?: string | null
          id?: string
          nomeFantasia?: string | null
          observacoes?: string | null
          razaoSocial?: string
          telefone?: string | null
          uf?: string | null
          vendedor?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "Fornecedor_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      Funcao: {
        Row: {
          ativo: boolean
          atualizadoEm: string
          criadoEm: string
          criadoPorId: string | null
          encargosPercent: number
          id: string
          nome: string
          salarioMensal: number
        }
        Insert: {
          ativo?: boolean
          atualizadoEm?: string
          criadoEm?: string
          criadoPorId?: string | null
          encargosPercent: number
          id?: string
          nome: string
          salarioMensal: number
        }
        Update: {
          ativo?: boolean
          atualizadoEm?: string
          criadoEm?: string
          criadoPorId?: string | null
          encargosPercent?: number
          id?: string
          nome?: string
          salarioMensal?: number
        }
        Relationships: [
          {
            foreignKeyName: "Funcao_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      Funcionario: {
        Row: {
          ativo: boolean
          atualizadoEm: string
          cargo: string
          criadoEm: string
          criadoPorId: string | null
          encargosPercent: number
          funcaoId: string | null
          id: string
          nome: string
          recebeProgramacao: boolean
          salarioMensal: number
          telefone: string | null
        }
        Insert: {
          ativo?: boolean
          atualizadoEm?: string
          cargo: string
          criadoEm?: string
          criadoPorId?: string | null
          encargosPercent: number
          funcaoId?: string | null
          id?: string
          nome: string
          recebeProgramacao?: boolean
          salarioMensal: number
          telefone?: string | null
        }
        Update: {
          ativo?: boolean
          atualizadoEm?: string
          cargo?: string
          criadoEm?: string
          criadoPorId?: string | null
          encargosPercent?: number
          funcaoId?: string | null
          id?: string
          nome?: string
          recebeProgramacao?: boolean
          salarioMensal?: number
          telefone?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "Funcionario_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Funcionario_funcaoId_fkey"
            columns: ["funcaoId"]
            isOneToOne: false
            referencedRelation: "Funcao"
            referencedColumns: ["id"]
          },
        ]
      }
      GrupoAlertaWhatsapp: {
        Row: {
          ativo: boolean
          criadoEm: string
          id: string
          jid: string
          nome: string
        }
        Insert: {
          ativo?: boolean
          criadoEm?: string
          id?: string
          jid: string
          nome: string
        }
        Update: {
          ativo?: boolean
          criadoEm?: string
          id?: string
          jid?: string
          nome?: string
        }
        Relationships: [
        ]
      }
      Indisponibilidade: {
        Row: {
          criadoEm: string
          criadoPorId: string | null
          dataFim: string
          dataInicio: string
          funcionarioId: string | null
          id: string
          motivo: string
          tipo: Database["public"]["Enums"]["TipoIndisponibilidade"]
          veiculoId: string | null
        }
        Insert: {
          criadoEm?: string
          criadoPorId?: string | null
          dataFim: string
          dataInicio: string
          funcionarioId?: string | null
          id?: string
          motivo: string
          tipo: Database["public"]["Enums"]["TipoIndisponibilidade"]
          veiculoId?: string | null
        }
        Update: {
          criadoEm?: string
          criadoPorId?: string | null
          dataFim?: string
          dataInicio?: string
          funcionarioId?: string | null
          id?: string
          motivo?: string
          tipo?: Database["public"]["Enums"]["TipoIndisponibilidade"]
          veiculoId?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "Indisponibilidade_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Indisponibilidade_funcionarioId_fkey"
            columns: ["funcionarioId"]
            isOneToOne: false
            referencedRelation: "Funcionario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Indisponibilidade_veiculoId_fkey"
            columns: ["veiculoId"]
            isOneToOne: false
            referencedRelation: "Veiculo"
            referencedColumns: ["id"]
          },
        ]
      }
      Interacao: {
        Row: {
          criadoEm: string
          data: string
          descricao: string
          id: string
          oportunidadeId: string
          responsavelId: string
          tipo: Database["public"]["Enums"]["TipoInteracao"]
        }
        Insert: {
          criadoEm?: string
          data: string
          descricao: string
          id?: string
          oportunidadeId: string
          responsavelId: string
          tipo: Database["public"]["Enums"]["TipoInteracao"]
        }
        Update: {
          criadoEm?: string
          data?: string
          descricao?: string
          id?: string
          oportunidadeId?: string
          responsavelId?: string
          tipo?: Database["public"]["Enums"]["TipoInteracao"]
        }
        Relationships: [
          {
            foreignKeyName: "Interacao_oportunidadeId_fkey"
            columns: ["oportunidadeId"]
            isOneToOne: false
            referencedRelation: "Oportunidade"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Interacao_responsavelId_fkey"
            columns: ["responsavelId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      InteracaoChamado: {
        Row: {
          chamadoId: string
          criadoEm: string
          data: string
          descricao: string
          direcao: Database["public"]["Enums"]["DirecaoInteracao"]
          id: string
          protocolo: string | null
          responsavelId: string
          tipo: Database["public"]["Enums"]["TipoInteracaoChamado"]
        }
        Insert: {
          chamadoId: string
          criadoEm?: string
          data?: string
          descricao: string
          direcao?: Database["public"]["Enums"]["DirecaoInteracao"]
          id?: string
          protocolo?: string | null
          responsavelId: string
          tipo: Database["public"]["Enums"]["TipoInteracaoChamado"]
        }
        Update: {
          chamadoId?: string
          criadoEm?: string
          data?: string
          descricao?: string
          direcao?: Database["public"]["Enums"]["DirecaoInteracao"]
          id?: string
          protocolo?: string | null
          responsavelId?: string
          tipo?: Database["public"]["Enums"]["TipoInteracaoChamado"]
        }
        Relationships: [
          {
            foreignKeyName: "InteracaoChamado_chamadoId_fkey"
            columns: ["chamadoId"]
            isOneToOne: false
            referencedRelation: "Chamado"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "InteracaoChamado_responsavelId_fkey"
            columns: ["responsavelId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      InversorMonitorado: {
        Row: {
          ativo: boolean
          criadoEm: string
          entradasIgnoradas: string[]
          id: string
          modelo: string | null
          nome: string | null
          numeroSerie: string | null
          psKey: string
          usinaMonitoradaId: string
          verificadoEm: string
        }
        Insert: {
          ativo?: boolean
          criadoEm?: string
          entradasIgnoradas?: string[]
          id?: string
          modelo?: string | null
          nome?: string | null
          numeroSerie?: string | null
          psKey: string
          usinaMonitoradaId: string
          verificadoEm?: string
        }
        Update: {
          ativo?: boolean
          criadoEm?: string
          entradasIgnoradas?: string[]
          id?: string
          modelo?: string | null
          nome?: string | null
          numeroSerie?: string | null
          psKey?: string
          usinaMonitoradaId?: string
          verificadoEm?: string
        }
        Relationships: [
          {
            foreignKeyName: "InversorMonitorado_usinaMonitoradaId_fkey"
            columns: ["usinaMonitoradaId"]
            isOneToOne: false
            referencedRelation: "UsinaMonitorada"
            referencedColumns: ["id"]
          },
        ]
      }
      Kit: {
        Row: {
          atualizadoEm: string
          categoria: string | null
          criadoEm: string
          criadoPorId: string | null
          id: string
          nome: string
        }
        Insert: {
          atualizadoEm?: string
          categoria?: string | null
          criadoEm?: string
          criadoPorId?: string | null
          id?: string
          nome: string
        }
        Update: {
          atualizadoEm?: string
          categoria?: string | null
          criadoEm?: string
          criadoPorId?: string | null
          id?: string
          nome?: string
        }
        Relationships: [
          {
            foreignKeyName: "Kit_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      KitItem: {
        Row: {
          id: string
          kitId: string
          materialId: string
          quantidade: number
        }
        Insert: {
          id?: string
          kitId: string
          materialId: string
          quantidade: number
        }
        Update: {
          id?: string
          kitId?: string
          materialId?: string
          quantidade?: number
        }
        Relationships: [
          {
            foreignKeyName: "KitItem_kitId_fkey"
            columns: ["kitId"]
            isOneToOne: false
            referencedRelation: "Kit"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "KitItem_materialId_fkey"
            columns: ["materialId"]
            isOneToOne: false
            referencedRelation: "Material"
            referencedColumns: ["id"]
          },
        ]
      }
      LeituraHorariaUsina: {
        Row: {
          acusaFalha: boolean
          atualizadoNaPlantaEm: string | null
          coletadoEm: string
          comunicando: boolean
          dataRef: string
          energiaDiaKwh: number | null
          hora: number
          id: string
          online: boolean
          potenciaInstantaneaKw: number | null
          usinaMonitoradaId: string
        }
        Insert: {
          acusaFalha?: boolean
          atualizadoNaPlantaEm?: string | null
          coletadoEm?: string
          comunicando: boolean
          dataRef: string
          energiaDiaKwh?: number | null
          hora: number
          id?: string
          online: boolean
          potenciaInstantaneaKw?: number | null
          usinaMonitoradaId: string
        }
        Update: {
          acusaFalha?: boolean
          atualizadoNaPlantaEm?: string | null
          coletadoEm?: string
          comunicando?: boolean
          dataRef?: string
          energiaDiaKwh?: number | null
          hora?: number
          id?: string
          online?: boolean
          potenciaInstantaneaKw?: number | null
          usinaMonitoradaId?: string
        }
        Relationships: [
          {
            foreignKeyName: "LeituraHorariaUsina_usinaMonitoradaId_fkey"
            columns: ["usinaMonitoradaId"]
            isOneToOne: false
            referencedRelation: "UsinaMonitorada"
            referencedColumns: ["id"]
          },
        ]
      }
      LeituraInversor: {
        Row: {
          coletadoEm: string
          correnteFaseA: number | null
          correnteFaseB: number | null
          correnteFaseC: number | null
          dadoNovo: boolean
          dataRef: string
          energiaDiaKwh: number | null
          energiaMesKwh: number | null
          energiaTotalKwh: number | null
          horaDispositivo: string | null
          id: string
          inversorMonitoradoId: string
          isolamentoKohm: number | null
          mpptCorrente: (number | null)[] | null
          mpptTensao: (number | null)[] | null
          potenciaAtivaKw: number | null
          potenciaReativaKvar: number | null
          slot: number
          statusFalha: number | null
          statusOperacao: number | null
          stringCorrente: (number | null)[] | null
          stringTensao: (number | null)[] | null
          temperaturaInternaC: number | null
          tensaoFaseA: number | null
          tensaoFaseB: number | null
          tensaoFaseC: number | null
        }
        Insert: {
          coletadoEm?: string
          correnteFaseA?: number | null
          correnteFaseB?: number | null
          correnteFaseC?: number | null
          dadoNovo: boolean
          dataRef: string
          energiaDiaKwh?: number | null
          energiaMesKwh?: number | null
          energiaTotalKwh?: number | null
          horaDispositivo?: string | null
          id?: string
          inversorMonitoradoId: string
          isolamentoKohm?: number | null
          mpptCorrente?: (number | null)[] | null
          mpptTensao?: (number | null)[] | null
          potenciaAtivaKw?: number | null
          potenciaReativaKvar?: number | null
          slot: number
          statusFalha?: number | null
          statusOperacao?: number | null
          stringCorrente?: (number | null)[] | null
          stringTensao?: (number | null)[] | null
          temperaturaInternaC?: number | null
          tensaoFaseA?: number | null
          tensaoFaseB?: number | null
          tensaoFaseC?: number | null
        }
        Update: {
          coletadoEm?: string
          correnteFaseA?: number | null
          correnteFaseB?: number | null
          correnteFaseC?: number | null
          dadoNovo?: boolean
          dataRef?: string
          energiaDiaKwh?: number | null
          energiaMesKwh?: number | null
          energiaTotalKwh?: number | null
          horaDispositivo?: string | null
          id?: string
          inversorMonitoradoId?: string
          isolamentoKohm?: number | null
          mpptCorrente?: (number | null)[] | null
          mpptTensao?: (number | null)[] | null
          potenciaAtivaKw?: number | null
          potenciaReativaKvar?: number | null
          slot?: number
          statusFalha?: number | null
          statusOperacao?: number | null
          stringCorrente?: (number | null)[] | null
          stringTensao?: (number | null)[] | null
          temperaturaInternaC?: number | null
          tensaoFaseA?: number | null
          tensaoFaseB?: number | null
          tensaoFaseC?: number | null
        }
        Relationships: [
          {
            foreignKeyName: "LeituraInversor_inversorMonitoradoId_fkey"
            columns: ["inversorMonitoradoId"]
            isOneToOne: false
            referencedRelation: "InversorMonitorado"
            referencedColumns: ["id"]
          },
        ]
      }
      LeituraUsina: {
        Row: {
          coletadoEm: string
          comunicando: boolean
          dataRef: string
          energiaDiaKwh: number | null
          energiaMesKwh: number | null
          fontePotencia: string | null
          id: string
          janela: Database["public"]["Enums"]["JanelaColetaUsina"]
          payload: Json | null
          potenciaInstantaneaKw: number | null
          usinaMonitoradaId: string
        }
        Insert: {
          coletadoEm?: string
          comunicando: boolean
          dataRef: string
          energiaDiaKwh?: number | null
          energiaMesKwh?: number | null
          fontePotencia?: string | null
          id?: string
          janela: Database["public"]["Enums"]["JanelaColetaUsina"]
          payload?: Json | null
          potenciaInstantaneaKw?: number | null
          usinaMonitoradaId: string
        }
        Update: {
          coletadoEm?: string
          comunicando?: boolean
          dataRef?: string
          energiaDiaKwh?: number | null
          energiaMesKwh?: number | null
          fontePotencia?: string | null
          id?: string
          janela?: Database["public"]["Enums"]["JanelaColetaUsina"]
          payload?: Json | null
          potenciaInstantaneaKw?: number | null
          usinaMonitoradaId?: string
        }
        Relationships: [
          {
            foreignKeyName: "LeituraUsina_usinaMonitoradaId_fkey"
            columns: ["usinaMonitoradaId"]
            isOneToOne: false
            referencedRelation: "UsinaMonitorada"
            referencedColumns: ["id"]
          },
        ]
      }
      Material: {
        Row: {
          atualizadoEm: string
          categoria: string
          codigo: string
          criadoEm: string
          criadoPorId: string | null
          custoUnitario: number
          descricao: string
          fornecedor: string | null
          id: string
          unidade: string
        }
        Insert: {
          atualizadoEm?: string
          categoria: string
          codigo: string
          criadoEm?: string
          criadoPorId?: string | null
          custoUnitario: number
          descricao: string
          fornecedor?: string | null
          id?: string
          unidade: string
        }
        Update: {
          atualizadoEm?: string
          categoria?: string
          codigo?: string
          criadoEm?: string
          criadoPorId?: string | null
          custoUnitario?: number
          descricao?: string
          fornecedor?: string | null
          id?: string
          unidade?: string
        }
        Relationships: [
          {
            foreignKeyName: "Material_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      Mensagem: {
        Row: {
          autorId: string
          conversaId: string
          corpo: string | null
          criadaEm: string
          id: string
          removidaEm: string | null
          removidaPorId: string | null
        }
        Insert: {
          autorId: string
          conversaId: string
          corpo?: string | null
          criadaEm?: string
          id?: string
          removidaEm?: string | null
          removidaPorId?: string | null
        }
        Update: {
          autorId?: string
          conversaId?: string
          corpo?: string | null
          criadaEm?: string
          id?: string
          removidaEm?: string | null
          removidaPorId?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "Mensagem_autorId_fkey"
            columns: ["autorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Mensagem_conversaId_fkey"
            columns: ["conversaId"]
            isOneToOne: false
            referencedRelation: "Conversa"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Mensagem_removidaPorId_fkey"
            columns: ["removidaPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      MensagemWhatsapp: {
        Row: {
          busca: unknown
          caminhoStorage: string | null
          chamadoId: string | null
          conteudo: string | null
          conversaId: string
          criadoEm: string
          direcao: Database["public"]["Enums"]["DirecaoMensagemWhatsapp"]
          entregue: boolean
          enviadoPorId: string | null
          erroEnvio: string | null
          id: string
          mensagemExternaId: string | null
          mime: string | null
          nomeArquivo: string | null
          ocultaEm: string | null
          ocultaPorId: string | null
          payload: Json | null
          recebidoEm: string
          tamanho: number | null
          tipo: Database["public"]["Enums"]["TipoMensagemWhatsapp"]
        }
        Insert: {
          busca?: unknown
          caminhoStorage?: string | null
          chamadoId?: string | null
          conteudo?: string | null
          conversaId: string
          criadoEm?: string
          direcao: Database["public"]["Enums"]["DirecaoMensagemWhatsapp"]
          entregue?: boolean
          enviadoPorId?: string | null
          erroEnvio?: string | null
          id?: string
          mensagemExternaId?: string | null
          mime?: string | null
          nomeArquivo?: string | null
          ocultaEm?: string | null
          ocultaPorId?: string | null
          payload?: Json | null
          recebidoEm?: string
          tamanho?: number | null
          tipo?: Database["public"]["Enums"]["TipoMensagemWhatsapp"]
        }
        Update: {
          busca?: unknown
          caminhoStorage?: string | null
          chamadoId?: string | null
          conteudo?: string | null
          conversaId?: string
          criadoEm?: string
          direcao?: Database["public"]["Enums"]["DirecaoMensagemWhatsapp"]
          entregue?: boolean
          enviadoPorId?: string | null
          erroEnvio?: string | null
          id?: string
          mensagemExternaId?: string | null
          mime?: string | null
          nomeArquivo?: string | null
          ocultaEm?: string | null
          ocultaPorId?: string | null
          payload?: Json | null
          recebidoEm?: string
          tamanho?: number | null
          tipo?: Database["public"]["Enums"]["TipoMensagemWhatsapp"]
        }
        Relationships: [
          {
            foreignKeyName: "MensagemWhatsapp_chamadoId_fkey"
            columns: ["chamadoId"]
            isOneToOne: false
            referencedRelation: "Chamado"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "MensagemWhatsapp_conversaId_fkey"
            columns: ["conversaId"]
            isOneToOne: false
            referencedRelation: "ConversaWhatsapp"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "MensagemWhatsapp_enviadoPorId_fkey"
            columns: ["enviadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "MensagemWhatsapp_ocultaPorId_fkey"
            columns: ["ocultaPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      NotificacaoMonitoramento: {
        Row: {
          alertaInversorId: string | null
          alertaUsinaId: string | null
          criadaEm: string
          id: string
          lidaEm: string | null
          referencia: string
          titulo: string
          usuarioId: string
        }
        Insert: {
          alertaInversorId?: string | null
          alertaUsinaId?: string | null
          criadaEm?: string
          id?: string
          lidaEm?: string | null
          referencia: string
          titulo: string
          usuarioId: string
        }
        Update: {
          alertaInversorId?: string | null
          alertaUsinaId?: string | null
          criadaEm?: string
          id?: string
          lidaEm?: string | null
          referencia?: string
          titulo?: string
          usuarioId?: string
        }
        Relationships: [
          {
            foreignKeyName: "NotificacaoMonitoramento_alertaInversorId_fkey"
            columns: ["alertaInversorId"]
            isOneToOne: false
            referencedRelation: "AlertaInversor"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "NotificacaoMonitoramento_alertaUsinaId_fkey"
            columns: ["alertaUsinaId"]
            isOneToOne: false
            referencedRelation: "AlertaUsina"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "NotificacaoMonitoramento_usuarioId_fkey"
            columns: ["usuarioId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      NotificacaoPosVenda: {
        Row: {
          chamadoId: string | null
          conversaId: string | null
          criadoEm: string
          detalhe: string | null
          geradaPorId: string | null
          id: string
          lidaEm: string | null
          referencia: string
          tipo: Database["public"]["Enums"]["TipoNotificacaoPosVenda"]
          titulo: string
          usuarioId: string
        }
        Insert: {
          chamadoId?: string | null
          conversaId?: string | null
          criadoEm?: string
          detalhe?: string | null
          geradaPorId?: string | null
          id?: string
          lidaEm?: string | null
          referencia?: string
          tipo: Database["public"]["Enums"]["TipoNotificacaoPosVenda"]
          titulo: string
          usuarioId: string
        }
        Update: {
          chamadoId?: string | null
          conversaId?: string | null
          criadoEm?: string
          detalhe?: string | null
          geradaPorId?: string | null
          id?: string
          lidaEm?: string | null
          referencia?: string
          tipo?: Database["public"]["Enums"]["TipoNotificacaoPosVenda"]
          titulo?: string
          usuarioId?: string
        }
        Relationships: [
          {
            foreignKeyName: "NotificacaoPosVenda_chamadoId_fkey"
            columns: ["chamadoId"]
            isOneToOne: false
            referencedRelation: "Chamado"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "NotificacaoPosVenda_conversaId_fkey"
            columns: ["conversaId"]
            isOneToOne: false
            referencedRelation: "ConversaWhatsapp"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "NotificacaoPosVenda_geradaPorId_fkey"
            columns: ["geradaPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "NotificacaoPosVenda_usuarioId_fkey"
            columns: ["usuarioId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      NotificacaoSuprimentos: {
        Row: {
          criadoEm: string
          detalhe: string | null
          geradaPorId: string | null
          id: string
          lidaEm: string | null
          pedidoCompraId: string | null
          referencia: string
          requisicaoId: string | null
          tipo: Database["public"]["Enums"]["TipoNotificacaoSuprimentos"]
          titulo: string
          usuarioId: string
        }
        Insert: {
          criadoEm?: string
          detalhe?: string | null
          geradaPorId?: string | null
          id?: string
          lidaEm?: string | null
          pedidoCompraId?: string | null
          referencia: string
          requisicaoId?: string | null
          tipo: Database["public"]["Enums"]["TipoNotificacaoSuprimentos"]
          titulo: string
          usuarioId: string
        }
        Update: {
          criadoEm?: string
          detalhe?: string | null
          geradaPorId?: string | null
          id?: string
          lidaEm?: string | null
          pedidoCompraId?: string | null
          referencia?: string
          requisicaoId?: string | null
          tipo?: Database["public"]["Enums"]["TipoNotificacaoSuprimentos"]
          titulo?: string
          usuarioId?: string
        }
        Relationships: [
          {
            foreignKeyName: "NotificacaoSuprimentos_geradaPorId_fkey"
            columns: ["geradaPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "NotificacaoSuprimentos_pedidoCompraId_fkey"
            columns: ["pedidoCompraId"]
            isOneToOne: false
            referencedRelation: "PedidoCompra"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "NotificacaoSuprimentos_requisicaoId_fkey"
            columns: ["requisicaoId"]
            isOneToOne: false
            referencedRelation: "Requisicao"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "NotificacaoSuprimentos_usuarioId_fkey"
            columns: ["usuarioId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      Obra: {
        Row: {
          atualizadoEm: string
          atualizadoPorId: string | null
          avancoFisicoPercent: number
          clienteId: string | null
          criadoEm: string
          custoOrcado: number
          custoRealizado: number
          dataInicio: string | null
          dataPrevistaConclusao: string | null
          id: string
          nomeProjeto: string | null
          oportunidadeId: string | null
          origem: Database["public"]["Enums"]["OrigemObra"]
          status: Database["public"]["Enums"]["StatusObra"]
        }
        Insert: {
          atualizadoEm?: string
          atualizadoPorId?: string | null
          avancoFisicoPercent?: number
          clienteId?: string | null
          criadoEm?: string
          custoOrcado: number
          custoRealizado?: number
          dataInicio?: string | null
          dataPrevistaConclusao?: string | null
          id?: string
          nomeProjeto?: string | null
          oportunidadeId?: string | null
          origem?: Database["public"]["Enums"]["OrigemObra"]
          status?: Database["public"]["Enums"]["StatusObra"]
        }
        Update: {
          atualizadoEm?: string
          atualizadoPorId?: string | null
          avancoFisicoPercent?: number
          clienteId?: string | null
          criadoEm?: string
          custoOrcado?: number
          custoRealizado?: number
          dataInicio?: string | null
          dataPrevistaConclusao?: string | null
          id?: string
          nomeProjeto?: string | null
          oportunidadeId?: string | null
          origem?: Database["public"]["Enums"]["OrigemObra"]
          status?: Database["public"]["Enums"]["StatusObra"]
        }
        Relationships: [
          {
            foreignKeyName: "Obra_atualizadoPorId_fkey"
            columns: ["atualizadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Obra_clienteId_fkey"
            columns: ["clienteId"]
            isOneToOne: false
            referencedRelation: "Cliente"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Obra_oportunidadeId_fkey"
            columns: ["oportunidadeId"]
            isOneToOne: true
            referencedRelation: "Oportunidade"
            referencedColumns: ["id"]
          },
        ]
      }
      ObraFaturamento: {
        Row: {
          atualizadoEm: string
          atualizadoPorId: string | null
          empresaId: string
          obraId: string
        }
        Insert: {
          atualizadoEm?: string
          atualizadoPorId?: string | null
          empresaId: string
          obraId: string
        }
        Update: {
          atualizadoEm?: string
          atualizadoPorId?: string | null
          empresaId?: string
          obraId?: string
        }
        Relationships: [
          {
            foreignKeyName: "ObraFaturamento_atualizadoPorId_fkey"
            columns: ["atualizadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ObraFaturamento_empresaId_fkey"
            columns: ["empresaId"]
            isOneToOne: false
            referencedRelation: "EmpresaGrupo"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ObraFaturamento_obraId_fkey"
            columns: ["obraId"]
            isOneToOne: true
            referencedRelation: "Obra"
            referencedColumns: ["id"]
          },
        ]
      }
      Oportunidade: {
        Row: {
          atualizadoEm: string
          clienteId: string
          criadoEm: string
          estagio: Database["public"]["Enums"]["EstagioOportunidade"]
          id: string
          motivoPerda: string | null
          orcamentoId: string
          proximaAcaoData: string | null
          responsavelId: string
          valorEstimado: number | null
        }
        Insert: {
          atualizadoEm?: string
          clienteId: string
          criadoEm?: string
          estagio?: Database["public"]["Enums"]["EstagioOportunidade"]
          id?: string
          motivoPerda?: string | null
          orcamentoId: string
          proximaAcaoData?: string | null
          responsavelId: string
          valorEstimado?: number | null
        }
        Update: {
          atualizadoEm?: string
          clienteId?: string
          criadoEm?: string
          estagio?: Database["public"]["Enums"]["EstagioOportunidade"]
          id?: string
          motivoPerda?: string | null
          orcamentoId?: string
          proximaAcaoData?: string | null
          responsavelId?: string
          valorEstimado?: number | null
        }
        Relationships: [
          {
            foreignKeyName: "Oportunidade_clienteId_fkey"
            columns: ["clienteId"]
            isOneToOne: false
            referencedRelation: "Cliente"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Oportunidade_orcamentoId_fkey"
            columns: ["orcamentoId"]
            isOneToOne: true
            referencedRelation: "Orcamento"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Oportunidade_responsavelId_fkey"
            columns: ["responsavelId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      Orcamento: {
        Row: {
          ajusteMaoObraPercent: number
          atualizadoEm: string
          bdiPersonalizado: number | null
          camposEspecificos: Json | null
          clienteId: string
          criadoEm: string
          criadoPorId: string
          descontoPercent: number
          descricao: string | null
          id: string
          impostosPersonalizado: number | null
          nomeProjeto: string
          status: Database["public"]["Enums"]["StatusOrcamento"]
          tipoProposta: Database["public"]["Enums"]["TipoProposta"]
        }
        Insert: {
          ajusteMaoObraPercent?: number
          atualizadoEm?: string
          bdiPersonalizado?: number | null
          camposEspecificos?: Json | null
          clienteId: string
          criadoEm?: string
          criadoPorId: string
          descontoPercent?: number
          descricao?: string | null
          id?: string
          impostosPersonalizado?: number | null
          nomeProjeto: string
          status?: Database["public"]["Enums"]["StatusOrcamento"]
          tipoProposta: Database["public"]["Enums"]["TipoProposta"]
        }
        Update: {
          ajusteMaoObraPercent?: number
          atualizadoEm?: string
          bdiPersonalizado?: number | null
          camposEspecificos?: Json | null
          clienteId?: string
          criadoEm?: string
          criadoPorId?: string
          descontoPercent?: number
          descricao?: string | null
          id?: string
          impostosPersonalizado?: number | null
          nomeProjeto?: string
          status?: Database["public"]["Enums"]["StatusOrcamento"]
          tipoProposta?: Database["public"]["Enums"]["TipoProposta"]
        }
        Relationships: [
          {
            foreignKeyName: "Orcamento_clienteId_fkey"
            columns: ["clienteId"]
            isOneToOne: false
            referencedRelation: "Cliente"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Orcamento_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      OrcamentoItem: {
        Row: {
          criadoEm: string
          custoUnitarioNoMomento: number
          id: string
          kitId: string | null
          materialId: string | null
          orcamentoId: string
          quantidade: number
          subtotal: number
          tipo: Database["public"]["Enums"]["TipoOrcamentoItem"]
        }
        Insert: {
          criadoEm?: string
          custoUnitarioNoMomento: number
          id?: string
          kitId?: string | null
          materialId?: string | null
          orcamentoId: string
          quantidade: number
          subtotal: number
          tipo: Database["public"]["Enums"]["TipoOrcamentoItem"]
        }
        Update: {
          criadoEm?: string
          custoUnitarioNoMomento?: number
          id?: string
          kitId?: string | null
          materialId?: string | null
          orcamentoId?: string
          quantidade?: number
          subtotal?: number
          tipo?: Database["public"]["Enums"]["TipoOrcamentoItem"]
        }
        Relationships: [
          {
            foreignKeyName: "OrcamentoItem_kitId_fkey"
            columns: ["kitId"]
            isOneToOne: false
            referencedRelation: "Kit"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "OrcamentoItem_materialId_fkey"
            columns: ["materialId"]
            isOneToOne: false
            referencedRelation: "Material"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "OrcamentoItem_orcamentoId_fkey"
            columns: ["orcamentoId"]
            isOneToOne: false
            referencedRelation: "Orcamento"
            referencedColumns: ["id"]
          },
        ]
      }
      OrcamentoMaoObra: {
        Row: {
          criadoEm: string
          custoCalculado: number
          diasAlocados: number
          funcaoId: string
          id: string
          orcamentoId: string
        }
        Insert: {
          criadoEm?: string
          custoCalculado: number
          diasAlocados: number
          funcaoId: string
          id?: string
          orcamentoId: string
        }
        Update: {
          criadoEm?: string
          custoCalculado?: number
          diasAlocados?: number
          funcaoId?: string
          id?: string
          orcamentoId?: string
        }
        Relationships: [
          {
            foreignKeyName: "OrcamentoMaoObra_funcaoId_fkey"
            columns: ["funcaoId"]
            isOneToOne: false
            referencedRelation: "Funcao"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "OrcamentoMaoObra_orcamentoId_fkey"
            columns: ["orcamentoId"]
            isOneToOne: false
            referencedRelation: "Orcamento"
            referencedColumns: ["id"]
          },
        ]
      }
      PapelUsuarioSuprimentos: {
        Row: {
          criadoEm: string
          criadoPorId: string | null
          id: string
          papel: Database["public"]["Enums"]["PapelSuprimentos"]
          usuarioId: string
        }
        Insert: {
          criadoEm?: string
          criadoPorId?: string | null
          id?: string
          papel: Database["public"]["Enums"]["PapelSuprimentos"]
          usuarioId: string
        }
        Update: {
          criadoEm?: string
          criadoPorId?: string | null
          id?: string
          papel?: Database["public"]["Enums"]["PapelSuprimentos"]
          usuarioId?: string
        }
        Relationships: [
          {
            foreignKeyName: "PapelUsuarioSuprimentos_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "PapelUsuarioSuprimentos_usuarioId_fkey"
            columns: ["usuarioId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      ParametroGeral: {
        Row: {
          atualizadoEm: string
          atualizadoPorId: string | null
          bdiPadrao: number
          diasSemanaComercial: number[]
          diasSemMovimentoChamado: number
          diasUteisMes: number
          encargosSociais: number
          horaFimAvisoMonitoramento: string
          horaFimComercial: string
          horaInicioAvisoMonitoramento: string
          horaInicioComercial: string
          id: string
          impostos: number
          margemMinima: number
          tetoDiarioAvisosMonitoramento: number
          tetoDiarioAvisosProgramacao: number
          tetoDiarioConversasNovas: number
          textoImpostosPadrao: string
          validadePropostaPadraoDias: number
          whatsappMonitoramentoAtivo: boolean
        }
        Insert: {
          atualizadoEm?: string
          atualizadoPorId?: string | null
          bdiPadrao: number
          diasSemanaComercial?: number[]
          diasSemMovimentoChamado?: number
          diasUteisMes?: number
          encargosSociais: number
          horaFimAvisoMonitoramento?: string
          horaFimComercial?: string
          horaInicioAvisoMonitoramento?: string
          horaInicioComercial?: string
          id?: string
          impostos: number
          margemMinima: number
          tetoDiarioAvisosMonitoramento?: number
          tetoDiarioAvisosProgramacao?: number
          tetoDiarioConversasNovas?: number
          textoImpostosPadrao: string
          validadePropostaPadraoDias: number
          whatsappMonitoramentoAtivo?: boolean
        }
        Update: {
          atualizadoEm?: string
          atualizadoPorId?: string | null
          bdiPadrao?: number
          diasSemanaComercial?: number[]
          diasSemMovimentoChamado?: number
          diasUteisMes?: number
          encargosSociais?: number
          horaFimAvisoMonitoramento?: string
          horaFimComercial?: string
          horaInicioAvisoMonitoramento?: string
          horaInicioComercial?: string
          id?: string
          impostos?: number
          margemMinima?: number
          tetoDiarioAvisosMonitoramento?: number
          tetoDiarioAvisosProgramacao?: number
          tetoDiarioConversasNovas?: number
          textoImpostosPadrao?: string
          validadePropostaPadraoDias?: number
          whatsappMonitoramentoAtivo?: boolean
        }
        Relationships: [
          {
            foreignKeyName: "ParametroGeral_atualizadoPorId_fkey"
            columns: ["atualizadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      ParametroSuprimentos: {
        Row: {
          atualizadoEm: string
          atualizadoPorId: string | null
          id: string
          limiteComprador: number
          limiteGerencia: number
          minimoCotacoes: number
        }
        Insert: {
          atualizadoEm?: string
          atualizadoPorId?: string | null
          id?: string
          limiteComprador?: number
          limiteGerencia?: number
          minimoCotacoes?: number
        }
        Update: {
          atualizadoEm?: string
          atualizadoPorId?: string | null
          id?: string
          limiteComprador?: number
          limiteGerencia?: number
          minimoCotacoes?: number
        }
        Relationships: [
          {
            foreignKeyName: "ParametroSuprimentos_atualizadoPorId_fkey"
            columns: ["atualizadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      ParticipanteConversa: {
        Row: {
          conversaId: string
          entrouEm: string
          id: string
          ultimaLeituraEm: string | null
          usuarioId: string
        }
        Insert: {
          conversaId: string
          entrouEm?: string
          id?: string
          ultimaLeituraEm?: string | null
          usuarioId: string
        }
        Update: {
          conversaId?: string
          entrouEm?: string
          id?: string
          ultimaLeituraEm?: string | null
          usuarioId?: string
        }
        Relationships: [
          {
            foreignKeyName: "ParticipanteConversa_conversaId_fkey"
            columns: ["conversaId"]
            isOneToOne: false
            referencedRelation: "Conversa"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ParticipanteConversa_usuarioId_fkey"
            columns: ["usuarioId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      PedidoCompra: {
        Row: {
          clienteId: string | null
          faturadoCliente: boolean
          formaPagamento: Database["public"]["Enums"]["FormaPagamento"] | null
          prazoPagamentoDias: number | null
          parcelas: number | null
          compraConfirmadaEm: string | null
          compraConfirmadaPorId: string | null
          codigo: string
          coletaPropria: boolean
          condicaoPagamento: string
          cotacaoId: string
          emitidoEm: string
          emitidoPorId: string | null
          empresaId: string | null
          fornecedorId: string
          frete: Database["public"]["Enums"]["ModalidadeFrete"]
          id: string
          prazoEntregaDias: number | null
          requisicaoId: string
          statusEntrega: Database["public"]["Enums"]["StatusEntregaPedido"]
          valorDesconto: number
          valorDifal: number
          valorFrete: number
          valorItens: number
          valorTotal: number
        }
        Insert: {
          clienteId?: string | null
          faturadoCliente?: boolean
          formaPagamento?: Database["public"]["Enums"]["FormaPagamento"] | null
          prazoPagamentoDias?: number | null
          parcelas?: number | null
          compraConfirmadaEm?: string | null
          compraConfirmadaPorId?: string | null
          codigo: string
          coletaPropria?: boolean
          condicaoPagamento: string
          cotacaoId: string
          emitidoEm?: string
          emitidoPorId?: string | null
          empresaId?: string | null
          fornecedorId: string
          frete: Database["public"]["Enums"]["ModalidadeFrete"]
          id?: string
          prazoEntregaDias?: number | null
          requisicaoId: string
          statusEntrega?: Database["public"]["Enums"]["StatusEntregaPedido"]
          valorDesconto?: number
          valorDifal?: number
          valorFrete?: number
          valorItens: number
          valorTotal: number
        }
        Update: {
          clienteId?: string | null
          faturadoCliente?: boolean
          formaPagamento?: Database["public"]["Enums"]["FormaPagamento"] | null
          prazoPagamentoDias?: number | null
          parcelas?: number | null
          compraConfirmadaEm?: string | null
          compraConfirmadaPorId?: string | null
          codigo?: string
          coletaPropria?: boolean
          condicaoPagamento?: string
          cotacaoId?: string
          emitidoEm?: string
          emitidoPorId?: string | null
          empresaId?: string | null
          fornecedorId?: string
          frete?: Database["public"]["Enums"]["ModalidadeFrete"]
          id?: string
          prazoEntregaDias?: number | null
          requisicaoId?: string
          statusEntrega?: Database["public"]["Enums"]["StatusEntregaPedido"]
          valorDesconto?: number
          valorDifal?: number
          valorFrete?: number
          valorItens?: number
          valorTotal?: number
        }
        Relationships: [
          {
            foreignKeyName: "PedidoCompra_clienteId_fkey"
            columns: ["clienteId"]
            isOneToOne: false
            referencedRelation: "Cliente"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "PedidoCompra_compraConfirmadaPorId_fkey"
            columns: ["compraConfirmadaPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "PedidoCompra_cotacaoId_fkey"
            columns: ["cotacaoId"]
            isOneToOne: false
            referencedRelation: "Cotacao"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "PedidoCompra_emitidoPorId_fkey"
            columns: ["emitidoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "PedidoCompra_empresaId_fkey"
            columns: ["empresaId"]
            isOneToOne: false
            referencedRelation: "EmpresaGrupo"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "PedidoCompra_fornecedorId_fkey"
            columns: ["fornecedorId"]
            isOneToOne: false
            referencedRelation: "Fornecedor"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "PedidoCompra_requisicaoId_fkey"
            columns: ["requisicaoId"]
            isOneToOne: false
            referencedRelation: "Requisicao"
            referencedColumns: ["id"]
          },
        ]
      }
      PedidoCompraItem: {
        Row: {
          quantidadeRecebida: number
          quantidadeDevolvida: number
          descricao: string
          especificacao: string | null
          id: string
          ordem: number
          pedidoCompraId: string
          precoTotal: number
          precoUnitario: number
          quantidade: number
          requisicaoItemId: string | null
          unidade: string
        }
        Insert: {
          quantidadeRecebida?: number
          quantidadeDevolvida?: number
          descricao: string
          especificacao?: string | null
          id?: string
          ordem: number
          pedidoCompraId: string
          precoTotal: number
          precoUnitario: number
          quantidade: number
          requisicaoItemId?: string | null
          unidade: string
        }
        Update: {
          quantidadeRecebida?: number
          quantidadeDevolvida?: number
          descricao?: string
          especificacao?: string | null
          id?: string
          ordem?: number
          pedidoCompraId?: string
          precoTotal?: number
          precoUnitario?: number
          quantidade?: number
          requisicaoItemId?: string | null
          unidade?: string
        }
        Relationships: [
          {
            foreignKeyName: "PedidoCompraItem_pedidoCompraId_fkey"
            columns: ["pedidoCompraId"]
            isOneToOne: false
            referencedRelation: "PedidoCompra"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "PedidoCompraItem_requisicaoItemId_fkey"
            columns: ["requisicaoItemId"]
            isOneToOne: false
            referencedRelation: "RequisicaoItem"
            referencedColumns: ["id"]
          },
        ]
      }
      Produto: {
        Row: {
          ativo: boolean
          atualizadoEm: string
          categoria: string | null
          chaveDescricao: string
          criadoEm: string
          criadoPorId: string | null
          descricao: string
          id: string
          numero: number
          observacoes: string | null
          revisar: boolean
          tipo: Database["public"]["Enums"]["TipoProdutoSuprimentos"]
          unidade: string
        }
        Insert: {
          ativo?: boolean
          atualizadoEm?: string
          categoria?: string | null
          chaveDescricao: string
          criadoEm?: string
          criadoPorId?: string | null
          descricao: string
          id?: string
          numero?: number
          observacoes?: string | null
          revisar?: boolean
          tipo?: Database["public"]["Enums"]["TipoProdutoSuprimentos"]
          unidade: string
        }
        Update: {
          ativo?: boolean
          atualizadoEm?: string
          categoria?: string | null
          chaveDescricao?: string
          criadoEm?: string
          criadoPorId?: string | null
          descricao?: string
          id?: string
          numero?: number
          observacoes?: string | null
          revisar?: boolean
          tipo?: Database["public"]["Enums"]["TipoProdutoSuprimentos"]
          unidade?: string
        }
        Relationships: [
          {
            foreignKeyName: "Produto_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      ProdutoCodigoExterno: {
        Row: {
          codigo: string
          criadoEm: string
          ean: string | null
          id: string
          origem: string
          produtoId: string
        }
        Insert: {
          codigo: string
          criadoEm?: string
          ean?: string | null
          id?: string
          origem: string
          produtoId: string
        }
        Update: {
          codigo?: string
          criadoEm?: string
          ean?: string | null
          id?: string
          origem?: string
          produtoId?: string
        }
        Relationships: [
          {
            foreignKeyName: "ProdutoCodigoExterno_produtoId_fkey"
            columns: ["produtoId"]
            isOneToOne: false
            referencedRelation: "Produto"
            referencedColumns: ["id"]
          },
        ]
      }
      ProgramacaoDiaria: {
        Row: {
          atualizadoEm: string | null
          atualizadoPorId: string | null
          criadoEm: string
          criadoPorId: string | null
          data: string
          descricaoAvulsa: string | null
          id: string
          motoristaId: string | null
          obraId: string | null
          observacao: string | null
          publicadaEm: string | null
          servico: string
          status: Database["public"]["Enums"]["StatusProgramacao"]
          temAlteracaoPendente: boolean
          tipoDestino: Database["public"]["Enums"]["TipoDestinoProgramacao"]
          veiculoId: string | null
        }
        Insert: {
          atualizadoEm?: string | null
          atualizadoPorId?: string | null
          criadoEm?: string
          criadoPorId?: string | null
          data: string
          descricaoAvulsa?: string | null
          id?: string
          motoristaId?: string | null
          obraId?: string | null
          observacao?: string | null
          publicadaEm?: string | null
          servico: string
          status?: Database["public"]["Enums"]["StatusProgramacao"]
          temAlteracaoPendente?: boolean
          tipoDestino: Database["public"]["Enums"]["TipoDestinoProgramacao"]
          veiculoId?: string | null
        }
        Update: {
          atualizadoEm?: string | null
          atualizadoPorId?: string | null
          criadoEm?: string
          criadoPorId?: string | null
          data?: string
          descricaoAvulsa?: string | null
          id?: string
          motoristaId?: string | null
          obraId?: string | null
          observacao?: string | null
          publicadaEm?: string | null
          servico?: string
          status?: Database["public"]["Enums"]["StatusProgramacao"]
          temAlteracaoPendente?: boolean
          tipoDestino?: Database["public"]["Enums"]["TipoDestinoProgramacao"]
          veiculoId?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "ProgramacaoDiaria_atualizadoPorId_fkey"
            columns: ["atualizadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ProgramacaoDiaria_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ProgramacaoDiaria_motoristaId_fkey"
            columns: ["motoristaId"]
            isOneToOne: false
            referencedRelation: "Funcionario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ProgramacaoDiaria_obraId_fkey"
            columns: ["obraId"]
            isOneToOne: false
            referencedRelation: "Obra"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ProgramacaoDiaria_veiculoId_fkey"
            columns: ["veiculoId"]
            isOneToOne: false
            referencedRelation: "Veiculo"
            referencedColumns: ["id"]
          },
        ]
      }
      ProgramacaoEquipe: {
        Row: {
          funcionarioId: string
          id: string
          programacaoId: string
        }
        Insert: {
          funcionarioId: string
          id?: string
          programacaoId: string
        }
        Update: {
          funcionarioId?: string
          id?: string
          programacaoId?: string
        }
        Relationships: [
          {
            foreignKeyName: "ProgramacaoEquipe_funcionarioId_fkey"
            columns: ["funcionarioId"]
            isOneToOne: false
            referencedRelation: "Funcionario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ProgramacaoEquipe_programacaoId_fkey"
            columns: ["programacaoId"]
            isOneToOne: false
            referencedRelation: "ProgramacaoDiaria"
            referencedColumns: ["id"]
          },
        ]
      }
      ProgramacaoResponsavel: {
        Row: {
          id: string
          programacaoId: string
          usuarioId: string
        }
        Insert: {
          id?: string
          programacaoId: string
          usuarioId: string
        }
        Update: {
          id?: string
          programacaoId?: string
          usuarioId?: string
        }
        Relationships: [
          {
            foreignKeyName: "ProgramacaoResponsavel_programacaoId_fkey"
            columns: ["programacaoId"]
            isOneToOne: false
            referencedRelation: "ProgramacaoDiaria"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ProgramacaoResponsavel_usuarioId_fkey"
            columns: ["usuarioId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      Proposta: {
        Row: {
          ano: number
          arquivoUrl: string
          geradoEm: string
          geradoPorId: string
          id: string
          modeloUsado: Database["public"]["Enums"]["TipoProposta"]
          numero: number
          orcamentoId: string
          revisao: number
          valorFinal: number
          versao: number
        }
        Insert: {
          ano: number
          arquivoUrl: string
          geradoEm?: string
          geradoPorId: string
          id?: string
          modeloUsado: Database["public"]["Enums"]["TipoProposta"]
          numero: number
          orcamentoId: string
          revisao?: number
          valorFinal: number
          versao?: number
        }
        Update: {
          ano?: number
          arquivoUrl?: string
          geradoEm?: string
          geradoPorId?: string
          id?: string
          modeloUsado?: Database["public"]["Enums"]["TipoProposta"]
          numero?: number
          orcamentoId?: string
          revisao?: number
          valorFinal?: number
          versao?: number
        }
        Relationships: [
          {
            foreignKeyName: "Proposta_geradoPorId_fkey"
            columns: ["geradoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Proposta_orcamentoId_fkey"
            columns: ["orcamentoId"]
            isOneToOne: false
            referencedRelation: "Orcamento"
            referencedColumns: ["id"]
          },
        ]
      }
      PropostaDadosComplementares: {
        Row: {
          atualizadoEm: string
          cidadeExecucao: string
          condicoesPagamento: string
          contatoDestinatarioId: string | null
          escopoTecnico: string
          id: string
          objetoResumo: string
          observacoesFinais: string | null
          orcamentoId: string
          prazoExecucaoDias: number
          textoImpostos: string
          ufExecucao: string
          validadePropostaDias: number
        }
        Insert: {
          atualizadoEm?: string
          cidadeExecucao: string
          condicoesPagamento: string
          contatoDestinatarioId?: string | null
          escopoTecnico: string
          id?: string
          objetoResumo: string
          observacoesFinais?: string | null
          orcamentoId: string
          prazoExecucaoDias: number
          textoImpostos: string
          ufExecucao: string
          validadePropostaDias: number
        }
        Update: {
          atualizadoEm?: string
          cidadeExecucao?: string
          condicoesPagamento?: string
          contatoDestinatarioId?: string | null
          escopoTecnico?: string
          id?: string
          objetoResumo?: string
          observacoesFinais?: string | null
          orcamentoId?: string
          prazoExecucaoDias?: number
          textoImpostos?: string
          ufExecucao?: string
          validadePropostaDias?: number
        }
        Relationships: [
          {
            foreignKeyName: "PropostaDadosComplementares_contatoDestinatarioId_fkey"
            columns: ["contatoDestinatarioId"]
            isOneToOne: false
            referencedRelation: "ContatoCliente"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "PropostaDadosComplementares_orcamentoId_fkey"
            columns: ["orcamentoId"]
            isOneToOne: true
            referencedRelation: "Orcamento"
            referencedColumns: ["id"]
          },
        ]
      }
      PropostaDadosSolar: {
        Row: {
          areaInstalacaoM2: number
          arvoresEquivalentesAno: number
          atualizadoEm: string
          certificacoes: string
          co2EvitadoToneladasAno: number
          consumoMedioMensalKwh: number
          contaAtualSemSolar: number
          contaEstimadaComSolar: number
          economiaAnualPrevista: number
          equipamentos: Json
          garantiaEstruturasAnos: number
          garantiaInversoresAnos: number
          garantiaModulosAnos: number
          geracaoMensalEstimada: Json
          id: string
          inflacaoEnergeticaPercent: number
          orcamentoId: string
          paybackEstimado: string
          perdaEficienciaAnos: number
          perdaEficienciaPercent: number
          valorKwhVigente: number
          vidaUtilAnos: number
        }
        Insert: {
          areaInstalacaoM2: number
          arvoresEquivalentesAno: number
          atualizadoEm?: string
          certificacoes: string
          co2EvitadoToneladasAno: number
          consumoMedioMensalKwh: number
          contaAtualSemSolar: number
          contaEstimadaComSolar: number
          economiaAnualPrevista: number
          equipamentos: Json
          garantiaEstruturasAnos: number
          garantiaInversoresAnos: number
          garantiaModulosAnos: number
          geracaoMensalEstimada: Json
          id?: string
          inflacaoEnergeticaPercent: number
          orcamentoId: string
          paybackEstimado: string
          perdaEficienciaAnos: number
          perdaEficienciaPercent: number
          valorKwhVigente: number
          vidaUtilAnos: number
        }
        Update: {
          areaInstalacaoM2?: number
          arvoresEquivalentesAno?: number
          atualizadoEm?: string
          certificacoes?: string
          co2EvitadoToneladasAno?: number
          consumoMedioMensalKwh?: number
          contaAtualSemSolar?: number
          contaEstimadaComSolar?: number
          economiaAnualPrevista?: number
          equipamentos?: Json
          garantiaEstruturasAnos?: number
          garantiaInversoresAnos?: number
          garantiaModulosAnos?: number
          geracaoMensalEstimada?: Json
          id?: string
          inflacaoEnergeticaPercent?: number
          orcamentoId?: string
          paybackEstimado?: string
          perdaEficienciaAnos?: number
          perdaEficienciaPercent?: number
          valorKwhVigente?: number
          vidaUtilAnos?: number
        }
        Relationships: [
          {
            foreignKeyName: "PropostaDadosSolar_orcamentoId_fkey"
            columns: ["orcamentoId"]
            isOneToOne: true
            referencedRelation: "Orcamento"
            referencedColumns: ["id"]
          },
        ]
      }
      Recebimento: {
        Row: {
          documentoRecebedor: string | null
          id: string
          nomeRecebedor: string | null
          observacao: string | null
          pedidoCompraId: string
          recebidoEm: string
          registradoPorId: string | null
          situacao: Database["public"]["Enums"]["SituacaoRecebimento"]
        }
        Insert: {
          documentoRecebedor?: string | null
          id?: string
          nomeRecebedor: string | null
          observacao?: string | null
          pedidoCompraId: string
          recebidoEm?: string
          registradoPorId?: string | null
          situacao: Database["public"]["Enums"]["SituacaoRecebimento"]
        }
        Update: {
          documentoRecebedor?: string | null
          id?: string
          nomeRecebedor?: string
          observacao?: string | null
          pedidoCompraId?: string
          recebidoEm?: string
          registradoPorId?: string | null
          situacao?: Database["public"]["Enums"]["SituacaoRecebimento"]
        }
        Relationships: [
          {
            foreignKeyName: "Recebimento_pedidoCompraId_fkey"
            columns: ["pedidoCompraId"]
            isOneToOne: false
            referencedRelation: "PedidoCompra"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Recebimento_registradoPorId_fkey"
            columns: ["registradoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      RecebimentoItem: {
        Row: {
          id: string
          pedidoCompraItemId: string
          quantidadeDevolvida: number
          quantidadeRecebida: number
          recebimentoId: string
        }
        Insert: {
          id?: string
          pedidoCompraItemId: string
          quantidadeDevolvida?: number
          quantidadeRecebida?: number
          recebimentoId: string
        }
        Update: {
          id?: string
          pedidoCompraItemId?: string
          quantidadeDevolvida?: number
          quantidadeRecebida?: number
          recebimentoId?: string
        }
        Relationships: [
          {
            foreignKeyName: "RecebimentoItem_pedidoCompraItemId_fkey"
            columns: ["pedidoCompraItemId"]
            isOneToOne: false
            referencedRelation: "PedidoCompraItem"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "RecebimentoItem_recebimentoId_fkey"
            columns: ["recebimentoId"]
            isOneToOne: false
            referencedRelation: "Recebimento"
            referencedColumns: ["id"]
          },
        ]
      }
      RecebimentoFoto: {
        Row: {
          caminho: string
          criadoEm: string
          id: string
          mime: string | null
          nome: string
          recebimentoId: string
          tamanho: number | null
        }
        Insert: {
          caminho: string
          criadoEm?: string
          id?: string
          mime?: string | null
          nome: string
          recebimentoId: string
          tamanho?: number | null
        }
        Update: {
          caminho?: string
          criadoEm?: string
          id?: string
          mime?: string | null
          nome?: string
          recebimentoId?: string
          tamanho?: number | null
        }
        Relationships: [
          {
            foreignKeyName: "RecebimentoFoto_recebimentoId_fkey"
            columns: ["recebimentoId"]
            isOneToOne: false
            referencedRelation: "Recebimento"
            referencedColumns: ["id"]
          },
        ]
      }
      Requisicao: {
        Row: {
          centroCustoId: string | null
          valorFaturadoCliente: number
          atualizadoEm: string
          canceladaEm: string | null
          canceladaPorId: string | null
          compradorId: string | null
          criadoEm: string
          dataSolicitacao: string
          enviadaAprovacaoEm: string | null
          id: string
          motivoCancelamento: string | null
          nivelAlcada: Database["public"]["Enums"]["NivelAlcada"] | null
          numero: number
          obraId: string | null
          observacoes: string | null
          prazoDesejado: string
          requisitanteId: string
          rodadaAprovacao: number
          status: Database["public"]["Enums"]["StatusRequisicao"]
          urgencia: Database["public"]["Enums"]["UrgenciaRequisicao"]
          valorTotal: number | null
        }
        Insert: {
          centroCustoId?: string | null
          valorFaturadoCliente?: number
          atualizadoEm?: string
          canceladaEm?: string | null
          canceladaPorId?: string | null
          compradorId?: string | null
          criadoEm?: string
          dataSolicitacao?: string
          enviadaAprovacaoEm?: string | null
          id?: string
          motivoCancelamento?: string | null
          nivelAlcada?: Database["public"]["Enums"]["NivelAlcada"] | null
          numero?: number
          obraId?: string | null
          observacoes?: string | null
          prazoDesejado: string
          requisitanteId: string
          rodadaAprovacao?: number
          status?: Database["public"]["Enums"]["StatusRequisicao"]
          urgencia?: Database["public"]["Enums"]["UrgenciaRequisicao"]
          valorTotal?: number | null
        }
        Update: {
          centroCustoId?: string | null
          valorFaturadoCliente?: number
          atualizadoEm?: string
          canceladaEm?: string | null
          canceladaPorId?: string | null
          compradorId?: string | null
          criadoEm?: string
          dataSolicitacao?: string
          enviadaAprovacaoEm?: string | null
          id?: string
          motivoCancelamento?: string | null
          nivelAlcada?: Database["public"]["Enums"]["NivelAlcada"] | null
          numero?: number
          obraId?: string | null
          observacoes?: string | null
          prazoDesejado?: string
          requisitanteId?: string
          rodadaAprovacao?: number
          status?: Database["public"]["Enums"]["StatusRequisicao"]
          urgencia?: Database["public"]["Enums"]["UrgenciaRequisicao"]
          valorTotal?: number | null
        }
        Relationships: [
          {
            foreignKeyName: "Requisicao_centroCustoId_fkey"
            columns: ["centroCustoId"]
            isOneToOne: false
            referencedRelation: "CentroCusto"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Requisicao_canceladaPorId_fkey"
            columns: ["canceladaPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Requisicao_compradorId_fkey"
            columns: ["compradorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Requisicao_obraId_fkey"
            columns: ["obraId"]
            isOneToOne: false
            referencedRelation: "Obra"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "Requisicao_requisitanteId_fkey"
            columns: ["requisitanteId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      RequisicaoItemFoto: {
        Row: {
          caminho: string
          criadoEm: string
          id: string
          mime: string | null
          nome: string
          requisicaoItemId: string
          tamanho: number | null
        }
        Insert: {
          caminho: string
          criadoEm?: string
          id?: string
          mime?: string | null
          nome: string
          requisicaoItemId: string
          tamanho?: number | null
        }
        Update: {
          caminho?: string
          criadoEm?: string
          id?: string
          mime?: string | null
          nome?: string
          requisicaoItemId?: string
          tamanho?: number | null
        }
        Relationships: [
          {
            foreignKeyName: "RequisicaoItemFoto_requisicaoItemId_fkey"
            columns: ["requisicaoItemId"]
            isOneToOne: false
            referencedRelation: "RequisicaoItem"
            referencedColumns: ["id"]
          },
        ]
      }
      RequisicaoItem: {
        Row: {
          cotacaoItemVencedorId: string | null
          motivoRecusa: string | null
          recusadoEm: string | null
          recusadoPorId: string | null
          descricao: string
          especificacao: string | null
          id: string
          ordem: number
          produtoId: string | null
          quantidade: number
          requisicaoId: string
          unidade: string
        }
        Insert: {
          cotacaoItemVencedorId?: string | null
          motivoRecusa?: string | null
          recusadoEm?: string | null
          recusadoPorId?: string | null
          descricao: string
          especificacao?: string | null
          id?: string
          ordem: number
          produtoId?: string | null
          quantidade: number
          requisicaoId: string
          unidade: string
        }
        Update: {
          cotacaoItemVencedorId?: string | null
          motivoRecusa?: string | null
          recusadoEm?: string | null
          recusadoPorId?: string | null
          descricao?: string
          especificacao?: string | null
          id?: string
          ordem?: number
          produtoId?: string | null
          quantidade?: number
          requisicaoId?: string
          unidade?: string
        }
        Relationships: [
          {
            foreignKeyName: "RequisicaoItem_cotacaoItemVencedorId_fkey"
            columns: ["cotacaoItemVencedorId"]
            isOneToOne: false
            referencedRelation: "CotacaoItem"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "RequisicaoItem_produtoId_fkey"
            columns: ["produtoId"]
            isOneToOne: false
            referencedRelation: "Produto"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "RequisicaoItem_requisicaoId_fkey"
            columns: ["requisicaoId"]
            isOneToOne: false
            referencedRelation: "Requisicao"
            referencedColumns: ["id"]
          },
        ]
      }
      TipoProblemaPosVenda: {
        Row: {
          ativo: boolean
          criadoEm: string
          dependeConcessionaria: boolean
          descricao: string | null
          diasAlerta: number
          id: string
          nome: string
          ordem: number
          prazoDias: number
        }
        Insert: {
          ativo?: boolean
          criadoEm?: string
          dependeConcessionaria?: boolean
          descricao?: string | null
          diasAlerta?: number
          id?: string
          nome: string
          ordem?: number
          prazoDias?: number
        }
        Update: {
          ativo?: boolean
          criadoEm?: string
          dependeConcessionaria?: boolean
          descricao?: string | null
          diasAlerta?: number
          id?: string
          nome?: string
          ordem?: number
          prazoDias?: number
        }
        Relationships: []
      }
      UnidadeConsumidora: {
        Row: {
          apelido: string | null
          ativo: boolean
          atualizadoEm: string
          cidade: string | null
          clienteId: string
          concessionariaId: string | null
          criadoEm: string
          endereco: string | null
          geradoraId: string | null
          id: string
          numero: string
          obraId: string | null
          percentualRateio: number | null
          potenciaKwp: number | null
          tipo: Database["public"]["Enums"]["TipoUnidadeConsumidora"]
          titular: string | null
          uf: string | null
        }
        Insert: {
          apelido?: string | null
          ativo?: boolean
          atualizadoEm?: string
          cidade?: string | null
          clienteId: string
          concessionariaId?: string | null
          criadoEm?: string
          endereco?: string | null
          geradoraId?: string | null
          id?: string
          numero: string
          obraId?: string | null
          percentualRateio?: number | null
          potenciaKwp?: number | null
          tipo?: Database["public"]["Enums"]["TipoUnidadeConsumidora"]
          titular?: string | null
          uf?: string | null
        }
        Update: {
          apelido?: string | null
          ativo?: boolean
          atualizadoEm?: string
          cidade?: string | null
          clienteId?: string
          concessionariaId?: string | null
          criadoEm?: string
          endereco?: string | null
          geradoraId?: string | null
          id?: string
          numero?: string
          obraId?: string | null
          percentualRateio?: number | null
          potenciaKwp?: number | null
          tipo?: Database["public"]["Enums"]["TipoUnidadeConsumidora"]
          titular?: string | null
          uf?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "UnidadeConsumidora_clienteId_fkey"
            columns: ["clienteId"]
            isOneToOne: false
            referencedRelation: "Cliente"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "UnidadeConsumidora_concessionariaId_fkey"
            columns: ["concessionariaId"]
            isOneToOne: false
            referencedRelation: "Concessionaria"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "UnidadeConsumidora_geradoraId_fkey"
            columns: ["geradoraId"]
            isOneToOne: false
            referencedRelation: "UnidadeConsumidora"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "UnidadeConsumidora_obraId_fkey"
            columns: ["obraId"]
            isOneToOne: false
            referencedRelation: "Obra"
            referencedColumns: ["id"]
          },
        ]
      }
      UsinaMonitorada: {
        Row: {
          apelido: string | null
          ativo: boolean
          clienteId: string
          criadoEm: string
          criadoPorId: string | null
          id: string
          inativadaEm: string | null
          motivoInativacao:
            | Database["public"]["Enums"]["MotivoInativacaoUsina"]
            | null
          nomeIsolar: string
          potenciaIsolarKwp: number | null
          psId: string
          unidadeConsumidoraId: string
        }
        Insert: {
          apelido?: string | null
          ativo?: boolean
          clienteId: string
          criadoEm?: string
          criadoPorId?: string | null
          id?: string
          inativadaEm?: string | null
          motivoInativacao?:
            | Database["public"]["Enums"]["MotivoInativacaoUsina"]
            | null
          nomeIsolar: string
          potenciaIsolarKwp?: number | null
          psId: string
          unidadeConsumidoraId: string
        }
        Update: {
          apelido?: string | null
          ativo?: boolean
          clienteId?: string
          criadoEm?: string
          criadoPorId?: string | null
          id?: string
          inativadaEm?: string | null
          motivoInativacao?:
            | Database["public"]["Enums"]["MotivoInativacaoUsina"]
            | null
          nomeIsolar?: string
          potenciaIsolarKwp?: number | null
          psId?: string
          unidadeConsumidoraId?: string
        }
        Relationships: [
          {
            foreignKeyName: "UsinaMonitorada_clienteId_fkey"
            columns: ["clienteId"]
            isOneToOne: false
            referencedRelation: "Cliente"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "UsinaMonitorada_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "UsinaMonitorada_unidadeConsumidoraId_fkey"
            columns: ["unidadeConsumidoraId"]
            isOneToOne: false
            referencedRelation: "UnidadeConsumidora"
            referencedColumns: ["id"]
          },
        ]
      }
      UnidadeMedida: {
        Row: {
          ativo: boolean
          criadoEm: string
          criadoPorId: string | null
          id: string
          nome: string
          ordem: number
          sigla: string
        }
        Insert: {
          ativo?: boolean
          criadoEm?: string
          criadoPorId?: string | null
          id?: string
          nome: string
          ordem?: number
          sigla: string
        }
        Update: {
          ativo?: boolean
          criadoEm?: string
          criadoPorId?: string | null
          id?: string
          nome?: string
          ordem?: number
          sigla?: string
        }
        Relationships: [
          {
            foreignKeyName: "UnidadeMedida_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
      Usuario: {
        Row: {
          modulosLiberados: string[]
          modulosOcultos: string[]
          ativo: boolean
          criadoEm: string
          email: string
          id: string
          nome: string
          notificaMonitoramento: boolean
          notificaPosVenda: boolean
          notificaWhatsappSemDono: boolean
          perfil: Database["public"]["Enums"]["PerfilUsuario"]
          recebeProgramacao: boolean
          recebeAlertaCritico: boolean
          senhaHash: string
          telefone: string | null
        }
        Insert: {
          modulosLiberados?: string[]
          modulosOcultos?: string[]
          ativo?: boolean
          criadoEm?: string
          email: string
          id?: string
          nome: string
          notificaMonitoramento?: boolean
          notificaPosVenda?: boolean
          notificaWhatsappSemDono?: boolean
          perfil: Database["public"]["Enums"]["PerfilUsuario"]
          recebeProgramacao?: boolean
          recebeAlertaCritico?: boolean
          senhaHash: string
          telefone?: string | null
        }
        Update: {
          modulosLiberados?: string[]
          modulosOcultos?: string[]
          ativo?: boolean
          criadoEm?: string
          email?: string
          id?: string
          nome?: string
          notificaMonitoramento?: boolean
          notificaPosVenda?: boolean
          notificaWhatsappSemDono?: boolean
          perfil?: Database["public"]["Enums"]["PerfilUsuario"]
          recebeProgramacao?: boolean
          recebeAlertaCritico?: boolean
          senhaHash?: string
          telefone?: string | null
        }
        Relationships: []
      }
      Veiculo: {
        Row: {
          ativo: boolean
          criadoEm: string
          criadoPorId: string | null
          id: string
          identificacao: string | null
          modelo: string
          placa: string
          tipo: Database["public"]["Enums"]["TipoVeiculo"]
        }
        Insert: {
          ativo?: boolean
          criadoEm?: string
          criadoPorId?: string | null
          id?: string
          identificacao?: string | null
          modelo: string
          placa: string
          tipo: Database["public"]["Enums"]["TipoVeiculo"]
        }
        Update: {
          ativo?: boolean
          criadoEm?: string
          criadoPorId?: string | null
          id?: string
          identificacao?: string | null
          modelo?: string
          placa?: string
          tipo?: Database["public"]["Enums"]["TipoVeiculo"]
        }
        Relationships: [
          {
            foreignKeyName: "Veiculo_criadoPorId_fkey"
            columns: ["criadoPorId"]
            isOneToOne: false
            referencedRelation: "Usuario"
            referencedColumns: ["id"]
          },
        ]
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      seguranca_registrar_tratativa_item: {
        Args: {
          p_anexos: Json
          p_autor_id: string
          p_prazo: string | null
          p_resposta_id: string
          p_situacao: Database["public"]["Enums"]["SituacaoItemNc"]
          p_texto: string
        }
        Returns: Json
      }
      seguranca_registrar_checklist: {
        Args: { p_autor_id: string; p_dados: Json }
        Returns: Json
      }
      conversas_do_usuario: {
        Args: { p_usuario_id: string }
        Returns: {
          id: string
          naoLidas: number
          obraId: string
          tipo: Database["public"]["Enums"]["TipoConversa"]
          titulo: string
          ultimaMensagemCorpo: string
          ultimaMensagemEm: string
        }[]
      }
      excluir_cliente_cascata: {
        Args: { p_cliente_id: string }
        Returns: undefined
      }
      suprimentos_decidir_aprovacao: {
        Args: {
          p_anexo_caminho: string | null
          p_anexo_nome: string | null
          p_comentario: string | null
          p_decisao: Database["public"]["Enums"]["DecisaoAprovacao"]
          p_itens_recusados?: string[]
          p_nivel: Database["public"]["Enums"]["NivelAlcada"]
          p_requisicao_id: string
          p_usuario_id: string
        }
        Returns: Json
      }
      suprimentos_emitir_pedidos: {
        Args: { p_requisicao_id: string; p_usuario_id: string }
        Returns: undefined
      }
      suprimentos_enviar_aprovacao: {
        Args: { p_requisicao_id: string; p_usuario_id: string }
        Returns: Json
      }
      suprimentos_registrar_recebimento: {
        Args: {
          p_documento_recebedor: string | null
          p_nome_recebedor: string
          p_observacao: string | null
          p_pedido_id: string
          p_situacao: Database["public"]["Enums"]["SituacaoRecebimento"]
          p_usuario_id: string
        }
        Returns: Json
      }
      suprimentos_confirmar_compra: {
        Args: { p_pedido_id: string; p_usuario_id: string }
        Returns: undefined
      }
      suprimentos_reabrir_cotacao: {
        Args: { p_motivo: string; p_requisicao_id: string; p_usuario_id: string }
        Returns: Json
      }
      suprimentos_registrar_recebimento_itens: {
        Args: {
          p_avaria: boolean
          p_encerrar: boolean
          p_itens: Json
          p_observacao: string | null
          p_pedido_id: string
          p_usuario_id: string
        }
        Returns: Json
      }
      suprimentos_total_escolha: {
        Args: { p_requisicao_id: string }
        Returns: number
      }
    }
    Enums: {
      SituacaoItemNc:
        | "aberta"
        | "em_andamento"
        | "resolvida"
      PapelSeguranca:
        | "responsavel_frota"
        | "gestor_sms"
      TipoFormularioSeguranca:
        | "checklist"
        | "apr"
        | "pt"
        | "dds"
        | "epi"
      PeriodicidadeChecklist:
        | "diaria"
        | "semanal"
        | "eventual"
      RespostaChecklist:
        | "c"
        | "nc"
        | "na"
        | "ni"
      SituacaoChecklist:
        | "conforme"
        | "pendente"
        | "tratada"
      TipoNotificacaoSeguranca:
        | "nao_conformidade"
        | "nc_tratada"
        | "nc_item_resolvido"
      FormaPagamento:
        | "boleto"
        | "pix"
        | "transferencia"
        | "cartao_credito"
        | "cartao_debito"
        | "dinheiro"
        | "cheque"
      DecisaoAprovacao: "aprovada" | "devolvida" | "recusada"
      DirecaoInteracao: "cliente" | "concessionaria" | "interno"
      DirecaoMensagemWhatsapp: "entrada" | "saida"
      EstagioChamado:
        | "aberto"
        | "em_analise"
        | "aguardando_concessionaria"
        | "concluido"
      EstagioOportunidade:
        | "lead"
        | "levantamento_escopo"
        | "orcamento_elaboracao"
        | "proposta_enviada"
        | "negociacao"
        | "aprovada"
        | "perdida"
      JanelaColetaUsina: "manha" | "meio_dia" | "fim_tarde"
      ModalidadeFrete: "cif" | "fob"
      MotivoInativacaoUsina: "plano_encerrado" | "manual"
      NivelAlcada: "comprador" | "gerencia" | "diretoria"
      OrigemObra: "funil" | "manual"
      PapelDestinatario:
        | "responsavel"
        | "motorista_novo"
        | "motorista_removido"
        | "alerta_usina"
      PapelSuprimentos:
        | "comprador"
        | "aprovador_gerencia"
        | "aprovador_diretoria"
        | "recebedor"
      PerfilUsuario:
        | "comercial"
        | "engenharia"
        | "obra"
        | "admin"
        | "atendimento"
        | "logistica"
      PrioridadeChamado: "baixa" | "media" | "alta" | "critica"
      RamoCliente: "energia_solar" | "redes_subestacoes"
      SituacaoAlertaUsina: "aberto" | "resolvido" | "ignorado"
      SituacaoRecebimento: "conforme" | "inconforme" | "parcial"
      StatusEntregaPedido:
        | "pendente"
        | "recebido_conforme"
        | "recebido_inconforme"
        | "recebido_parcial"
      StatusObra: "em_andamento" | "concluida" | "atrasada"
      StatusOrcamento: "em_elaboracao" | "finalizado" | "revisao"
      StatusProgramacao: "rascunho" | "publicada" | "cancelada"
      StatusRequisicao:
        | "pendente"
        | "em_cotacao"
        | "aguardando_aprovacao"
        | "aprovada"
        | "recusada"
        | "pedido_emitido"
        | "concluida"
        | "cancelada"
      TipoAlertaUsina:
        | "falha"
        | "sem_comunicacao"
        | "sem_geracao"
        | "potencia_baixa"
        | "plano_a_vencer"
      TipoConversa: "obra" | "direta" | "grupo"
      TipoDestinoProgramacao: "obra" | "avulso"
      TipoIndisponibilidade: "funcionario" | "veiculo"
      TipoInteracao: "ligacao" | "email" | "reuniao" | "visita"
      TipoInteracaoChamado:
        | "ligacao"
        | "email"
        | "whatsapp"
        | "reuniao"
        | "visita"
        | "agencia_cosern"
        | "protocolo"
        | "nota_interna"
      TipoMensagemWhatsapp: "texto" | "imagem" | "documento" | "audio"
      TipoNotificacaoPosVenda:
        | "chamado_novo"
        | "chamado_vencido"
        | "chamado_atualizado"
        | "interacao_registrada"
        | "conversa_sem_dono"
        | "conversa_atribuida"
        | "chamado_direcionado"
        | "responsavel_alterado"
        | "chamado_sem_movimento"
      TipoNotificacaoSuprimentos:
        | "nova_requisicao"
        | "aprovacao_pendente"
        | "requisicao_devolvida"
        | "requisicao_recusada"
        | "requisicao_cancelada"
        | "pedido_emitido"
        | "recebimento_registrado"
        | "compra_confirmada"
        | "cotacao_reaberta"
      TipoOrcamentoItem: "material" | "kit"
      TipoProdutoSuprimentos: "material" | "servico" | "locacao"
      TipoProposta: "usina_solar" | "redes"
      TipoUnidadeConsumidora: "geradora" | "beneficiaria"
      TipoVeiculo:
        | "caminhonete"
        | "van"
        | "munck"
        | "caminhao"
        | "carro_passeio"
        | "outro"
      UrgenciaRequisicao: "normal" | "emergencial"
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R
      }
      ? R
      : never
    : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I
      }
      ? I
      : never
    : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U
      }
      ? U
      : never
    : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends (DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never) = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends (PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never) = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  public: {
    Enums: {
      SituacaoItemNc: ["aberta", "em_andamento", "resolvida"],
      PapelSeguranca: ["responsavel_frota", "gestor_sms"],
      TipoFormularioSeguranca: ["checklist", "apr", "pt", "dds", "epi"],
      PeriodicidadeChecklist: ["diaria", "semanal", "eventual"],
      RespostaChecklist: ["c", "nc", "na", "ni"],
      SituacaoChecklist: ["conforme", "pendente", "tratada"],
      TipoNotificacaoSeguranca: ["nao_conformidade", "nc_tratada", "nc_item_resolvido"],
      FormaPagamento: ["boleto", "pix", "transferencia", "cartao_credito", "cartao_debito", "dinheiro", "cheque"],
      DecisaoAprovacao: ["aprovada", "devolvida", "recusada"],
      DirecaoInteracao: ["cliente", "concessionaria", "interno"],
      DirecaoMensagemWhatsapp: ["entrada", "saida"],
      EstagioChamado: [
        "aberto",
        "em_analise",
        "aguardando_concessionaria",
        "concluido",
      ],
      EstagioOportunidade: [
        "lead",
        "levantamento_escopo",
        "orcamento_elaboracao",
        "proposta_enviada",
        "negociacao",
        "aprovada",
        "perdida",
      ],
      JanelaColetaUsina: ["manha", "meio_dia", "fim_tarde"],
      ModalidadeFrete: ["cif", "fob"],
      MotivoInativacaoUsina: ["plano_encerrado", "manual"],
      NivelAlcada: ["comprador", "gerencia", "diretoria"],
      OrigemObra: ["funil", "manual"],
      PapelDestinatario: [
        "responsavel",
        "motorista_novo",
        "motorista_removido",
        "alerta_usina",
      ],
      PapelSuprimentos: [
        "comprador",
        "aprovador_gerencia",
        "aprovador_diretoria",
        "recebedor",
      ],
      PerfilUsuario: [
        "comercial",
        "engenharia",
        "obra",
        "admin",
        "atendimento",
        "logistica",
      ],
      PrioridadeChamado: ["baixa", "media", "alta", "critica"],
      RamoCliente: ["energia_solar", "redes_subestacoes"],
      SituacaoAlertaUsina: ["aberto", "resolvido", "ignorado"],
      SituacaoRecebimento: ["conforme", "inconforme", "parcial"],
      StatusEntregaPedido: [
        "pendente",
        "recebido_conforme",
        "recebido_inconforme",
        "recebido_parcial",
      ],
      StatusObra: ["em_andamento", "concluida", "atrasada"],
      StatusOrcamento: ["em_elaboracao", "finalizado", "revisao"],
      StatusProgramacao: ["rascunho", "publicada", "cancelada"],
      StatusRequisicao: [
        "pendente",
        "em_cotacao",
        "aguardando_aprovacao",
        "aprovada",
        "recusada",
        "pedido_emitido",
        "concluida",
        "cancelada",
      ],
      TipoAlertaUsina: [
        "falha",
        "sem_comunicacao",
        "sem_geracao",
        "potencia_baixa",
        "plano_a_vencer",
      ],
      TipoConversa: ["obra", "direta", "grupo"],
      TipoDestinoProgramacao: ["obra", "avulso"],
      TipoIndisponibilidade: ["funcionario", "veiculo"],
      TipoInteracao: ["ligacao", "email", "reuniao", "visita"],
      TipoInteracaoChamado: [
        "ligacao",
        "email",
        "whatsapp",
        "reuniao",
        "visita",
        "agencia_cosern",
        "protocolo",
        "nota_interna",
      ],
      TipoMensagemWhatsapp: ["texto", "imagem", "documento", "audio"],
      TipoNotificacaoPosVenda: [
        "chamado_novo",
        "chamado_vencido",
        "chamado_atualizado",
        "interacao_registrada",
        "conversa_sem_dono",
        "conversa_atribuida",
        "chamado_direcionado",
        "responsavel_alterado",
        "chamado_sem_movimento",
      ],
      TipoNotificacaoSuprimentos: [
        "nova_requisicao",
        "aprovacao_pendente",
        "requisicao_devolvida",
        "requisicao_recusada",
        "requisicao_cancelada",
        "pedido_emitido",
        "recebimento_registrado",
        "compra_confirmada",
        "cotacao_reaberta",
      ],
      TipoOrcamentoItem: ["material", "kit"],
      TipoProdutoSuprimentos: ["material", "servico", "locacao"],
      TipoProposta: ["usina_solar", "redes"],
      TipoUnidadeConsumidora: ["geradora", "beneficiaria"],
      TipoVeiculo: [
        "caminhonete",
        "van",
        "munck",
        "caminhao",
        "carro_passeio",
        "outro",
      ],
      UrgenciaRequisicao: ["normal", "emergencial"],
    },
  },
} as const
