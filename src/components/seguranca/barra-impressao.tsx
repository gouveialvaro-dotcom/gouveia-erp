"use client";

import { useEffect } from "react";
import Link from "next/link";
import { Button } from "@/components/ui/button";

// Abre o diálogo de impressão depois que as assinaturas carregam (são imagens
// do bucket privado, chegam por link assinado), para não sair PDF sem elas.
export function BarraImpressaoChecklist({ voltarHref }: { voltarHref: string }) {
  useEffect(() => {
    let cancelado = false;
    const carregou = (img: HTMLImageElement) =>
      img.complete
        ? Promise.resolve()
        : new Promise<void>((ok) => {
            img.addEventListener("load", () => ok(), { once: true });
            img.addEventListener("error", () => ok(), { once: true });
          });
    Promise.all([...document.images].map(carregou)).then(() =>
      setTimeout(() => {
        if (!cancelado) window.print();
      }, 300)
    );
    return () => {
      cancelado = true;
    };
  }, []);

  return (
    <div className="sem-impressao flex items-center justify-between gap-4 border-b bg-muted/40 px-6 py-3">
      <Link href={voltarHref} className="text-sm text-muted-foreground hover:underline">
        ← Voltar ao checklist
      </Link>
      <div className="flex items-center gap-3">
        <span className="hidden sm:inline text-sm text-muted-foreground">
          No diálogo de impressão, escolha <strong>Salvar como PDF</strong>.
        </span>
        <Button onClick={() => window.print()}>Imprimir / Salvar PDF</Button>
      </div>
    </div>
  );
}
