import Link from "next/link";
import { notFound, redirect } from "next/navigation";
import { supabase } from "@/lib/supabase";
import { acessoModulo } from "@/lib/pagina-auth";
import { podeEscrever } from "@/lib/permissoes";
import { dataRefBrasil } from "@/lib/monitoramento";
import { somarDias } from "@/lib/pos-venda";
import { CORRENTE_MINIMA_A } from "@/lib/monitoramento-quartis";
import { formatarData } from "@/lib/format";
import { Button } from "@/components/ui/button";
import { salvarEntradasIgnoradas } from "../actions";

// Entradas MPPT/string de cada inversor da planta, com a opção "Ignorar alerta
// de entrada em desuso": entrada vazia de propósito ou ligada em paralelo no
// campo não deve acusar 0 A nem desvio de quartil.

/** Dias de leitura olhados para descobrir quantas entradas o inversor tem. */
const DIAS_INVENTARIO = 14;

type Uso = { maxCorrente: number; visto: boolean };

export default async function PaginaEntradasUsina({ params }: { params: Promise<{ id: string }> }) {
  const { perfil } = await acessoModulo("administracao");
  if (!podeEscrever(perfil, "administracao")) redirect("/monitoramento");
  const { id } = await params;

  const { data: usina } = await supabase
    .from("UsinaMonitorada")
    .select("id, nomeIsolar, apelido, psId, cliente:Cliente(razaoSocial)")
    .eq("id", id)
    .maybeSingle();
  if (!usina) notFound();

  const { data: inversoresData } = await supabase
    .from("InversorMonitorado")
    .select("id, nome, modelo, psKey, numeroSerie, ativo, entradasIgnoradas")
    .eq("usinaMonitoradaId", id)
    .order("psKey");
  const inversores = inversoresData ?? [];

  // Inventário das entradas pelas leituras recentes: posição que já veio com
  // valor é uma entrada que o modelo tem; corrente acima de 0,5 A mostra uso.
  const hoje = dataRefBrasil();
  const usoPorInversor = new Map<string, Map<string, Uso>>();
  if (inversores.length) {
    for (let inicio = 0; inicio < 20_000; inicio += 1000) {
      const { data } = await supabase
        .from("LeituraInversor")
        .select("inversorMonitoradoId, mpptTensao, mpptCorrente, stringTensao, stringCorrente")
        .in(
          "inversorMonitoradoId",
          inversores.map((i) => i.id)
        )
        .eq("dadoNovo", true)
        .gte("dataRef", somarDias(hoje, -DIAS_INVENTARIO))
        .order("id")
        .range(inicio, inicio + 999);
      if (!data?.length) break;
      for (const l of data) {
        const uso = usoPorInversor.get(l.inversorMonitoradoId) ?? new Map<string, Uso>();
        const registrar = (tipo: string, tensoes: (number | null)[] | null, correntes: (number | null)[] | null) => {
          const n = Math.max(tensoes?.length ?? 0, correntes?.length ?? 0);
          for (let i = 0; i < n; i++) {
            const t = tensoes?.[i] ?? null;
            const c = correntes?.[i] ?? null;
            if (t === null && c === null) continue;
            const chave = `${tipo}:${i + 1}`;
            const atual = uso.get(chave) ?? { maxCorrente: 0, visto: true };
            atual.maxCorrente = Math.max(atual.maxCorrente, Number(c ?? 0));
            uso.set(chave, atual);
          }
        };
        registrar("mppt", l.mpptTensao, l.mpptCorrente);
        registrar("string", l.stringTensao, l.stringCorrente);
        usoPorInversor.set(l.inversorMonitoradoId, uso);
      }
      if (data.length < 1000) break;
    }
  }

  const nome = usina.apelido?.trim() || usina.nomeIsolar;

  return (
    <div className="flex flex-col gap-6">
      <div>
        <Link href="/monitoramento/cadastro" className="text-sm text-muted-foreground hover:underline">
          ← Cadastro de usinas
        </Link>
        <h2 className="mt-1 text-lg font-semibold">Entradas MPPT e strings · {nome}</h2>
        <p className="text-sm text-muted-foreground">
          {usina.cliente?.razaoSocial ?? "Sem cliente"} · ps_id {usina.psId}
        </p>
      </div>

      <p className="max-w-3xl text-sm text-muted-foreground">
        Entre 08h e 16h, uma entrada <strong>em uso</strong> que cai para 0 A enquanto as outras do mesmo
        inversor geram vira alerta <strong>crítico</strong> (circuito aberto, fusível queimado, disjuntor
        desarmado) e vai para o WhatsApp. Marque aqui as entradas vazias de propósito ou ligadas em paralelo
        no campo: elas deixam de alertar 0 A e desvio de quartil. A lista sai das leituras dos últimos{" "}
        {DIAS_INVENTARIO} dias.
      </p>

      {inversores.length === 0 && (
        <p className="rounded-xl border bg-card px-4 py-8 text-center text-sm text-muted-foreground">
          Nenhum inversor identificado nesta planta ainda. A coleta de 15 minutos busca a lista no
          iSolarCloud.
        </p>
      )}

      {inversores.map((inv) => {
        const uso = usoPorInversor.get(inv.id) ?? new Map<string, Uso>();
        const ignoradas = new Set(inv.entradasIgnoradas ?? []);
        // Entrada marcada que não apareceu nas leituras recentes continua na lista.
        for (const e of ignoradas) if (!uso.has(e)) uso.set(e, { maxCorrente: 0, visto: false });
        const ordenadas = [...uso.entries()].sort(([a], [b]) => {
          const [ta, na] = a.split(":");
          const [tb, nb] = b.split(":");
          return ta === tb ? Number(na) - Number(nb) : ta === "mppt" ? -1 : 1;
        });

        return (
          <section key={inv.id} className="rounded-xl border bg-card p-5">
            <header className="flex flex-wrap items-baseline justify-between gap-2">
              <h3 className="font-semibold">
                {inv.nome ?? inv.psKey}
                {inv.modelo && <span className="font-normal text-muted-foreground"> · {inv.modelo}</span>}
              </h3>
              <span className="font-mono text-xs text-muted-foreground">
                {inv.numeroSerie ?? inv.psKey}
                {!inv.ativo && " · fora do inventário"}
              </span>
            </header>

            {ordenadas.length === 0 ? (
              <p className="mt-3 text-sm text-muted-foreground">
                Sem leitura de MPPT/string nos últimos {DIAS_INVENTARIO} dias.
              </p>
            ) : (
              <form action={salvarEntradasIgnoradas} className="mt-3 flex flex-col gap-3">
                <input type="hidden" name="inversorId" value={inv.id} />
                <fieldset>
                  <legend className="mb-2 text-sm font-medium">Ignorar alerta de MPPT/string em desuso</legend>
                  <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-4">
                    {ordenadas.map(([entrada, u]) => {
                      const [tipo, n] = entrada.split(":");
                      const emUso = u.maxCorrente > CORRENTE_MINIMA_A;
                      return (
                        <label
                          key={entrada}
                          className="flex items-start gap-2 rounded-md border px-3 py-2 text-sm hover:bg-muted/50"
                        >
                          <input
                            type="checkbox"
                            name="ignoradas"
                            value={entrada}
                            defaultChecked={ignoradas.has(entrada)}
                            className="mt-0.5 size-4"
                          />
                          <span>
                            <span className="font-medium">
                              {tipo === "mppt" ? "MPPT" : "String"} {n}
                            </span>
                            <span className="block text-xs text-muted-foreground">
                              {!u.visto
                                ? "sem leitura recente"
                                : emUso
                                  ? `em uso · até ${u.maxCorrente.toLocaleString("pt-BR", { maximumFractionDigits: 1 })} A`
                                  : "nunca passou de 0,5 A"}
                            </span>
                          </span>
                        </label>
                      );
                    })}
                  </div>
                </fieldset>
                <div>
                  <Button type="submit" size="sm">
                    Salvar entradas
                  </Button>
                </div>
              </form>
            )}
          </section>
        );
      })}

      <p className="text-xs text-muted-foreground">Leituras consideradas até {formatarData(hoje)}.</p>
    </div>
  );
}
