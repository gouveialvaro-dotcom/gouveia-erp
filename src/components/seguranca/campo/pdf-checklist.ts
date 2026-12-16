"use client";

import { jsPDF } from "jspdf";
import autoTable from "jspdf-autotable";
import { ROTULO_ASSINATURA, SIGLA_RESPOSTA, codigoChecklist } from "@/lib/seguranca";
import type { ModeloPacote, PacoteCampo } from "@/lib/seguranca-campo-tipos";
import type { ChecklistLocal } from "./armazenamento";

// PDF do checklist gerado NO APARELHO, a partir do que está guardado nele:
// funciona sem internet e sai com as assinaturas e a foto. Mesmo desenho da
// folha de impressão do ERP (/checklists-seguranca/[id]). Carregado sob
// demanda (import dinâmico) para não pesar a abertura do app.

const MARGEM = 12;
const dataBr = (iso: string) => iso.slice(0, 10).split("-").reverse().join("/");
const dataHoraBr = (iso: string) =>
  new Date(iso).toLocaleString("pt-BR", { day: "2-digit", month: "2-digit", year: "numeric", hour: "2-digit", minute: "2-digit" });

/** Largura/altura da imagem para caber na caixa sem distorcer. */
async function caber(dataUrl: string, larguraMax: number, alturaMax: number) {
  const img = new Image();
  img.src = dataUrl;
  await img.decode();
  const escala = Math.min(larguraMax / img.naturalWidth, alturaMax / img.naturalHeight);
  return { w: img.naturalWidth * escala, h: img.naturalHeight * escala };
}

