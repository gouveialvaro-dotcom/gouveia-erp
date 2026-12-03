-- Suprimentos: desconto total na cotação e aprovação parcial de itens.
--
-- Rodar DEPOIS do 018 e ANTES do merge do código que usa as colunas novas. Só
-- acrescenta colunas e troca funções; nada é apagado.
--
--  1. Desconto total: o fornecedor que dá desconto no valor final da nota tem
--     o campo "valorDesconto" na cotação. Quando a compra é dividida e só
--     parte dos itens fica com ele, o desconto entra na proporção do valor
--     escolhido sobre o valor cotado. O pedido guarda o desconto aplicado.
--  2. Aprovação parcial: o aprovador pode aprovar sem alguns itens. Os itens
--     tirados ficam marcados como recusados (com o motivo) e saem do total,
--     dos pedidos e das próximas rodadas; o resto da compra segue.
--
-- Rodar no SQL Editor do Supabase, inteiro de uma vez.

begin;

-- 1. Colunas novas.
alter table public."Cotacao"
  add column if not exists "valorDesconto" numeric(14, 2) not null default 0;
alter table public."Cotacao" drop constraint if exists "Cotacao_valorDesconto_check";
alter table public."Cotacao" add constraint "Cotacao_valorDesconto_check" check ("valorDesconto" >= 0);

alter table public."PedidoCompra"
  add column if not exists "valorDesconto" numeric(14, 2) not null default 0;

alter table public."RequisicaoItem"
  add column if not exists "recusadoEm" timestamptz,
  add column if not exists "recusadoPorId" text references public."Usuario"(id) on delete set null,
  add column if not exists "motivoRecusa" text;

-- Itens que o aprovador tirou nesta decisão (ids de RequisicaoItem).
alter table public."Aprovacao"
  add column if not exists "itensRecusados" text[] not null default '{}';

-- 2. Desconto de uma cotação proporcional aos itens escolhidos dela.
-- Base: tudo o que o fornecedor cotou (inclusive item recusado depois), para o
-- desconto de uma nota cheia não migrar inteiro para uma compra menor.
create or replace function public.suprimentos_desconto_aplicado(p_cotacao_id text, p_valor_itens numeric)
returns numeric
language sql
stable
set search_path = public
as $$
  select case
    when c."valorDesconto" <= 0 or b.cotados <= 0 then 0
    else least(p_valor_itens, round(c."valorDesconto" * p_valor_itens / b.cotados, 2))
  end::numeric(14, 2)
  from "Cotacao" c
  cross join lateral (
    select coalesce(sum(round(ri.quantidade * ci."precoUnitario", 2)), 0) as cotados
    from "CotacaoItem" ci
    join "RequisicaoItem" ri on ri.id = ci."requisicaoItemId"
    where ci."cotacaoId" = c.id
  ) b
  where c.id = p_cotacao_id;
$$;

-- Por fornecedor usado na escolha: itens, desconto, frete e DIFAL. Itens
-- recusados na aprovação ficam de fora.
create or replace function public.suprimentos_escolha_por_cotacao(p_requisicao_id text)
returns table (
  "cotacaoId" text,
  "faturadoCliente" boolean,
  itens numeric,
  desconto numeric,
  frete numeric,
  difal numeric
)
language sql
stable
set search_path = public
as $$
  select
    u.id,
    u."faturadoCliente",
    u.itens,
    suprimentos_desconto_aplicado(u.id, u.itens),
    u.frete,
    u.difal
  from (
    select
      c.id,
      c."faturadoCliente",
      c."valorFrete" as frete,
      case when c."incideDifal" then c."valorDifal" else 0 end as difal,
      sum(round(ri.quantidade * ci."precoUnitario", 2)) as itens
    from "RequisicaoItem" ri
    join "CotacaoItem" ci on ci.id = ri."cotacaoItemVencedorId"
    join "Cotacao" c on c.id = ci."cotacaoId"
    where ri."requisicaoId" = p_requisicao_id and ri."recusadoEm" is null
    group by c.id
  ) u;
$$;

-- Total da compra escolhida: itens − desconto + frete + DIFAL de cada
-- fornecedor usado. A tela faz a mesma conta em src/lib/suprimentos-cotacao.ts.
create or replace function public.suprimentos_total_escolha(p_requisicao_id text)
returns numeric
language sql
stable
set search_path = public
as $$
  select coalesce(sum(itens - desconto + frete + difal), 0)::numeric(14, 2)
  from suprimentos_escolha_por_cotacao(p_requisicao_id);
$$;

create or replace function public.suprimentos_total_cliente(p_requisicao_id text)
returns numeric
language sql
stable
set search_path = public
as $$
  select coalesce(sum(itens - desconto + frete + difal) filter (where "faturadoCliente"), 0)::numeric(14, 2)
  from suprimentos_escolha_por_cotacao(p_requisicao_id);
