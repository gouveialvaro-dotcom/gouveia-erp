"use client";

import Link from "next/link";
import { startTransition, useActionState, useMemo, useState } from "react";
import { AlertTriangle } from "lucide-react";
import {
  salvarCotacao,
  type EstadoFormCotacao,
} from "@/app/(app)/suprimentos/requisicoes/cotacao-actions";
import {
  FORMAS_PAGAMENTO,
  ROTULO_FORMA_PAGAMENTO,
  ROTULO_FRETE,
  UF_EMPRESA,
  textoCondicaoPagamento,
  type FormaPagamento,
  type ModalidadeFrete,
} from "@/lib/suprimentos";
import { centavos, moeda, numeroBr, totalLinha } from "@/lib/suprimentos-cotacao";
import { cn } from "@/lib/utils";
import { Button } from "@/components/ui/button";
import { Checkbox } from "@/components/ui/checkbox";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { SelectNativo } from "@/components/ui/select-nativo";
import { Textarea } from "@/components/ui/textarea";

export type FornecedorOpcao = {
  id: string;
  nome: string;
  uf: string | null;
  vendedor: string | null;
};

export type CotacaoInicial = {
  id: string;
  fornecedorId: string;
  vendedor: string | null;
  incideDifal: boolean;
  aliquotaDifal: number | null;
  valorDifal: number;
  valorDesconto: number;
  frete: ModalidadeFrete;
  coletaPropria: boolean;
  valorFrete: number;
  condicaoPagamento: string;
  empresaId: string | null;
  faturadoCliente: boolean;
  autorizacaoNome: string | null;
  formaPagamento: FormaPagamento | null;
  prazoPagamentoDias: number | null;
  parcelas: number | null;
  prazoEntregaDias: number | null;
  observacoes: string | null;
  precos: Record<string, number>;
};

/** Para quem a nota sai: um CNPJ do grupo ou um cliente do cadastro. */
export type FaturamentoOpcoes = {
  empresas: { id: string; nome: string }[];
  /** Empresa sugerida de início (requisições antigas, de obra). */
  empresaPadraoId: string | null;
  /** Clientes do cadastro, para a compra em nome do cliente. */
  clientes: { id: string; nome: string }[];
  /** Cliente já escolhido (ou o da obra, nas requisições antigas). */
  clientePadraoId: string | null;
};

type ItemCotado = { id: string; ordem: number; descricao: string; quantidade: number; unidade: string };

const br = (n: number | null | undefined, casas = 2) =>
  n === null || n === undefined
    ? ""
    : n.toLocaleString("pt-BR", { minimumFractionDigits: 0, maximumFractionDigits: casas, useGrouping: false });

