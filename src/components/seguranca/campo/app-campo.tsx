"use client";

import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { CloudOff, Cloud, Delete, FileDown, LogOut, RefreshCw, UserPlus, Users } from "lucide-react";
import { ROTULO_PERIODICIDADE, codigoChecklist } from "@/lib/seguranca";
import type { ModeloPacote, PacoteCampo } from "@/lib/seguranca-campo-tipos";
import { cn } from "@/lib/utils";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import {
  apagar,
  conferePin,
  gravar,
  hashPin,
  hojeLocal,
  lerPacote,
  listar,
  type ChecklistLocal,
  type UsuarioLocal,
} from "./armazenamento";
import { atualizarPacote, sincronizar } from "./sincronizacao";
import { FormularioChecklist } from "./formulario-checklist";

// App de campo da Segurança. Funciona sem internet depois da primeira vez:
// o service worker guarda a página e o IndexedDB guarda modelos, pessoas e
// checklists. Aparelho compartilhado: cada pessoa entra uma vez com e-mail e
// senha (online) e cria um PIN de 4 dígitos para as trocas do dia a dia.

const BLOQUEIO_MS = 10 * 60_000;
const INTERVALO_SYNC_MS = 60_000;

type Tela =
  | { nome: "carregando" }
  | { nome: "pessoas" }
  | { nome: "pin"; usuario: UsuarioLocal }
  | { nome: "entrar"; email?: string }
  | { nome: "criarPin"; usuario: Omit<UsuarioLocal, "pinHash" | "pinSal"> }
  | { nome: "inicio" }
  | { nome: "formulario"; checklist: ChecklistLocal }
  | { nome: "concluido"; checklist: ChecklistLocal };

