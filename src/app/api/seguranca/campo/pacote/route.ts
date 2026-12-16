import { NextResponse } from "next/server";
import { supabase } from "@/lib/supabase";
import { exigirUsuarioCampo, respostaErroCampo } from "@/lib/seguranca-campo-auth";
import { ROTULO_TIPO_VEICULO, type PapelAssinatura } from "@/lib/seguranca";
import type { PacoteCampo } from "@/lib/seguranca-campo-tipos";

// Pacote de referência que o aparelho guarda para preencher sem internet:
// modelos ativos (itens e motivos), clientes, centros de custo, equipamentos
// (frota + equipamentos de Segurança) e funcionários (nome e cargo, para o
// encarregado que assina). Nada de valores, salários ou contatos.

export async function GET(request: Request) {
  try {
    await exigirUsuarioCampo(request);

    const [modelos, clientes, centros, equipamentos, veiculos, funcionarios, categorias, vinculos] = await Promise.all([
      supabase
        .from("ModeloChecklist")
        .select(
          "id, codigo, titulo, categoria, categoriaId, revisao, periodicidade, exigeEquipamento, assinaturas, instrucoes, itens:ModeloChecklistItem(id, ordem, secao, texto, ativo, motivos:MotivoNaoConformidade(id, ordem, texto, ativo))"
        )
        .eq("ativo", true)
        .eq("tipo", "checklist")
        .order("titulo"),
      supabase.from("Cliente").select("id, razaoSocial").order("razaoSocial"),
      supabase.from("CentroCusto").select("id, nome, codigo").eq("ativo", true).order("nome"),
      supabase
        .from("EquipamentoSeguranca")
        .select("id, descricao, identificacao")
        .eq("ativo", true)
        .order("descricao"),
      supabase.from("Veiculo").select("id, placa, modelo, tipo, identificacao").eq("ativo", true).order("modelo"),
      supabase.from("Funcionario").select("id, nome, cargo").eq("ativo", true).order("nome"),
      supabase.from("CategoriaChecklist").select("id, nome"),
      supabase.from("EquipamentoCategoriaChecklist").select("categoriaId, equipamentoId, veiculoId"),
    ]);
    const erro = [modelos, clientes, centros, equipamentos, veiculos, funcionarios, categorias, vinculos].find((r) => r.error)?.error;
    if (erro) throw new Error(erro.message);

    const nomeCategoria = new Map((categorias.data ?? []).map((c) => [c.id, c.nome]));
    const categoriasDe = (coluna: "equipamentoId" | "veiculoId", id: string) =>
      (vinculos.data ?? []).filter((v) => v[coluna] === id).map((v) => v.categoriaId);
    const nomes = (ids: string[]) => ids.map((id) => nomeCategoria.get(id)).filter(Boolean).join(", ");

    const pacote: PacoteCampo = {
      geradoEm: new Date().toISOString(),
      modelos: (modelos.data ?? []).map((m) => ({
        id: m.id,
        codigo: m.codigo,
        titulo: m.titulo,
        categoria: m.categoria,
        categoriaId: m.categoriaId,
        revisao: m.revisao,
        periodicidade: m.periodicidade,
        exigeEquipamento: m.exigeEquipamento,
        assinaturas: m.assinaturas as PapelAssinatura[],
        instrucoes: m.instrucoes,
        itens: m.itens
          .filter((i) => i.ativo)
          .sort((a, b) => a.ordem - b.ordem)
          .map((i) => ({
            id: i.id,
            ordem: i.ordem,
            secao: i.secao,
            texto: i.texto,
            motivos: i.motivos
              .filter((mo) => mo.ativo)
              .sort((a, b) => a.ordem - b.ordem)
              .map((mo) => ({ id: mo.id, texto: mo.texto })),
          })),
      })),
      clientes: (clientes.data ?? []).map((c) => ({ id: c.id, nome: c.razaoSocial })),
      centrosCusto: centros.data ?? [],
      equipamentos: [
        ...(equipamentos.data ?? []).map((e) => {
          const ids = categoriasDe("equipamentoId", e.id);
          return { chave: `e:${e.id}`, descricao: e.descricao, categoria: nomes(ids), categoriaIds: ids, identificacao: e.identificacao };
        }),
        ...(veiculos.data ?? []).map((v) => {
          const ids = categoriasDe("veiculoId", v.id);
          return {
            chave: `v:${v.id}`,
            descricao: v.identificacao ? `${v.modelo} (${v.identificacao})` : v.modelo,
            categoria: ROTULO_TIPO_VEICULO[v.tipo],
            categoriaIds: ids,
            identificacao: v.placa,
          };
        }),
      ],
      funcionarios: funcionarios.data ?? [],
    };

    return NextResponse.json(pacote, { headers: { "Cache-Control": "no-store" } });
  } catch (erro) {
    return respostaErroCampo(erro);
  }
}
