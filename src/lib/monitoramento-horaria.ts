// Coleta de hora em hora das usinas monitoradas. SERVER ONLY.
//
// Roda das 06h às 18h (Brasil) e responde três perguntas por usina:
//   - está online? (atualizou no iSolarCloud nas últimas 2 horas)
//   - qual a potência agora?
//   - quanto gerou no dia até este momento?
//
// Convive com a coleta das 3 janelas (monitoramento-coleta.ts), que segue dona
// da mediana de referência e dos alertas de falha, potência baixa, sem geração
// e plano a vencer. Esta aqui é dona de UM alerta só: `sem_comunicacao`.
//
// Não inativa usina por plano vencido — isso continua nas janelas. Aqui só se
// filtra quem é elegível, para não coletar de quem não paga.

import { supabase } from "@/lib/supabase";
import { acusaFalha, estaComunicando, listarUsinas } from "@/lib/isolarcloud";
import {
  criarNotificacoesMonitoramento,
  SELECT_USINA_COLETA,
} from "@/lib/monitoramento-coleta";
import {
  dataRefBrasil,
  dentroDaFaixaHoraria,
  elegivelParaColeta,
  estaOnline,
  HORA_MINIMA_ALERTA_OFFLINE,
  horaBrasil,
  mensagemDoAlerta,
  minutosSemAtualizar,
  referenciaAlerta,
} from "@/lib/monitoramento";

export type ResultadoColetaHoraria = {
  dataRef: string;
  hora: number;
  /** Verdadeiro quando chamada fora de 06h–18h sem `forcar`: nada foi feito. */
  foraDaFaixa: boolean;
  elegiveis: number;
  gravadas: number;
  online: number;
  offline: number;
  alertasAbertos: number;
  alertasResolvidos: number;
  /** Cadastradas aqui que a conta do iSolarCloud não devolveu. */
  semRetorno: string[];
  /** Falha de COLETA (API, rede, banco) — nunca é usina em falha. */
  erro: string | null;
};

