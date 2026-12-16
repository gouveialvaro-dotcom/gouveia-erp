"use client";

import type { PacoteCampo, ChecklistEnvio, AssinaturaEnvio, FotoEnvio } from "@/lib/seguranca-campo-tipos";
import type { RespostaChecklist } from "@/lib/seguranca";

// Banco local do app de campo (IndexedDB). Tudo o que o aparelho precisa para
// trabalhar sem internet fica aqui: o pacote de referência, as pessoas que já
// entraram neste aparelho e os checklists (rascunho, aguardando envio,
// enviados). Sem biblioteca: são três "tabelas" simples.

const NOME = "gouveia-campo";
const VERSAO = 1;

export type UsuarioLocal = {
  id: string;
  nome: string;
  email: string;
  token: string;
  /** ms desde epoch. */
  expiraEm: number;
  pinHash: string;
  pinSal: string;
  ultimoUso: number;
};

/** "rascunho" aparece para quem usa como "Preenchimento incompleto". */
export type StatusLocal = "rascunho" | "pendente" | "enviado" | "erro";

export type RespostaLocal = { resposta: RespostaChecklist | null; motivoIds: string[]; observacao: string };

export type ChecklistLocal = {
  id: string;
  autorId: string;
  modeloId: string;
  status: StatusLocal;
  /** Mensagem do servidor quando ele recusou o conteúdo. */
  erro?: string;
  numero?: number;
  situacao?: string;
  criadoEm: number;
  atualizadoEm: number;
  enviadoEm?: number;
  dataReferencia: string;
  clienteId: string | null;
  centroCustoId: string | null;
  equipamentoChave: string | null;
  equipamentoDescricao: string;
  observacoes: string;
  respostas: Record<string, RespostaLocal>;
  assinaturas: AssinaturaEnvio[];
  foto?: FotoEnvio | null;
  preenchidoEm?: string;
};

type Lojas = {
  pacote: { chave: "atual"; pacote: PacoteCampo };
  usuarios: UsuarioLocal;
  checklists: ChecklistLocal;
};

let conexao: Promise<IDBDatabase> | null = null;

function abrir() {
  conexao ??= new Promise((ok, falha) => {
    const req = indexedDB.open(NOME, VERSAO);
    req.onupgradeneeded = () => {
      const db = req.result;
      if (!db.objectStoreNames.contains("pacote")) db.createObjectStore("pacote", { keyPath: "chave" });
      if (!db.objectStoreNames.contains("usuarios")) db.createObjectStore("usuarios", { keyPath: "id" });
      if (!db.objectStoreNames.contains("checklists")) db.createObjectStore("checklists", { keyPath: "id" });
    };
    req.onsuccess = () => ok(req.result);
    req.onerror = () => falha(req.error);
  });
  return conexao;
}

function pedido<T>(req: IDBRequest<T>) {
  return new Promise<T>((ok, falha) => {
    req.onsuccess = () => ok(req.result);
    req.onerror = () => falha(req.error);
  });
}

async function loja<L extends keyof Lojas>(nome: L, modo: IDBTransactionMode) {
  return (await abrir()).transaction(nome, modo).objectStore(nome);
}

export async function listar<L extends keyof Lojas>(nome: L): Promise<Lojas[L][]> {
  return pedido((await loja(nome, "readonly")).getAll());
}

export async function ler<L extends keyof Lojas>(nome: L, chave: string): Promise<Lojas[L] | undefined> {
  return pedido((await loja(nome, "readonly")).get(chave));
}

export async function gravar<L extends keyof Lojas>(nome: L, valor: Lojas[L]) {
  await pedido((await loja(nome, "readwrite")).put(valor));
}

export async function apagar<L extends keyof Lojas>(nome: L, chave: string) {
  await pedido((await loja(nome, "readwrite")).delete(chave));
}

export async function lerPacote() {
  return (await ler("pacote", "atual"))?.pacote ?? null;
}

export async function gravarPacote(pacote: PacoteCampo) {
  await gravar("pacote", { chave: "atual", pacote });
}

/** Monta o corpo que a rota de sincronização espera. */
export function paraEnvio(c: ChecklistLocal): ChecklistEnvio {
  return {
    id: c.id,
    modeloId: c.modeloId,
    dataReferencia: c.dataReferencia,
    clienteId: c.clienteId,
    centroCustoId: c.centroCustoId,
    equipamentoChave: c.equipamentoChave,
    equipamentoDescricao: c.equipamentoDescricao,
    preenchidoEm: c.preenchidoEm ?? new Date(c.atualizadoEm).toISOString(),
    observacoes: c.observacoes,
    dispositivo: navigator.userAgent.slice(0, 300),
    respostas: Object.entries(c.respostas)
      .filter(([, r]) => r.resposta)
      .map(([itemId, r]) => ({
        itemId,
        resposta: r.resposta!,
        motivoIds: r.resposta === "nc" ? r.motivoIds : [],
        observacao: r.observacao,
      })),
    assinaturas: c.assinaturas,
    foto: c.foto?.imagem ? c.foto : null,
  };
}

// ----------------------------------------------------------------------- PIN

function hex(buf: ArrayBuffer | Uint8Array) {
  return [...new Uint8Array(buf)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

/** PBKDF2 local. O PIN só protege a troca de pessoa no aparelho; nunca sai dele. */
export async function hashPin(pin: string, salHex?: string) {
  const sal = salHex
    ? new Uint8Array(salHex.match(/../g)!.map((h) => parseInt(h, 16)))
    : crypto.getRandomValues(new Uint8Array(16));
  const chave = await crypto.subtle.importKey("raw", new TextEncoder().encode(pin), "PBKDF2", false, ["deriveBits"]);
  const bits = await crypto.subtle.deriveBits({ name: "PBKDF2", salt: sal, iterations: 150_000, hash: "SHA-256" }, chave, 256);
  return { hash: hex(bits), sal: hex(sal) };
}

export async function conferePin(usuario: UsuarioLocal, pin: string) {
  return (await hashPin(pin, usuario.pinSal)).hash === usuario.pinHash;
}

/** "YYYY-MM-DD" no fuso do aparelho. */
export function hojeLocal() {
  const d = new Date();
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}-${String(d.getDate()).padStart(2, "0")}`;
}
