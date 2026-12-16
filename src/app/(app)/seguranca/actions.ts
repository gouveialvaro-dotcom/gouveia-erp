"use server";

import { z } from "zod";
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { supabase } from "@/lib/supabase";
import { exigirPapelSeguranca, mensagemDeErro } from "@/lib/seguranca-auth";
import { notificarSeguranca } from "@/lib/seguranca-notificacoes";
import {
  MAX_ANEXOS_POR_REGISTRO,
  MAX_BYTES_ENVIO_ANEXOS,
  PAPEIS_ASSINATURA,
  PAPEIS_SEGURANCA,
  TIPOS_ANEXO,
  codigoChecklist,
  type PapelSeguranca,
} from "@/lib/seguranca";

export type EstadoSeguranca = { erro?: string; ok?: string } | undefined;

const texto = (v: FormDataEntryValue | null) => String(v ?? "").trim();

// ---------------------------------------------------------------- tratativa

/**
 * Andamento ou fechamento de UM item não conforme, com fotos e PDF.
 *
 * Os arquivos sobem antes; a gravação (registro, anexos, situação do item e,
 * se foi o último, do checklist) é uma transação só no banco. Se ela falhar,
 * os arquivos enviados são apagados.
 */
export async function registrarTratativaItem(
  respostaId: string,
  _estado: EstadoSeguranca,
  formData: FormData
): Promise<EstadoSeguranca> {
  const enviados: string[] = [];
  try {
    const { usuarioId } = await exigirPapelSeguranca("responsavel_frota", "gestor_sms");

    const descricao = texto(formData.get("texto"));
    if (descricao.length < 3) return { erro: "Descreva o que foi feito." };
    const situacao = formData.get("situacao") === "resolvida" ? "resolvida" : "em_andamento";
    const prazoBruto = texto(formData.get("prazo"));
    const prazo = /^\d{4}-\d{2}-\d{2}$/.test(prazoBruto) ? prazoBruto : null;

    const arquivos = formData
      .getAll("anexos")
      .filter((a): a is File => a instanceof File && a.size > 0);
    if (arquivos.length > MAX_ANEXOS_POR_REGISTRO) {
      return { erro: `Envie no máximo ${MAX_ANEXOS_POR_REGISTRO} arquivos por registro.` };
    }
    if (arquivos.reduce((t, a) => t + a.size, 0) > MAX_BYTES_ENVIO_ANEXOS) {
      return { erro: "Os arquivos passam de 4 MB juntos. Envie em mais de um registro." };
    }
    const invalido = arquivos.find((a) => !(TIPOS_ANEXO as readonly string[]).includes(a.type));
    if (invalido) return { erro: `"${invalido.name}" não é foto (JPG, PNG) nem PDF.` };

    const { data: resposta } = await supabase
      .from("ChecklistResposta")
      .select("checklistId, ordem, textoItem")
      .eq("id", respostaId)
      .maybeSingle();
    if (!resposta) return { erro: "Item não encontrado." };

    const anexos = [];
    for (const arquivo of arquivos) {
      const extensao = arquivo.type === "application/pdf" ? "pdf" : arquivo.type.split("/")[1].replace("jpeg", "jpg");
      const caminho = `checklists/${resposta.checklistId}/tratativas/${crypto.randomUUID()}.${extensao}`;
      const { error } = await supabase.storage
        .from("seguranca")
        .upload(caminho, Buffer.from(await arquivo.arrayBuffer()), { contentType: arquivo.type });
      if (error) throw new Error(`Falha ao guardar "${arquivo.name}": ${error.message}`);
      enviados.push(caminho);
      anexos.push({ caminho, nome: arquivo.name.slice(0, 200), tipoMime: arquivo.type, tamanho: arquivo.size });
    }

    const { data, error } = await supabase.rpc("seguranca_registrar_tratativa_item", {
      p_resposta_id: respostaId,
      p_autor_id: usuarioId,
      p_texto: descricao,
      p_situacao: situacao,
      p_prazo: situacao === "em_andamento" ? prazo : null,
      p_anexos: anexos,
    });
    if (error) {
      if (enviados.length) await supabase.storage.from("seguranca").remove(enviados);
      return { erro: error.code === "P0001" ? error.message : "Falha ao registrar a tratativa." };
    }
    const r = data as { checklistId: string; itensAbertos: number; checklistTratado: boolean };

    // Quem preencheu fica sabendo de cada item resolvido e do fechamento.
    const { data: checklist } = await supabase
      .from("Checklist")
      .select("numero, modeloTitulo, autorId")
      .eq("id", r.checklistId)
      .single();
    if (checklist && situacao === "resolvida") {
      const codigo = codigoChecklist(checklist.numero);
      await notificarSeguranca([checklist.autorId], {
        tipo: "nc_item_resolvido",
        titulo: `${codigo} · item ${resposta.ordem} resolvido`,
        detalhe: `${resposta.textoItem}: ${descricao}`,
        checklistId: r.checklistId,
        referencia: respostaId,
        geradaPorId: usuarioId,
      });
      if (r.checklistTratado) {
        await notificarSeguranca([checklist.autorId], {
          tipo: "nc_tratada",
          titulo: `${codigo} · ${checklist.modeloTitulo}: todas as não conformidades resolvidas`,
          detalhe: null,
          checklistId: r.checklistId,
          referencia: r.checklistId,
          geradaPorId: usuarioId,
        });
      }
    }

    revalidatePath("/seguranca", "layout");
    if (situacao === "em_andamento") return { ok: "Andamento registrado." };
    return {
      ok: r.checklistTratado
        ? "Item resolvido. Todas as não conformidades deste checklist estão resolvidas."
        : `Item resolvido. Falta${r.itensAbertos > 1 ? "m" : ""} ${r.itensAbertos} item(ns).`,
    };
  } catch (erro) {
    if (enviados.length) await supabase.storage.from("seguranca").remove(enviados).catch(() => null);
    return { erro: mensagemDeErro(erro) };
  }
}

