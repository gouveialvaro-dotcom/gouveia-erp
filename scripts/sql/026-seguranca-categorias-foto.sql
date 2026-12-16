-- Segurança: cadastro de categorias de checklist, equipamentos por categoria
-- e foto de quem assinou.
--
-- Cada modelo de checklist pertence a uma categoria e cada equipamento
-- (próprio ou veículo da frota) diz a quais categorias se aplica. No app, o
-- checklist só lista os equipamentos da categoria dele. Equipamento sem
-- nenhuma categoria continua aparecendo em todos, para um veículo recém-
-- cadastrado na frota não sumir do app antes de ser classificado.
--
-- Tudo aditivo. Rodar depois da 025.

-- 1. Categorias. Nascem dos textos que já existiam em modelos e equipamentos.
create table public."CategoriaChecklist" (
  id text primary key default (gen_random_uuid())::text,
  nome text not null,
  ativo boolean not null default true,
  "criadoEm" timestamptz not null default now()
);
create unique index "CategoriaChecklist_nome_key" on public."CategoriaChecklist" (lower(btrim(nome)));

insert into public."CategoriaChecklist" (nome)
select distinct on (lower(btrim(nome))) btrim(nome)
from (
  select categoria as nome from public."ModeloChecklist"
  union all
  select categoria from public."EquipamentoSeguranca"
) t
where coalesce(btrim(nome), '') <> ''
order by lower(btrim(nome)), nome;

-- 2. Modelo -> categoria. O texto "categoria" do modelo continua sendo
-- gravado (é o nome da categoria) porque agrupa os modelos no app.
alter table public."ModeloChecklist"
  add column "categoriaId" text references public."CategoriaChecklist"(id) on delete set null;

update public."ModeloChecklist" m set "categoriaId" = c.id
from public."CategoriaChecklist" c
where lower(btrim(c.nome)) = lower(btrim(m.categoria));

-- 3. Equipamento/veículo -> categorias (N para N).
create table public."EquipamentoCategoriaChecklist" (
  id text primary key default (gen_random_uuid())::text,
  "categoriaId" text not null references public."CategoriaChecklist"(id) on delete cascade,
  "equipamentoId" text references public."EquipamentoSeguranca"(id) on delete cascade,
  "veiculoId" text references public."Veiculo"(id) on delete cascade,
  constraint "EquipamentoCategoriaChecklist_um_check" check (num_nonnulls("equipamentoId", "veiculoId") = 1)
);
create unique index "EquipamentoCategoriaChecklist_equip_key"
  on public."EquipamentoCategoriaChecklist" ("equipamentoId", "categoriaId") where "equipamentoId" is not null;
create unique index "EquipamentoCategoriaChecklist_veiculo_key"
  on public."EquipamentoCategoriaChecklist" ("veiculoId", "categoriaId") where "veiculoId" is not null;

-- Equipamentos: a categoria em texto que tinham vira o vínculo.
insert into public."EquipamentoCategoriaChecklist" ("categoriaId", "equipamentoId")
select c.id, e.id
from public."EquipamentoSeguranca" e
join public."CategoriaChecklist" c on lower(btrim(c.nome)) = lower(btrim(e.categoria));

-- Veículos da frota: entram na categoria "Veículos", se ela existir (é a dos
-- checklists de caminhão importados na 022).
insert into public."EquipamentoCategoriaChecklist" ("categoriaId", "veiculoId")
select c.id, v.id
from public."Veiculo" v
cross join public."CategoriaChecklist" c
where lower(btrim(c.nome)) = 'veículos';

-- O texto livre do equipamento deixa de ser obrigatório (as categorias agora
-- são os vínculos acima). Fica a coluna para o histórico.
alter table public."EquipamentoSeguranca" alter column categoria drop not null;

alter table public."CategoriaChecklist" enable row level security;
alter table public."EquipamentoCategoriaChecklist" enable row level security;

-- 4. Foto tirada ao final, depois das assinaturas, para comprovar quem
-- assinou. JPEG no bucket "seguranca".
alter table public."Checklist"
  add column "fotoCaminho" text,
  add column "fotoEm" timestamptz;