export async function coletarHora(
  opcoes: { agora?: Date; forcar?: boolean } = {}
): Promise<ResultadoColetaHoraria> {
  const agora = opcoes.agora ?? new Date();
  const hoje = dataRefBrasil(agora);
  const hora = horaBrasil(agora);

  const resultado: ResultadoColetaHoraria = {
    dataRef: hoje,
    hora,
    foraDaFaixa: false,
    elegiveis: 0,
    gravadas: 0,
    online: 0,
    offline: 0,
    alertasAbertos: 0,
    alertasResolvidos: 0,
    semRetorno: [],
    erro: null,
  };

  // O cron já só dispara na faixa; esta trava cobre execução atrasada pela fila
  // e chamada manual à noite, quando toda usina tem potência zero e "offline"
  // seria só o datalogger dormindo.
  if (!opcoes.forcar && !dentroDaFaixaHoraria(hora)) {
    resultado.foraDaFaixa = true;
    return resultado;
  }

  const { data: cadastradas, error: erroCadastro } = await supabase
    .from("UsinaMonitorada")
    .select(SELECT_USINA_COLETA)
    .eq("ativo", true);
  if (erroCadastro) {
    resultado.erro = `Falha ao ler as usinas: ${erroCadastro.message}`;
    return resultado;
  }

  const elegiveis = (cadastradas ?? []).filter(
    (u) => u.cliente && elegivelParaColeta(u, u.cliente, hoje)
  );
  resultado.elegiveis = elegiveis.length;
  if (!elegiveis.length) return resultado;

  // Uma chamada traz todas as plantas da conta — mesma razão da coleta das janelas.
  const resposta = await listarUsinas();
  if (!resposta.ok) {
    resultado.erro = resposta.erro;
    return resultado;
  }
  const porPsId = new Map(resposta.dados.map((p) => [p.psId, p]));
  const ids = elegiveis.map((u) => u.id);

  const [{ data: anterioresData }, { data: alertasData }] = await Promise.all([
    // Última leitura de hoje ANTES desta hora: base da tolerância de 2 horas
    // quando a planta não manda carimbo de atualização.
    supabase
      .from("LeituraHorariaUsina")
      .select("usinaMonitoradaId, hora, comunicando")
      .in("usinaMonitoradaId", ids)
      .eq("dataRef", hoje)
      .lt("hora", hora)
      .order("hora", { ascending: false }),
    supabase
      .from("AlertaUsina")
      .select("id, usinaMonitoradaId")
      .in("usinaMonitoradaId", ids)
      .eq("tipo", "sem_comunicacao")
      .eq("situacao", "aberto"),
  ]);

  const anterior = new Map<string, boolean>();
  for (const l of anterioresData ?? []) {
    if (!anterior.has(l.usinaMonitoradaId)) anterior.set(l.usinaMonitoradaId, l.comunicando);
  }
  const alertaAbertoPorUsina = new Map(
    (alertasData ?? []).map((a) => [a.usinaMonitoradaId, a.id])
  );

  const coletadoEm = agora.toISOString();
  const linhas = [];
  const paraAbrir = [];
  const paraResolver: string[] = [];

  for (const usina of elegiveis) {
    const planta = porPsId.get(usina.psId);
    // Problema de cadastro, não usina parada: não vira leitura nem alerta.
    if (!planta) {
      resultado.semRetorno.push(usina.psId);
      continue;
    }

    const comunicando = estaComunicando(planta);
    const minutos = minutosSemAtualizar(planta.atualizadoEm, agora);
    const online = estaOnline({
      minutosSemAtualizar: minutos,
      comunicando,
      comunicandoHoraAnterior: anterior.get(usina.id) ?? null,
    });

    linhas.push({
      usinaMonitoradaId: usina.id,
      dataRef: hoje,
      hora,
      coletadoEm,
      comunicando,
      atualizadoNaPlantaEm: normalizarInstante(planta.atualizadoEm),
      online,
      potenciaInstantaneaKw: planta.potenciaAtualKw,
      energiaDiaKwh: planta.energiaDiaKwh,
      acusaFalha: acusaFalha(planta),
    });

    if (online) {
      resultado.online++;
      const alertaId = alertaAbertoPorUsina.get(usina.id);
      if (alertaId) paraResolver.push(alertaId);
    } else {
      resultado.offline++;
      // Já existe alerta aberto (mesmo de dia anterior): é o mesmo problema,
      // não se abre outro — senão a usina parada geraria um alerta por dia.
      if (alertaAbertoPorUsina.has(usina.id)) continue;
      if (hora < HORA_MINIMA_ALERTA_OFFLINE) continue;

      const cliente = usina.cliente as { razaoSocial?: string } | null;
      paraAbrir.push({
        usinaMonitoradaId: usina.id,
        tipo: "sem_comunicacao" as const,
        referencia: referenciaAlerta("sem_comunicacao", { dataRef: hoje }),
        situacao: "aberto" as const,
        // Reabertura no mesmo dia reaproveita a chave única: limpa o fechamento
        // e a última notificação para o aviso sair de novo.
        resolvidoEm: null,
        ultimaNotificacaoEm: null,
        mensagem: mensagemDoAlerta({
          tipo: "sem_comunicacao",
          usina: planta.nome,
          cliente: cliente?.razaoSocial ?? "—",
          detalhe: minutos !== null ? `há ${formatarDuracao(minutos)}` : null,
        }),
        valorObservado: minutos,
        valorReferencia: null,
      });
    }
  }

  if (linhas.length) {
    const { error } = await supabase
      .from("LeituraHorariaUsina")
      .upsert(linhas, { onConflict: "usinaMonitoradaId,dataRef,hora" });
    if (error) {
      resultado.erro = `Falha ao gravar as leituras horárias: ${error.message}`;
      return resultado;
    }
    resultado.gravadas = linhas.length;
  }

  if (paraAbrir.length) {
    const { error } = await supabase
      .from("AlertaUsina")
      .upsert(paraAbrir, { onConflict: "usinaMonitoradaId,tipo,referencia" });
    if (error) resultado.erro = `Falha ao abrir alertas: ${error.message}`;
    else resultado.alertasAbertos = paraAbrir.length;
  }

  if (paraResolver.length) {
    const { error } = await supabase
      .from("AlertaUsina")
      .update({ situacao: "resolvido", resolvidoEm: coletadoEm })
      .in("id", paraResolver);
    if (error) resultado.erro = `Falha ao resolver alertas: ${error.message}`;
    else resultado.alertasResolvidos = paraResolver.length;
  }

  if (resultado.alertasAbertos) await criarNotificacoesMonitoramento(hoje);

  return resultado;
}

/** O carimbo vem com offset (+08:00); grava em ISO UTC ou nulo se ilegível. */
function normalizarInstante(valor: string | null) {
  if (!valor) return null;
  const ms = Date.parse(valor);
  return Number.isNaN(ms) ? null : new Date(ms).toISOString();
}

function formatarDuracao(minutos: number) {
  if (minutos < 60) return `${minutos} min`;
  const horas = Math.floor(minutos / 60);
  if (horas < 48) return `${horas}h`;
  return `${Math.floor(horas / 24)} dias`;
}