// --------------------------------------------------------------- categorias

export async function salvarCategoria(
  categoriaId: string | null,
  _estado: EstadoSeguranca,
  formData: FormData
): Promise<EstadoSeguranca> {
  try {
    await exigirPapelSeguranca("responsavel_frota", "gestor_sms");
    const nome = texto(formData.get("nome")).replace(/\s+/g, " ");
    if (nome.length < 2) return { erro: "Informe o nome da categoria." };

    const { error } = categoriaId
      ? await supabase.from("CategoriaChecklist").update({ nome }).eq("id", categoriaId)
      : await supabase.from("CategoriaChecklist").insert({ nome });
    if (error) return { erro: error.code === "23505" ? "Já existe uma categoria com este nome." : error.message };
    // O nome também fica no modelo (agrupa os modelos no app).
    if (categoriaId) await supabase.from("ModeloChecklist").update({ categoria: nome }).eq("categoriaId", categoriaId);

    revalidatePath("/seguranca", "layout");
    return { ok: categoriaId ? "Categoria renomeada." : "Categoria cadastrada." };
  } catch (erro) {
    return { erro: mensagemDeErro(erro) };
  }
}

export async function alternarCategoria(categoriaId: string, ativo: boolean) {
  await exigirPapelSeguranca("responsavel_frota", "gestor_sms");
  await supabase.from("CategoriaChecklist").update({ ativo }).eq("id", categoriaId);
  revalidatePath("/seguranca", "layout");
}

/** Ids de categoria marcados no formulário, conferidos contra o cadastro. */
async function lerCategorias(formData: FormData) {
  const marcadas = [...new Set(formData.getAll("categorias").map(String))];
  if (marcadas.length === 0) return [];
  const { data } = await supabase.from("CategoriaChecklist").select("id").in("id", marcadas);
  return (data ?? []).map((c) => c.id);
}

