-- Leitura de 15 em 15 minutos de CADA INVERSOR das usinas monitoradas.
--
-- Até aqui o módulo só lia a PLANTA (getPowerStationList): potência, energia e
-- contagem de alarme somadas. Tensão por fase, MPPT e string só existem no
-- nível do dispositivo (getDeviceRealTimeData), que é o que esta migração
-- passa a guardar. Convive com LeituraUsina e LeituraHorariaUsina.
--
-- Guardado para sempre (decisão de 10/12/2026): é a base do "comparar com o
-- histórico do próprio inversor". Volume estimado: ~50 coletas/dia (06h–18h45)
-- × inversores. Com 30 inversores, ~550 mil linhas/ano, ~600 bytes cada — sem
-- payload cru de propósito, para não dobrar o tamanho.

-- Inversores de cada planta, descobertos pelo getDeviceList.
-- Uma UsinaMonitorada (planta do iSolarCloud) pode ter mais de um inversor.
create table public."InversorMonitorado" (
  id text primary key default (gen_random_uuid())::text,
  "usinaMonitoradaId" text not null
    references public."UsinaMonitorada"(id) on delete cascade,
  -- Chave do dispositivo no iSolarCloud ("1923480_1_1_1"): é o que a leitura
  -- em tempo real pede.
  "psKey" text not null,
  "numeroSerie" text,
  nome text,
  modelo text,
  -- Falso quando o inversor some do getDeviceList (trocado, removido).
  ativo boolean not null default true,
  -- Última vez que o getDeviceList confirmou este inversor.
  "verificadoEm" timestamptz not null default now(),
  "criadoEm" timestamptz not null default now()
);

create unique index "InversorMonitorado_psKey_key"
  on public."InversorMonitorado" ("psKey");
create index "InversorMonitorado_usina_idx"
  on public."InversorMonitorado" ("usinaMonitoradaId");

create table public."LeituraInversor" (
  id text primary key default (gen_random_uuid())::text,
  "inversorMonitoradoId" text not null
    references public."InversorMonitorado"(id) on delete cascade,

  -- Dia e quarto de hora em horário do Brasil: slot 0 = 00:00, 24 = 06:00,
  -- 75 = 18:45. Não UTC.
  "dataRef" date not null,
  slot smallint not null check (slot between 0 and 95),
  "coletadoEm" timestamptz not null default now(),

  -- Relógio do próprio inversor (device_time), sem fuso: vem no fuso que o
  -- instalador configurou, e já foi visto 1h adiantado.
  "horaDispositivo" timestamp,
  -- Falso quando o inversor devolveu dado velho (o iSolarCloud repete o último
  -- valor recebido, até de meses atrás). Nesse caso as grandezas abaixo ficam
  -- NULAS: gravar o valor velho contaminaria o histórico.
  "dadoNovo" boolean not null,

  -- Nulo = o modelo não tem o ponto ou não mandou; NUNCA zero.
  "tensaoFaseA" numeric,
  "tensaoFaseB" numeric,
  "tensaoFaseC" numeric,
  "potenciaAtivaKw" numeric,
  "energiaDiaKwh" numeric,
  "energiaMesKwh" numeric,
  "energiaTotalKwh" numeric,
  -- Índice 1 do array = MPPT 1 / String 1. Posição nula = ponto ausente.
  "mpptTensao" numeric[],
  "mpptCorrente" numeric[],
  "stringTensao" numeric[],
  "stringCorrente" numeric[],
  "isolamentoKohm" numeric,
  "temperaturaInternaC" numeric,
  -- Códigos crus do iSolarCloud, sem tradução: a escala varia por modelo.
  "statusOperacao" integer,
  "statusFalha" integer
);

-- Idempotente: retentativa ou coleta manual no mesmo quarto de hora atualiza.
create unique index "LeituraInversor_slot_key"
  on public."LeituraInversor" ("inversorMonitoradoId", "dataRef", slot);
create index "LeituraInversor_dataRef_idx"
  on public."LeituraInversor" ("dataRef");

-- RLS ligado e nenhuma policy: só o service role (que ignora RLS) acessa.
-- As tabelas mais antigas do módulo estão com RLS desligado; aqui já se nasce
-- fechado, para a chave pública nunca ler dado de cliente.
alter table public."InversorMonitorado" enable row level security;
alter table public."LeituraInversor" enable row level security;
