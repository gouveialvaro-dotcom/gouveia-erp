"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { useRouter } from "next/navigation";
import { SunMedium } from "lucide-react";
import { cn } from "@/lib/utils";
import { tempoRelativo } from "@/lib/pos-venda";
import type { AvisoMonitoramentoItem } from "@/app/api/monitoramento/notificacoes/route";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";

// Sino do monitoramento de usinas: alertas novos das usinas e dos inversores
// (falha, crítico e Atenção). Só recebe quem marcou "Sino" na aba Alertas
// WhatsApp. Mesmo comportamento do sino de Segurança.

const INTERVALO_MS = 60_000;

const ROTULO_AVISO: Record<string, { texto: string; variant: "destructive" | "outline" | "secondary" }> = {
  critico: { texto: "Crítico", variant: "destructive" },
  falha: { texto: "Falha", variant: "destructive" },
  alerta: { texto: "Atenção", variant: "secondary" },
  sem_comunicacao: { texto: "Sem comunicação", variant: "outline" },
  sem_geracao: { texto: "Sem geração", variant: "destructive" },
  plano_a_vencer: { texto: "Plano a vencer", variant: "outline" },
};

export function SinoMonitoramento() {
  const router = useRouter();
  const [itens, setItens] = useState<AvisoMonitoramentoItem[]>([]);
  const [naoLidas, setNaoLidas] = useState(0);
  const [aberto, setAberto] = useState(false);
  const painel = useRef<HTMLDivElement>(null);

  const carregar = useCallback(async () => {
    try {
      const resposta = await fetch("/api/monitoramento/notificacoes", { cache: "no-store" });
      if (!resposta.ok) return;
      const dados = await resposta.json();
      setItens(dados.itens);
      setNaoLidas(dados.naoLidas);
    } catch {
      // Acessório: sem rede, o sino só não atualiza.
    }
  }, []);

  useEffect(() => {
    const primeira = setTimeout(carregar, 0);
    const timer = setInterval(carregar, INTERVALO_MS);
    const aoFocar = () => carregar();
    window.addEventListener("focus", aoFocar);
    return () => {
      clearTimeout(primeira);
      clearInterval(timer);
      window.removeEventListener("focus", aoFocar);
    };
  }, [carregar]);

  useEffect(() => {
    if (!aberto) return;
    function aoClicarFora(evento: MouseEvent) {
      if (!painel.current?.contains(evento.target as Node)) setAberto(false);
    }
    function aoTeclar(evento: KeyboardEvent) {
      if (evento.key === "Escape") setAberto(false);
    }
    document.addEventListener("mousedown", aoClicarFora);
    document.addEventListener("keydown", aoTeclar);
    return () => {
      document.removeEventListener("mousedown", aoClicarFora);
      document.removeEventListener("keydown", aoTeclar);
    };
  }, [aberto]);

  async function marcar(corpo: Record<string, unknown>) {
    await fetch("/api/monitoramento/notificacoes", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(corpo),
    });
    await carregar();
  }

  async function abrir(item: AvisoMonitoramentoItem) {
    setAberto(false);
    if (!item.lida) await marcar({ id: item.id });
    router.push(item.usinaId ? `/monitoramento/${item.usinaId}` : "/monitoramento");
  }

  return (
    <div className="relative" ref={painel}>
      <Button
        variant="ghost"
        size="icon"
        title="Avisos das usinas"
        aria-label={`Avisos das usinas${naoLidas > 0 ? ` (${naoLidas} não lidos)` : ""}`}
        onClick={() => setAberto((v) => !v)}
      >
        <SunMedium className="h-4 w-4" />
        {naoLidas > 0 && (
          <span className="absolute -top-0.5 -right-0.5 flex h-4 min-w-4 items-center justify-center rounded-full bg-destructive px-1 text-[10px] font-medium text-white">
            {naoLidas > 9 ? "9+" : naoLidas}
          </span>
        )}
      </Button>

      {aberto && (
        <div className="absolute right-0 top-10 z-50 w-[min(24rem,calc(100vw-2rem))] rounded-lg border bg-popover shadow-lg">
          <div className="flex items-center justify-between border-b px-3 py-2">
            <span className="text-sm font-medium">Usinas</span>
            {naoLidas > 0 && (
              <button
                type="button"
                className="text-xs text-muted-foreground hover:underline"
                onClick={() => marcar({ todas: true })}
              >
                Marcar todos como lidos
              </button>
            )}
          </div>

          <div className="max-h-96 overflow-y-auto">
            {itens.map((item) => (
              <button
                key={item.id}
                type="button"
                onClick={() => abrir(item)}
                className={cn(
                  "flex w-full flex-col gap-1 border-b px-3 py-2 text-left last:border-b-0 hover:bg-muted",
                  !item.lida && "bg-muted/40"
                )}
              >
                <div className="flex items-center justify-between gap-2">
                  <Badge variant={ROTULO_AVISO[item.gravidade]?.variant ?? "outline"}>
                    {ROTULO_AVISO[item.gravidade]?.texto ?? "Alerta"}
                  </Badge>
                  <span className="text-xs text-muted-foreground">{tempoRelativo(item.criadoEm)}</span>
                </div>
                <span className={cn("text-sm", !item.lida && "font-medium")}>{item.titulo}</span>
              </button>
            ))}
            {itens.length === 0 && (
              <p className="px-3 py-8 text-center text-sm text-muted-foreground">Nenhum aviso.</p>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
