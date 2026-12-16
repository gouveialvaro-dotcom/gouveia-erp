import { contextoSeguranca } from "@/lib/seguranca-auth";
import { SuprimentosSubnav as Subnav, type ItemSubnavSuprimentos } from "@/components/suprimentos/subnav";
import { TituloPagina } from "@/components/titulo-pagina";
import { exigirModuloVisivel } from "@/lib/modulos-visiveis";

export default async function SegurancaLayout({ children }: { children: React.ReactNode }) {
  await exigirModuloVisivel("seguranca");
  const { ehAdmin, gereCadastros, gereEquipamentos } = await contextoSeguranca();

  const itens: ItemSubnavSuprimentos[] = [{ titulo: "Checklists", href: "/seguranca" }];
  if (gereEquipamentos) {
    itens.push({ titulo: "Equipamentos", href: "/seguranca/equipamentos" });
    itens.push({ titulo: "Categorias", href: "/seguranca/categorias" });
  }
  if (gereCadastros) itens.push({ titulo: "Modelos", href: "/seguranca/modelos" });
  if (ehAdmin) itens.push({ titulo: "Configuração", href: "/seguranca/configuracao" });

  return (
    <div className="flex flex-col gap-6">
      <TituloPagina titulo="Segurança" />
      <Subnav itens={itens} />
      {children}
    </div>
  );
}