/** Troca as categorias de um equipamento ou de um veículo da frota. */
async function gravarCategorias(alvo: { equipamentoId: string } | { veiculoId: string }, categorias: string[]) {
  const [coluna, id] = "equipamentoId" in alvo ? (["equipamentoId", alvo.equipamentoId] as const) : (["veiculoId", alvo.veiculoId] as const);
  const { error: erroApagar } = await supabase.from("EquipamentoCategoriaChecklist").delete().eq(coluna, id);
  if (erroApagar) throw new Error(erroApagar.message);
  if (categorias.length === 0) return;
  const { error } = await supabase
    .from("EquipamentoCategoriaChecklist")
    .insert(
      categorias.map((categoriaId) =>
        "equipamentoId" in alvo ? { categoriaId, equipamentoId: alvo.equipamentoId } : { categoriaId, veiculoId: alvo.veiculoId }
      )
    );
  if (error) throw new Error(error.message);
}

// ------------------------------------------------------------- equipamentos

const equipamentoSchema = z.object({
  descricao: z.string().min(2, "Informe a descrição."),
  identificacao: z.string(),
});

export async function salvarEquipamento(
  equipamentoId: string | null,
  _estado: EstadoSeguranca,
  formData: FormData
): Promise<EstadoSeguranca> {
  try {
    const { usuarioId } = await exigirPapelSeguranca("responsavel_frota", "gestor_sms");
    const dados = equipamentoSchema.safeParse({
      descricao: texto(formData.get("descricao")),
      identificacao: texto(formData.get("identificacao")),
    });
    if (!dados.success) return { erro: dados.error.issues[0]?.message };
    const categorias = await lerCategorias(formData);
    if (categorias.length === 0) return { erro: "Marque a quais checklists o equipamento se aplica." };
    const registro = { ...dados.data, identificacao: dados.data.identificacao || null };

    let id = equipamentoId;
    if (id) {
      const { error } = await supabase.from("EquipamentoSeguranca").update(registro).eq("id", id);
      if (error) return { erro: error.message };
    } else {
      const { data, error } = await supabase
        .from("EquipamentoSeguranca")
        .insert({ ...registro, criadoPorId: usuarioId })
        .select("id")
        .single();
      if (error) return { erro: error.message };
      id = data.id;
    }
    await gravarCategorias({ equipamentoId: id }, categorias);

    revalidatePath("/seguranca", "layout");
    return { ok: equipamentoId ? "Equipamento atualizado." : "Equipamento cadastrado." };
  } catch (erro) {
    return { erro: mensagemDeErro(erro) };
  }
}

export async function alternarEquipamento(equipamentoId: string, ativo: boolean) {
  await exigirPapelSeguranca("responsavel_frota", "gestor_sms");
  await supabase.from("EquipamentoSeguranca").update({ ativo }).eq("id", equipamentoId);
  revalidatePath("/seguranca/equipamentos");
}

/** Veículo continua cadastrado na Frota; aqui só se diz a quais checklists ele se aplica. */
export async function salvarCategoriasVeiculo(
  veiculoId: string,
  _estado: EstadoSeguranca,
  formData: FormData
): Promise<EstadoSeguranca> {
  try {
    await exigirPapelSeguranca("responsavel_frota", "gestor_sms");
    const { data: veiculo } = await supabase.from("Veiculo").select("id").eq("id", veiculoId).maybeSingle();
    if (!veiculo) return { erro: "Veículo não encontrado." };
    await gravarCategorias({ veiculoId }, await lerCategorias(formData));
    revalidatePath("/seguranca", "layout");
    return { ok: "Categorias do veículo salvas." };
  } catch (erro) {
    return { erro: mensagemDeErro(erro) };
  }
}

// ------------------------------------------------------------------ modelos

const modeloSchema = z.object({
  codigo: z.string().min(3, "Informe o código do documento."),
  titulo: z.string().min(3, "Informe o título."),
  categoriaId: z.string().min(1, "Escolha a categoria."),
  revisao: z.string().min(1, "Informe a revisão."),
  periodicidade: z.enum(["diaria", "semanal", "eventual"]),
  exigeEquipamento: z.boolean(),
  assinaturas: z.array(z.enum(PAPEIS_ASSINATURA)).min(1, "Marque pelo menos uma assinatura."),
  instrucoes: z.string(),
  ativo: z.boolean(),
});

