"use client";

import { useActionState } from "react";
import { registrarTratativa } from "@/app/(app)/seguranca/actions";
import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";

export function FormTratativa({ checklistId }: { checklistId: string }) {
  const [estado, acao, pendente] = useActionState(registrarTratativa.bind(null, checklistId), undefined);
  return (
    <form action={acao} className="flex flex-col gap-2">
      <Label htmlFor="tratativa">O que foi feito</Label>
      <Textarea
        id="tratativa"
        name="tratativa"
        rows={3}
        required
        placeholder="Ex.: mangueira hidráulica trocada pela oficina em 08/12; equipamento liberado."
      />
      {estado?.erro && <p className="text-sm text-destructive">{estado.erro}</p>}
      {estado?.ok && <p className="text-sm text-emerald-600">{estado.ok}</p>}
      <div>
        <Button type="submit" disabled={pendente}>
          {pendente ? "Salvando..." : "Registrar tratativa"}
        </Button>
      </div>
    </form>
  );
}
