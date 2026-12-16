-- Monitoramento por inversor, fase 3 (16/12/2026):
--   - configurações do módulo (janela do quartil, carência, WhatsApp da Atenção);
--   - corrente por fase e potência reativa na leitura de 15 minutos;
--   - índice para buscar o MESMO horário dos últimos N dias de um inversor;
--   - entradas MPPT/string que o administrador marcou como "em desuso";
--   - contadores de persistência do alerta (base do aviso da Atenção);
--   - sino do monitoramento também para os alertas de inversor.
--
-- Tudo aditivo. Rodar inteiro, uma vez, no SQL Editor.

-- 1. Configurações (uma linha só) ---------------------------------------------

create table public."ConfiguracaoMonitoramento" (
  id boolean primary key default true check (id),
  -- Quantos dias corridos entram no cálculo dos quartis (Q1, Q3, IQR).
  "diasQuartil" smallint not null default 40 check ("diasQuartil" between 7 and 180),
  -- Mínimo de dias válidos no MESMO horário para o quartil valer (carência).
  "minDiasQuartil" smallint not null default 10 check ("minDiasQuartil" between 3 and 180),
  -- Multiplicador do IQR nos limites (1,5 é o padrão de Tukey).
  "fatorIqr" numeric not null default 1.5 check ("fatorIqr" > 0 and "fatorIqr" <= 5),
  -- Faixa do dia em que o quartil é checado, em quartos de hora
  -- (slot 32 = 08:00, 66 = 16:30).
  "slotInicioQuartil" smallint not null default 32 check ("slotInicioQuartil" between 24 and 75),
  "slotFimQuartil" smallint not null default 66 check ("slotFimQuartil" between 24 and 75),
  -- Atenção (desvio de quartil) vai para o WhatsApp quando persiste?
  "atencaoWhatsapp" boolean not null default true,
  -- ... por este número de coletas SEGUIDAS (2 = 30 minutos) ...
  "atencaoSeguidas" smallint not null default 2 check ("atencaoSeguidas" between 1 and 20),
  -- ... ou por este número de coletas no MESMO dia, mesmo intercaladas (0 = não usa).
  "atencaoNoDia" smallint not null default 0 check ("atencaoNoDia" between 0 and 60),
  -- Coletas seguidas sem o problema para dar o alerta por encerrado (2 = 30 min).
  "coletasParaNormalizar" smallint not null default 2 check ("coletasParaNormalizar" between 1 and 8),
  "atualizadoEm" timestamptz not null default now(),
  check ("slotInicioQuartil" <= "slotFimQuartil"),
  check ("minDiasQuartil" <= "diasQuartil")
);

insert into public."ConfiguracaoMonitoramento" (id) values (true) on conflict do nothing;

alter table public."ConfiguracaoMonitoramento" enable row level security;

-- 2. Leitura de 15 minutos: corrente por fase e potência reativa ---------------
-- Nulo = o modelo não manda o ponto (monofásico não tem fase B/C).

alter table public."LeituraInversor"
  add column "correnteFaseA" numeric,
  add column "correnteFaseB" numeric,
  add column "correnteFaseC" numeric,
  add column "potenciaReativaKvar" numeric;

-- O quartil compara 10:30 de hoje só com 10:30 dos últimos N dias do mesmo
-- inversor. A unique existente começa por (inversor, dataRef) e obrigaria a
-- varrer o dia inteiro de cada dia; esta vai direto ao horário.
create index "LeituraInversor_inversor_slot_idx"
  on public."LeituraInversor" ("inversorMonitoradoId", slot, "dataRef");

-- 3. Entradas em desuso ---------------------------------------------------------
-- "mppt:3", "string:7": entrada vazia de propósito ou em paralelo no campo.
-- Não alerta 0 A nem desvio de quartil.

alter table public."InversorMonitorado"
  add column "entradasIgnoradas" text[] not null default '{}';

-- 4. Persistência do alerta -----------------------------------------------------

alter table public."AlertaInversor"
  -- Coletas SEGUIDAS em que a ocorrência apareceu (zera ao falhar uma).
  add column seguidas smallint not null default 1,
  -- Coletas em que apareceu desde que abriu.
  add column vezes smallint not null default 1;

-- 5. Sino: alertas de inversor também ---------------------------------------------

alter table public."NotificacaoMonitoramento"
  alter column "alertaUsinaId" drop not null,
  add column "alertaInversorId" text
    references public."AlertaInversor"(id) on delete cascade,
  add constraint "NotificacaoMonitoramento_um_alerta"
    check (("alertaUsinaId" is null) <> ("alertaInversorId" is null));

create unique index "NotificacaoMonitoramento_inversor_key"
  on public."NotificacaoMonitoramento" ("usuarioId", "alertaInversorId")
  where "alertaInversorId" is not null;

-- 6. Fim das regras de porcentagem ----------------------------------------------
-- "Potência abaixo do padrão" (50% da mediana de 7 dias, coleta por usina) e
-- "potência % do normal" (70% de 14 dias, por inversor) saem: o quartil de 40
-- dias substitui as duas. Fecha o que estiver aberto delas.

update public."AlertaUsina"
   set situacao = 'resolvido', "resolvidoEm" = now()
 where tipo = 'potencia_baixa' and situacao = 'aberto';

update public."AlertaInversor"
   set "resolvidoEm" = now()
 where chave = 'potencia_baixa' and "resolvidoEm" is null;
