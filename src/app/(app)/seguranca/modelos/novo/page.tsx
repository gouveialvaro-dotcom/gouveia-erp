import { redirect } from "next/navigation";
import { supabase } from "@/lib/supabase";
import { contextoSeguranca } from "@/lib/seguranca-auth";
import { FormModelo } from "@/components/seguranca/cadastros-forms";

export default async function PaginaNovoModelo() {
  const { gereCadastros } = await contextoSeguranca();
  if (!gereCadastros) redirect("/seguranca");
  const { data } = await supabase.from("ModeloChecklist").select("categoria");
  const categorias = [...new Set((data ?? []).map((m) => m.categoria))].sort();

  return (
    <div className="flex flex-col gap-4 max-w-5xl">
      <h2 className="text-lg font-semibold">Novo modelo de checklist</h2>
      <FormModelo categorias={categorias} />
    </div>
  );
}
