import { notFound } from "next/navigation";
import { sessaoAtual } from "@/lib/pagina-auth";
import { podeLer } from "@/lib/permissoes";
import { papeisSeguranca } from "@/lib/seguranca-auth";
import { carregarChecklist } from "@/lib/seguranca-checklist";
import { ROTULO_ASSINATURA, ROTULO_SITUACAO_ITEM, codigoChecklist, type PapelAssinatura } from "@/lib/seguranca";
import { formatarData, formatarDataHora } from "@/lib/format";
import { LegendaRespostas, SiglaResposta } from "@/components/seguranca/marcadores";
import { BarraImpressaoChecklist } from "@/components/seguranca/barra-impressao";

// Fora do grupo (app), como o pedido de compra: sai sem sidebar e topbar. O
// diálogo de impressão é por onde se salva o PDF.
export default async function PaginaImprimirChecklist({ params }: { params: Promise<{ id: string }> }) {
  const { userId, perfil } = await sessaoAtual();
  if (!podeLer(perfil, "seguranca")) notFound();
  const { id } = await params;
  const c = await carregarChecklist(id);
  if (!c) notFound();
  if (perfil !== "admin" && c.autorId !== userId && (await papeisSeguranca(userId)).size === 0) notFound();

  const celula = "border border-black/60 px-2 py-1 align-top";
  const cabeca = "border border-black/60 px-2 py-1 align-middle";
  const itensNc = c.respostas.filter((r) => r.ncSituacao);

  return (
    <div style={{ backgroundColor: "#ffffff", minHeight: "100vh", color: "#000" }}>
      <style>{`
        @media print {
          .sem-impressao { display: none !important; }
          @page { size: A4; margin: 12mm; }
          tr { break-inside: avoid; }
        }
      `}</style>
      <BarraImpressaoChecklist voltarHref={`/seguranca/checklists/${c.id}`} />
      <div className="mx-auto max-w-4xl p-6 print:p-0 text-[12px] leading-snug flex flex-col gap-3">
        <table className="w-full border-collapse">
          <tbody>
            <tr>
              <td className={`${cabeca} w-40 text-center font-bold text-base`}>GOUVEIA</td>
              <td className={`${cabeca} text-center`}>
                <div className="text-base font-bold uppercase">Checklist — {c.modeloTitulo}</div>
              </td>
              <td className={`${celula} w-52 p-0`}>
                <div className="border-b border-black/60 px-2 py-1">
                  <div className="text-[10px] uppercase">Código do formulário</div>
                  <div className="font-semibold">
                    {c.modeloCodigo} · Rev. {c.modeloRevisao}
                  </div>
                </div>
                <div className="px-2 py-1">
                  <div className="text-[10px] uppercase">Nº de controle</div>
                  <div className="font-mono text-xl font-bold leading-tight">{codigoChecklist(c.numero)}</div>
                </div>
              </td>
            </tr>
          </tbody>
        </table>

        <table className="w-full border-collapse">
          <tbody>
            <tr>
              <td className={celula}>
                <b>Data:</b> {formatarData(c.dataReferencia)}
              </td>
              <td className={celula} colSpan={2}>
                <b>Equipamento:</b> {c.equipamentoDescricao || "—"}
              </td>
            </tr>
            <tr>
              <td className={celula}>
                <b>Cliente:</b> {c.cliente?.razaoSocial ?? "—"}
              </td>
              <td className={celula}>
                <b>Centro de custo:</b> {c.centroCusto?.nome ?? "—"}
              </td>
              <td className={celula}>
                <b>Preenchido por:</b> {c.autor?.nome ?? "—"} em {formatarDataHora(c.preenchidoEm)}
              </td>
            </tr>
          </tbody>
        </table>

        <LegendaRespostas className="border border-black/60 p-2" />

        <table className="w-full border-collapse">
          <thead>
            <tr className="bg-black/5">
              <th className={`${celula} w-8`}>Nº</th>
              <th className={`${celula} text-left`}>Item verificado</th>
              <th className={`${celula} w-14`}>Status</th>
              <th className={`${celula} text-left w-[38%]`}>Motivo / observação</th>
            </tr>
          </thead>
          <tbody>
            {c.respostas.flatMap((r, i) => {
              const linhas = [];
              if (r.secao && r.secao !== c.respostas[i - 1]?.secao) {
                linhas.push(
                  <tr key={`s-${r.id}`} className="bg-black/5">
                    <td className={`${celula} font-bold uppercase`} colSpan={4}>
                      {r.secao}
                    </td>
                  </tr>
                );
              }
              linhas.push(
                <tr key={r.id}>
                  <td className={`${celula} text-center`}>{r.ordem}</td>
                  <td className={celula}>{r.textoItem}</td>
                  <td className={`${celula} text-center`}>
                    <SiglaResposta resposta={r.resposta} className="print:border-0 print:font-bold" />
                  </td>
                  <td className={celula}>
                    {[r.motivos.join("; "), r.observacao].filter(Boolean).join(" — ")}
                  </td>
                </tr>
              );
              return linhas;
            })}
          </tbody>
        </table>

        <div className="border border-black/60 p-2">
          <b>Resultado:</b> {c.totalC} conforme(s), {c.totalNc} não conforme(s), {c.totalNa} não se aplica,{" "}
          {c.totalNi} não inspecionado(s).
          {c.observacoes && (
            <p className="mt-1 whitespace-pre-wrap">
              <b>Observações:</b> {c.observacoes}
            </p>
          )}
        </div>

        {itensNc.length > 0 && (
          <table className="w-full border-collapse">
            <thead>
              <tr className="bg-black/5">
                <th className={`${celula} text-left`} colSpan={3}>
                  Tratativa das não conformidades
                </th>
              </tr>
              <tr className="bg-black/5">
                <th className={`${celula} w-8`}>Nº</th>
                <th className={`${celula} text-left w-[30%]`}>Item</th>
                <th className={`${celula} text-left`}>Registros e evidências</th>
              </tr>
            </thead>
            <tbody>
              {itensNc.map((r) => (
                <tr key={r.id}>
                  <td className={`${celula} text-center`}>{r.ordem}</td>
                  <td className={celula}>
                    <div>{r.textoItem}</div>
                    <div className="mt-1 font-bold">{ROTULO_SITUACAO_ITEM[r.ncSituacao!]}</div>
                    {r.ncSituacao === "em_andamento" && r.ncPrazo && <div>Previsão: {formatarData(r.ncPrazo)}</div>}
                  </td>
                  <td className={celula}>
                    {r.tratativas.length === 0 && <span>Sem tratativa registrada.</span>}
                    {r.tratativas.map((t) => (
                      <div key={t.id} className="mb-1.5 last:mb-0">
                        <div className="text-[10px]">
                          {formatarDataHora(t.criadoEm)} · {t.autor?.nome ?? "—"} ·{" "}
                          {t.situacao === "resolvida" ? "Resolveu o item" : "Andamento"}
                          {t.prazo ? ` · previsão ${formatarData(t.prazo)}` : ""}
                        </div>
                        <div className="whitespace-pre-wrap">{t.texto}</div>
                        {t.anexos.length > 0 && (
                          <div className="mt-1 flex flex-wrap items-start gap-1.5">
                            {t.anexos.map((a) =>
                              a.tipoMime.startsWith("image/") ? (
                                // eslint-disable-next-line @next/next/no-img-element -- imagem privada via link assinado
                                <img
                                  key={a.id}
                                  src={`/api/seguranca/anexos/${a.id}`}
                                  alt={a.nome}
                                  className="h-28 max-w-40 border border-black/30 object-contain"
                                />
                              ) : (
                                <span key={a.id} className="border border-black/30 px-1">
                                  PDF: {a.nome}
                                </span>
                              )
                            )}
                          </div>
                        )}
                      </div>
                    ))}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        )}

        <div className="grid grid-cols-2 gap-4 pt-2">
          {c.assinaturas.map((a) => (
            <div key={a.id} className="flex flex-col items-center text-center">
              {/* eslint-disable-next-line @next/next/no-img-element -- imagem privada via link assinado */}
              <img src={`/api/seguranca/assinaturas/${a.id}`} alt={`Assinatura de ${a.nome}`} className="h-20 object-contain" />
              <div className="w-full border-t border-black pt-1">
                <div className="font-semibold">{a.nome}</div>
                <div>
                  {ROTULO_ASSINATURA[a.papel as PapelAssinatura] ?? a.papel} · {formatarDataHora(a.assinadoEm)}
                </div>
              </div>
            </div>
          ))}
        </div>

        {c.fotoCaminho && (
          <div className="flex flex-col items-center gap-1 pt-2" style={{ breakInside: "avoid" }}>
            <div className="self-stretch flex justify-between text-[10px]">
              <b>Foto de quem assinou</b>
              {c.fotoEm && <span>{formatarDataHora(c.fotoEm)}</span>}
            </div>
            {/* eslint-disable-next-line @next/next/no-img-element -- imagem privada via link assinado */}
            <img src={`/api/seguranca/checklists/${c.id}/foto`} alt="Foto de quem assinou" className="max-h-72 object-contain border border-black/30" />
          </div>
        )}
      </div>
    </div>
  );
}
