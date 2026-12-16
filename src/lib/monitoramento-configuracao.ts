// Configurações do módulo de monitoramento (tabela de uma linha só). SERVER ONLY.

import { supabase } from "@/lib/supabase";
import { CONFIGURACAO_PADRAO, type ConfiguracaoQuartil } from "@/lib/monitoramento-quartis";

/**
 * Sem a linha (ou antes de a migração 027 rodar) vale o padrão: a coleta não
 * pode parar por falta de configuração.
 */
export async function carregarConfiguracao(): Promise<ConfiguracaoQuartil> {
  const { data } = await supabase
    .from("ConfiguracaoMonitoramento")
    .select(
      "diasQuartil, minDiasQuartil, fatorIqr, slotInicioQuartil, slotFimQuartil, atencaoWhatsapp, atencaoSeguidas, atencaoNoDia, coletasParaNormalizar"
    )
    .eq("id", true)
    .maybeSingle();
  if (!data) return CONFIGURACAO_PADRAO;
  return { ...data, fatorIqr: Number(data.fatorIqr) };
}
