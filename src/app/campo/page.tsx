import { AppCampo } from "@/components/seguranca/campo/app-campo";

// Página estática de propósito: o service worker guarda este HTML e o app abre
// sem internet. Nada de sessão nem dado do servidor aqui — tudo vem do
// IndexedDB e das rotas /api/seguranca/campo.
export const dynamic = "force-static";

export default function PaginaCampo() {
  return <AppCampo />;
}
