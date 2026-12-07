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

    const [modelos, clientes, centros, equipamentos, veiculos, funcionarios] = await Promise.all([
      supabase
        .from("ModeloChecklist")
        .select(
          "id, codigo, titulo, categoria, revisao, periodicidade, exigeEquipamento, assinaturas, instrucoes, itens:ModeloChecklistItem(id, ordem, secao, texto, ativo, motivos:MotivoNaoConformidade(id, ordem, texto, ativo))"
        )
        .eq("ativo", true)
        .eq("tipo", "checklist")
        .order("titulo"),
      supabase.from("Cliente").select("id, razaoSocial").order("razaoSocial"),
      supabase.from("CentroCusto").select("id, nome, codigo").eq("ativo", true).order("nome"),
      supabase
        .from("EquipamentoSeguranca")
        .select("id, descricao, categoria, identificacao")
        .eq("ativo", true)
        .order("descricao"),
      supabase.from("Veiculo").select("id, placa, modelo, tipo, identificacao").eq("ativo", true).order("modelo"),
      supabase.from("Funcionario").select("id, nome, cargo").eq("ativo", true).order("nome"),
    ]);
    const erro = [modelos, clientes, centros, equipamentos, veiculos, funcionarios].find((r) => r.error)?.error;
    if (erro) throw new Error(erro.message);

    const pacote: PacoteCampo = {
      geradoEm: new Date().toISOString(),
      modelos: (modelos.data ?? []).map((m) => ({
        id: m.id,
        codigo: m.codigo,
        titulo: m.titulo,
        categoria: m.categoria,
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
        ...(equipamentos.data ?? []).map((e) => ({
          chave: `e:${e.id}`,
          descricao: e.descricao,
          categoria: e.categoria,
          identificacao: e.identificacao,
        })),
        ...(veiculos.data ?? []).map((v) => ({
          chave: `v:${v.id}`,
          descricao: v.identificacao ? `${v.modelo} (${v.identificacao})` : v.modelo,
          categoria: ROTULO_TIPO_VEICULO[v.tipo],
          identificacao: v.placa,
        })),
      ],
      funcionarios: funcionarios.data ?? [],
    };

    return NextResponse.json(pacote, { headers: { "Cache-Control": "no-store" } });
  } catch (erro) {
    return respostaErroCampo(erro);
  }
}