export function AppCampo() {
  const [tela, setTela] = useState<Tela>({ nome: "carregando" });
  const [usuarios, setUsuarios] = useState<UsuarioLocal[]>([]);
  const [atual, setAtual] = useState<UsuarioLocal | null>(null);
  const [pacote, setPacote] = useState<PacoteCampo | null>(null);
  const [checklists, setChecklists] = useState<ChecklistLocal[]>([]);
  const [online, setOnline] = useState(true);
  const [sincronizando, setSincronizando] = useState(false);
  const [aviso, setAviso] = useState<string | null>(null);
  // Relógio da última leitura local, para marcar acesso vencido sem chamar
  // Date.now() durante a renderização.
  const [agora, setAgora] = useState(0);
  const ultimaAtividade = useRef(0);

  const recarregar = useCallback(async () => {
    const [u, c, p] = await Promise.all([listar("usuarios"), listar("checklists"), lerPacote()]);
    setUsuarios(u.sort((a, b) => b.ultimoUso - a.ultimoUso));
    setChecklists(c.sort((a, b) => b.atualizadoEm - a.atualizadoEm));
    setPacote(p);
    setAgora(Date.now());
    return { usuarios: u, pacote: p };
  }, []);

  const rodarSync = useCallback(
    async (quem?: UsuarioLocal | null) => {
      if (!navigator.onLine) return;
      setSincronizando(true);
      try {
        const r = await sincronizar();
        const novoPacote = await atualizarPacote(quem ?? undefined);
        if (novoPacote) setPacote(novoPacote);
        if (r.recusados > 0) setAviso(`${r.recusados} checklist(s) recusado(s) pelo sistema. Abra para corrigir.`);
        else if (r.semAcesso.length > 0)
          setAviso(`Acesso vencido de ${r.semAcesso.join(", ")}. Entre de novo para enviar os checklists.`);
        await recarregar();
      } finally {
        setSincronizando(false);
      }
    },
    [recarregar]
  );

  // Início: service worker (só em produção), dados locais e primeira sincronização.
  useEffect(() => {
    if ("serviceWorker" in navigator && process.env.NODE_ENV === "production") {
      navigator.serviceWorker
        .register("/sw-campo.js", { scope: "/campo" })
        .then(async () => {
          // Guarda os arquivos que a página já carregou, para abrir sem rede.
          const pronto = await navigator.serviceWorker.ready;
          // O gerador de PDF só carrega quando usado; com internet, carrega já
          // para entrar no cache e o PDF sair também sem rede.
          if (navigator.onLine) await import("./pdf-checklist").catch(() => null);
          const urls = performance
            .getEntriesByType("resource")
            .map((e) => e.name)
            .filter((u) => u.startsWith(location.origin) && u.includes("/_next/static/"));
          pronto.active?.postMessage({ tipo: "precache", urls: [...urls, location.href] });
        })
        .catch(() => {});
    }
    ultimaAtividade.current = Date.now();
    const inicio = setTimeout(() =>
      recarregar().then(() => {
        setOnline(navigator.onLine);
        setTela({ nome: "pessoas" });
        rodarSync();
      })
    );
    return () => clearTimeout(inicio);
  }, [recarregar, rodarSync]);

  // Sincroniza ao voltar a rede, a cada minuto e quando o app volta à frente.
  useEffect(() => {
    const aoMudarRede = () => {
      setOnline(navigator.onLine);
      if (navigator.onLine) rodarSync(atual);
    };
    const aoVoltar = () => {
      if (document.visibilityState === "visible") rodarSync(atual);
    };
    window.addEventListener("online", aoMudarRede);
    window.addEventListener("offline", aoMudarRede);
    document.addEventListener("visibilitychange", aoVoltar);
    const timer = setInterval(() => rodarSync(atual), INTERVALO_SYNC_MS);
    return () => {
      window.removeEventListener("online", aoMudarRede);
      window.removeEventListener("offline", aoMudarRede);
      document.removeEventListener("visibilitychange", aoVoltar);
      clearInterval(timer);
    };
  }, [atual, rodarSync]);

  // Aparelho parado por 10 minutos volta para a escolha de pessoa.
  useEffect(() => {
    const marcar = () => {
      ultimaAtividade.current = Date.now();
    };
    const eventos = ["pointerdown", "keydown", "scroll"] as const;
    eventos.forEach((e) => window.addEventListener(e, marcar, { passive: true }));
    const timer = setInterval(() => {
      if (atual && Date.now() - ultimaAtividade.current > BLOQUEIO_MS) {
        setAtual(null);
        setTela({ nome: "pessoas" });
      }
    }, 30_000);
    return () => {
      eventos.forEach((e) => window.removeEventListener(e, marcar));
      clearInterval(timer);
    };
  }, [atual]);

  async function entrarComo(u: UsuarioLocal) {
    const atualizado = { ...u, ultimoUso: Date.now() };
    await gravar("usuarios", atualizado);
    setAtual(atualizado);
    setAviso(null);
    await recarregar();
    setTela({ nome: "inicio" });
    if (!pacote) rodarSync(atualizado);
  }

  function sairDaPessoa() {
    setAtual(null);
    setTela({ nome: "pessoas" });
  }

  const [gerandoPdf, setGerandoPdf] = useState<string | null>(null);
  async function baixarPdf(c: ChecklistLocal) {
    const modelo = pacote?.modelos.find((m) => m.id === c.modeloId);
    if (!modelo) {
      alert("O modelo deste checklist não está mais neste aparelho. Baixe o PDF pelo sistema.");
      return;
    }
    setGerandoPdf(c.id);
    try {
      const { gerarPdfChecklist, entregarPdf } = await import("./pdf-checklist");
      const autor = usuarios.find((u) => u.id === c.autorId)?.nome ?? atual?.nome ?? "—";
      await entregarPdf(await gerarPdfChecklist(c, modelo, pacote, autor));
    } catch {
      alert("Não foi possível gerar o PDF neste aparelho. Abra o app com internet uma vez e tente de novo.");
    } finally {
      setGerandoPdf(null);
    }
  }

  function novoChecklist(modelo: ModeloPacote) {
    if (!atual) return;
    const agora = Date.now();
    const c: ChecklistLocal = {
      id: crypto.randomUUID(),
      autorId: atual.id,
      modeloId: modelo.id,
      status: "rascunho",
      criadoEm: agora,
      atualizadoEm: agora,
      dataReferencia: hojeLocal(),
      clienteId: null,
      centroCustoId: null,
      equipamentoChave: null,
      equipamentoDescricao: "",
      observacoes: "",
      respostas: {},
      assinaturas: [],
    };
    setTela({ nome: "formulario", checklist: c });
  }

  const conteudo = (() => {
    switch (tela.nome) {
      case "carregando":
        return <p className="py-20 text-center text-muted-foreground">Carregando…</p>;
      case "pessoas":
        return (
          <TelaPessoas
            usuarios={usuarios}
            checklists={checklists}
            online={online}
            agora={agora}
            aoEscolher={(u) =>
              u.expiraEm < Date.now() ? setTela({ nome: "entrar", email: u.email }) : setTela({ nome: "pin", usuario: u })
            }
            aoAdicionar={() => setTela({ nome: "entrar" })}
          />
        );
      case "pin":
        return (
          <TelaPin
            usuario={tela.usuario}
            aoVoltar={() => setTela({ nome: "pessoas" })}
            aoConfirmar={() => entrarComo(tela.usuario)}
            aoEsquecer={() => setTela({ nome: "entrar", email: tela.usuario.email })}
          />
        );
      case "entrar":
        return (
          <TelaEntrar
            email={tela.email}
            online={online}
            aoVoltar={() => setTela({ nome: "pessoas" })}
            aoEntrar={async (dados) => {
              const existente = usuarios.find((u) => u.id === dados.id);
              // Quem já tinha PIN neste aparelho e só renovou o acesso mantém o PIN.
              if (existente && tela.email) {
                const renovado = { ...existente, ...dados };
                await gravar("usuarios", renovado);
                await entrarComo(renovado);
                rodarSync(renovado);
              } else {
                setTela({ nome: "criarPin", usuario: dados });
              }
            }}
          />
        );
      case "criarPin":
        return (
          <TelaCriarPin
            nome={tela.usuario.nome}
            aoVoltar={() => setTela({ nome: "pessoas" })}
            aoCriar={async (pin) => {
              const { hash, sal } = await hashPin(pin);
              const u: UsuarioLocal = { ...tela.usuario, pinHash: hash, pinSal: sal };
              await gravar("usuarios", u);
              await entrarComo(u);
              rodarSync(u);
            }}
          />
        );
      case "inicio":
        return atual ? (
          <TelaInicio
            usuario={atual}
            pacote={pacote}
            checklists={checklists.filter((c) => c.autorId === atual.id)}
            online={online}
            sincronizando={sincronizando}
            aviso={aviso}
            aoNovo={novoChecklist}
            aoAbrir={(c) => setTela({ nome: "formulario", checklist: c })}
            aoPdf={baixarPdf}
            gerandoPdf={gerandoPdf}
            aoDescartar={async (c) => {
              await apagar("checklists", c.id);
              await recarregar();
            }}
            aoSincronizar={() => rodarSync(atual)}
            aoTrocar={sairDaPessoa}
            aoRemoverDoAparelho={async () => {
              await apagar("usuarios", atual.id);
              sairDaPessoa();
              await recarregar();
            }}
          />
        ) : null;
      case "formulario": {
        const modelo = pacote?.modelos.find((m) => m.id === tela.checklist.modeloId);
        if (!atual || !pacote || !modelo) {
          return (
            <div className="py-20 text-center">
              <p className="text-muted-foreground">Este modelo não está mais disponível neste aparelho.</p>
              <Button className="mt-4" onClick={() => setTela({ nome: "inicio" })}>
                Voltar
              </Button>
            </div>
          );
        }
        return (
          <FormularioChecklist
            key={tela.checklist.id}
            inicial={tela.checklist}
            modelo={modelo}
            pacote={pacote}
            usuario={atual}
            aoSair={async () => {
              await recarregar();
              setTela({ nome: "inicio" });
            }}
            aoConcluir={async (c) => {
              await recarregar();
              setTela({ nome: "concluido", checklist: c });
              rodarSync(atual);
            }}
          />
        );
      }
      case "concluido": {
        const c = checklists.find((x) => x.id === tela.checklist.id) ?? tela.checklist;
        const temNc = Object.values(c.respostas).some((r) => r.resposta === "nc");
        return (
          <div className="flex flex-col items-center gap-4 py-16 text-center">
            <div className="text-5xl">✓</div>
            <h2 className="text-xl font-semibold">Checklist concluído</h2>
            <p className="max-w-sm text-muted-foreground">
              {c.status === "enviado"
                ? `Enviado ao sistema como ${codigoChecklist(c.numero ?? 0)}.`
                : online
                  ? "Enviando ao sistema…"
                  : "Guardado no aparelho. Será enviado sozinho quando houver internet."}
            </p>
            {temNc && (
              <p className="max-w-sm rounded-lg border border-red-300 bg-red-50 p-3 text-sm text-red-900">
                Há item não conforme. Não utilize o equipamento até a liberação.
              </p>
            )}
            <Button variant="outline" className="h-12" disabled={gerandoPdf === c.id} onClick={() => baixarPdf(c)}>
              <FileDown className="h-5 w-5" /> {gerandoPdf === c.id ? "Gerando PDF…" : "Baixar PDF"}
            </Button>
            <div className="flex gap-2">
              <Button variant="outline" className="h-12" onClick={sairDaPessoa}>
                Trocar pessoa
              </Button>
              <Button className="h-12" onClick={() => setTela({ nome: "inicio" })}>
                Fazer outro checklist
              </Button>
            </div>
          </div>
        );
      }
    }
  })();

  return (
    <div className="mx-auto flex min-h-dvh w-full max-w-2xl flex-col px-4">
      {tela.nome !== "formulario" && (
        <div className="flex items-center justify-between py-3 text-xs text-muted-foreground">
          <span className="font-semibold text-foreground">Gouveia · Checklists</span>
          <span className={cn("flex items-center gap-1", !online && "text-amber-600")}>
            {online ? <Cloud className="h-3.5 w-3.5" /> : <CloudOff className="h-3.5 w-3.5" />}
            {online ? (sincronizando ? "Sincronizando…" : "Online") : "Sem internet"}
          </span>
        </div>
      )}
      {conteudo}
    </div>
  );
}

