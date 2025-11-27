import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Kondo - Gestão de Condomínios",
  description: "Sistema inteligente de gestão para condomínios",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="pt-BR">
      <body className="antialiased">{children}</body>
    </html>
  );
}
