-- Módulo Segurança (checklists digitais). Só cria objetos novos: nada do que
-- existe é alterado. Os modelos iniciais (Munck, cinto/talabarte,
-- retroescavadeira e caminhão Sky) entram pelo 022.
--
-- Desenho:
-- * ModeloChecklist / ModeloChecklistItem / MotivoNaoConformidade: os
--   formulários, editáveis em Segurança → Modelos. O campo "tipo" deixa a mesma
--   base pronta para APR, PT, DDS e ficha de EPI.
-- * Checklist e filhas: o que foi preenchido em campo. O texto do item, os
--   motivos e os dados do modelo são copiados no preenchimento, para que editar
--   um modelo depois não mude o histórico.
-- * O id do checklist nasce no aparelho (UUID): reenviar o mesmo checklist
--   depois de uma queda de rede não cria duplicata.

begin;

-- 1. Tipos.

create type public."PapelSeguranca" as enum ('responsavel_frota', 'gestor_sms');
create type public."TipoFormularioSeguranca" as enum ('checklist', 'apr', 'pt', 'dds', 'epi');
create type public."PeriodicidadeChecklist" as enum ('diaria', 'semanal', 'eventual');
-- C = conforme, NC = não conforme, NA = não se aplica, NI = não inspecionado.
create type public."RespostaChecklist" as enum ('c', 'nc', 'na', 'ni');
-- pendente = tem item não conforme ainda sem tratativa do responsável.
create type public."SituacaoChecklist" as enum ('conforme', 'pendente', 'tratada');
create type public."TipoNotificacaoSeguranca" as enum ('nao_conformidade', 'nc_tratada');

-- 2. Papéis dentro do módulo. Qualquer pessoa preenche checklist; os papéis
-- dizem quem recebe os alertas e trata as não conformidades (responsável pela
-- frota) e quem mantém modelos e equipamentos (gestor de SMS).

create table public."PapelUsuarioSeguranca" (
  id text primary key default (gen_random_uuid())::text,
  "usuarioId" text not null references public."Usuario"(id) on delete cascade,
  papel public."PapelSeguranca" not null,
  "criadoPorId" text references public."Usuario"(id) on delete set null,
  "criadoEm" timestamptz not null default now(),
  unique ("usuarioId", papel)
);

-- 3. Equipamentos que não são veículos da frota (máquinas, cestos, cintos e
-- talabartes por número de série). Os veículos continuam em "Veiculo" e
-- aparecem junto na hora de escolher o equipamento do checklist.

create table public."EquipamentoSeguranca" (
  id text primary key default (gen_random_uuid())::text,
  descricao text not null,
  -- Livre: "Retroescavadeira", "Cinto de segurança"... Agrupa a lista no app.
  categoria text not null,
  -- Placa, número de série ou patrimônio.
  identificacao text,
  ativo boolean not null default true,
  "criadoPorId" text references public."Usuario"(id) on delete set null,
  "criadoEm" timestamptz not null default now()
);

-- 4. Modelos.

create table public."ModeloChecklist" (
  id text primary key default (gen_random_uuid())::text,
  -- Código do documento do SGI (FOR.CL.GOU.001).
  codigo text not null unique,
  titulo text not null,
  categoria text not null,
  tipo public."TipoFormularioSeguranca" not null default 'checklist',
  revisao text not null default '00',
  periodicidade public."PeriodicidadeChecklist" not null default 'diaria',
  "exigeEquipamento" boolean not null default true,
  -- Quem assina, na ordem: operador, encarregado, seguranca, responsavel_obra.
  assinaturas text[] not null default '{operador,encarregado}',
  -- Nota do procedimento, mostrada no preenchimento.
  instrucoes text,
  ativo boolean not null default true,
  "criadoEm" timestamptz not null default now(),
  "atualizadoEm" timestamptz not null default now(),
  constraint "ModeloChecklist_assinaturas_check" check (
    assinaturas <@ array['operador', 'encarregado', 'seguranca', 'responsavel_obra']
  )
);

create table public."ModeloChecklistItem" (
  id text primary key default (gen_random_uuid())::text,
  "modeloId" text not null references public."ModeloChecklist"(id) on delete cascade,
  ordem integer not null,
  secao text,
  texto text not null,
  -- Item usado não é apagado: sai do formulário e fica no histórico.
  ativo boolean not null default true,
  "criadoEm" timestamptz not null default now()
);

create index "ModeloChecklistItem_modelo_idx" on public."ModeloChecklistItem" ("modeloId", ordem);

create table public."MotivoNaoConformidade" (
  id text primary key default (gen_random_uuid())::text,
  "itemId" text not null references public."ModeloChecklistItem"(id) on delete cascade,
  ordem integer not null default 0,
  texto text not null,
  ativo boolean not null default true,
  "criadoEm" timestamptz not null default now()
);

