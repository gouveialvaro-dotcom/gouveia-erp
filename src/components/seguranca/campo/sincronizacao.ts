"use client";

import type { PacoteCampo } from "@/lib/seguranca-campo-tipos";
import { gravar, gravarPacote, listar, paraEnvio, type UsuarioLocal } from "./armazenamento";

// Envio dos checklists concluídos e atualização do pacote. Cada checklist vai
// com o token de quem o preencheu: num aparelho compartilhado, a autoria é de
// quem assinou, não de quem estiver com o app aberto na hora em que a rede
// voltar. O servidor é idempotente pelo id, então reenviar é seguro.

export type ResultadoSync = { enviados: number; falhas: number; recusados: number; semAcesso: string[] };

let emAndamento: Promise<ResultadoSync> | null = null;

export function sincronizar(): Promise<ResultadoSync> {
  emAndamento ??= executar().finally(() => {
    emAndamento = null;
  });
  return emAndamento;
}

async function executar(): Promise<ResultadoSync> {
  const resultado: ResultadoSync = { enviados: 0, falhas: 0, recusados: 0, semAcesso: [] };
  if (!navigator.onLine) return resultado;

  const usuarios = new Map((await listar("usuarios")).map((u) => [u.id, u]));
  const fila = (await listar("checklists"))
    .filter((c) => c.status === "pendente")
    .sort((a, b) => a.atualizadoEm - b.atualizadoEm);

  for (const c of fila) {
    const autor = usuarios.get(c.autorId);
    if (!autor || autor.expiraEm < Date.now()) {
      if (autor && !resultado.semAcesso.includes(autor.nome)) resultado.semAcesso.push(autor.nome);
      continue;
    }
    try {
      const resposta = await fetch("/api/seguranca/campo/sincronizar", {
        method: "POST",
        headers: { "Content-Type": "application/json", Authorization: `Bearer ${autor.token}` },
        body: JSON.stringify(paraEnvio(c)),
      });
      const corpo = await resposta.json().catch(() => ({}));
      if (resposta.ok) {
        await gravar("checklists", {
          ...c,
          status: "enviado",
          erro: undefined,
          numero: corpo.numero,
          situacao: corpo.situacao,
          enviadoEm: Date.now(),
          // Assinaturas e foto ficam no aparelho por um tempo para o PDF sair
          // completo mesmo sem internet (ver limparAntigos).
        });
        resultado.enviados += 1;
      } else if (resposta.status === 401) {
        if (!resultado.semAcesso.includes(autor.nome)) resultado.semAcesso.push(autor.nome);
        await gravar("usuarios", { ...autor, expiraEm: 0 });
      } else if (resposta.status === 422 && corpo.definitivo) {
        await gravar("checklists", { ...c, status: "erro", erro: corpo.erro ?? "Recusado pelo servidor." });
        resultado.recusados += 1;
      } else {
        resultado.falhas += 1;
      }
    } catch {
      resultado.falhas += 1;
      break; // caiu a rede no meio: tenta tudo de novo depois
    }
  }
  await limparAntigos();
  return resultado;
}

const GUARDAR_IMAGENS_MS = 30 * 24 * 60 * 60 * 1000;

/** Enviado há mais de 30 dias: tira as imagens (o PDF completo continua no ERP). */
async function limparAntigos() {
  const limite = Date.now() - GUARDAR_IMAGENS_MS;
  for (const c of await listar("checklists")) {
    if (c.status !== "enviado" || (c.enviadoEm ?? 0) > limite) continue;
    if (!c.foto && c.assinaturas.every((a) => !a.imagem)) continue;
    await gravar("checklists", { ...c, foto: null, assinaturas: c.assinaturas.map((a) => ({ ...a, imagem: "" })) });
  }
}

/** Baixa o pacote com o token de qualquer pessoa válida do aparelho. */
export async function atualizarPacote(preferido?: UsuarioLocal): Promise<PacoteCampo | null> {
  if (!navigator.onLine) return null;
  const candidatos = [preferido, ...(await listar("usuarios"))].filter(
    (u): u is UsuarioLocal => !!u && u.expiraEm > Date.now()
  );
  for (const u of candidatos) {
    try {
      const resposta = await fetch("/api/seguranca/campo/pacote", {
        headers: { Authorization: `Bearer ${u.token}` },
        cache: "no-store",
      });
      if (resposta.status === 401) continue;
      if (!resposta.ok) return null;
      const pacote = (await resposta.json()) as PacoteCampo;
      await gravarPacote(pacote);
      return pacote;
    } catch {
      return null;
    }
  }
  return null;
}
