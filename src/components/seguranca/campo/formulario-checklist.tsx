"use client";

import { useEffect, useMemo, useRef, useState } from "react";
import { AlertTriangle, Camera, ChevronLeft, Info } from "lucide-react";
import {
  EXPLICACAO_RESPOSTA,
  RESPOSTAS,
  ROTULO_ASSINATURA,
  ROTULO_RESPOSTA,
  SIGLA_RESPOSTA,
  type PapelAssinatura,
  type RespostaChecklist,
} from "@/lib/seguranca";
import type { ModeloPacote, PacoteCampo } from "@/lib/seguranca-campo-tipos";
import { cn } from "@/lib/utils";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { apagar, gravar, type ChecklistLocal, type RespostaLocal, type UsuarioLocal } from "./armazenamento";
import { QuadroAssinatura } from "./quadro-assinatura";

const COR_ATIVA: Record<RespostaChecklist, string> = {
  c: "bg-emerald-600 border-emerald-600 text-white",
  nc: "bg-red-600 border-red-600 text-white",
  na: "bg-slate-500 border-slate-500 text-white",
  ni: "bg-amber-500 border-amber-500 text-white",
};

const SEM_RESPOSTA: RespostaLocal = { resposta: null, motivoIds: [], observacao: "" };

type Problema = { alvo: string; texto: string };

/** O que impede concluir. Vazio = pode concluir. */
function conferir(c: ChecklistLocal, modelo: ModeloPacote): Problema[] {
  const problemas: Problema[] = [];
  if (!c.dataReferencia) problemas.push({ alvo: "cabecalho", texto: "Informe a data." });
  if (modelo.exigeEquipamento && !c.equipamentoChave && !c.equipamentoDescricao.trim()) {
    problemas.push({ alvo: "cabecalho", texto: "Escolha o equipamento." });
  }
  for (const item of modelo.itens) {
    const r = c.respostas[item.id] ?? SEM_RESPOSTA;
    if (!r.resposta) problemas.push({ alvo: `item-${item.id}`, texto: `Item ${item.ordem} sem resposta.` });
    else if (r.resposta === "nc" && r.motivoIds.length === 0 && !r.observacao.trim()) {
      problemas.push({ alvo: `item-${item.id}`, texto: `Item ${item.ordem}: escolha o motivo ou descreva o problema.` });
    } else if (r.resposta === "ni" && !r.observacao.trim()) {
      problemas.push({ alvo: `item-${item.id}`, texto: `Item ${item.ordem}: diga por que não foi inspecionado.` });
    }
  }
  for (const papel of modelo.assinaturas) {
    const a = c.assinaturas.find((x) => x.papel === papel);
    if (!a?.nome.trim() || !a.imagem) {
      problemas.push({ alvo: `assinatura-${papel}`, texto: `Falta a assinatura: ${ROTULO_ASSINATURA[papel]}.` });
    }
  }
  if (!c.foto?.imagem) problemas.push({ alvo: "foto", texto: "Falta a foto de quem assinou." });
  return problemas;
}

/** Foto da câmera (3–6 MB) vira JPEG de até 1280 px, ~150–300 KB: cabe no aparelho e no envio. */
async function reduzirFoto(arquivo: File) {
  const bitmap = await createImageBitmap(arquivo);
  const escala = Math.min(1, 1280 / Math.max(bitmap.width, bitmap.height));
  const canvas = document.createElement("canvas");
  canvas.width = Math.round(bitmap.width * escala);
  canvas.height = Math.round(bitmap.height * escala);
  canvas.getContext("2d")!.drawImage(bitmap, 0, 0, canvas.width, canvas.height);
  bitmap.close();
  return canvas.toDataURL("image/jpeg", 0.8);
}

