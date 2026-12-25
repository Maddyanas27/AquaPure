import type { Metadata } from "next";
import { Geist } from "next/font/google";
import AdminShell from "@/components/AdminShell";
import "./globals.css";

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
});

export const metadata: Metadata = {
  title: "AquaPure Admin",
  description: "Manage AquaPure orders, dealers and service requests",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="en" className={`${geistSans.variable} h-full antialiased`}>
      <body className="min-h-full font-sans">
        <AdminShell>{children}</AdminShell>
      </body>
    </html>
  );
}