$$;

-- 3. Pedidos: com desconto e sem os itens recusados.
create or replace function public.suprimentos_emitir_pedidos(p_requisicao_id text, p_usuario_id text)
returns void
language plpgsql
set search_path = public
as $$
declare
  r "Requisicao"%rowtype;
  c "Cotacao"%rowtype;
  v_letra integer := 0;
  v_sufixo text;
  v_pedido text;
  v_empresa_obra text;
  v_itens numeric(14, 2);
  v_desconto numeric(14, 2);
  v_difal numeric(14, 2);
begin
  select * into r from "Requisicao" where id = p_requisicao_id;
  -- Só requisições antigas, de obra, têm empresa padrão.
  select "empresaId" into v_empresa_obra from "ObraFaturamento" where "obraId" = r."obraId";

  for c in
    select * from "Cotacao"
    where id in (
      select ci."cotacaoId"
      from "RequisicaoItem" ri
      join "CotacaoItem" ci on ci.id = ri."cotacaoItemVencedorId"
      where ri."requisicaoId" = r.id and ri."recusadoEm" is null
    )
    order by "criadoEm", id
  loop
    v_letra := v_letra + 1;
    v_sufixo := case when v_letra <= 26 then chr(64 + v_letra) else v_letra::text end;

    select coalesce(sum(round(ri.quantidade * ci."precoUnitario", 2)), 0)
      into v_itens
    from "RequisicaoItem" ri
    join "CotacaoItem" ci on ci.id = ri."cotacaoItemVencedorId"
    where ri."requisicaoId" = r.id and ci."cotacaoId" = c.id and ri."recusadoEm" is null;

    v_desconto := suprimentos_desconto_aplicado(c.id, v_itens);
    v_difal := case when c."incideDifal" then c."valorDifal" else 0 end;

    insert into "PedidoCompra" (
      "requisicaoId", "cotacaoId", "fornecedorId", codigo, "empresaId", "faturadoCliente", "clienteId",
      "valorItens", "valorDesconto", "valorFrete", "valorDifal", "valorTotal",
      frete, "coletaPropria", "condicaoPagamento", "formaPagamento", "prazoPagamentoDias", parcelas,
      "prazoEntregaDias", "emitidoPorId"
    ) values (
      r.id, c.id, c."fornecedorId",
      'PED-' || lpad(r.numero::text, 4, '0') || '-' || v_sufixo,
      case when c."faturadoCliente" then null else coalesce(c."empresaId", v_empresa_obra) end,
      c."faturadoCliente",
      case when c."faturadoCliente" then c."clienteId" end,
      v_itens, v_desconto, c."valorFrete", v_difal, v_itens - v_desconto + c."valorFrete" + v_difal,
      c.frete, c."coletaPropria", c."condicaoPagamento", c."formaPagamento", c."prazoPagamentoDias", c.parcelas,
      c."prazoEntregaDias", coalesce(r."compradorId", p_usuario_id)
    )
    returning id into v_pedido;

    insert into "PedidoCompraItem" (
      "pedidoCompraId", "requisicaoItemId", ordem, descricao, especificacao,
      quantidade, unidade, "precoUnitario", "precoTotal"
    )
    select
      v_pedido, ri.id, ri.ordem, coalesce(p.descricao, ri.descricao), ri.especificacao,
      ri.quantidade, ri.unidade, ci."precoUnitario", round(ri.quantidade * ci."precoUnitario", 2)
    from "RequisicaoItem" ri
    join "CotacaoItem" ci on ci.id = ri."cotacaoItemVencedorId"
    left join "Produto" p on p.id = ri."produtoId"
    where ri."requisicaoId" = r.id and ci."cotacaoId" = c.id and ri."recusadoEm" is null;
  end loop;

  update "Requisicao"
     set status = 'pedido_emitido', "atualizadoEm" = now()
   where id = r.id;
end;
$$;

-- 4. Envio para aprovação: ignora os itens recusados (do 018, com o desconto).
create or replace function public.suprimentos_enviar_aprovacao(p_requisicao_id text, p_usuario_id text)
returns jsonb
language plpgsql
set search_path = public
as $$
declare
  r "Requisicao"%rowtype;
  v_total numeric(14, 2);
  v_cliente numeric(14, 2);
  v_tem_cliente boolean;
  v_limite_comprador numeric(14, 2);
  v_limite_gerencia numeric(14, 2);
  v_nivel "NivelAlcada";
  v_rodada integer;