// -------------------------------------------------------------------- telas

function TelaPessoas({
  usuarios,
  checklists,
  online,
  agora,
  aoEscolher,
  aoAdicionar,
}: {
  usuarios: UsuarioLocal[];
  checklists: ChecklistLocal[];
  online: boolean;
  agora: number;
  aoEscolher: (u: UsuarioLocal) => void;
  aoAdicionar: () => void;
}) {
  const pendentes = checklists.filter((c) => c.status === "pendente").length;
  return (
    <div className="flex flex-col gap-4 py-4">
      <div className="flex items-center gap-2">
        <Users className="h-5 w-5" />
        <h1 className="text-xl font-semibold">Quem vai preencher?</h1>
      </div>
      {pendentes > 0 && (
        <p className="rounded-lg bg-amber-50 p-3 text-sm text-amber-900">
          {pendentes} checklist(s) aguardando internet para enviar.
        </p>
      )}
      <div className="grid grid-cols-2 gap-3">
        {usuarios.map((u) => (
          <button
            key={u.id}
            type="button"
            onClick={() => aoEscolher(u)}
            className="flex min-h-24 flex-col items-center justify-center gap-1 rounded-xl border bg-card p-3 text-center active:bg-muted"
          >
            <span className="flex h-10 w-10 items-center justify-center rounded-full bg-primary text-sm font-semibold text-primary-foreground">
              {u.nome
                .split(" ")
                .filter(Boolean)
                .slice(0, 2)
                .map((p) => p[0]?.toUpperCase())
                .join("")}
            </span>
            <span className="text-sm font-medium leading-tight">{u.nome}</span>
            {u.expiraEm < agora && <span className="text-xs text-destructive">Entrar de novo</span>}
          </button>
        ))}
        <button
          type="button"
          onClick={aoAdicionar}
          className="flex min-h-24 flex-col items-center justify-center gap-1 rounded-xl border-2 border-dashed p-3 text-sm text-muted-foreground active:bg-muted"
        >
          <UserPlus className="h-6 w-6" />
          Adicionar pessoa
          {!online && <span className="text-xs">(precisa de internet)</span>}
        </button>
      </div>
    </div>
  );
}

