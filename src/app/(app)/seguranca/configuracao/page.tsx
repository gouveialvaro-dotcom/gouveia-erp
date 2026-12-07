import { redirect } from "next/navigation";
import { supabase } from "@/lib/supabase";
import { contextoSeguranca } from "@/lib/seguranca-auth";
import { ROTULO_PERFIL, type Perfil } from "@/lib/permissoes";
import { DESCRICAO_PAPEL_SEGURANCA, PAPEIS_SEGURANCA, ROTULO_PAPEL_SEGURANCA } from "@/lib/seguranca";
import { FormPapeisSeguranca } from "@/components/seguranca/cadastros-forms";

export default async function PaginaConfiguracaoSeguranca() {
  const { ehAdmin } = await contextoSeguranca();
  if (!ehAdmin) redirect("/seguranca");

  const [{ data: usuarios }, { data: papeis }] = await Promise.all([
    supabase.from("Usuario").select("id, nome, email, perfil").eq("ativo", true).order("nome"),
    supabase.from("PapelUsuarioSeguranca").select("usuarioId, papel"),
  ]);

  return (
    <section className="flex flex-col gap-3">
      <div>
        <h2 className="text-lg font-semibold">Papéis no módulo</h2>
        <p className="text-sm text-muted-foreground">
          Qualquer usuário preenche checklist pelo app de campo. Os papéis abaixo definem quem recebe os alertas e
          mantém os cadastros. Sem ninguém marcado, os alertas vão para os administradores.
        </p>
        <ul className="mt-2 text-sm list-disc pl-5">
          {PAPEIS_SEGURANCA.map((p) => (
            <li key={p}>
              <span className="font-medium">{ROTULO_PAPEL_SEGURANCA[p]}:</span> {DESCRICAO_PAPEL_SEGURANCA[p]}
            </li>
          ))}
        </ul>
      </div>
      <FormPapeisSeguranca
        usuarios={(usuarios ?? []).map((u) => ({
          id: u.id,
          nome: u.nome,
          email: u.email,
          perfil: ROTULO_PERFIL[u.perfil as Perfil] ?? u.perfil,
        }))}
        marcados={(papeis ?? []).map((p) => `${p.usuarioId}:${p.papel}`)}
      />
    </section>
  );
}
