"use client";

import { useEffect, useRef, useState } from "react";
import { Button } from "@/components/ui/button";

// Assinatura com o dedo (ou caneta) num canvas. A imagem sai em PNG reduzido,
// fundo branco, para caber no aparelho offline e no PDF.

const LARGURA_SAIDA = 600;
const ALTURA_SAIDA = 200;

export function QuadroAssinatura({
  imagem,
  aoMudar,
}: {
  imagem: string;
  aoMudar: (dataUrl: string) => void;
}) {
  const canvas = useRef<HTMLCanvasElement>(null);
  const desenhando = useRef(false);
  const ultimo = useRef<{ x: number; y: number } | null>(null);
  const tracou = useRef(false);
  const [vazio, setVazio] = useState(!imagem);

  // Ajusta a resolução ao tamanho real na tela e redesenha o que já havia.
  useEffect(() => {
    const c = canvas.current!;
    const ajustar = () => {
      const r = c.getBoundingClientRect();
      const dpr = window.devicePixelRatio || 1;
      c.width = Math.round(r.width * dpr);
      c.height = Math.round(r.height * dpr);
      const ctx = c.getContext("2d")!;
      ctx.scale(dpr, dpr);
      ctx.lineWidth = 2.4;
      ctx.lineCap = "round";
      ctx.lineJoin = "round";
      ctx.strokeStyle = "#111";
      if (imagem) {
        const img = new Image();
        img.onload = () => ctx.drawImage(img, 0, 0, r.width, r.height);
        img.src = imagem;
      }
    };
    ajustar();
    window.addEventListener("resize", ajustar);
    return () => window.removeEventListener("resize", ajustar);
    // Só na montagem: depois disso o canvas é a fonte da verdade.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const ponto = (e: React.PointerEvent) => {
    const r = canvas.current!.getBoundingClientRect();
    return { x: e.clientX - r.left, y: e.clientY - r.top };
  };

  function exportar() {
    const c = canvas.current!;
    const saida = document.createElement("canvas");
    saida.width = LARGURA_SAIDA;
    saida.height = ALTURA_SAIDA;
    const ctx = saida.getContext("2d")!;
    ctx.fillStyle = "#fff";
    ctx.fillRect(0, 0, LARGURA_SAIDA, ALTURA_SAIDA);
    ctx.drawImage(c, 0, 0, LARGURA_SAIDA, ALTURA_SAIDA);
    aoMudar(saida.toDataURL("image/png"));
  }

  return (
    <div className="flex flex-col gap-2">
      <div className="relative rounded-md border-2 border-dashed bg-white">
        <canvas
          ref={canvas}
          className="block h-40 w-full touch-none"
          aria-label="Área de assinatura"
          onPointerDown={(e) => {
            e.currentTarget.setPointerCapture(e.pointerId);
            desenhando.current = true;
            ultimo.current = ponto(e);
            const ctx = canvas.current!.getContext("2d")!;
            ctx.beginPath();
            ctx.arc(ultimo.current.x, ultimo.current.y, 1.1, 0, Math.PI * 2);
            ctx.fillStyle = "#111";
            ctx.fill();
            tracou.current = true;
            setVazio(false);
          }}
          onPointerMove={(e) => {
            if (!desenhando.current || !ultimo.current) return;
            const p = ponto(e);
            const ctx = canvas.current!.getContext("2d")!;
            ctx.beginPath();
            ctx.moveTo(ultimo.current.x, ultimo.current.y);
            ctx.lineTo(p.x, p.y);
            ctx.stroke();
            ultimo.current = p;
          }}
          onPointerUp={() => {
            desenhando.current = false;
            ultimo.current = null;
            if (tracou.current) exportar();
          }}
          onPointerCancel={() => {
            desenhando.current = false;
            ultimo.current = null;
          }}
        />
        {vazio && (
          <span className="pointer-events-none absolute inset-0 flex items-center justify-center text-sm text-slate-400">
            Assine aqui com o dedo
          </span>
        )}
        <div className="pointer-events-none absolute bottom-8 left-6 right-6 border-b border-slate-300" />
      </div>
      <div>
        <Button
          type="button"
          variant="outline"
          size="sm"
          onClick={() => {
            const c = canvas.current!;
            c.getContext("2d")!.clearRect(0, 0, c.width, c.height);
            tracou.current = false;
            setVazio(true);
            aoMudar("");
          }}
        >
          Limpar assinatura
        </Button>
      </div>
    </div>
  );
}