function TecladoPin({ valor, aoMudar }: { valor: string; aoMudar: (v: string) => void }) {
  return (
    <div className="flex flex-col items-center gap-4">
      <div className="flex gap-3" aria-label={`${valor.length} de 4 dígitos`}>
        {[0, 1, 2, 3].map((i) => (
          <span key={i} className={cn("h-4 w-4 rounded-full border-2 border-primary", i < valor.length && "bg-primary")} />
        ))}
      </div>
      <div className="grid grid-cols-3 gap-3">
        {["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "⌫"].map((t, i) =>
          t === "" ? (
            <span key={i} />
          ) : (
            <button
              key={i}
              type="button"
              aria-label={t === "⌫" ? "Apagar" : t}
              onClick={() => aoMudar(t === "⌫" ? valor.slice(0, -1) : (valor + t).slice(0, 4))}
              className="flex h-16 w-16 items-center justify-center rounded-full border bg-card text-2xl font-medium active:bg-muted"
            >
              {t === "⌫" ? <Delete className="h-6 w-6" /> : t}
            </button>
          )
        )}
      </div>
    </div>
  );
}

function TelaPin({
  usuario,
  aoVoltar,
  aoConfirmar,
  aoEsquecer,
}: {
  usuario: UsuarioLocal;
  aoVoltar: () => void;
  aoConfirmar: () => void;
  aoEsquecer: () => void;
}) {
  const [pin, setPin] = useState("");
  const [erro, setErro] = useState(false);
  const [tentativas, setTentativas] = useState(0);

  async function digitar(v: string) {
    setErro(false);
    setPin(v);
    if (v.length !== 4) return;
    if (await conferePin(usuario, v)) aoConfirmar();
    else {
      setErro(true);
      setTentativas((t) => t + 1);
      setPin("");
    }
  }

  return (
    <div className="flex flex-col items-center gap-6 py-8">
      <div className="text-center">
        <p className="text-sm text-muted-foreground">Olá,</p>
        <h1 className="text-xl font-semibold">{usuario.nome}</h1>
        <p className={cn("mt-2 text-sm", erro ? "text-destructive" : "text-muted-foreground")}>
          {erro ? "PIN incorreto. Tente de novo." : "Digite seu PIN de 4 dígitos"}
        </p>
      </div>
      <TecladoPin valor={pin} aoMudar={digitar} />
      <div className="flex gap-4 text-sm">
        <button type="button" className="text-muted-foreground underline" onClick={aoVoltar}>
          Não sou eu
        </button>
        {tentativas >= 2 && (
          <button type="button" className="text-primary underline" onClick={aoEsquecer}>
            Esqueci o PIN
          </button>
        )}
      </div>
    </div>
  );
}

