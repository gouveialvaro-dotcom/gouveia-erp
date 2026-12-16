-- Segurança: tratativa por item não conforme, com anexos (fotos e PDF).
--
-- Até aqui a tratativa era uma só, no checklist inteiro. Agora cada item NC
-- tem o próprio andamento: um pode ser resolvido na hora e outro ir para a
-- oficina com prazo. O checklist só fica "tratado" quando todos os itens NC
-- estão resolvidos. As colunas antigas de Checklist (tratativa, tratadoPorId,
-- tratadoEm) ficam para o histórico e passam a registrar o fechamento final.
--
-- Tudo aditivo. Rodar depois da 021.

-- 1. Situação de cada item não conforme.
create type public."SituacaoItemNc" as enum ('aberta', 'em_andamento', 'resolvida');

alter table public."ChecklistResposta"
  add column "ncSituacao" public."SituacaoItemNc",
  -- Data prevista de solução (ex.: retorno da oficina). Opcional.
  add column "ncPrazo" date,
  add column "ncResolvidaEm" timestamptz,
  add column "ncResolvidaPorId" text references public."Usuario"(id) on delete set null;

-- Só item NC tem situação, e todo item NC tem.
update public."ChecklistResposta" r
set "ncSituacao" = case when c.situacao = 'tratada' then 'resolvida'::public."SituacaoItemNc" else 'aberta' end,
    "ncResolvidaEm" = case when c.situacao = 'tratada' then c."tratadoEm" end,
    "ncResolvidaPorId" = case when c.situacao = 'tratada' then c."tratadoPorId" end
from public."Checklist" c
where c.id = r."checklistId" and r.resposta = 'nc';

alter table public."ChecklistResposta"
  add constraint "ChecklistResposta_ncSituacao_check"
  check ((resposta = 'nc') = ("ncSituacao" is not null));

create index "ChecklistResposta_nc_abertas_idx"
  on public."ChecklistResposta" ("checklistId")
  where "ncSituacao" in ('aberta', 'em_andamento');

-- 2. Registros da tratativa de cada item: andamentos e o fechamento.
create table public."TratativaItem" (
  id text primary key default (gen_random_uuid())::text,
  "respostaId" text not null references public."ChecklistResposta"(id) on delete cascade,
  "checklistId" text not null references public."Checklist"(id) on delete cascade,
  texto text not null,
  -- Situação em que o item ficou com este registro.
  situacao public."SituacaoItemNc" not null check (situacao <> 'aberta'),
  prazo date,
  "autorId" text references public."Usuario"(id) on delete set null,
  "criadoEm" timestamptz not null default now()
);
create index "TratativaItem_resposta_idx" on public."TratativaItem" ("respostaId", "criadoEm");

-- Checklists que já estavam tratados: a tratativa geral vira o registro de
-- fechamento de cada item NC, para o histórico aparecer no lugar novo.
insert into public."TratativaItem" ("respostaId", "checklistId", texto, situacao, "autorId", "criadoEm")
select r.id, c.id, c.tratativa, 'resolvida', c."tratadoPorId", coalesce(c."tratadoEm", now())
from public."Checklist" c
join public."ChecklistResposta" r on r."checklistId" = c.id and r.resposta = 'nc'
where c.situacao = 'tratada' and coalesce(btrim(c.tratativa), '') <> '';

-- 3. Anexos (fotos e PDF, como ordem de serviço da oficina).
create table public."AnexoTratativa" (
  id text primary key default (gen_random_uuid())::text,
  "tratativaId" text not null references public."TratativaItem"(id) on delete cascade,
  "checklistId" text not null references public."Checklist"(id) on delete cascade,
  -- Caminho no bucket "seguranca".
  caminho text not null,
  nome text not null,
  "tipoMime" text not null,
  tamanho integer not null,
  "criadoEm" timestamptz not null default now()
);
create index "AnexoTratativa_tratativa_idx" on public."AnexoTratativa" ("tratativaId");

alter table public."TratativaItem" enable row level security;
alter table public."AnexoTratativa" enable row level security;

-- 4. Bucket: PDF de oficina passa fácil de 2 MB.
update storage.buckets set file_size_limit = 10485760 where id = 'seguranca';

