import { redirect } from "next/navigation";
import { acessoModulo } from "@/lib/pagina-auth";
import { podeEscrever } from "@/lib/permissoes";
import { carregarConfiguracao } from "@/lib/monitoramento-configuracao";
import { horarioDoSlot } from "@/lib/monitoramento-analise";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { SelectNativo } from "@/components/ui/select-nativo";
import { salvarConfiguracao } from "./actions";

// Configurações do monitoramento por inversor: quartil histórico (IQR) e
// regras de aviso. Só administrador.

/** 06:00 a 18:45, de 15 em 15 minutos. */
const SLOTS = Array.from({ length: 52 }, (_, i) => 24 + i);

export default async function PaginaConfiguracoes({
  searchParams,
}: {
  searchParams: Promise<{ erro?: string; ok?: string }>;
}) {
  const { perfil } = await acessoModulo("administracao");
  if (!podeEscrever(perfil, "administracao")) redirect("/monitoramento");
  const { erro, ok } = await searchParams;
  const c = await carregarConfiguracao();

  return (
    <form action={salvarConfiguracao} className="flex max-w-3xl flex-col gap-6">
      {erro && <p className="rounded-md border border-destructive/40 bg-red-50 px-3 py-2 text-sm text-destructive dark:bg-red-950">{erro}</p>}
      {ok && (
        <p className="rounded-md border border-emerald-600/30 bg-emerald-50 px-3 py-2 text-sm text-emerald-800 dark:bg-emerald-950 dark:text-emerald-300">
          Configurações salvas. Valem a partir da próxima coleta de 15 minutos.
        </p>
      )}

      <section className="flex flex-col gap-4 rounded-xl border bg-card p-5">
        <div>
          <h2 className="text-base font-semibold">Quartil histórico (IQR)</h2>
          <p className="mt-1 text-sm text-muted-foreground">
            Cada leitura de 15 minutos é comparada com o <strong>mesmo horário</strong> dos últimos dias do
            mesmo inversor e da mesma entrada/fase. Limite inferior = máx(0; Q1 − fator × IQR); superior =
            Q3 + fator × IQR. Vale para potência, energia do dia, corrente (fases, MPPT, strings) e tensão CC
            dos MPPTs. A tensão CA segue as faixas fixas do PRODIST.
          </p>
        </div>
        <div className="grid gap-4 sm:grid-cols-3">
          <Campo id="diasQuartil" rotulo="Dias da base" ajuda="Dias corridos no cálculo (7 a 180).">
            <Input id="diasQuartil" name="diasQuartil" type="number" min={7} max={180} defaultValue={c.diasQuartil} required />
          </Campo>
          <Campo id="minDiasQuartil" rotulo="Carência (dias válidos)" ajuda="Abaixo disso no horário, o quartil não alerta.">
            <Input id="minDiasQuartil" name="minDiasQuartil" type="number" min={3} max={180} defaultValue={c.minDiasQuartil} required />
          </Campo>
          <Campo id="fatorIqr" rotulo="Fator do IQR" ajuda="1,5 é o padrão (Tukey). Maior = menos alertas.">
            <Input id="fatorIqr" name="fatorIqr" inputMode="decimal" defaultValue={String(c.fatorIqr).replace(".", ",")} required />
          </Campo>
          <Campo id="slotInicioQuartil" rotulo="Checar a partir de" ajuda="Antes disso o sol ainda está baixo.">
            <SelectNativo id="slotInicioQuartil" name="slotInicioQuartil" defaultValue={String(c.slotInicioQuartil)}>
              {SLOTS.map((s) => (
                <option key={s} value={s}>
                  {horarioDoSlot(s)}
                </option>
              ))}
            </SelectNativo>
          </Campo>
          <Campo id="slotFimQuartil" rotulo="Checar até" ajuda="Leitura deste horário ainda é checada.">
            <SelectNativo id="slotFimQuartil" name="slotFimQuartil" defaultValue={String(c.slotFimQuartil)}>
              {SLOTS.map((s) => (
                <option key={s} value={s}>
                  {horarioDoSlot(s)}
                </option>
              ))}
            </SelectNativo>
          </Campo>
        </div>
      </section>

      <section className="flex flex-col gap-4 rounded-xl border bg-card p-5">
        <div>
          <h2 className="text-base font-semibold">Avisos</h2>
          <p className="mt-1 text-sm text-muted-foreground">
            Desvio de quartil é <strong>Atenção</strong>: fica amarelo no painel e vai para o sino de quem
            assina os avisos (aba Alertas WhatsApp). Críticos (inversor em falha, fase CA sem tensão ou
            crítica, entrada MPPT/string ativa em 0 A) vão sempre ao WhatsApp na abertura.
          </p>
        </div>
        <label className="flex items-start gap-2 text-sm">
          <input type="checkbox" name="atencaoWhatsapp" defaultChecked={c.atencaoWhatsapp} className="mt-0.5 size-4" />
          <span>
            <span className="font-medium">Mandar a Atenção para o WhatsApp quando persistir</span>
            <span className="block text-muted-foreground">Desligado: a Atenção fica só no painel e no sino.</span>
          </span>
        </label>
        <div className="grid gap-4 sm:grid-cols-3">
          <Campo id="atencaoSeguidas" rotulo="Coletas seguidas" ajuda="2 = o desvio durou 30 minutos.">
            <Input id="atencaoSeguidas" name="atencaoSeguidas" type="number" min={1} max={20} defaultValue={c.atencaoSeguidas} required />
          </Campo>
          <Campo id="atencaoNoDia" rotulo="Ou vezes no mesmo dia" ajuda="Mesmo intercaladas. 0 = não usa.">
            <Input id="atencaoNoDia" name="atencaoNoDia" type="number" min={0} max={60} defaultValue={c.atencaoNoDia} required />
          </Campo>
          <Campo id="coletasParaNormalizar" rotulo="Coletas para normalizar" ajuda="Sem o problema por N coletas fecha o alerta (2 = 30 min).">
            <Input
              id="coletasParaNormalizar"
              name="coletasParaNormalizar"
              type="number"
              min={1}
              max={8}
              defaultValue={c.coletasParaNormalizar}
              required
            />
          </Campo>
        </div>
        <p className="text-xs text-muted-foreground">
          Cada alerta avisa uma vez ao abrir e uma vez ao normalizar. Das 17h em diante nada abre nem fecha, e
          o envio respeita o teto diário de mensagens de Parâmetros.
        </p>
      </section>

      <div>
        <Button type="submit">Salvar configurações</Button>
      </div>
    </form>
  );
}

function Campo({
  id,
  rotulo,
  ajuda,
  children,
}: {
  id: string;
  rotulo: string;
  ajuda: string;
  children: React.ReactNode;
}) {
  return (
    <div className="flex flex-col gap-1.5">
      <Label htmlFor={id}>{rotulo}</Label>
      {children}
      <p className="text-xs text-muted-foreground">{ajuda}</p>
    </div>
  );
}