function TelaEntrar({
  email: emailInicial,
  online,
  aoVoltar,
  aoEntrar,
}: {
  email?: string;
  online: boolean;
  aoVoltar: () => void;
  aoEntrar: (u: Omit<UsuarioLocal, "pinHash" | "pinSal">) => void;
}) {
  const [email, setEmail] = useState(emailInicial ?? "");
  const [senha, setSenha] = useState("");
  const [erro, setErro] = useState<string | null>(null);
  const [enviando, setEnviando] = useState(false);

  async function enviar(e: React.FormEvent) {
    e.preventDefault();
    setErro(null);
    setEnviando(true);
    try {
      const r = await fetch("/api/seguranca/campo/entrar", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email, senha }),
      });
      const corpo = await r.json().catch(() => ({}));
      if (!r.ok) {
        setErro(corpo.erro ?? "Não foi possível entrar.");
        return;
      }
      aoEntrar({
        id: corpo.usuario.id,
        nome: corpo.usuario.nome,
        email: corpo.usuario.email,
        token: corpo.token,
        expiraEm: corpo.expiraEm,
        ultimoUso: Date.now(),
      });
    } catch {
      setErro("Sem conexão com o sistema. Tente quando houver internet.");
    } finally {
      setEnviando(false);
    }
  }

  return (
    <form onSubmit={enviar} className="flex flex-col gap-4 py-6">
      <div>
        <h1 className="text-xl font-semibold">{emailInicial ? "Entrar de novo" : "Adicionar pessoa"}</h1>
        <p className="text-sm text-muted-foreground">
          Use o mesmo e-mail e senha do sistema. Só é preciso internet agora; depois, a troca de pessoa é pelo PIN.
        </p>
      </div>
      {!online && (
        <p className="rounded-lg bg-amber-50 p-3 text-sm text-amber-900">
          Sem internet no momento. Conecte o aparelho para adicionar alguém.
        </p>
      )}
      <Input
        type="email"
        autoComplete="username"
        value={email}
        onChange={(e) => setEmail(e.target.value)}
        placeholder="E-mail"
        className="h-12"
        required
      />
      <Input
        type="password"
        autoComplete="current-password"
        value={senha}
        onChange={(e) => setSenha(e.target.value)}
        placeholder="Senha"
        className="h-12"
        required
      />
      {erro && <p className="text-sm text-destructive">{erro}</p>}
      <div className="flex gap-2">
        <Button type="button" variant="outline" className="h-12 flex-1" onClick={aoVoltar}>
          Voltar
        </Button>
        <Button type="submit" className="h-12 flex-[2]" disabled={enviando || !online}>
          {enviando ? "Entrando…" : "Entrar"}
        </Button>
      </div>
    </form>
  );
}