-- 5. Aviso ao autor quando um item é resolvido (o "nc_tratada" segue para o
-- fechamento do checklist inteiro).
alter type public."TipoNotificacaoSeguranca" add value if not exists 'nc_item_resolvido';

-- 6. Item NC nasce "aberta" (vale para o que chega do app de campo).
create or replace function public.seguranca_nc_nasce_aberta()
returns trigger
language plpgsql
as $$
begin
  if new.resposta = 'nc' and new."ncSituacao" is null then
    new."ncSituacao" := 'aberta';
  end if;
  return new;
end;
$$;

create trigger "ChecklistResposta_nc_aberta"
  before insert on public."ChecklistResposta"
  for each row execute function public.seguranca_nc_nasce_aberta();

-- 7. Registro atômico de um andamento ou fechamento de item, com anexos já
-- enviados ao bucket. Trava o checklist para dois fechamentos simultâneos não
-- deixarem a situação dele errada. Quando o último item NC é resolvido, o
-- checklist passa a "tratada".
create or replace function public.seguranca_registrar_tratativa_item(
  p_resposta_id text,
  p_autor_id text,
  p_texto text,
  p_situacao public."SituacaoItemNc",
  p_prazo date,
  p_anexos jsonb
)
returns jsonb
language plpgsql
as $$
declare
  v_resposta record;
  v_tratativa_id text;
  v_abertas integer;
  v_fechou boolean := false;
begin
  if p_situacao not in ('em_andamento', 'resolvida') then
    raise exception 'Situação inválida.';
  end if;
  if coalesce(btrim(p_texto), '') = '' then
    raise exception 'Descreva o que foi feito.';
  end if;

  -- Trava o checklist ANTES de ler a situação do item.
  perform 1 from "Checklist" c
  join "ChecklistResposta" r on r."checklistId" = c.id
  where r.id = p_resposta_id
  for update of c;

  select r.id, r."checklistId", r."ncSituacao" into v_resposta
  from "ChecklistResposta" r where r.id = p_resposta_id;
  if not found or v_resposta."ncSituacao" is null then
    raise exception 'Item não conforme não encontrado.';
  end if;

  if v_resposta."ncSituacao" = 'resolvida' then
    raise exception 'Este item já foi resolvido.';
  end if;

  insert into "TratativaItem" ("respostaId", "checklistId", texto, situacao, prazo, "autorId")
  values (p_resposta_id, v_resposta."checklistId", btrim(p_texto), p_situacao, p_prazo, p_autor_id)
  returning id into v_tratativa_id;

  insert into "AnexoTratativa" ("tratativaId", "checklistId", caminho, nome, "tipoMime", tamanho)
  select v_tratativa_id, v_resposta."checklistId", a->>'caminho', a->>'nome', a->>'tipoMime',
    (a->>'tamanho')::integer
  from jsonb_array_elements(coalesce(p_anexos, '[]'::jsonb)) a;

  update "ChecklistResposta" set
    "ncSituacao" = p_situacao,
    "ncPrazo" = case when p_situacao = 'em_andamento' then coalesce(p_prazo, "ncPrazo") else "ncPrazo" end,
    "ncResolvidaEm" = case when p_situacao = 'resolvida' then now() end,
    "ncResolvidaPorId" = case when p_situacao = 'resolvida' then p_autor_id end
  where id = p_resposta_id;

  select count(*) into v_abertas from "ChecklistResposta"
  where "checklistId" = v_resposta."checklistId" and "ncSituacao" in ('aberta', 'em_andamento');

  if v_abertas = 0 then
    update "Checklist" set situacao = 'tratada', "tratadoPorId" = p_autor_id, "tratadoEm" = now()
    where id = v_resposta."checklistId" and situacao = 'pendente';
    v_fechou := found;
  end if;

  return jsonb_build_object('tratativaId', v_tratativa_id, 'checklistId', v_resposta."checklistId",
    'itensAbertos', v_abertas, 'checklistTratado', v_fechou);
end;
$$;

revoke all on function public.seguranca_registrar_tratativa_item(text, text, text, public."SituacaoItemNc", date, jsonb)
  from public, anon, authenticated;
grant execute on function public.seguranca_registrar_tratativa_item(text, text, text, public."SituacaoItemNc", date, jsonb)
  to service_role;
