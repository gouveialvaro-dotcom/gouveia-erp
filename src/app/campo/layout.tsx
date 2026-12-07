import type { Metadata, Viewport } from "next";

export const metadata: Metadata = {
  title: "Checklists · Gouveia",
  manifest: "/campo.webmanifest",
  appleWebApp: { capable: true, title: "Checklists", statusBarStyle: "default" },
  icons: { apple: "/campo-icone-apple-180.png" },
};

export const viewport: Viewport = {
  themeColor: "#b42318",
  width: "device-width",
  initialScale: 1,
  // Evita zoom acidental ao tocar nos botões e no quadro de assinatura.
  maximumScale: 1,
};

export default function CampoLayout({ children }: { children: React.ReactNode }) {
  return <div className="flex min-h-dvh flex-col bg-muted/30">{children}</div>;
}
