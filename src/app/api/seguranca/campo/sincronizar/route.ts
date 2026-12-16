import { NextResponse } from "next/server";
import { z } from "zod";
import { supabase } from "@/lib/supabase";
import { exigirUsuarioCampo, respostaErroCampo } from "@/lib/seguranca-campo-auth";
import { notificarSeguranca, usuariosComPapelSeguranca } from "@/lib/seguranca-notificacoes";
import { PAPEIS_ASSINATURA, ROTULO_RESPOSTA, codigoChecklist } from "@/lib/seguranca";
import { hojeSaoPaulo, somarDiasIso } from "@/lib/suprimentos";

// Recebe um checklist preenchido no aparelho. Idempotente pelo id gerado lá:
// se a rede cair depois de gravar e o aparelho reenviar, a resposta é a mesma
// e nada se duplica. Os textos de item e motivo são lidos do banco, nunca do
// aparelho.

const BUCKET = "seguranca";
const TAMANHO_MAXIMO_ASSINATURA = 600 * 1024;
// O app reduz a foto para ~300 KB; a folga cobre câmera de resolução alta.
const TAMANHO_MAXIMO_FOTO = 2 * 1024 * 1024;
const PREFIXO_FOTO = "data:image/jpeg;base64,";

const schema = z.object({
  id: z.string().uuid(),
  modeloId: z.string().min(1),
  dataReferencia: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
  clienteId: z.string().nullable(),
  centroCustoId: z.string().nullable(),
  equipamentoChave: z.string().nullable(),
  equipamentoDescricao: z.string().max(300),
  preenchidoEm: z.string().datetime({ offset: true }),
  observacoes: z.string().max(4000),
  dispositivo: z.string().max(300),
  respostas: z
    .array(
      z.object({
        itemId: z.string().min(1),
        resposta: z.enum(["c", "nc", "na", "ni"]),
        motivoIds: z.array(z.string()).max(30),
        observacao: z.string().max(2000),
      })
    )
    .min(1)
    .max(300),
  assinaturas: z
    .array(
      z.object({
        papel: z.enum(PAPEIS_ASSINATURA),
        nome: z.string().trim().min(1).max(200),
        funcionarioId: z.string().nullable(),
        imagem: z.string().startsWith("data:image/png;base64,"),
        assinadoEm: z.string().datetime({ offset: true }),
      })
    )
    .min(1)
    .max(PAPEIS_ASSINATURA.length),
  // Opcional para não recusar o que vem de aparelho com a versão anterior do
  // app; a versão atual não conclui sem ela.
  foto: z
    .object({ imagem: z.string().startsWith(PREFIXO_FOTO), tiradaEm: z.string().datetime({ offset: true }) })
    .nullish(),
});

/** Erro de conteúdo: o aparelho mostra a mensagem e não tenta de novo sozinho. */
const invalido = (mensagem: string) => NextResponse.json({ erro: mensagem, definitivo: true }, { status: 422 });

async function existe(tabela: "Cliente" | "CentroCusto" | "Funcionario" | "Veiculo" | "EquipamentoSeguranca", id: string | null) {
  if (!id) return null;
  const { data } = await supabase.from(tabela).select("id").eq("id", id).maybeSingle();
  return data?.id ?? null;
}

/** Foto de quem assinou: caminho fixo por checklist, então reenviar sobrescreve. */
async function guardarFoto(checklistId: string, foto: { imagem: string; tiradaEm: string }) {
  const bytes = Buffer.from(foto.imagem.slice(PREFIXO_FOTO.length), "base64");
  if (bytes.length === 0 || bytes.length > TAMANHO_MAXIMO_FOTO) throw new FotoInvalida();
  const caminho = `checklists/${checklistId}/foto.jpg`;
  const { error } = await supabase.storage.from(BUCKET).upload(caminho, bytes, { contentType: "image/jpeg", upsert: true });
  if (error) throw new Error(`Falha ao guardar a foto: ${error.message}`);
  const { error: erroBanco } = await supabase
    .from("Checklist")
    .update({ fotoCaminho: caminho, fotoEm: foto.tiradaEm })
    .eq("id", checklistId);
  if (erroBanco) throw new Error(erroBanco.message);
}

class FotoInvalida extends Error {}

