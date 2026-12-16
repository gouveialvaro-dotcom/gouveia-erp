import { redirect } from "next/navigation";
import { supabase } from "@/lib/supabase";
import { acessoModulo } from "@/lib/pagina-auth";
import { podeEscrever } from "@/lib/permissoes";
import { gatewayConfigurado, listarGrupos } from "@/lib/uazapi";
import { formatarDataHora } from "@/lib/format";
import { Button } from "@/components/ui/button";
import { CampoTelefone } from "@/components/ui/campo-telefone";
import { cn } from "@/lib/utils";
import {
  adicionarGrupo,
  alternarGrupo,
  alternarSino,
  alternarUsuario,
  enviarTeste,
  removerGrupo,
  salvarTelefone,
} from "./actions";

// Quem recebe no WhatsApp os alertas CRÍTICOS das usinas (inversor em falha,
// fase sem tensão): usuários escolhidos, no próprio telefone, e grupos de que o
// número corporativo participa.

export default async function PaginaAlertasWhatsapp({
  searchParams,
}: {
  searchParams: Promise<{ erro?: string; teste?: string }>;
}) {
  const { perfil } = await acessoModulo("administracao");
  if (!podeEscrever(perfil, "administracao")) redirect("/monitoramento");
  const { erro, teste } = await searchParams;

  const [{ data: usuariosData }, { data: gruposData }, gruposWhatsapp, { data: enviosData }, { data: alertasData }] =
    await Promise.all([
      supabase
        .from("Usuario")
        .select("id, nome, email, telefone, recebeAlertaCritico, notificaMonitoramento")
        .eq("ativo", true)
        .order("nome"),
      supabase.from("GrupoAlertaWhatsapp").select("id, jid, nome, ativo").order("nome"),
      gatewayConfigurado() ? listarGrupos() : Promise.resolve(null),
      supabase
        .from("EnvioWhatsapp")
        .select("id, telefone, usuarioId, status, erro, criadoEm, enviadoEm, mensagem")
        .eq("papel", "alerta_usina")
        .order("criadoEm", { ascending: false })
        .limit(15),
      supabase
        .from("AlertaInversor")
        .select("id, mensagem, abertoEm, resolvidoEm, notificadoEm, inversor:InversorMonitorado(nome, modelo, usina:UsinaMonitorada(nomeIsolar, apelido))")
        .eq("gravidade", "critico")
        .order("abertoEm", { ascending: false })
        .limit(15),
    ]);

  const usuarios = usuariosData ?? [];
  const grupos = gruposData ?? [];
  const jidsCadastrados = new Set(grupos.map((g) => g.jid));
  const nomePorDestino = new Map<string, string>([
    ...usuarios.map((u) => [u.id, u.nome] as [string, string]),
    ...grupos.map((g) => [g.jid, `Grupo ${g.nome}`] as [string, string]),
  ]);
  const marcados = usuarios.filter((u) => u.recebeAlertaCritico && u.telefone).length;
  const gruposAtivos = grupos.filter((g) => g.ativo).length;
  const [enviadosTeste, falhasTeste] = (teste ?? "").split("|").map(Number);

  return (
    <div className="flex flex-col gap-6">
      <section className="rounded-xl border bg-card p-5 text-sm">
        <h2 className="text-base font-semibold">Alertas críticos no WhatsApp</h2>
        <p className="mt-1 text-muted-foreground">
          Vão para o WhatsApp os alertas <strong>críticos</strong>: inversor em falha, fase CA sem
          tensão (0 V) ou na faixa crítica do PRODIST, e entrada MPPT/string ativa em 0 A com sol. A{" "}
          <strong>Atenção</strong> (desvio do quartil histórico) vai só quando persiste, conforme as
          Configurações do módulo. Os demais (tensão precária, offline) ficam no painel. Cada alerta é
          avisado uma vez, quando abre, e de novo quando normaliza (✅), pelo número corporativo do
          pós-venda, para os usuários e grupos marcados abaixo.
        </p>
        <p className="mt-2">
          Hoje recebem: <strong>{marcados}</strong> usuário(s) e <strong>{gruposAtivos}</strong>{" "}
          grupo(s).
        </p>
        <form action={enviarTeste} className="mt-3">
          <Button type="submit" variant="outline" size="sm">
            Enviar mensagem de teste para todos os destinos
          </Button>
        </form>
        {erro && <p className="mt-2 text-destructive">{erro}</p>}
        {teste && (
          <p className={cn("mt-2", falhasTeste ? "text-destructive" : "text-emerald-700 dark:text-emerald-400")}>
            Teste: {enviadosTeste} enviada(s){falhasTeste ? `, ${falhasTeste} com falha — veja abaixo` : ""}.
          </p>
        )}
      </section>

      {/* Usuários ------------------------------------------------------------ */}
      <section className="rounded-xl border bg-card p-5">
        <h2 className="text-base font-semibold">Usuários</h2>
        <p className="mt-1 text-sm text-muted-foreground">
          WhatsApp: quem recebe no próprio celular (sem telefone não há como enviar — informe aqui
          mesmo). Sino: quem vê os alertas novos das usinas, inclusive a Atenção, no sino do sistema.
        </p>
        <div className="mt-3 overflow-x-auto">
          <table className="w-full min-w-[640px] text-sm">
            <thead>
              <tr className="border-b text-left text-xs uppercase tracking-wide text-muted-foreground">
                <th className="py-2 pr-3">Usuário</th>
                <th className="py-2 pr-3">Telefone (WhatsApp)</th>
                <th className="py-2 pr-3 text-right">WhatsApp</th>
                <th className="py-2 text-right" title="Atenção, falha e crítico no sino do sistema">Sino</th>
              </tr>
            </thead>
            <tbody>
              {usuarios.map((u) => (
                <tr key={u.id} className="border-b last:border-0">
                  <td className="py-2 pr-3">
                    <p className="font-medium">{u.nome}</p>
                    <p className="text-xs text-muted-foreground">{u.email}</p>
                  </td>
                  <td className="py-2 pr-3">
                    <form action={salvarTelefone} className="flex items-start gap-2">
                      <input type="hidden" name="usuarioId" value={u.id} />
                      <div className="w-44">
                        <CampoTelefone name="telefone" defaultValue={u.telefone} />
                      </div>
                      <Button type="submit" variant="ghost" size="sm">
                        Salvar
                      </Button>
                    </form>
                  </td>
                  <td className="py-2 pr-3 text-right">
                    <form action={alternarUsuario}>
                      <input type="hidden" name="usuarioId" value={u.id} />
                      <input type="hidden" name="receber" value={u.recebeAlertaCritico ? "nao" : "sim"} />
                      {u.recebeAlertaCritico ? (
                        <span className="inline-flex items-center gap-2">
                          <span className={cn("text-xs font-medium", u.telefone ? "text-emerald-700 dark:text-emerald-400" : "text-amber-600")}>
                            {u.telefone ? "Recebe" : "Marcado, mas sem telefone"}
                          </span>
                          <Button type="submit" variant="outline" size="sm">
                            Parar
                          </Button>
                        </span>
                      ) : (
                        <Button type="submit" size="sm" disabled={!u.telefone} title={u.telefone ? undefined : "Informe o telefone primeiro"}>
                          Receber
                        </Button>
                      )}
                    </form>
                  </td>
                  <td className="py-2 pl-3 text-right">
                    <form action={alternarSino}>
                      <input type="hidden" name="usuarioId" value={u.id} />
                      <input type="hidden" name="receber" value={u.notificaMonitoramento ? "nao" : "sim"} />
                      <Button type="submit" size="sm" variant={u.notificaMonitoramento ? "outline" : "default"}>
                        {u.notificaMonitoramento ? "Tirar" : "Receber"}
                      </Button>
                    </form>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>

      {/* Grupos -------------------------------------------------------------- */}
      <section className="rounded-xl border bg-card p-5">
        <h2 className="text-base font-semibold">Grupos de WhatsApp</h2>
        <details className="mt-2 text-sm">
          <summary className="cursor-pointer font-medium">Como receber os alertas num grupo</summary>
          <ol className="mt-2 list-decimal space-y-1 pl-5 text-muted-foreground">
            <li>No seu WhatsApp, crie um grupo (por exemplo, &quot;Alertas Usinas — Gouveia&quot;).</li>
            <li>
              Adicione ao grupo o <strong>número corporativo do pós-venda</strong> (o mesmo que
              atende os clientes) e as pessoas que devem receber os alertas.
            </li>
            <li>
              Se o grupo estiver com &quot;só administradores enviam mensagens&quot;, torne o número
              corporativo administrador do grupo.
            </li>
            <li>Volte a esta tela e recarregue: o grupo aparece na lista abaixo. Clique em Adicionar.</li>
            <li>Use &quot;Enviar mensagem de teste&quot; para confirmar que chegou.</li>
          </ol>
        </details>

        <h3 className="mt-4 text-sm font-medium">Recebendo alertas</h3>
        {grupos.length === 0 ? (
          <p className="mt-1 text-sm text-muted-foreground">Nenhum grupo cadastrado.</p>
        ) : (
          <ul className="mt-2 flex flex-col divide-y rounded-md border text-sm">
            {grupos.map((g) => (
              <li key={g.id} className="flex flex-wrap items-center gap-2 px-3 py-2">
                <span className="min-w-0 flex-1">
                  <span className="font-medium">{g.nome}</span>
                  {!g.ativo && <span className="ml-2 text-xs text-muted-foreground">(pausado)</span>}
                  {gruposWhatsapp?.ok && !gruposWhatsapp.grupos.some((x) => x.jid === g.jid) && (
                    <span className="ml-2 text-xs text-destructive">
                      o número corporativo não está mais neste grupo
                    </span>
                  )}
                </span>
                <form action={alternarGrupo}>
                  <input type="hidden" name="grupoId" value={g.id} />
                  <input type="hidden" name="ativo" value={g.ativo ? "nao" : "sim"} />
                  <Button type="submit" variant="outline" size="sm">
                    {g.ativo ? "Pausar" : "Retomar"}
                  </Button>
                </form>
                <form action={removerGrupo}>
                  <input type="hidden" name="grupoId" value={g.id} />
                  <Button type="submit" variant="destructive" size="sm">
                    Remover
                  </Button>
                </form>
              </li>
            ))}
          </ul>
        )}

        <h3 className="mt-4 text-sm font-medium">Grupos do número corporativo</h3>
        {!gruposWhatsapp ? (
          <p className="mt-1 text-sm text-muted-foreground">Integração do WhatsApp não configurada.</p>
        ) : !gruposWhatsapp.ok ? (
          <p className="mt-1 text-sm text-destructive">Não foi possível listar os grupos: {gruposWhatsapp.erro}</p>
        ) : (
          <ul className="mt-2 flex max-h-80 flex-col divide-y overflow-y-auto rounded-md border text-sm">
            {gruposWhatsapp.grupos.map((g) => (
              <li key={g.jid} className="flex items-center gap-2 px-3 py-1.5">
                <span className="min-w-0 flex-1 truncate">{g.nome}</span>
                {jidsCadastrados.has(g.jid) ? (
                  <span className="text-xs text-muted-foreground">já cadastrado</span>
                ) : (
                  <form action={adicionarGrupo}>
                    <input type="hidden" name="jid" value={g.jid} />
                    <input type="hidden" name="nome" value={g.nome} />
                    <Button type="submit" variant="outline" size="sm">
                      Adicionar
                    </Button>
                  </form>
                )}
              </li>
            ))}
          </ul>
        )}
      </section>

      {/* Histórico ------------------------------------------------------------ */}
      <section className="grid gap-4 lg:grid-cols-2">
        <div className="rounded-xl border bg-card p-5">
          <h2 className="text-base font-semibold">Últimos alertas críticos</h2>
          {!alertasData?.length ? (
            <p className="mt-2 text-sm text-muted-foreground">Nenhum alerta crítico ainda.</p>
          ) : (
            <ul className="mt-2 flex flex-col divide-y text-sm">
              {alertasData.map((a) => {
                const usina = a.inversor?.usina;
                const nomeUsina = usina ? usina.apelido?.trim() || usina.nomeIsolar : "—";
                return (
                  <li key={a.id} className="py-2">
                    <p>
                      <span className="font-medium">{nomeUsina}</span>
                      {a.inversor?.modelo ? ` · ${a.inversor.modelo}` : ""} · {a.mensagem}
                    </p>
                    <p className="text-xs text-muted-foreground">
                      Aberto {formatarDataHora(a.abertoEm)}
                      {a.resolvidoEm ? ` · resolvido ${formatarDataHora(a.resolvidoEm)}` : " · em aberto"}
                      {a.notificadoEm ? "" : " · não avisado"}
                    </p>
                  </li>
                );
              })}
            </ul>
          )}
        </div>
        <div className="rounded-xl border bg-card p-5">
          <h2 className="text-base font-semibold">Últimos envios</h2>
          {!enviosData?.length ? (
            <p className="mt-2 text-sm text-muted-foreground">Nenhuma mensagem enviada ainda.</p>
          ) : (
            <ul className="mt-2 flex flex-col divide-y text-sm">
              {enviosData.map((e) => (
                <li key={e.id} className="py-2">
                  <p className="flex items-center justify-between gap-2">
                    <span className="font-medium">
                      {nomePorDestino.get(e.usuarioId ?? e.telefone) ?? e.telefone}
                    </span>
                    <span
                      className={cn(
                        "text-xs font-medium",
                        e.status === "enviado" ? "text-emerald-700 dark:text-emerald-400" : e.status === "falha" ? "text-destructive" : "text-muted-foreground"
                      )}
                    >
                      {e.status}
                    </span>
                  </p>
                  <p className="text-xs text-muted-foreground">
                    {formatarDataHora(e.criadoEm)}
                    {e.erro ? ` · ${e.erro}` : ""}
                  </p>
                </li>
              ))}
            </ul>
          )}
          <p className="mt-2 text-xs text-muted-foreground">
            Envio com falha pode ser reenviado em Programação → Envios.
          </p>
        </div>
      </section>
    </div>
  );
}