/** Equipamentos que servem para o checklist: os da categoria do modelo e os sem categoria. */
function equipamentosDoModelo(pacote: PacoteCampo, modelo: ModeloPacote) {
  if (!modelo.categoriaId) return pacote.equipamentos;
  return pacote.equipamentos.filter(
    (e) => !e.categoriaIds || e.categoriaIds.length === 0 || e.categoriaIds.includes(modelo.categoriaId!)
  );
}

export function FormularioChecklist({
  inicial,
  modelo,
  pacote,
  usuario,
  aoSair,
  aoConcluir,
}: {
  inicial: ChecklistLocal;
  modelo: ModeloPacote;
  pacote: PacoteCampo;
  usuario: UsuarioLocal;
  aoSair: () => void;
  aoConcluir: (c: ChecklistLocal) => void;
}) {
  const [c, setC] = useState(inicial);
  const [tentouConcluir, setTentouConcluir] = useState(false);
  const [lendoFoto, setLendoFoto] = useState(false);
  const [erroFoto, setErroFoto] = useState<string | null>(null);
  const entradaFoto = useRef<HTMLInputElement>(null);
  const [buscaEquip, setBuscaEquip] = useState("");
  const [obsAbertas, setObsAbertas] = useState<Set<string>>(
    () => new Set(Object.entries(inicial.respostas).filter(([, r]) => r.observacao).map(([id]) => id))
  );
  const primeira = useRef(true);
  // Depois de sair ou concluir, nenhum salvamento atrasado pode sobrescrever.
  const encerrado = useRef(false);

  // Rascunho salvo no aparelho a cada mudança (com respiro de 300 ms).
  useEffect(() => {
    if (primeira.current) {
      primeira.current = false;
      return;
    }
    const t = setTimeout(() => {
      if (!encerrado.current) gravar("checklists", { ...c, atualizadoEm: Date.now() });
    }, 300);
    return () => clearTimeout(t);
  }, [c]);

  const mudar = (parcial: Partial<ChecklistLocal>) => setC((atual) => ({ ...atual, ...parcial }));
  const mudarResposta = (itemId: string, parcial: Partial<RespostaLocal>) =>
    setC((atual) => ({
      ...atual,
      respostas: { ...atual.respostas, [itemId]: { ...(atual.respostas[itemId] ?? SEM_RESPOSTA), ...parcial } },
    }));
  const mudarAssinatura = (papel: PapelAssinatura, parcial: { nome?: string; funcionarioId?: string | null; imagem?: string }) =>
    setC((atual) => {
      const anterior = atual.assinaturas.find((a) => a.papel === papel) ?? {
        papel,
        nome: "",
        funcionarioId: null,
        imagem: "",
        assinadoEm: "",
      };
      const nova = { ...anterior, ...parcial, assinadoEm: parcial.imagem ? new Date().toISOString() : anterior.assinadoEm };
      return { ...atual, assinaturas: [...atual.assinaturas.filter((a) => a.papel !== papel), nova] };
    });

  const problemas = useMemo(() => conferir(c, modelo), [c, modelo]);
  const alvosComProblema = tentouConcluir ? new Set(problemas.map((p) => p.alvo)) : new Set<string>();
  const ncs = modelo.itens.filter((i) => c.respostas[i.id]?.resposta === "nc");
  const respondidos = modelo.itens.filter((i) => c.respostas[i.id]?.resposta).length;

  const doModelo = useMemo(() => equipamentosDoModelo(pacote, modelo), [pacote, modelo]);
  const equipamentos = useMemo(() => {
    const termo = buscaEquip.trim().toLowerCase();
    const lista = doModelo;
    if (!termo) return lista.slice(0, 30);
    return lista
      .filter((e) => `${e.descricao} ${e.categoria} ${e.identificacao ?? ""}`.toLowerCase().includes(termo))
      .slice(0, 30);
  }, [buscaEquip, doModelo]);

  async function escolherFoto(arquivo: File | undefined) {
    if (!arquivo) return;
    setErroFoto(null);
    setLendoFoto(true);
    try {
      mudar({ foto: { imagem: await reduzirFoto(arquivo), tiradaEm: new Date().toISOString() } });
    } catch {
      setErroFoto("Não foi possível ler a foto. Tente de novo.");
    } finally {
      setLendoFoto(false);
      if (entradaFoto.current) entradaFoto.current.value = "";
    }
  }
  const equipEscolhido = pacote.equipamentos.find((e) => e.chave === c.equipamentoChave);

  // Sai gravando na hora (o salvamento automático espera 300 ms). Checklist
  // aberto e abandonado sem nada marcado não vira rascunho.
  function sair() {
    encerrado.current = true;
    const vazio =
      Object.values(c.respostas).every((r) => !r.resposta) && c.assinaturas.every((a) => !a.imagem) && !c.foto?.imagem;
    const acao = vazio && c.status === "rascunho" ? apagar("checklists", c.id) : gravar("checklists", { ...c, atualizadoEm: Date.now() });
    acao.finally(aoSair);
  }

  function concluir() {
    setTentouConcluir(true);
    if (problemas.length > 0) {
      document.getElementById(problemas[0].alvo)?.scrollIntoView({ behavior: "smooth", block: "center" });
      return;
    }
    encerrado.current = true;
    const final: ChecklistLocal = {
      ...c,
      status: "pendente",
      erro: undefined,
      preenchidoEm: new Date().toISOString(),
      atualizadoEm: Date.now(),
      // Só ficam as assinaturas que o modelo pede.
      assinaturas: c.assinaturas.filter((a) => modelo.assinaturas.includes(a.papel)),
    };
    gravar("checklists", final).then(() => aoConcluir(final));
  }

  return (
    <div className="flex flex-col gap-4 pb-28">
      <header className="sticky top-0 z-10 -mx-4 flex items-center gap-2 border-b bg-background/95 px-4 py-2 backdrop-blur">
        <Button variant="ghost" size="icon" onClick={sair} aria-label="Voltar">
          <ChevronLeft className="h-5 w-5" />
        </Button>
        <div className="min-w-0 flex-1">
          <div className="truncate font-semibold">{modelo.titulo}</div>
          <div className="text-xs text-muted-foreground">
            {modelo.codigo} · {respondidos}/{modelo.itens.length} itens · salvo no aparelho como preenchimento incompleto
          </div>
        </div>
      </header>

      {c.status === "erro" && c.erro && (
        <div className="rounded-lg border border-destructive bg-destructive/10 p-3 text-sm text-destructive">
          O sistema recusou o envio: {c.erro} Corrija e conclua de novo.
        </div>
      )}

      {modelo.instrucoes && (
        <div className="flex gap-2 rounded-lg border border-amber-300 bg-amber-50 p-3 text-sm text-amber-900">
          <Info className="h-4 w-4 shrink-0 mt-0.5" />
          <p>{modelo.instrucoes}</p>
        </div>
      )}

      <section
        id="cabecalho"
        className={cn("flex flex-col gap-3 rounded-lg border bg-card p-3", alvosComProblema.has("cabecalho") && "border-destructive")}
      >
        <label className="flex flex-col gap-1 text-sm">
          <span className="font-medium">Data do checklist</span>
          <Input type="date" value={c.dataReferencia} onChange={(e) => mudar({ dataReferencia: e.target.value })} className="h-11" />
        </label>
        <label className="flex flex-col gap-1 text-sm">
          <span className="font-medium">Cliente</span>
          <select
            value={c.clienteId ?? ""}
            onChange={(e) => mudar({ clienteId: e.target.value || null })}
            className="h-11 rounded-md border bg-background px-3"
          >
            <option value="">— Sem cliente —</option>
            {pacote.clientes.map((cl) => (
              <option key={cl.id} value={cl.id}>
                {cl.nome}
              </option>
            ))}
          </select>
        </label>
        <label className="flex flex-col gap-1 text-sm">
          <span className="font-medium">Obra / centro de custo</span>
          <select
            value={c.centroCustoId ?? ""}
            onChange={(e) => mudar({ centroCustoId: e.target.value || null })}
            className="h-11 rounded-md border bg-background px-3"
          >
            <option value="">— Não informado —</option>
            {pacote.centrosCusto.map((cc) => (
              <option key={cc.id} value={cc.id}>
                {cc.codigo ? `${cc.codigo} · ` : ""}
                {cc.nome}
              </option>
            ))}
          </select>
        </label>
        <div className="flex flex-col gap-1 text-sm">
          <span className="font-medium">Equipamento{modelo.exigeEquipamento ? "" : " (opcional)"}</span>
          {c.equipamentoChave || c.equipamentoDescricao ? (
            <div className="flex items-center gap-2 rounded-md border bg-muted/40 p-2">
              <div className="flex-1">
                <div className="font-medium">{equipEscolhido?.descricao ?? c.equipamentoDescricao}</div>
                <div className="text-xs text-muted-foreground">
                  {equipEscolhido
                    ? [equipEscolhido.categoria, equipEscolhido.identificacao].filter(Boolean).join(" · ")
                    : "Fora do cadastro"}
                </div>
              </div>
              <Button variant="outline" size="sm" onClick={() => mudar({ equipamentoChave: null, equipamentoDescricao: "" })}>
                Trocar
              </Button>
            </div>
          ) : (
            <>
              <Input
                value={buscaEquip}
                onChange={(e) => setBuscaEquip(e.target.value)}
                placeholder="Buscar por nome, placa ou número de série"
                className="h-11"
              />
              <div className="max-h-56 overflow-y-auto rounded-md border divide-y">
                {equipamentos.map((e) => (
                  <button
                    key={e.chave}
                    type="button"
                    className="flex w-full flex-col px-3 py-2 text-left hover:bg-muted"
                    onClick={() => mudar({ equipamentoChave: e.chave, equipamentoDescricao: e.descricao })}
                  >
                    <span className="font-medium">{e.descricao}</span>
                    <span className="text-xs text-muted-foreground">
                      {[e.categoria, e.identificacao].filter(Boolean).join(" · ")}
                    </span>
                  </button>
                ))}
                {buscaEquip.trim().length >= 3 && (
                  <button
                    type="button"
                    className="w-full px-3 py-2 text-left text-sm text-primary hover:bg-muted"
                    onClick={() => mudar({ equipamentoChave: null, equipamentoDescricao: buscaEquip.trim() })}
                  >
                    Não está na lista: usar “{buscaEquip.trim()}”
                  </button>
                )}
                {equipamentos.length === 0 && buscaEquip.trim().length < 3 && (
                  <p className="px-3 py-2 text-muted-foreground">Nenhum equipamento encontrado.</p>
                )}
              </div>
            </>
          )}
        </div>
      </section>

      <details className="rounded-lg border bg-card p-3 text-sm" open>
        <summary className="cursor-pointer font-medium">O que significa cada sigla</summary>
        <dl className="mt-2 flex flex-col gap-1.5">
          {RESPOSTAS.map((r) => (
            <div key={r} className="flex gap-2">
              <dt className={cn("flex h-6 w-10 shrink-0 items-center justify-center rounded text-xs font-bold", COR_ATIVA[r])}>
                {SIGLA_RESPOSTA[r]}
              </dt>
              <dd>
                <b>{ROTULO_RESPOSTA[r]}.</b> {EXPLICACAO_RESPOSTA[r]}
              </dd>
            </div>
          ))}
        </dl>
      </details>

      <ol className="flex flex-col gap-3">
        {modelo.itens.map((item, i) => {
          const r = c.respostas[item.id] ?? SEM_RESPOSTA;
          const cabecalho = item.secao && item.secao !== modelo.itens[i - 1]?.secao ? item.secao : null;
          const mostraObs = r.resposta === "nc" || r.resposta === "ni" || obsAbertas.has(item.id);
          return (
            <li key={item.id} className="flex flex-col gap-2">
              {cabecalho && <h3 className="mt-2 text-xs font-semibold uppercase tracking-wide text-muted-foreground">{cabecalho}</h3>}
              <div
                id={`item-${item.id}`}
                className={cn(
                  "flex flex-col gap-3 rounded-lg border bg-card p-3",
                  r.resposta === "nc" && "border-red-300 bg-red-50/60",
                  alvosComProblema.has(`item-${item.id}`) && "border-destructive ring-2 ring-destructive/40"
                )}
              >
                <p className="text-sm">
                  <span className="mr-1 font-semibold text-muted-foreground">{item.ordem}.</span>
                  {item.texto}
                </p>
                <div className="grid grid-cols-4 gap-2" role="radiogroup" aria-label={`Resposta do item ${item.ordem}`}>
                  {RESPOSTAS.map((op) => (
                    <button
                      key={op}
                      type="button"
                      role="radio"
                      aria-checked={r.resposta === op}
                      title={ROTULO_RESPOSTA[op]}
                      onClick={() => mudarResposta(item.id, { resposta: op })}
                      className={cn(
                        "h-12 rounded-md border-2 text-base font-bold transition-colors",
                        r.resposta === op ? COR_ATIVA[op] : "bg-background text-foreground border-input"
                      )}
                    >
                      {SIGLA_RESPOSTA[op]}
                    </button>
                  ))}
                </div>
                {r.resposta === "nc" && item.motivos.length > 0 && (
                  <fieldset className="flex flex-col gap-1">
                    <legend className="mb-1 text-sm font-medium text-red-700">Motivo da não conformidade</legend>
                    {item.motivos.map((m) => (
                      <label key={m.id} className="flex items-start gap-3 rounded-md px-1 py-1.5 text-sm">
                        <input
                          type="checkbox"
                          className="mt-0.5 h-5 w-5 shrink-0 accent-red-600"
                          checked={r.motivoIds.includes(m.id)}
                          onChange={(e) =>
                            mudarResposta(item.id, {
                              motivoIds: e.target.checked ? [...r.motivoIds, m.id] : r.motivoIds.filter((x) => x !== m.id),
                            })
                          }
                        />
                        {m.texto}
                      </label>
                    ))}
                  </fieldset>
                )}
                {mostraObs ? (
                  <Textarea
                    value={r.observacao}
                    onChange={(e) => mudarResposta(item.id, { observacao: e.target.value })}
                    rows={2}
                    placeholder={
                      r.resposta === "ni"
                        ? "Por que não foi possível inspecionar? (obrigatório)"
                        : r.resposta === "nc"
                          ? "Descreva o problema (obrigatório se nenhum motivo foi marcado)"
                          : "Observação"
                    }
                  />
                ) : (
                  <button
                    type="button"
                    className="self-start text-sm text-primary"
                    onClick={() => setObsAbertas((s) => new Set(s).add(item.id))}
                  >
                    + Observação
                  </button>
                )}
              </div>
            </li>
          );
        })}
      </ol>

      <label className="flex flex-col gap-1 text-sm">
        <span className="font-medium">Observações gerais</span>
        <Textarea value={c.observacoes} onChange={(e) => mudar({ observacoes: e.target.value })} rows={3} />
      </label>

      {ncs.length > 0 && (
        <div className="flex gap-2 rounded-lg border border-red-400 bg-red-50 p-3 text-sm text-red-900">
          <AlertTriangle className="h-5 w-5 shrink-0" />
          <div>
            <p className="font-semibold">
              {ncs.length} item(ns) não conforme(s). O responsável pela frota será avisado assim que este checklist for
              enviado.
            </p>
            <p>Siga o procedimento: não utilize o equipamento até a correção e a liberação.</p>
          </div>
        </div>
      )}

      <section className="flex flex-col gap-4">
        <h3 className="font-semibold">Assinaturas</h3>
        <datalist id="funcionarios-campo">
          {pacote.funcionarios.map((f) => (
            <option key={f.id} value={f.nome}>
              {f.cargo}
            </option>
          ))}
        </datalist>
        {modelo.assinaturas.map((papel) => {
          const a = c.assinaturas.find((x) => x.papel === papel);
          const nomePadrao = papel === "operador" ? usuario.nome : "";
          return (
            <div
              key={papel}
              id={`assinatura-${papel}`}
              className={cn(
                "flex flex-col gap-2 rounded-lg border bg-card p-3",
                alvosComProblema.has(`assinatura-${papel}`) && "border-destructive ring-2 ring-destructive/40"
              )}
            >
              <div className="text-sm font-medium">{ROTULO_ASSINATURA[papel]}</div>
              <Input
                value={a?.nome ?? nomePadrao}
                list="funcionarios-campo"
                onChange={(e) => {
                  const nome = e.target.value;
                  const func = pacote.funcionarios.find((f) => f.nome === nome);
                  mudarAssinatura(papel, { nome, funcionarioId: func?.id ?? null });
                }}
                onFocus={() => {
                  if (!a && nomePadrao) mudarAssinatura(papel, { nome: nomePadrao });
                }}
                placeholder="Nome completo"
                className="h-11"
              />
              <QuadroAssinatura
                imagem={a?.imagem ?? ""}
                aoMudar={(imagem) => mudarAssinatura(papel, { imagem, nome: a?.nome || nomePadrao })}
              />
            </div>
          );
        })}
      </section>

      <section
        id="foto"
        className={cn(
          "flex flex-col gap-2 rounded-lg border bg-card p-3",
          alvosComProblema.has("foto") && "border-destructive ring-2 ring-destructive/40"
        )}
      >
        <div>
          <h3 className="font-semibold">Foto de quem assinou</h3>
          <p className="text-sm text-muted-foreground">
            Tire uma foto de quem assinou, de preferência junto ao equipamento. Ela comprova a assinatura.
          </p>
        </div>
        {c.foto?.imagem && (
          // eslint-disable-next-line @next/next/no-img-element -- imagem local do aparelho
          <img src={c.foto.imagem} alt="Foto de quem assinou" className="max-h-72 w-full rounded-md border object-contain bg-muted" />
        )}
        <input
          ref={entradaFoto}
          type="file"
          accept="image/*"
          capture="user"
          className="hidden"
          aria-label="Foto de quem assinou"
          onChange={(e) => escolherFoto(e.target.files?.[0])}
        />
        <Button
          type="button"
          variant={c.foto?.imagem ? "outline" : "default"}
          className="h-12"
          disabled={lendoFoto}
          onClick={() => entradaFoto.current?.click()}
        >
          <Camera className="h-5 w-5" /> {lendoFoto ? "Preparando…" : c.foto?.imagem ? "Tirar outra foto" : "Tirar foto"}
        </Button>
        {erroFoto && <p className="text-sm text-destructive">{erroFoto}</p>}
      </section>

      {tentouConcluir && problemas.length > 0 && (
        <div className="rounded-lg border border-destructive bg-destructive/10 p-3 text-sm text-destructive">
          <p className="font-semibold">Falta completar:</p>
          <ul className="list-disc pl-5">
            {problemas.slice(0, 8).map((p, i) => (
              <li key={i}>{p.texto}</li>
            ))}
            {problemas.length > 8 && <li>e mais {problemas.length - 8}.</li>}
          </ul>
        </div>
      )}

      <div className="fixed inset-x-0 bottom-0 z-10 border-t bg-background/95 p-3 backdrop-blur">
        <div className="mx-auto flex max-w-2xl gap-2">
          <Button variant="outline" className="h-12 flex-1 leading-tight whitespace-normal" onClick={sair}>
            Salvar incompleto
          </Button>
          <Button className="h-12 flex-[2]" onClick={concluir}>
            Concluir checklist
          </Button>
        </div>
      </div>
    </div>
  );
}