begin
  select * into r from "Requisicao" where id = p_requisicao_id for update;
  if not found then
    raise exception 'Requisição não encontrada.';
  end if;
  if r.status <> 'em_cotacao' then
    raise exception 'Só uma requisição em cotação pode ir para aprovação.';
  end if;
  if not exists (select 1 from "RequisicaoItem" where "requisicaoId" = r.id and "recusadoEm" is null) then
    raise exception 'Todos os itens desta requisição foram recusados.';
  end if;
  if exists (
    select 1 from "RequisicaoItem"
    where "requisicaoId" = r.id and "recusadoEm" is null and "produtoId" is null
  ) then
    raise exception 'Vincule todos os itens ao catálogo antes de enviar.';
  end if;
  if exists (
    select 1 from "RequisicaoItem"
    where "requisicaoId" = r.id and "recusadoEm" is null and "cotacaoItemVencedorId" is null
  ) then
    raise exception 'Escolha o fornecedor de todos os itens antes de enviar.';
  end if;

  select coalesce(bool_or("faturadoCliente"), false)
    into v_tem_cliente
  from suprimentos_escolha_por_cotacao(r.id);

  v_total := suprimentos_total_escolha(r.id);
  v_cliente := suprimentos_total_cliente(r.id);

  select coalesce(max("limiteComprador"), 500), coalesce(max("limiteGerencia"), 3000)
    into v_limite_comprador, v_limite_gerencia
  from "ParametroSuprimentos" where id = 'padrao';

  v_nivel := case
    when v_total - v_cliente > v_limite_gerencia then 'diretoria'
    when v_total - v_cliente > v_limite_comprador or v_tem_cliente then 'gerencia'
    else 'comprador'
  end;
  v_rodada := r."rodadaAprovacao" + 1;

  update "Requisicao"
     set status = 'aguardando_aprovacao',
         "valorTotal" = v_total,
         "valorFaturadoCliente" = v_cliente,
         "nivelAlcada" = v_nivel,
         "rodadaAprovacao" = v_rodada,
         "enviadaAprovacaoEm" = now(),
         "compradorId" = coalesce("compradorId", p_usuario_id),
         "atualizadoEm" = now()
   where id = r.id;

  if v_nivel = 'comprador' then
    insert into "Aprovacao" (
      "requisicaoId", rodada, nivel, "aprovadorId", decisao, comentario,
      "proprioRequisitante", "valorTotal"
    ) values (
      r.id, v_rodada, 'comprador', p_usuario_id, 'aprovada', 'Dentro da autonomia do comprador.',
      p_usuario_id = r."requisitanteId", v_total
    );
    perform suprimentos_emitir_pedidos(r.id, p_usuario_id);
  end if;

  return jsonb_build_object(
    'nivel', v_nivel,
    'total', v_total,
    'rodada', v_rodada,
    'status', (select status from "Requisicao" where id = r.id)
  );
end;
$$;

-- 5. Decisão do aprovador, agora com a opção de aprovar sem alguns itens
-- (p_itens_recusados). A assinatura muda: a versão antiga sai.
drop function if exists public.suprimentos_decidir_aprovacao(
  text, text, "NivelAlcada", "DecisaoAprovacao", text, text, text
);

create or replace function public.suprimentos_decidir_aprovacao(
  p_requisicao_id text,
  p_usuario_id text,
  p_nivel "NivelAlcada",
  p_decisao "DecisaoAprovacao",
  p_comentario text,
  p_anexo_caminho text,
  p_anexo_nome text,
  p_itens_recusados text[] default '{}'
)
returns jsonb
language plpgsql
set search_path = public
as $$
declare
  r "Requisicao"%rowtype;
  v_pendentes "NivelAlcada"[] := array[]::"NivelAlcada"[];
  v_recusados text[] := coalesce(p_itens_recusados, '{}');
  v_validos integer;
