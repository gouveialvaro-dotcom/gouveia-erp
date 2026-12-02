-- Leitura de hora em hora das usinas monitoradas.
--
-- Convive com a LeituraUsina (3 janelas por dia), não a substitui: as janelas
-- continuam sendo a base da mediana de referência e dos alertas de potência e
-- geração. Esta tabela dá a curva do dia e é a fonte do status online/offline
-- e do alerta `sem_comunicacao`, que passou a ser responsabilidade da coleta
-- horária (ver src/lib/monitoramento-horaria.ts).
--
-- Volume: ~13 coletas/dia (06h–18h) × usinas ativas. Com 150 usinas, ~700 mil
-- linhas/ano — linhas estreitas, sem payload.

create table public."LeituraHorariaUsina" (
  id text primary key default (gen_random_uuid())::text,
  "usinaMonitoradaId" text not null
    references public."UsinaMonitorada"(id) on delete cascade,

  -- Dia solar e hora cheia em horário do Brasil (0–23), não UTC.
  "dataRef" date not null,
  hora smallint not null check (hora between 0 and 23),
  "coletadoEm" timestamptz not null default now(),

  -- ps_status da planta = 1. Sozinho não basta para dizer "online".
  comunicando boolean not null,
  -- Quando a planta atualizou a potência pela última vez (curr_power_update_time).
  "atualizadoNaPlantaEm" timestamptz,
  -- Decisão da coleta: falso quando a planta está há 2h ou mais sem atualizar.
  online boolean not null,

  -- Nulo = API não devolveu o ponto; NUNCA zero.
  "potenciaInstantaneaKw" numeric,
  "energiaDiaKwh" numeric,
  "acusaFalha" boolean not null default false
);

-- Idempotente: retentativa ou coleta manual na mesma hora atualiza a linha.
create unique index "LeituraHorariaUsina_hora_key"
  on public."LeituraHorariaUsina" ("usinaMonitoradaId", "dataRef", hora);
create index "LeituraHorariaUsina_dataRef_idx"
  on public."LeituraHorariaUsina" ("dataRef");

-- Mesmo regime das demais tabelas do módulo: acesso só pelo service role.
