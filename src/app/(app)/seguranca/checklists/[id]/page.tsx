import Link from "next/link";
import { notFound } from "next/navigation";
import { Printer } from "lucide-react";
import { carregarChecklist } from "@/lib/seguranca-checklist";
import { contextoSeguranca } from "@/lib/seguranca-auth";
import { ROTULO_ASSINATURA, codigoChecklist, type PapelAssinatura } from "@/lib/seguranca";
import { formatarData, formatarDataHora } from "@/lib/format";
import { cn } from "@/lib/utils";
import { Button } from "@/components/ui/button";
import { BadgeSituacao, LegendaRespostas, SiglaResposta } from "@/components/seguranca/marcadores";
import { BadgeSituacaoItem, TratativasItens, type ItemNcTela } from "@/components/seguranca/tratativas-itens";

export default async function PaginaChecklist({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const { usuarioId, veTodos, podeTratar } = await contextoSeguranca();
  const c = await carregarChecklist(id);
  if (!c || (!veTodos && c.autorId !== usuarioId)) notFound();

  const itensNc: ItemNcTela[] = c.respostas
    .filter((r) => r.resposta === "nc" && r.ncSituacao)
    .map((r) => ({
      id: r.id,
      ordem: r.ordem,
      textoItem: r.textoItem,
      motivos: r.motivos,
      observacao: r.observacao,
      situacao: r.ncSituacao!,
      prazo: r.ncPrazo,
      resolvidaEm: r.ncResolvidaEm,
      resolvidaPor: r.resolvidaPor?.nome ?? null,
      tratativas: r.tratativas.map((t) => ({
        id: t.id,
        texto: t.texto,
        situacao: t.situacao,
        prazo: t.prazo,
        criadoEm: t.criadoEm,
        autor: t.autor?.nome ?? null,
        anexos: t.anexos,
      })),
    }));
  const resolvidos = itensNc.filter((i) => i.situacao === "resolvida").length;

  return (
    <div className="flex flex-col gap-6 max-w-4xl">
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div>
          <div className="flex items-center gap-2">
            <h2 className="text-xl font-semibold font-mono">{codigoChecklist(c.numero)}</h2>
            <BadgeSituacao situacao={c.situacao} />
          </div>
          <p className="text-sm text-muted-foreground">
            {c.modeloTitulo} · {c.modeloCodigo} rev. {c.modeloRevisao}
          </p>
        </div>
        <div className="flex gap-2">
          <Button variant="outline" render={<Link href="/seguranca" />} nativeButton={false}>
            Voltar
          </Button>
          <Button render={<Link href={`/checklists-seguranca/${c.id}`} target="_blank" />} nativeButton={false}>
            <Printer className="h-4 w-4" /> Imprimir / PDF
          </Button>
        </div>
      </div>

      <dl className="grid gap-x-6 gap-y-3 rounded-lg border bg-card p-4 text-sm sm:grid-cols-3">
        {[
          ["Data do checklist", formatarData(c.dataReferencia)],
          ["Equipamento", c.equipamentoDescricao || "—"],
          ["Cliente", c.cliente?.razaoSocial ?? "—"],
          ["Centro de custo", c.centroCusto ? `${c.centroCusto.codigo ?? ""} ${c.centroCusto.nome}`.trim() : "—"],
          ["Preenchido por", c.autor?.nome ?? "—"],
          ["Concluído no aparelho", formatarDataHora(c.preenchidoEm)],
          ["Recebido no sistema", formatarDataHora(c.recebidoEm)],
          ["Resultado", `${c.totalC} C · ${c.totalNc} NC · ${c.totalNa} NA · ${c.totalNi} NI`],
        ].map(([rotulo, valor]) => (
          <div key={rotulo}>
            <dt className="text-xs text-muted-foreground">{rotulo}</dt>
            <dd className="font-medium">{valor}</dd>
          </div>
        ))}
      </dl>

      {itensNc.length > 0 && (
        <section className="flex flex-col gap-3">
          <div className="flex flex-wrap items-baseline justify-between gap-2">
            <h3 className="font-semibold">Tratativa das não conformidades</h3>
            <span className={cn("text-sm", resolvidos < itensNc.length ? "text-destructive" : "text-emerald-700")}>
              {resolvidos} de {itensNc.length} resolvido(s)
            </span>
          </div>
          <p className="text-sm text-muted-foreground">
            Cada item tem a própria tratativa: registre andamentos (ex.: enviado à oficina, com previsão) e resolva
            quando estiver corrigido, anexando fotos ou PDF como evidência.
          </p>
          <TratativasItens itens={itensNc} podeTratar={podeTratar} />
        </section>
      )}

      <section className="flex flex-col gap-3">
        <h3 className="font-semibold">Itens verificados</h3>
        <LegendaRespostas className="rounded-lg border bg-muted/30 p-3" />
        <ol className="flex flex-col divide-y rounded-lg border bg-card">
          {c.respostas.map((r, i) => {
            const cabecalho = r.secao && r.secao !== c.respostas[i - 1]?.secao ? r.secao : null;
            return (
              <li key={r.id} className={cn("flex flex-col", r.resposta === "nc" && "bg-destructive/5")}>
                {cabecalho && (
                  <div className="bg-muted px-3 py-1.5 text-xs font-semibold uppercase tracking-wide">{cabecalho}</div>
                )}
                <div className="flex gap-3 px-3 py-2">
                  <span className="w-6 shrink-0 text-right text-sm text-muted-foreground">{r.ordem}</span>
                  <div className="flex-1 text-sm">
                    <p>{r.textoItem}</p>
                    {r.motivos.length > 0 && (
                      <p className="mt-1 text-destructive">Motivo: {r.motivos.join("; ")}</p>
                    )}
                    {r.observacao && <p className="mt-1 text-muted-foreground">Obs.: {r.observacao}</p>}
                  </div>
                  <div className="flex shrink-0 flex-col items-end gap-1">
                    <SiglaResposta resposta={r.resposta} />
                    {r.ncSituacao && <BadgeSituacaoItem situacao={r.ncSituacao} />}
                  </div>
                </div>
              </li>
            );
          })}
        </ol>
      </section>

      {c.observacoes && (
        <section className="flex flex-col gap-1">
          <h3 className="font-semibold">Observações gerais</h3>
          <p className="text-sm whitespace-pre-wrap">{c.observacoes}</p>
        </section>
      )}

      <section className="flex flex-col gap-3">
        <h3 className="font-semibold">Assinaturas</h3>
        <div className="grid gap-4 sm:grid-cols-2">
          {c.assinaturas.map((a) => (
            <figure key={a.id} className="rounded-lg border bg-card p-3">
              {/* eslint-disable-next-line @next/next/no-img-element -- imagem privada via link assinado */}
              <img
                src={`/api/seguranca/assinaturas/${a.id}`}
                alt={`Assinatura de ${a.nome}`}
                className="h-24 w-full object-contain bg-white"
              />
              <figcaption className="mt-2 border-t pt-2 text-sm">
                <div className="font-medium">{a.nome}</div>
                <div className="text-xs text-muted-foreground">
                  {ROTULO_ASSINATURA[a.papel as PapelAssinatura] ?? a.papel} · {formatarDataHora(a.assinadoEm)}
                </div>
              </figcaption>
            </figure>
          ))}
        </div>
      </section>

      {c.fotoCaminho && (
        <section className="flex flex-col gap-3">
          <h3 className="font-semibold">Foto de quem assinou</h3>
          <figure className="rounded-lg border bg-card p-3 sm:max-w-md">
            <a href={`/api/seguranca/checklists/${c.id}/foto`} target="_blank" rel="noreferrer">
              {/* eslint-disable-next-line @next/next/no-img-element -- imagem privada via link assinado */}
              <img src={`/api/seguranca/checklists/${c.id}/foto`} alt="Foto de quem assinou" className="max-h-80 w-full object-contain" />
            </a>
            {c.fotoEm && <figcaption className="mt-2 text-xs text-muted-foreground">Tirada em {formatarDataHora(c.fotoEm)}</figcaption>}
          </figure>
        </section>
      )}
    </div>
  );
}
