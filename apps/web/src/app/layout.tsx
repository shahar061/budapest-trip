import type { Metadata, Viewport } from "next";
import { Heebo, Rubik } from "next/font/google";
import "./globals.css";

const heebo = Heebo({ variable: "--font-heebo", subsets: ["hebrew", "latin"] });
const rubik = Rubik({ variable: "--font-rubik", subsets: ["hebrew", "latin"], weight: ["500", "700"] });

export const metadata: Metadata = {
  title: { default: "הטיולים שלנו", template: "%s · הטיולים שלנו" },
  description: "לו״ז, מאגר מקומות, מפה, מסמכים והוצאות לטיול",
  appleWebApp: { capable: true, title: "טיולים", statusBarStyle: "default" },
};

export const viewport: Viewport = {
  themeColor: "#14213D",
  viewportFit: "cover",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="he" dir="rtl" className={`${heebo.variable} ${rubik.variable} h-full antialiased`}>
      <body className="min-h-full">{children}</body>
    </html>
  );
}