export function CotacaoForm({
  requisicaoId,
  cotacao,
  fornecedores,
  itens,
  faturamento,
}: {
  requisicaoId: string;
  faturamento: FaturamentoOpcoes;
  cotacao: CotacaoInicial | null;
  /** Já sem os fornecedores que têm cotação nesta requisição (exceto o desta). */
  fornecedores: FornecedorOpcao[];
  itens: ItemCotado[];
}) {
  const [estado, acao, pendente] = useActionState<EstadoFormCotacao, FormData>(
    salvarCotacao.bind(null, cotacao?.id ?? null),
    undefined
  );

  const [fornecedorId, setFornecedorId] = useState(cotacao?.fornecedorId ?? "");
  const fornecedor = fornecedores.find((f) => f.id === fornecedorId) ?? null;
  const [vendedor, setVendedor] = useState(cotacao?.vendedor ?? "");
  const [incideDifal, setIncideDifal] = useState(cotacao?.incideDifal ?? false);
  const [aliquota, setAliquota] = useState(br(cotacao?.aliquotaDifal, 4));
  const [valorDifal, setValorDifal] = useState(br(cotacao?.valorDifal || null));
  const [difalEditado, setDifalEditado] = useState(Boolean(cotacao?.valorDifal));
  const [frete, setFrete] = useState<ModalidadeFrete>(cotacao?.frete ?? "cif");
  const [coletaPropria, setColetaPropria] = useState(cotacao?.coletaPropria ?? false);
  const [valorFrete, setValorFrete] = useState(br(cotacao?.valorFrete || null));
  const [valorDesconto, setValorDesconto] = useState(br(cotacao?.valorDesconto || null));
  const [faturarPara, setFaturarPara] = useState(() => {
    if (cotacao?.faturadoCliente) return "cliente";
    const empresa = cotacao?.empresaId ?? faturamento.empresaPadraoId;
    return empresa ? `empresa:${empresa}` : "";
  });
  const paraCliente = faturarPara === "cliente";
  const [clienteId, setClienteId] = useState(faturamento.clientePadraoId ?? "");
  const [formaPagamento, setFormaPagamento] = useState<FormaPagamento | "">(cotacao?.formaPagamento ?? "");
  const [prazoPagamento, setPrazoPagamento] = useState(br(cotacao?.prazoPagamentoDias, 0));
  const [parcelas, setParcelas] = useState(br(cotacao?.parcelas ?? 1, 0));
  const resumoPagamento = formaPagamento
    ? textoCondicaoPagamento({
        formaPagamento,
        prazoPagamentoDias: prazoPagamento === "" ? 0 : Number(prazoPagamento),
        parcelas: parcelas === "" ? 1 : Number(parcelas),
      })
    : "";
  const [prazo, setPrazo] = useState(br(cotacao?.prazoEntregaDias, 0));
  const [observacoes, setObservacoes] = useState(cotacao?.observacoes ?? "");
  const [precos, setPrecos] = useState<Record<string, string>>(() =>
    Object.fromEntries(Object.entries(cotacao?.precos ?? {}).map(([k, v]) => [k, br(v, 4)]))
  );

  const subtotal = useMemo(() => {
    let soma = 0;
    for (const item of itens) {
      const preco = numeroBr(precos[item.id]);
      if (preco !== null && Number.isFinite(preco)) soma += totalLinha(item.quantidade, preco);
    }
    return centavos(soma);
  }, [itens, precos]);

  const descontoNumero = numeroBr(valorDesconto);
  const desconto = descontoNumero !== null && Number.isFinite(descontoNumero) ? descontoNumero : 0;
  const descontoInvalido = descontoNumero !== null && (!Number.isFinite(descontoNumero) || descontoNumero < 0 || descontoNumero > subtotal);
  const liquido = centavos(subtotal - desconto);

  const aliquotaNumero = numeroBr(aliquota);
  const difalSugerido =
    aliquotaNumero !== null && Number.isFinite(aliquotaNumero) ? centavos((liquido * aliquotaNumero) / 100) : null;
  // Enquanto o comprador não digitar o valor, o DIFAL acompanha alíquota × (itens − desconto).
  const difalEfetivo = difalEditado ? valorDifal : difalSugerido !== null ? br(difalSugerido) : "";
  const foraDoEstado = fornecedor?.uf != null && fornecedor.uf !== UF_EMPRESA;

  const total =
    liquido +
    (incideDifal ? (numeroBr(difalEfetivo) || 0) : 0) +
    (numeroBr(valorFrete) || 0);

  function escolherFornecedor(id: string) {
    setFornecedorId(id);
    const novo = fornecedores.find((f) => f.id === id);
    if (!novo) return;
    if (!vendedor && novo.vendedor) setVendedor(novo.vendedor);
    // Fornecedor de outro estado: DIFAL marcado por padrão (o comprador desmarca
    // se não incidir). Do RN, desmarcado.
    if (!cotacao) setIncideDifal(novo.uf != null && novo.uf !== UF_EMPRESA);
  }

  const precosJson = JSON.stringify(precos);

  return (
    <form
      // Envio manual: com action={} o React limpa o form após um erro e os
      // campos controlados (fornecedor, frete) voltariam ao início.
      onSubmit={(evento) => {
        evento.preventDefault();
        const dados = new FormData(evento.currentTarget);
        startTransition(() => acao(dados));
      }}
      encType="multipart/form-data"
      className="flex flex-col gap-6 max-w-4xl"
    >
      <input type="hidden" name="requisicaoId" value={requisicaoId} />
      <input type="hidden" name="precos" value={precosJson} />
      <input type="hidden" name="frete" value={frete} />
      {incideDifal && <input type="hidden" name="incideDifal" value="on" />}
      {coletaPropria && frete === "fob" && <input type="hidden" name="coletaPropria" value="on" />}
      {incideDifal && <input type="hidden" name="valorDifal" value={difalEfetivo} />}

      <section className="grid gap-4 rounded-md border bg-card p-4 sm:grid-cols-2">
        <div className="flex flex-col gap-1.5 sm:col-span-2">
          <div className="flex items-center justify-between">
            <Label htmlFor="fornecedorId">Fornecedor</Label>
            <Link
              href="/suprimentos/fornecedores/novo"
              target="_blank"
              className="text-xs text-muted-foreground hover:underline"
            >
              + Cadastrar fornecedor (nova aba)
            </Link>
          </div>
          <SelectNativo
            id="fornecedorId"
            name="fornecedorId"
            value={fornecedorId}
            onChange={(e) => escolherFornecedor(e.target.value)}
            required
            className="h-10"
          >
            <option value="" disabled>
              Selecione o fornecedor
            </option>
            {fornecedores.map((f) => (
              <option key={f.id} value={f.id}>
                {f.nome}
                {f.uf ? ` — ${f.uf}` : ""}
              </option>
            ))}
          </SelectNativo>
          {fornecedores.length === 0 && (
            <p className="text-xs text-muted-foreground">
              Todos os fornecedores ativos já têm cotação aqui. Cadastre outro.
            </p>
          )}
        </div>

        <div className="flex flex-col gap-1.5">
          <Label htmlFor="vendedor">Vendedor</Label>
          <Input id="vendedor" name="vendedor" value={vendedor} onChange={(e) => setVendedor(e.target.value)} />
        </div>

        <div className="flex flex-col gap-1.5">
          <Label htmlFor="prazoEntregaDias">Prazo de entrega (dias)</Label>
          <Input
            id="prazoEntregaDias"
            name="prazoEntregaDias"
            inputMode="numeric"
            placeholder="0 = pronta entrega"
            value={prazo}
            onChange={(e) => setPrazo(e.target.value.replace(/\D/g, ""))}
          />
        </div>
      </section>

      <section className="grid gap-4 rounded-md border bg-card p-4 sm:grid-cols-3">
        <div className="flex flex-col gap-1.5 sm:col-span-3">
          <Label htmlFor="faturarPara">Faturar para</Label>
          <SelectNativo
            id="faturarPara"
            name="faturarPara"
            value={faturarPara}
            onChange={(e) => setFaturarPara(e.target.value)}
            required
            className="h-10"
          >
            <option value="" disabled>
              Selecione o CNPJ que será faturado
            </option>
            {faturamento.empresas.map((e) => (
              <option key={e.id} value={`empresa:${e.id}`}>
                {e.nome}
              </option>
            ))}
            {faturamento.clientes.length > 0 && <option value="cliente">Em nome de um cliente</option>}
          </SelectNativo>
          {faturamento.empresas.length === 0 && (
            <span className="text-xs text-amber-700 dark:text-amber-300">
              Nenhuma empresa do grupo cadastrada. O administrador cadastra em Suprimentos → Empresas.
            </span>
          )}
        </div>
        {paraCliente && (
          <div className="flex flex-col gap-1.5 rounded-md border border-sky-300 bg-sky-50 p-3 text-sm sm:col-span-3 dark:border-sky-700 dark:bg-sky-950">
            <Label htmlFor="clienteId">Cliente</Label>
            <SelectNativo
              id="clienteId"
              name="clienteId"
              value={clienteId}
              onChange={(e) => setClienteId(e.target.value)}
              required
              className="h-10 bg-background"
            >
              <option value="" disabled>
                Selecione o cliente (digite para buscar)
              </option>
              {faturamento.clientes.map((c) => (
                <option key={c.id} value={c.id}>
                  {c.nome}
                </option>
              ))}
            </SelectNativo>
            <Label htmlFor="autorizacao" className="mt-2">
              Autorização do cliente (opcional)
            </Label>
            <span className="text-xs text-muted-foreground">
              Ordem de compra, e-mail ou print da conversa em que o cliente autoriza, se houver. A compra em
              nome do cliente passa pela Gerência.
            </span>
            {cotacao?.autorizacaoNome && (
              <a
                href={`/api/suprimentos/cotacoes/${cotacao.id}/autorizacao`}
                target="_blank"
                rel="noreferrer"
                className="text-sm underline"
              >
                Anexada: {cotacao.autorizacaoNome}
              </a>
            )}
            <Input
              id="autorizacao"
              name="autorizacao"
              type="file"
              accept=".pdf,image/*"
            />
            <span className="text-xs text-muted-foreground">
              {cotacao?.autorizacaoNome ? "Escolha um arquivo só para trocar o anexo. " : ""}PDF ou imagem, até 10 MB.
            </span>
          </div>
        )}
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="formaPagamento">Forma de pagamento</Label>
          <SelectNativo
            id="formaPagamento"
            name="formaPagamento"
            value={formaPagamento}
            onChange={(e) => setFormaPagamento(e.target.value as FormaPagamento)}
            required
            className="h-10"
          >
            <option value="" disabled>
              Selecione
            </option>
            {FORMAS_PAGAMENTO.map((f) => (
              <option key={f} value={f}>
                {ROTULO_FORMA_PAGAMENTO[f]}
              </option>
            ))}
          </SelectNativo>
        </div>
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="prazoPagamentoDias">Prazo (dias)</Label>
          <Input
            id="prazoPagamentoDias"
            name="prazoPagamentoDias"
            inputMode="numeric"
            placeholder="0 = à vista"
            value={prazoPagamento}
            onChange={(e) => setPrazoPagamento(e.target.value.replace(/\D/g, ""))}
          />
        </div>
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="parcelas">Parcelas</Label>
          <Input
            id="parcelas"
            name="parcelas"
            inputMode="numeric"
            value={parcelas}
            onChange={(e) => setParcelas(e.target.value.replace(/\D/g, ""))}
          />
        </div>
        {resumoPagamento && (
          <p className="text-xs text-muted-foreground sm:col-span-3">No pedido: {resumoPagamento}</p>
        )}
      </section>

      <section className="flex flex-col gap-2">
        <h3 className="text-sm font-semibold">Preços unitários</h3>
        <p className="text-xs text-muted-foreground">
          Deixe em branco o item que este fornecedor não cotou.
        </p>
        <div className="rounded-md border bg-card divide-y">
          {itens.map((item) => {
            const preco = numeroBr(precos[item.id]);
            const invalido = preco !== null && (!Number.isFinite(preco) || preco < 0);
            return (
              <div key={item.id} className="grid gap-2 p-3 sm:grid-cols-[1fr_9rem_8rem] sm:items-center">
                <div className="text-sm">
                  <span className="text-muted-foreground mr-1">{item.ordem}.</span>
                  {item.descricao}
                  <span className="block text-xs text-muted-foreground">
                    {item.quantidade.toLocaleString("pt-BR")} {item.unidade}
                  </span>
                </div>
                <Input
                  aria-label={`Preço unitário do item ${item.ordem}`}
                  inputMode="decimal"
                  placeholder="R$ / un."
                  value={precos[item.id] ?? ""}
                  onChange={(e) => setPrecos((p) => ({ ...p, [item.id]: e.target.value }))}
                  className={cn("h-9 text-right", invalido && "border-destructive")}
                />
                <span className="text-right text-sm tabular-nums text-muted-foreground">
                  {preco !== null && Number.isFinite(preco) ? moeda(totalLinha(item.quantidade, preco)) : "—"}
                </span>
              </div>
            );
          })}
        </div>
      </section>

      <section className="grid gap-4 rounded-md border bg-card p-4 sm:grid-cols-2">
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="valorDesconto">Desconto total (R$)</Label>
          <Input
            id="valorDesconto"
            name="valorDesconto"
            inputMode="decimal"
            placeholder="0 se não houver"
            value={valorDesconto}
            onChange={(e) => setValorDesconto(e.target.value)}
            className={cn(descontoInvalido && "border-destructive")}
          />
        </div>
        <p className="text-xs text-muted-foreground sm:self-end">
          Desconto que o fornecedor dá no valor final da nota. Se a compra for dividida, ele entra na
          proporção dos itens que ficarem com este fornecedor.
          {descontoInvalido && (
            <span className="block text-destructive">O desconto não pode passar do valor dos itens.</span>
          )}
        </p>
      </section>

      <section className="grid gap-4 rounded-md border bg-card p-4 sm:grid-cols-2">
        <div className="flex flex-col gap-1.5 sm:col-span-2">
          <Label>Frete</Label>
          <div className="grid grid-cols-2 gap-2">
            {(["cif", "fob"] as const).map((modalidade) => (
              <button
                key={modalidade}
                type="button"
                onClick={() => setFrete(modalidade)}
                className={cn(
                  "rounded-lg border px-3 py-2 text-left text-sm transition-colors",
                  frete === modalidade ? "border-primary bg-primary/5 font-medium" : "hover:bg-muted"
                )}
              >
                {ROTULO_FRETE[modalidade]}
              </button>
            ))}
          </div>
        </div>
        {frete === "fob" && (
          <label className="flex items-center gap-2 text-sm sm:col-span-2">
            <Checkbox checked={coletaPropria} onCheckedChange={(v) => setColetaPropria(Boolean(v))} />
            Coleta com veículo/motorista próprio
          </label>
        )}
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="valorFrete">Valor do frete</Label>
          <Input
            id="valorFrete"
            name="valorFrete"
            inputMode="decimal"
            placeholder={frete === "cif" ? "0 se incluso" : "Custo da coleta/transportadora"}
            value={valorFrete}
            onChange={(e) => setValorFrete(e.target.value)}
          />
        </div>
      </section>

      <section className="grid gap-4 rounded-md border bg-card p-4 sm:grid-cols-2">
        {foraDoEstado && (
          <div className="flex items-start gap-2 rounded-md border border-amber-300 bg-amber-50 p-3 text-sm text-amber-900 sm:col-span-2 dark:border-amber-700 dark:bg-amber-950 dark:text-amber-200">
            <AlertTriangle className="mt-0.5 h-4 w-4 shrink-0" />
            Fornecedor de {fornecedor?.uf}, fora do {UF_EMPRESA}: confira se incide DIFAL.
          </div>
        )}
        <label className="flex items-center gap-2 text-sm sm:col-span-2">
          <Checkbox checked={incideDifal} onCheckedChange={(v) => setIncideDifal(Boolean(v))} />
          Incide DIFAL nesta compra
        </label>
        {incideDifal && (
          <>
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="aliquotaDifal">Alíquota DIFAL (%)</Label>
              <Input
                id="aliquotaDifal"
                name="aliquotaDifal"
                inputMode="decimal"
                placeholder="Ex.: 8"
                value={aliquota}
                onChange={(e) => setAliquota(e.target.value)}
              />
            </div>
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="valorDifalVisivel">Valor do DIFAL</Label>
              <Input
                id="valorDifalVisivel"
                inputMode="decimal"
                value={difalEfetivo}
                onChange={(e) => {
                  setValorDifal(e.target.value);
                  setDifalEditado(true);
                }}
              />
              <span className="text-xs text-muted-foreground">
                {difalEditado
                  ? "Valor informado por você."
                  : "Calculado: alíquota × (itens − desconto). Digite para ajustar."}
              </span>
            </div>
          </>
        )}
      </section>

      <div className="flex flex-col gap-1.5">
        <Label htmlFor="observacoes">Observações (opcional)</Label>
        <Textarea
          id="observacoes"
          name="observacoes"
          rows={2}
          value={observacoes}
          onChange={(e) => setObservacoes(e.target.value)}
        />
      </div>

      <div className="flex flex-wrap items-center justify-between gap-4 rounded-md border bg-muted/40 p-4">
        <div className="text-sm">
          <span className="text-muted-foreground">
            Itens {moeda(subtotal)}
            {desconto > 0 && !descontoInvalido ? ` − desconto ${moeda(desconto)}` : ""}
          </span>
          <span className="block text-base font-semibold">Total desta cotação: {moeda(centavos(total))}</span>
        </div>
        <div className="flex items-center gap-2">
          <Button
            type="button"
            variant="ghost"
            render={<Link href={`/suprimentos/requisicoes/${requisicaoId}/cotacao`} />}
            nativeButton={false}
          >
            Voltar
          </Button>
          <Button type="submit" disabled={pendente}>
            {pendente ? "Salvando..." : "Salvar cotação"}
          </Button>
        </div>
      </div>

      {estado?.erro && <p className="text-sm text-destructive">{estado.erro}</p>}
    </form>
  );
}