/** Nome da categoria escolhida: o modelo guarda os dois (o nome agrupa no app). */
async function nomeCategoria(categoriaId: string) {
  const { data } = await supabase.from("CategoriaChecklist").select("nome").eq("id", categoriaId).maybeSingle();
  return data?.nome ?? null;
}

function lerModelo(formData: FormData) {
  return modeloSchema.safeParse({
    codigo: texto(formData.get("codigo")).toUpperCase(),
    titulo: texto(formData.get("titulo")),
    categoriaId: texto(formData.get("categoriaId")),
    revisao: texto(formData.get("revisao")) || "00",
    periodicidade: formData.get("periodicidade") ?? "diaria",
    exigeEquipamento: formData.get("exigeEquipamento") === "on",
    // Mantém a ordem canônica (operador, encarregado...), não a do clique.
    assinaturas: PAPEIS_ASSINATURA.filter((p) => formData.get(`assinatura:${p}`) === "on"),
    instrucoes: texto(formData.get("instrucoes")),
    ativo: formData.get("ativo") === "on",
  });
}

export async function criarModelo(_estado: EstadoSeguranca, formData: FormData): Promise<EstadoSeguranca> {
  let id: string;
  try {
    await exigirPapelSeguranca("gestor_sms");
    formData.set("ativo", "on");
    const dados = lerModelo(formData);
    if (!dados.success) return { erro: dados.error.issues[0]?.message };
    const categoria = await nomeCategoria(dados.data.categoriaId);
    if (!categoria) return { erro: "Categoria não encontrada." };
    const { data, error } = await supabase
      .from("ModeloChecklist")
      .insert({ ...dados.data, categoria, instrucoes: dados.data.instrucoes || null })
      .select("id")
      .single();
    if (error) return { erro: error.code === "23505" ? "Já existe um modelo com este código." : error.message };
    id = data.id;
  } catch (erro) {
    return { erro: mensagemDeErro(erro) };
  }
  redirect(`/seguranca/modelos/${id}`);
}

export async function salvarModelo(
  modeloId: string,
  _estado: EstadoSeguranca,
  formData: FormData
): Promise<EstadoSeguranca> {
  try {
    await exigirPapelSeguranca("gestor_sms");
    const dados = lerModelo(formData);
    if (!dados.success) return { erro: dados.error.issues[0]?.message };
    const categoria = await nomeCategoria(dados.data.categoriaId);
    if (!categoria) return { erro: "Categoria não encontrada." };
    const { error } = await supabase
      .from("ModeloChecklist")
      .update({ ...dados.data, categoria, instrucoes: dados.data.instrucoes || null, atualizadoEm: new Date().toISOString() })
      .eq("id", modeloId);
    if (error) return { erro: error.code === "23505" ? "Já existe um modelo com este código." : error.message };
    revalidatePath("/seguranca/modelos", "layout");
    return { ok: "Modelo salvo." };
  } catch (erro) {
    return { erro: mensagemDeErro(erro) };
  }
}

// Itens e motivos chegam inteiros do editor. Nada é apagado: item ou motivo
// que sai do modelo fica inativo, e os checklists antigos guardam o texto que
// tinham. Itens sem id são novos.
const itensSchema = z.array(
  z.object({
    id: z.string().nullable(),
    secao: z.string(),
    texto: z.string().trim().min(3, "Há um item sem texto."),
    ativo: z.boolean(),
    motivos: z.array(
      z.object({ id: z.string().nullable(), texto: z.string().trim().min(2, "Há um motivo sem texto."), ativo: z.boolean() })
    ),
  })
);