export async function gerarPdfChecklist(c: ChecklistLocal, modelo: ModeloPacote, pacote: PacoteCampo | null, autor: string) {
  const doc = new jsPDF({ unit: "mm", format: "a4" });
  const largura = doc.internal.pageSize.getWidth() - MARGEM * 2;
  const alturaPagina = doc.internal.pageSize.getHeight();
  const numero = c.numero ? codigoChecklist(c.numero) : "Aguardando envio";
  const cliente = pacote?.clientes.find((x) => x.id === c.clienteId)?.nome ?? "—";
  const centro = pacote?.centrosCusto.find((x) => x.id === c.centroCustoId);
  const linhaBase = { lineColor: [80, 80, 80] as [number, number, number], lineWidth: 0.2, textColor: 0, fontSize: 8.5 };

  // Cabeçalho: empresa | título | código do formulário + nº de controle.
  autoTable(doc, {
    startY: MARGEM,
    margin: { left: MARGEM, right: MARGEM },
    theme: "grid",
    styles: { ...linhaBase, valign: "middle" },
    body: [
      [
        { content: "GOUVEIA", rowSpan: 2, styles: { fontStyle: "bold", fontSize: 12, halign: "center", cellWidth: 32 } },
        { content: `CHECKLIST — ${modelo.titulo.toUpperCase()}`, rowSpan: 2, styles: { fontStyle: "bold", fontSize: 11, halign: "center" } },
        { content: `CÓDIGO DO FORMULÁRIO\n${modelo.codigo} · Rev. ${modelo.revisao}`, styles: { fontSize: 7.5, cellWidth: 48 } },
      ],
      [{ content: `Nº DE CONTROLE\n${numero}`, styles: { fontStyle: "bold", fontSize: c.numero ? 12 : 9 } }],
    ],
  });

  autoTable(doc, {
    margin: { left: MARGEM, right: MARGEM },
    theme: "grid",
    styles: linhaBase,
    body: [
      [`Data: ${dataBr(c.dataReferencia)}`, { content: `Equipamento: ${c.equipamentoDescricao || "—"}`, colSpan: 2 }],
      [
        `Cliente: ${cliente}`,
        `Centro de custo: ${centro ? `${centro.codigo ? `${centro.codigo} ` : ""}${centro.nome}` : "—"}`,
        `Preenchido por: ${autor}${c.preenchidoEm ? ` em ${dataHoraBr(c.preenchidoEm)}` : ""}`,
      ],
    ],
  });

  autoTable(doc, {
    margin: { left: MARGEM, right: MARGEM },
    theme: "plain",
    styles: { fontSize: 7.5, cellPadding: 0.8 },
    body: [["C = Conforme · NC = Não conforme · NA = Não se aplica · NI = Não inspecionado"]],
  });

  // Itens, com a seção como linha de título.
  const linhas: (string | { content: string; colSpan?: number; styles?: object })[][] = [];
  let secao: string | null = null;
  const motivoTexto = new Map(modelo.itens.flatMap((i) => i.motivos.map((m) => [m.id, m.texto] as const)));
  let totais = { c: 0, nc: 0, na: 0, ni: 0 };
  for (const item of modelo.itens) {
    if (item.secao && item.secao !== secao) {
      secao = item.secao;
      linhas.push([{ content: secao.toUpperCase(), colSpan: 4, styles: { fontStyle: "bold", fillColor: [240, 240, 240] } }]);
    }
    const r = c.respostas[item.id];
    if (r?.resposta) totais = { ...totais, [r.resposta]: totais[r.resposta] + 1 };
    const motivos = r?.resposta === "nc" ? r.motivoIds.map((id) => motivoTexto.get(id)).filter(Boolean).join("; ") : "";
    linhas.push([
      String(item.ordem),
      item.texto,
      r?.resposta ? SIGLA_RESPOSTA[r.resposta] : "—",
      [motivos, r?.observacao?.trim()].filter(Boolean).join(" — "),
    ]);
  }
  autoTable(doc, {
    margin: { left: MARGEM, right: MARGEM },
    theme: "grid",
    styles: linhaBase,
    headStyles: { fillColor: [235, 235, 235], textColor: 0, fontStyle: "bold" },
    head: [["Nº", "Item verificado", "Status", "Motivo / observação"]],
    body: linhas,
    columnStyles: {
      0: { cellWidth: 9, halign: "center" },
      2: { cellWidth: 14, halign: "center", fontStyle: "bold" },
      3: { cellWidth: 62 },
    },
    didParseCell: (d) => {
      if (d.section === "body" && d.column.index === 2 && d.cell.raw === "NC") d.cell.styles.textColor = [200, 0, 0];
    },
  });

  const corpoResultado = [
    `Resultado: ${totais.c} conforme(s), ${totais.nc} não conforme(s), ${totais.na} não se aplica, ${totais.ni} não inspecionado(s).`,
  ];
  if (c.observacoes.trim()) corpoResultado.push(`Observações: ${c.observacoes.trim()}`);
  autoTable(doc, {
    margin: { left: MARGEM, right: MARGEM },
    theme: "grid",
    styles: linhaBase,
    body: corpoResultado.map((t) => [t]),
  });

  // Assinaturas lado a lado; depois a foto.
  let y = (doc as unknown as { lastAutoTable: { finalY: number } }).lastAutoTable.finalY + 6;
  const assinaturas = modelo.assinaturas
    .map((papel) => c.assinaturas.find((a) => a.papel === papel))
    .filter((a): a is NonNullable<typeof a> => !!a);
  const colunas = 2;
  const larguraCol = (largura - 8) / colunas;
  for (let i = 0; i < assinaturas.length; i += colunas) {
    if (y + 34 > alturaPagina - MARGEM) {
      doc.addPage();
      y = MARGEM;
    }
    assinaturas.slice(i, i + colunas).forEach((a, j) => {
      const x = MARGEM + j * (larguraCol + 8);
      doc.setDrawColor(0);
      doc.line(x, y + 22, x + larguraCol, y + 22);
      doc.setFontSize(8.5);
      doc.setFont("helvetica", "bold");
      doc.text(a.nome || "—", x + larguraCol / 2, y + 26, { align: "center" });
      doc.setFont("helvetica", "normal");
      doc.text(
        `${ROTULO_ASSINATURA[a.papel]}${a.assinadoEm ? ` · ${dataHoraBr(a.assinadoEm)}` : ""}`,
        x + larguraCol / 2,
        y + 30,
        { align: "center" }
      );
    });
    for (const [j, a] of assinaturas.slice(i, i + colunas).entries()) {
      if (!a.imagem) continue;
      const x = MARGEM + j * (larguraCol + 8);
      const { w, h } = await caber(a.imagem, larguraCol, 20);
      doc.addImage(a.imagem, "PNG", x + (larguraCol - w) / 2, y + 21 - h, w, h);
    }
    y += 36;
  }

  if (c.foto?.imagem) {
    const { w, h } = await caber(c.foto.imagem, largura, 85);
    if (y + h + 12 > alturaPagina - MARGEM) {
      doc.addPage();
      y = MARGEM;
    }
    doc.setFontSize(8.5);
    doc.setFont("helvetica", "bold");
    doc.text("Foto de quem assinou", MARGEM, y + 3);
    doc.setFont("helvetica", "normal");
    doc.text(dataHoraBr(c.foto.tiradaEm), MARGEM + largura, y + 3, { align: "right" });
    doc.addImage(c.foto.imagem, "JPEG", MARGEM + (largura - w) / 2, y + 5, w, h);
  }

  // Rodapé com página em todas as folhas.
  const paginas = doc.getNumberOfPages();
  for (let p = 1; p <= paginas; p++) {
    doc.setPage(p);
    doc.setFontSize(7);
    doc.setTextColor(110);
    doc.text(`${numero} · ${modelo.codigo} · página ${p} de ${paginas}`, MARGEM + largura, alturaPagina - 5, { align: "right" });
    doc.setTextColor(0);
  }

  const nome = `${c.numero ? codigoChecklist(c.numero) : "checklist"}-${modelo.titulo}-${c.dataReferencia}`
    .normalize("NFD")
    .replace(/[̀-ͯ]/g, "")
    .replace(/[^\w-]+/g, "-")
    .replace(/-+/g, "-");
  return new File([doc.output("blob")], `${nome}.pdf`, { type: "application/pdf" });
}

/** Abre o compartilhar do celular (WhatsApp, e-mail, salvar em arquivos); sem ele, baixa. */
export async function entregarPdf(arquivo: File) {
  if (navigator.canShare?.({ files: [arquivo] })) {
    try {
      await navigator.share({ files: [arquivo], title: arquivo.name });
      return;
    } catch (erro) {
      if ((erro as Error).name === "AbortError") return;
    }
  }
  const url = URL.createObjectURL(arquivo);
  const a = document.createElement("a");
  a.href = url;
  a.download = arquivo.name;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 30_000);
}