function TelaCriarPin({ nome, aoVoltar, aoCriar }: { nome: string; aoVoltar: () => void; aoCriar: (pin: string) => void }) {
  const [primeiro, setPrimeiro] = useState<string | null>(null);
  const [pin, setPin] = useState("");
  const [erro, setErro] = useState<string | null>(null);

  function digitar(v: string) {
    setErro(null);
    setPin(v);
    if (v.length !== 4) return;
    // Respiro curto para a quarta bolinha aparecer antes de limpar.
    setTimeout(() => {
      if (primeiro === null) {
        setPrimeiro(v);
        setPin("");
      } else if (primeiro === v) {
        aoCriar(v);
      } else {
        setErro("Os PINs não conferem. Comece de novo.");
        setPrimeiro(null);
        setPin("");
      }
    }, 150);
  }

  return (
    <div className="flex flex-col items-center gap-6 py-8">
      <div className="text-center">
        <h1 className="text-xl font-semibold">{nome}</h1>
        <p className="mt-2 text-sm text-muted-foreground">
          {primeiro === null ? "Crie um PIN de 4 dígitos para trocar de pessoa neste aparelho" : "Digite o PIN de novo"}
        </p>
        {erro && <p className="mt-1 text-sm text-destructive">{erro}</p>}
      </div>
      <TecladoPin valor={pin} aoMudar={digitar} />
      <button type="button" className="text-sm text-muted-foreground underline" onClick={aoVoltar}>
        Cancelar
      </button>
    </div>
  );
}