export async function salvarItensModelo(modeloId: string, json: string): Promise<EstadoSeguranca> {
  try {
    await exigirPapelSeguranca("gestor_sms");
    const dados = itensSchema.safeParse(JSON.parse(json));
    if (!dados.success) return { erro: dados.error.issues[0]?.message ?? "Itens inválidos." };
    if (!dados.data.some((i) => i.ativo)) return { erro: "O modelo precisa de pelo menos um item ativo." };

    const { data: atuais } = await supabase
      .from("ModeloChecklistItem")
      .select("id, motivos:MotivoNaoConformidade(id)")
      .eq("modeloId", modeloId);
    const idsItens = new Set((atuais ?? []).map((i) => i.id));
    const idsMotivos = new Map((atuais ?? []).map((i) => [i.id, new Set(i.motivos.map((m) => m.id))]));

    let ordem = 0;
    for (const item of dados.data) {
      ordem += 1;
      const registro = { secao: item.secao.trim() || null, texto: item.texto, ativo: item.ativo, ordem };
      let itemId = item.id;
      if (itemId && idsItens.has(itemId)) {
        const { error } = await supabase.from("ModeloChecklistItem").update(registro).eq("id", itemId);
        if (error) return { erro: error.message };
      } else {
        const { data, error } = await supabase
          .from("ModeloChecklistItem")
          .insert({ ...registro, modeloId })
          .select("id")
          .single();
        if (error) return { erro: error.message };
        itemId = data.id;
      }
      const doItem = idsMotivos.get(itemId) ?? new Set<string>();
      let ordemMotivo = 0;
      for (const motivo of item.motivos) {
        ordemMotivo += 1;
        const reg = { texto: motivo.texto, ativo: motivo.ativo, ordem: ordemMotivo };
        const { error } =
          motivo.id && doItem.has(motivo.id)
            ? await supabase.from("MotivoNaoConformidade").update(reg).eq("id", motivo.id)
            : await supabase.from("MotivoNaoConformidade").insert({ ...reg, itemId });
        if (error) return { erro: error.message };
      }
    }

    await supabase.from("ModeloChecklist").update({ atualizadoEm: new Date().toISOString() }).eq("id", modeloId);
    revalidatePath("/seguranca/modelos", "layout");
    return { ok: "Itens salvos. Os aparelhos recebem a mudança na próxima vez que estiverem online." };
  } catch (erro) {
    return { erro: mensagemDeErro(erro) };
  }
}

// ------------------------------------------------------------------- papéis

export async function salvarPapeisSeguranca(
  _estado: EstadoSeguranca,
  formData: FormData
): Promise<EstadoSeguranca> {
  try {
    const { usuarioId, ehAdmin } = await exigirPapelSeguranca();
    if (!ehAdmin) return { erro: "Só o administrador define os papéis." };

    const desejados = new Set<string>();
    for (const [chave, valor] of formData.entries()) {
      if (valor === "off" || valor === "false") continue;
      const [prefixo, alvo, papel] = chave.split(":");
      if (prefixo === "papel" && alvo && PAPEIS_SEGURANCA.includes(papel as PapelSeguranca)) {
        desejados.add(`${alvo}:${papel}`);
      }
    }

    const { data: atuais, error: erroLeitura } = await supabase
      .from("PapelUsuarioSeguranca")
      .select("id, usuarioId, papel");
    if (erroLeitura) return { erro: erroLeitura.message };
    const existentes = new Map((atuais ?? []).map((l) => [`${l.usuarioId}:${l.papel}`, l.id]));

    const remover = [...existentes].filter(([chave]) => !desejados.has(chave)).map(([, id]) => id);
    const inserir = [...desejados]
      .filter((chave) => !existentes.has(chave))
      .map((chave) => {
        const [alvo, papel] = chave.split(":");
        return { usuarioId: alvo, papel: papel as PapelSeguranca, criadoPorId: usuarioId };
      });

    if (remover.length) {
      const { error } = await supabase.from("PapelUsuarioSeguranca").delete().in("id", remover);
      if (error) return { erro: error.message };
    }
    if (inserir.length) {
      const { error } = await supabase.from("PapelUsuarioSeguranca").insert(inserir);
      if (error) return { erro: error.message };
    }

    revalidatePath("/seguranca", "layout");
    return { ok: "Papéis salvos." };
  } catch (erro) {
    return { erro: mensagemDeErro(erro) };
  }
}