begin
  select * into r from "Requisicao" where id = p_requisicao_id for update;
  if not found then
    raise exception 'Requisição não encontrada.';
  end if;
  if r.status <> 'aguardando_aprovacao' then
    raise exception 'Esta requisição não está mais aguardando aprovação.';
  end if;
  if r."nivelAlcada" not in ('gerencia', 'diretoria') or p_nivel not in ('gerencia', 'diretoria') then
    raise exception 'Esta compra não pede aprovação neste nível.';
  end if;
  if exists (
    select 1 from "Aprovacao"
    where "requisicaoId" = r.id and rodada = r."rodadaAprovacao" and nivel = p_nivel
  ) then
    raise exception 'Este nível já decidiu esta compra.';
  end if;
  if exists (
    select 1 from "Aprovacao"
    where "requisicaoId" = r.id and rodada = r."rodadaAprovacao" and "aprovadorId" = p_usuario_id
  ) then
    raise exception 'Você já decidiu esta compra. A outra aprovação precisa ser de outra pessoa.';
  end if;
  if p_decisao <> 'aprovada' and coalesce(btrim(p_comentario), '') = '' then
    raise exception 'Explique o motivo ao devolver ou recusar.';
  end if;

  -- Aprovação parcial: tira os itens antes de gravar a decisão, para o valor
  -- aprovado já sair sem eles.
  if cardinality(v_recusados) > 0 then
    if p_decisao <> 'aprovada' then
      raise exception 'Só dá para tirar itens ao aprovar.';
    end if;
    if coalesce(btrim(p_comentario), '') = '' then
      raise exception 'Explique por que os itens foram recusados.';
    end if;
    select count(*) into v_validos
    from "RequisicaoItem"
    where "requisicaoId" = r.id and "recusadoEm" is null and id = any(v_recusados);
    if v_validos <> cardinality(v_recusados) then
      raise exception 'Algum item escolhido não faz parte desta compra.';
    end if;
    if not exists (
      select 1 from "RequisicaoItem"
      where "requisicaoId" = r.id and "recusadoEm" is null and not (id = any(v_recusados))
    ) then
      raise exception 'Para recusar todos os itens, use Recusar.';
    end if;

    update "RequisicaoItem"
       set "recusadoEm" = now(), "recusadoPorId" = p_usuario_id, "motivoRecusa" = btrim(p_comentario)
     where "requisicaoId" = r.id and id = any(v_recusados);

    update "Requisicao"
       set "valorTotal" = suprimentos_total_escolha(r.id),
           "valorFaturadoCliente" = suprimentos_total_cliente(r.id),
           "atualizadoEm" = now()
     where id = r.id
     returning * into r;
  end if;

  insert into "Aprovacao" (
    "requisicaoId", rodada, nivel, "aprovadorId", decisao, comentario,
    "proprioRequisitante", "valorTotal", "anexoCaminho", "anexoNome", "itensRecusados"
  ) values (
    r.id, r."rodadaAprovacao", p_nivel, p_usuario_id, p_decisao, nullif(btrim(p_comentario), ''),
    p_usuario_id = r."requisitanteId", r."valorTotal", p_anexo_caminho, p_anexo_nome, v_recusados
  );

  if p_decisao = 'devolvida' then
    update "Requisicao"
       set status = 'em_cotacao', "nivelAlcada" = null, "valorTotal" = null,
           "valorFaturadoCliente" = 0, "atualizadoEm" = now()
     where id = r.id;
  elsif p_decisao = 'recusada' then
    update "Requisicao" set status = 'recusada', "atualizadoEm" = now() where id = r.id;
  else
    if r."nivelAlcada" = 'diretoria' then
      select coalesce(array_agg(n), array[]::"NivelAlcada"[]) into v_pendentes
      from unnest(array['gerencia', 'diretoria']::"NivelAlcada"[]) as n
      where not exists (
        select 1 from "Aprovacao"
        where "requisicaoId" = r.id and rodada = r."rodadaAprovacao" and nivel = n and decisao = 'aprovada'
      );
    end if;
    if cardinality(v_pendentes) = 0 then
      perform suprimentos_emitir_pedidos(r.id, p_usuario_id);
    end if;
  end if;

  return jsonb_build_object(
    'status', (select status from "Requisicao" where id = r.id),
    'pendentes', to_jsonb(v_pendentes)
  );
end;
$$;

-- Execução só pelo servidor (service_role), como as demais.
revoke all on function public.suprimentos_desconto_aplicado(text, numeric) from public, anon, authenticated;
revoke all on function public.suprimentos_escolha_por_cotacao(text) from public, anon, authenticated;
revoke all on function public.suprimentos_total_escolha(text) from public, anon, authenticated;
revoke all on function public.suprimentos_total_cliente(text) from public, anon, authenticated;
revoke all on function public.suprimentos_emitir_pedidos(text, text) from public, anon, authenticated;
revoke all on function public.suprimentos_enviar_aprovacao(text, text) from public, anon, authenticated;
revoke all on function public.suprimentos_decidir_aprovacao(
  text, text, "NivelAlcada", "DecisaoAprovacao", text, text, text, text[]
) from public, anon, authenticated;

grant execute on function public.suprimentos_desconto_aplicado(text, numeric) to service_role;
grant execute on function public.suprimentos_escolha_por_cotacao(text) to service_role;
grant execute on function public.suprimentos_total_escolha(text) to service_role;
grant execute on function public.suprimentos_total_cliente(text) to service_role;
grant execute on function public.suprimentos_emitir_pedidos(text, text) to service_role;
grant execute on function public.suprimentos_enviar_aprovacao(text, text) to service_role;
grant execute on function public.suprimentos_decidir_aprovacao(
  text, text, "NivelAlcada", "DecisaoAprovacao", text, text, text, text[]
) to service_role;

commit;
