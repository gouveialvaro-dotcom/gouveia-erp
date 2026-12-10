-- Fase 2 do monitoramento por inversor: alertas gravados e aviso de WhatsApp
-- dos críticos (decisão de 10/12/2026: só crítico vai para o WhatsApp).
--
-- Tudo aditivo: duas tabelas novas, uma coluna em Usuario e uma em
-- EnvioWhatsapp.

-- Alertas que a análise de 15 em 15 minutos encontrou em cada inversor
-- (ver src/lib/monitoramento-analise.ts). Um alerta fica aberto enquanto a
-- ocorrência continuar aparecendo; fecha depois de 30 minutos sem ela.
create table public."AlertaInversor" (
  id text primary key default (gen_random_uuid())::text,
  "inversorMonitoradoId" text not null
    references public."InversorMonitorado"(id) on delete cascade,
  -- Identidade da ocorrência: "falha_inversor", "fase_sem_tensao_B",
  -- "tensao_critica_C", "offline", ... Mesma chave aberta = mesmo problema.
  chave text not null,
  gravidade text not null check (gravidade in ('critico', 'falha', 'alerta', 'offline')),
  mensagem text not null,
  "abertoEm" timestamptz not null default now(),
  -- Última coleta em que a ocorrência apareceu: base do fechamento.
  "vistoEm" timestamptz not null default now(),
  "resolvidoEm" timestamptz,
  -- Quando o aviso de WhatsApp foi gerado (só críticos). Nulo = não avisado.
  "notificadoEm" timestamptz
);

-- No máximo um alerta ABERTO por inversor e chave.
create unique index "AlertaInversor_aberto_key"
  on public."AlertaInversor" ("inversorMonitoradoId", chave)
  where "resolvidoEm" is null;
create index "AlertaInversor_abertoEm_idx" on public."AlertaInversor" ("abertoEm");

-- Grupos de WhatsApp que recebem os alertas críticos. O número corporativo
-- (instância da uazapi) precisa ser membro do grupo.
create table public."GrupoAlertaWhatsapp" (
  id text primary key default (gen_random_uuid())::text,
  -- Identificador do grupo no WhatsApp ("120363…@g.us").
  jid text not null,
  nome text not null,
  ativo boolean not null default true,
  "criadoEm" timestamptz not null default now()
);
create unique index "GrupoAlertaWhatsapp_jid_key" on public."GrupoAlertaWhatsapp" (jid);

-- Usuário escolhido para receber, no próprio telefone, os alertas críticos.
alter table public."Usuario"
  add column "recebeAlertaCritico" boolean not null default false;

-- Envio ligado ao alerta de inversor que o originou.
alter table public."EnvioWhatsapp"
  add column "alertaInversorId" text
    references public."AlertaInversor"(id) on delete set null;

alter table public."AlertaInversor" enable row level security;
alter table public."GrupoAlertaWhatsapp" enable row level security;