const ROTULO_STATUS: Record<ChecklistLocal["status"], string> = {
  rascunho: "Preenchimento incompleto",
  pendente: "Aguardando envio",
  enviado: "Enviado",
  erro: "Recusado — corrigir",
};

function TelaInicio({
  usuario,
  pacote,
  checklists,
  online,
  sincronizando,
  aviso,
  aoNovo,
  aoAbrir,
  aoPdf,
  gerandoPdf,
  aoDescartar,
  aoSincronizar,
  aoTrocar,
  aoRemoverDoAparelho,
}: {
  usuario: UsuarioLocal;
  pacote: PacoteCampo | null;
  checklists: ChecklistLocal[];
  online: boolean;
  sincronizando: boolean;
  aviso: string | null;
  aoNovo: (m: ModeloPacote) => void;
  aoAbrir: (c: ChecklistLocal) => void;
  aoPdf: (c: ChecklistLocal) => void;
  gerandoPdf: string | null;
  aoDescartar: (c: ChecklistLocal) => void;
  aoSincronizar: () => void;
  aoTrocar: () => void;
  aoRemoverDoAparelho: () => void;
}) {
  const [busca, setBusca] = useState("");
  const modelos = useMemo(() => {
    const termo = busca.trim().toLowerCase();
    const lista = (pacote?.modelos ?? []).filter(
      (m) => !termo || `${m.titulo} ${m.codigo} ${m.categoria}`.toLowerCase().includes(termo)
    );
    const grupos = new Map<string, ModeloPacote[]>();
    for (const m of lista) grupos.set(m.categoria, [...(grupos.get(m.categoria) ?? []), m]);
    return [...grupos].sort(([a], [b]) => a.localeCompare(b));
  }, [busca, pacote]);
  const titulo = (id: string) => pacote?.modelos.find((m) => m.id === id)?.titulo ?? "Modelo";
  const totalItens = (id: string) => pacote?.modelos.find((m) => m.id === id)?.itens.length ?? 0;

  const abertos = checklists.filter((c) => c.status === "rascunho" || c.status === "erro");
  const recentes = checklists.filter((c) => c.status === "pendente" || c.status === "enviado").slice(0, 15);

  return (
    <div className="flex flex-col gap-5 pb-10">
      <div className="flex items-center justify-between gap-2">
        <div>
          <p className="text-xs text-muted-foreground">Preenchendo como</p>
          <h1 className="text-lg font-semibold leading-tight">{usuario.nome}</h1>
        </div>
        <Button variant="outline" onClick={aoTrocar}>
          <Users className="h-4 w-4" /> Trocar pessoa
        </Button>
      </div>

      {aviso && <p className="rounded-lg bg-amber-50 p-3 text-sm text-amber-900">{aviso}</p>}

      {!pacote ? (
        <div className="rounded-lg border p-4 text-sm">
          <p>Os modelos de checklist ainda não foram baixados neste aparelho.</p>
          <Button className="mt-3" onClick={aoSincronizar} disabled={!online || sincronizando}>
            <RefreshCw className="h-4 w-4" /> {online ? "Baixar agora" : "Conecte à internet"}
          </Button>
        </div>
      ) : (
        <>
          {abertos.length > 0 && (
            <section className="flex flex-col gap-2">
              <h2 className="text-sm font-semibold">Preenchimento incompleto</h2>
              <p className="-mt-1 text-xs text-muted-foreground">Toque para continuar de onde parou.</p>
              {abertos.map((c) => (
                <div key={c.id} className="flex items-center gap-2 rounded-lg border bg-card p-3">
                  <button type="button" className="flex-1 text-left" onClick={() => aoAbrir(c)}>
                    <div className="font-medium">{titulo(c.modeloId)}</div>
                    <div className={cn("text-xs", c.status === "erro" ? "text-destructive" : "text-muted-foreground")}>
                      {ROTULO_STATUS[c.status]} · {c.equipamentoDescricao || "sem equipamento"} ·{" "}
                      {Object.values(c.respostas).filter((r) => r.resposta).length} de {totalItens(c.modeloId)} itens
                    </div>
                  </button>
                  <Button
                    variant="ghost"
                    size="sm"
                    onClick={() => {
                      if (confirm("Descartar este checklist incompleto? O que foi marcado será perdido.")) aoDescartar(c);
                    }}
                  >
                    Descartar
                  </Button>
                </div>
              ))}
            </section>
          )}

          <section className="flex flex-col gap-2">
            <h2 className="text-sm font-semibold">Novo checklist</h2>
            <Input value={busca} onChange={(e) => setBusca(e.target.value)} placeholder="Buscar modelo" className="h-11" />
            {modelos.map(([categoria, lista]) => (
              <div key={categoria} className="flex flex-col gap-2">
                <h3 className="mt-1 text-xs font-semibold uppercase tracking-wide text-muted-foreground">{categoria}</h3>
                {lista.map((m) => (
                  <button
                    key={m.id}
                    type="button"
                    onClick={() => aoNovo(m)}
                    className="flex items-center justify-between gap-2 rounded-lg border bg-card p-3 text-left active:bg-muted"
                  >
                    <span className="font-medium">{m.titulo}</span>
                    <span className="shrink-0 text-xs text-muted-foreground">
                      {ROTULO_PERIODICIDADE[m.periodicidade]} · {m.itens.length} itens
                    </span>
                  </button>
                ))}
              </div>
            ))}
            {modelos.length === 0 && <p className="text-sm text-muted-foreground">Nenhum modelo encontrado.</p>}
          </section>

          {recentes.length > 0 && (
            <section className="flex flex-col gap-2">
              <div className="flex items-center justify-between">
                <h2 className="text-sm font-semibold">Meus checklists recentes</h2>
                <Button variant="ghost" size="sm" onClick={aoSincronizar} disabled={!online || sincronizando}>
                  <RefreshCw className={cn("h-4 w-4", sincronizando && "animate-spin")} /> Enviar agora
                </Button>
              </div>
              <ul className="divide-y rounded-lg border bg-card">
                {recentes.map((c) => (
                  <li key={c.id} className="flex items-center justify-between gap-2 p-3 text-sm">
                    <div>
                      <div className="font-medium">{titulo(c.modeloId)}</div>
                      <div className="text-xs text-muted-foreground">
                        {c.dataReferencia.split("-").reverse().join("/")} · {c.equipamentoDescricao || "—"}
                      </div>
                    </div>
                    <div className="flex shrink-0 items-center gap-1">
                      <span className={cn("text-xs", c.status === "pendente" ? "text-amber-700" : "text-emerald-700")}>
                        {c.status === "enviado" && c.numero ? codigoChecklist(c.numero) : ROTULO_STATUS[c.status]}
                      </span>
                      <Button
                        variant="ghost"
                        size="sm"
                        aria-label="Baixar PDF"
                        disabled={gerandoPdf === c.id}
                        onClick={() => aoPdf(c)}
                      >
                        <FileDown className={cn("h-4 w-4", gerandoPdf === c.id && "animate-pulse")} /> PDF
                      </Button>
                    </div>
                  </li>
                ))}
              </ul>
            </section>
          )}
        </>
      )}

      <button
        type="button"
        className="mt-6 flex items-center gap-1 self-center text-xs text-muted-foreground underline"
        onClick={() => {
          const pendentes = checklists.filter((c) => c.status === "pendente").length;
          if (pendentes > 0) {
            alert("Há checklists seus aguardando envio. Conecte o aparelho e envie antes de sair dele.");
            return;
          }
          if (confirm("Remover você deste aparelho? Para voltar será preciso e-mail e senha.")) aoRemoverDoAparelho();
        }}
      >
        <LogOut className="h-3 w-3" /> Remover-me deste aparelho
      </button>
    </div>
  );
}
