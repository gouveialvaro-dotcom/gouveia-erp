import Link from "next/link";
import { acessoModulo } from "@/lib/pagina-auth";
import { podeEscrever } from "@/lib/permissoes";
import {
  carregarPainel,
  type ProblemaDaUsina,
  type UsinaAgrupada,
} from "@/lib/monitoramento-servidor";
import { formatarData, formatarDataHora } from "@/lib/format";
import { tempoRelativo } from "@/lib/pos-venda";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { ignorarAlerta } from "../actions";

// Uma tela só com o que precisa de gente: cada usina (unidade geradora) com
// problema aparece uma vez, com tudo o que está errado nela junto — inclusive
// de qual inversor veio cada problema, quando ela tem mais de um.

export default async function PaginaProblemas() {
  const { perfil } = await acessoModulo("monitoramento");
  const podeAgir = podeEscrever(perfil, "monitoramento");
  const podeAbrirChamado = podeEscrever(perfil, "posVenda");

  const { grupos: usinas, atualizadoEm, hoje } = await carregarPainel();

  const comProblema = usinas
    .filter((u) => u.problemas.length > 0 || u.falhasAtivas.length > 0)
    .sort((a, b) => {
      const ga = a.problemas[0]?.gravidade ?? 99;
      const gb = b.problemas[0]?.gravidade ?? 99;
      if (ga !== gb) return ga - gb;
      return b.problemas.length - a.problemas.length;
    });
  const semProblema = usinas.length - comProblema.length;

  return (
    <div className="flex flex-col gap-6">
      <div className="flex flex-wrap items-center justify-between gap-2 text-sm text-muted-foreground">
        <span>
          {comProblema.length} de {usinas.length} usina(s) com problema · {semProblema} sem
          problema · dia solar de {formatarData(hoje)}
        </span>
        <span>
          {atualizadoEm
            ? `Última coleta: ${formatarDataHora(atualizadoEm)}`
            : "Nenhuma coleta registrada ainda"}
        </span>
      </div>

      {comProblema.length === 0 ? (
        <p className="rounded-md border bg-card px-4 py-10 text-center text-sm text-muted-foreground">
          Nenhuma usina com problema agora.
        </p>
      ) : (
        <div className="flex flex-col gap-4">
          {comProblema.map((usina) => (
            <section
              key={usina.unidadeId}
              id={usina.unidadeId}
              className="scroll-mt-20 rounded-md border bg-card"
            >
              <header className="flex flex-wrap items-center justify-between gap-2 border-b px-4 py-3">
                <div className="min-w-0">
                  {usina.inversores.length === 1 ? (
                    <Link
                      href={`/monitoramento/${usina.inversores[0].id}`}
                      className="font-medium hover:underline"
                    >
                      {usina.nome}
                    </Link>
                  ) : (
                    <span className="font-medium">{usina.nome}</span>
                  )}
                  <span className="ml-2 text-sm text-muted-foreground">
                    {usina.cliente} · UG {usina.unidade}
                  </span>
                </div>
                <div className="flex items-center gap-3 text-sm text-muted-foreground">
                  <span>{resumoStatus(usina)}</span>
                  <span>
                    {usina.energiaHojeKwh === null
                      ? "— kWh"
                      : `${usina.energiaHojeKwh.toLocaleString("pt-BR", { maximumFractionDigits: 1 })} kWh hoje`}
                  </span>
                </div>
              </header>

              <ul className="divide-y">
                {usina.problemas.map((problema, i) => (
                  <ItemProblema
                    key={problema.alerta?.id ?? `${problema.tipo}-${i}`}
                    problema={problema}
                    podeAgir={podeAgir}
                    podeAbrirChamado={podeAbrirChamado}
                  />
                ))}
              </ul>

              {usina.falhasAtivas.length > 0 && (
                <div className="border-t bg-muted/30 px-4 py-3">
                  <p className="text-xs font-medium text-muted-foreground">
                    Falhas ativas no equipamento
                  </p>
                  <ul className="mt-1 flex flex-col gap-1 text-sm">
                    {usina.falhasAtivas.map((f) => (
                      <li key={f.id}>
                        {usina.inversores.length > 1 && (
                          <span className="font-medium">{f.inversor}: </span>
                        )}
                        <span className="font-mono text-xs">{f.codigo}</span> — {f.descricao}
                        {f.dispositivo ? ` (${f.dispositivo})` : ""}
                        <span className="text-muted-foreground">
                          {" "}
                          · desde {formatarDataHora(f.detectadaEm)}
                        </span>
                      </li>
                    ))}
                  </ul>
                </div>
              )}
            </section>
          ))}
        </div>
      )}
    </div>
  );
}

function resumoStatus(usina: UsinaAgrupada) {
  const total = usina.inversores.length;
  if (usina.inversoresSemLeitura === total) return "Sem leitura hoje";
  if (total === 1) {
    const agora = usina.inversores[0].agora;
    return agora ? `${agora.online ? "Online" : "Offline"} às ${agora.hora}h` : "Sem leitura hoje";
  }
  return `${usina.inversoresOnline} de ${total} inversores online`;
}

function ItemProblema({
  problema,
  podeAgir,
  podeAbrirChamado,
}: {
  problema: ProblemaDaUsina;
  podeAgir: boolean;
  podeAbrirChamado: boolean;
}) {
  const alerta = problema.alerta;
  // Gravidade 0–1 (falha, sem comunicação) é parada agora: destaque vermelho.
  const variante = problema.gravidade <= 1 ? "destructive" : problema.gravidade <= 3 ? "default" : "outline";

  return (
    <li className="flex flex-wrap items-start justify-between gap-3 px-4 py-3">
      <div className="min-w-0 flex-1">
        <div className="flex flex-wrap items-center gap-2">
          <Badge variant={variante}>{problema.titulo}</Badge>
          {problema.inversor && (
            <span className="text-sm font-medium">{problema.inversor}</span>
          )}
          {!alerta && (
            <span className="text-xs text-muted-foreground">ainda não é alerta</span>
          )}
        </div>
        <p className="mt-1 text-sm text-muted-foreground">{problema.detalhe}</p>
        {problema.desde && (
          <p className="mt-1 text-xs text-muted-foreground">
            {alerta ? "Aberto" : "Última atualização"} {tempoRelativo(problema.desde)}
          </p>
        )}
      </div>

      {alerta && (
        <div className="flex shrink-0 items-center gap-2">
          {alerta.chamadoId ? (
            <Button
              variant="outline"
              size="sm"
              render={<Link href={`/pos-venda/${alerta.chamadoId}`} />}
            >
              Ver chamado
            </Button>
          ) : (
            podeAbrirChamado && (
              <Button variant="outline" size="sm" render={<Link href="/pos-venda/novo" />}>
                Abrir chamado
              </Button>
            )
          )}
          {podeAgir && (
            <form action={ignorarAlerta}>
              <input type="hidden" name="alertaId" value={alerta.id} />
              <Button type="submit" variant="ghost" size="sm">
                Ignorar
              </Button>
            </form>
          )}
        </div>
      )}
    </li>
  );
}