export async function POST(request: Request) {
  try {
    const autor = await exigirUsuarioCampo(request);
    const corpo = schema.safeParse(await request.json().catch(() => null));
    if (!corpo.success) return invalido("Checklist com dados incompletos. Abra e confira o preenchimento.");
    const c = corpo.data;
    // Antes de gravar qualquer coisa: foto grande demais volta para o aparelho.
    if (c.foto && ((c.foto.imagem.length - PREFIXO_FOTO.length) * 3) / 4 > TAMANHO_MAXIMO_FOTO) {
      return invalido("A foto está grande demais. Tire outra e conclua de novo.");
    }

    // Já recebido: devolve o que está gravado.
    const { data: ja } = await supabase
      .from("Checklist")
      .select("id, numero, situacao, autorId")
      .eq("id", c.id)
      .maybeSingle();
    if (ja) {
      if (ja.autorId !== autor.id) return invalido("Este checklist já foi enviado por outra pessoa.");
      // A rede pode ter caído entre gravar o checklist e gravar a foto.
      if (c.foto) await guardarFoto(c.id, c.foto);
      return NextResponse.json({ id: ja.id, numero: ja.numero, situacao: ja.situacao });
    }

    if (c.dataReferencia > somarDiasIso(hojeSaoPaulo(), 1)) return invalido("A data do checklist está no futuro.");

    const { data: modelo } = await supabase
      .from("ModeloChecklist")
      .select("id, codigo, titulo, itens:ModeloChecklistItem(id, ordem, secao, texto, motivos:MotivoNaoConformidade(id, texto))")
      .eq("id", c.modeloId)
      .maybeSingle();
    if (!modelo) return invalido("O modelo deste checklist não existe mais.");

    const itens = new Map(modelo.itens.map((i) => [i.id, i]));
    const vistos = new Set<string>();
    const respostas = [];
    for (const r of c.respostas) {
      const item = itens.get(r.itemId);
      if (!item || vistos.has(r.itemId)) return invalido("Há um item que não pertence a este modelo.");
      vistos.add(r.itemId);
      const motivosDoItem = new Map(item.motivos.map((m) => [m.id, m.texto]));
      const motivos = r.resposta === "nc" ? r.motivoIds.map((id) => motivosDoItem.get(id)).filter((t): t is string => !!t) : [];
      const observacao = r.observacao.trim();
      if (r.resposta === "nc" && motivos.length === 0 && !observacao) {
        return invalido(`Item ${item.ordem}: escolha o motivo da não conformidade ou descreva.`);
      }
      if (r.resposta === "ni" && !observacao) {
        return invalido(`Item ${item.ordem}: explique por que não foi inspecionado.`);
      }
      respostas.push({
        itemId: item.id,
        ordem: item.ordem,
        secao: item.secao,
        textoItem: item.texto,
        resposta: r.resposta,
        motivos,
        observacao,
      });
    }
    respostas.sort((a, b) => a.ordem - b.ordem);

    // Equipamento: some do cadastro depois do preenchimento? Fica a descrição.
    const [tipo, idEquip] = c.equipamentoChave?.split(":") ?? [];
    const veiculoId = tipo === "v" ? await existe("Veiculo", idEquip) : null;
    const equipamentoId = tipo === "e" ? await existe("EquipamentoSeguranca", idEquip) : null;

    // Assinaturas sobem antes; o caminho é fixo por checklist e papel, então
    // reenviar sobrescreve em vez de acumular arquivos.
    const assinaturas = [];
    for (const a of c.assinaturas) {
      const bytes = Buffer.from(a.imagem.slice("data:image/png;base64,".length), "base64");
      if (bytes.length === 0 || bytes.length > TAMANHO_MAXIMO_ASSINATURA) return invalido("Assinatura inválida.");
      const caminho = `checklists/${c.id}/${a.papel}.png`;
      const { error } = await supabase.storage
        .from(BUCKET)
        .upload(caminho, bytes, { contentType: "image/png", upsert: true });
      if (error) throw new Error(`Falha ao guardar assinatura: ${error.message}`);
      assinaturas.push({
        papel: a.papel,
        nome: a.nome,
        funcionarioId: await existe("Funcionario", a.funcionarioId),
        caminho,
        assinadoEm: a.assinadoEm,
      });
    }

    const { data, error } = await supabase.rpc("seguranca_registrar_checklist", {
      p_autor_id: autor.id,
      p_dados: {
        id: c.id,
        modeloId: modelo.id,
        dataReferencia: c.dataReferencia,
        clienteId: await existe("Cliente", c.clienteId),
        centroCustoId: await existe("CentroCusto", c.centroCustoId),
        equipamentoId,
        veiculoId,
        equipamentoDescricao: c.equipamentoDescricao,
        preenchidoEm: c.preenchidoEm,
        observacoes: c.observacoes,
        dispositivo: c.dispositivo,
        respostas,
        assinaturas,
      },
    });
    if (error) {
      if (error.code === "P0001") return invalido(error.message);
      throw new Error(error.message);
    }
    const resultado = data as { id: string; numero: number; situacao: string; novo: boolean };
    if (c.foto) await guardarFoto(c.id, c.foto);

    if (resultado.novo && resultado.situacao === "pendente") {
      const ncs = respostas.filter((r) => r.resposta === "nc");
      const codigo = codigoChecklist(resultado.numero);
      await notificarSeguranca(await usuariosComPapelSeguranca("responsavel_frota", "gestor_sms"), {
        tipo: "nao_conformidade",
        titulo: `${codigo} · ${modelo.titulo}: ${ncs.length} item(ns) ${ROTULO_RESPOSTA.nc.toLowerCase()}`,
        detalhe: [
          c.equipamentoDescricao,
          ncs.map((r) => `${r.ordem}. ${r.textoItem}${r.motivos.length ? ` (${r.motivos.join("; ")})` : ""}`).join(" · "),
        ]
          .filter(Boolean)
          .join(" — "),
        checklistId: resultado.id,
        referencia: resultado.id,
        geradaPorId: autor.id,
      });
    }

    return NextResponse.json({ id: resultado.id, numero: resultado.numero, situacao: resultado.situacao });
  } catch (erro) {
    if (erro instanceof FotoInvalida) return invalido("A foto está grande demais. Tire outra e conclua de novo.");
    return respostaErroCampo(erro);
  }
}