create index "MotivoNaoConformidade_item_idx" on public."MotivoNaoConformidade" ("itemId", ordem);

-- 5. Checklists preenchidos.

create table public."Checklist" (
  -- Gerado no aparelho.
  id text primary key,
  numero bigint generated always as identity unique,
  "modeloId" text not null references public."ModeloChecklist"(id) on delete restrict,
  "modeloCodigo" text not null,
  "modeloTitulo" text not null,
  "modeloRevisao" text not null,
  -- Dia (ou início da semana) a que o checklist se refere. Vem preenchido com
  -- o dia de hoje e pode ser mudado.
  "dataReferencia" date not null,
  "clienteId" text references public."Cliente"(id) on delete set null,
  "centroCustoId" text references public."CentroCusto"(id) on delete set null,
  "equipamentoId" text references public."EquipamentoSeguranca"(id) on delete set null,
  "veiculoId" text references public."Veiculo"(id) on delete set null,
  -- Retrato do equipamento como estava no preenchimento (ou texto livre).
  "equipamentoDescricao" text,
  "autorId" text not null references public."Usuario"(id) on delete restrict,
  -- Relógio do aparelho, na hora de concluir.
  "preenchidoEm" timestamptz not null,
  -- Relógio do servidor, na chegada.
  "recebidoEm" timestamptz not null default now(),
  observacoes text,
  "totalC" integer not null default 0,
  "totalNc" integer not null default 0,
  "totalNa" integer not null default 0,
  "totalNi" integer not null default 0,
  situacao public."SituacaoChecklist" not null,
  tratativa text,
  "tratadoPorId" text references public."Usuario"(id) on delete set null,
  "tratadoEm" timestamptz,
  dispositivo text,
  constraint "Checklist_um_equipamento_check" check (num_nonnulls("equipamentoId", "veiculoId") <= 1)
);

create index "Checklist_data_idx" on public."Checklist" ("dataReferencia" desc);
create index "Checklist_pendentes_idx" on public."Checklist" ("recebidoEm" desc) where situacao = 'pendente';
create index "Checklist_autor_idx" on public."Checklist" ("autorId", "dataReferencia" desc);

create table public."ChecklistResposta" (
  id text primary key default (gen_random_uuid())::text,
  "checklistId" text not null references public."Checklist"(id) on delete cascade,
  "itemId" text references public."ModeloChecklistItem"(id) on delete set null,
  ordem integer not null,
  secao text,
  "textoItem" text not null,
  resposta public."RespostaChecklist" not null,
  -- Textos dos motivos escolhidos (retrato, como o item).
  motivos text[] not null default '{}',
  observacao text,
  constraint "ChecklistResposta_nc_check" check (
    resposta <> 'nc' or cardinality(motivos) > 0 or coalesce(btrim(observacao), '') <> ''
  ),
  constraint "ChecklistResposta_ni_check" check (
    resposta <> 'ni' or coalesce(btrim(observacao), '') <> ''
  )
);

create index "ChecklistResposta_checklist_idx" on public."ChecklistResposta" ("checklistId", ordem);

create table public."ChecklistAssinatura" (
  id text primary key default (gen_random_uuid())::text,
  "checklistId" text not null references public."Checklist"(id) on delete cascade,
  papel text not null,
  nome text not null,
  "funcionarioId" text references public."Funcionario"(id) on delete set null,
  -- PNG no bucket "seguranca".
  caminho text not null,
  "assinadoEm" timestamptz not null,
  unique ("checklistId", papel)
);

-- 6. Avisos (sino próprio na barra superior, como em Suprimentos).

create table public."NotificacaoSeguranca" (
  id text primary key default (gen_random_uuid())::text,
  "usuarioId" text not null references public."Usuario"(id) on delete cascade,
  "checklistId" text references public."Checklist"(id) on delete cascade,
  tipo public."TipoNotificacaoSeguranca" not null,
  titulo text not null,
  detalhe text,
  referencia text not null,
  "geradaPorId" text references public."Usuario"(id) on delete set null,
  "criadoEm" timestamptz not null default now(),
  "lidaEm" timestamptz,
  unique ("usuarioId", tipo, referencia)
);

create index "NotificacaoSeguranca_naoLidas_idx"
  on public."NotificacaoSeguranca" ("usuarioId", "criadoEm" desc)
  where "lidaEm" is null;

-- 7. Gravação atômica de um checklist vindo do aparelho. O app valida antes
-- (itens do modelo, motivos, assinaturas já no bucket); aqui ficam a
-- idempotência e a gravação em uma transação só.
--
-- p_dados: { id, modeloId, dataReferencia, clienteId, centroCustoId,
--   equipamentoId, veiculoId, equipamentoDescricao, preenchidoEm, observacoes,
--   dispositivo, respostas: [{itemId, ordem, secao, textoItem, resposta,
--   motivos, observacao}], assinaturas: [{papel, nome, funcionarioId,
--   caminho, assinadoEm}] }

create or replace function public.seguranca_registrar_checklist(p_dados jsonb, p_autor_id text)
returns jsonb
language plpgsql
as $$
declare
  v_id text := p_dados->>'id';
  v_existente record;
  v_modelo record;
  v_c integer; v_nc integer; v_na integer; v_ni integer;
  v_numero bigint;
begin
  select id, numero, situacao, "autorId" into v_existente from "Checklist" where id = v_id;
  if found then
    if v_existente."autorId" <> p_autor_id then
      raise exception 'Este checklist já foi enviado por outra pessoa.';
    end if;
    return jsonb_build_object('id', v_id, 'numero', v_existente.numero,
      'situacao', v_existente.situacao, 'novo', false);
  end if;

  select * into v_modelo from "ModeloChecklist" where id = p_dados->>'modeloId';
  if not found then
    raise exception 'Modelo de checklist não encontrado.';
  end if;

  select
    count(*) filter (where r->>'resposta' = 'c'),
    count(*) filter (where r->>'resposta' = 'nc'),
    count(*) filter (where r->>'resposta' = 'na'),
    count(*) filter (where r->>'resposta' = 'ni')
  into v_c, v_nc, v_na, v_ni
  from jsonb_array_elements(p_dados->'respostas') r;

  if v_c + v_nc + v_na + v_ni = 0 then
    raise exception 'Checklist sem respostas.';
  end if;

  insert into "Checklist" (
    id, "modeloId", "modeloCodigo", "modeloTitulo", "modeloRevisao", "dataReferencia",
    "clienteId", "centroCustoId", "equipamentoId", "veiculoId", "equipamentoDescricao",
    "autorId", "preenchidoEm", observacoes, "totalC", "totalNc", "totalNa", "totalNi",
    situacao, dispositivo
  ) values (
    v_id, v_modelo.id, v_modelo.codigo, v_modelo.titulo, v_modelo.revisao,
    (p_dados->>'dataReferencia')::date,
    nullif(p_dados->>'clienteId', ''), nullif(p_dados->>'centroCustoId', ''),
    nullif(p_dados->>'equipamentoId', ''), nullif(p_dados->>'veiculoId', ''),
    nullif(btrim(p_dados->>'equipamentoDescricao'), ''),
    p_autor_id, (p_dados->>'preenchidoEm')::timestamptz,
    nullif(btrim(p_dados->>'observacoes'), ''), v_c, v_nc, v_na, v_ni,
    case when v_nc > 0 then 'pendente' else 'conforme' end::"SituacaoChecklist",
    nullif(p_dados->>'dispositivo', '')
  )
  returning numero into v_numero;

  insert into "ChecklistResposta" (
    "checklistId", "itemId", ordem, secao, "textoItem", resposta, motivos, observacao
  )
  select v_id, nullif(r->>'itemId', ''), (r->>'ordem')::integer, nullif(r->>'secao', ''),
    r->>'textoItem', (r->>'resposta')::"RespostaChecklist",
    coalesce(array(select jsonb_array_elements_text(r->'motivos')), '{}'),
    nullif(btrim(r->>'observacao'), '')
  from jsonb_array_elements(p_dados->'respostas') r;

  insert into "ChecklistAssinatura" ("checklistId", papel, nome, "funcionarioId", caminho, "assinadoEm")
  select v_id, a->>'papel', a->>'nome', nullif(a->>'funcionarioId', ''), a->>'caminho',
    (a->>'assinadoEm')::timestamptz
  from jsonb_array_elements(coalesce(p_dados->'assinaturas', '[]'::jsonb)) a;

  return jsonb_build_object('id', v_id, 'numero', v_numero,
    'situacao', case when v_nc > 0 then 'pendente' else 'conforme' end, 'novo', true);
end;
$$;

revoke all on function public.seguranca_registrar_checklist(jsonb, text) from public, anon, authenticated;
grant execute on function public.seguranca_registrar_checklist(jsonb, text) to service_role;

-- 8. RLS ligada e sem policy, como no resto do schema (acesso só pela
-- service_role, no servidor).

alter table public."PapelUsuarioSeguranca" enable row level security;
alter table public."EquipamentoSeguranca"  enable row level security;
alter table public."ModeloChecklist"       enable row level security;
alter table public."ModeloChecklistItem"   enable row level security;
alter table public."MotivoNaoConformidade" enable row level security;
alter table public."Checklist"             enable row level security;
alter table public."ChecklistResposta"     enable row level security;
alter table public."ChecklistAssinatura"   enable row level security;
alter table public."NotificacaoSeguranca"  enable row level security;

-- 9. Bucket privado das assinaturas (PNG pequeno; 2 MB sobra).

insert into storage.buckets (id, name, public, file_size_limit)
values ('seguranca', 'seguranca', false, 2097152)
on conflict (id) do nothing;

commit;
