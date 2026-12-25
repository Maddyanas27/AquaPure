"use client";

import { useEffect, useState, type FormEvent, type ReactNode } from "react";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { onAuthStateChanged, signInWithEmailAndPassword, signOut, type User } from "firebase/auth";
import { doc, getDoc } from "firebase/firestore";
import { auth, db } from "@/lib/firebase";

type Gate = { status: "loading" } | { status: "signedOut" } | { status: "denied"; user: User } | { status: "admin"; user: User };

const NAV = [
  { href: "/", label: "Dashboard" },
  { href: "/orders", label: "Orders" },
  { href: "/dealers", label: "Dealers" },
  { href: "/service", label: "Service desk" },
];

/** Signs the admin in and only shows the panel to users whose role is 'admin'. */
export default function AdminShell({ children }: { children: ReactNode }) {
  const [gate, setGate] = useState<Gate>({ status: "loading" });
  const pathname = usePathname();

  useEffect(
    () =>
      onAuthStateChanged(auth, async (user) => {
        if (!user) return setGate({ status: "signedOut" });
        const profile = await getDoc(doc(db, "users", user.uid)).catch(() => null);
        setGate(profile?.data()?.role === "admin" ? { status: "admin", user } : { status: "denied", user });
      }),
    [],
  );

  if (gate.status === "loading") return <Centered>Loading…</Centered>;
  if (gate.status === "signedOut") return <Login />;
  if (gate.status === "denied")
    return (
      <Centered>
        <p className="mb-4 text-slate-700">{gate.user.email} is not an admin account.</p>
        <button onClick={() => signOut(auth)} className="text-sky-700 underline">
          Sign out
        </button>
      </Centered>
    );

  return (
    <div className="flex min-h-screen bg-slate-50">
      <aside className="hidden w-60 shrink-0 flex-col bg-slate-900 p-5 text-slate-200 md:flex">
        <div className="mb-8 flex items-center gap-2 text-lg font-bold text-white">
          <span className="text-2xl">💧</span> AquaPure Admin
        </div>
        <nav className="flex flex-col gap-1">
          {NAV.map((n) => (
            <Link
              key={n.href}
              href={n.href}
              className={`rounded-lg px-3 py-2 text-sm font-medium ${
                pathname === n.href ? "bg-sky-700 text-white" : "hover:bg-slate-800"
              }`}
            >
              {n.label}
            </Link>
          ))}
        </nav>
        <div className="mt-auto border-t border-slate-700 pt-4 text-xs text-slate-400">
          <p className="mb-2 truncate">{gate.user.email}</p>
          <button onClick={() => signOut(auth)} className="text-sky-300 hover:underline">
            Sign out
          </button>
        </div>
      </aside>
      <div className="flex-1">
        {/* Top nav for small screens */}
        <nav className="flex gap-3 overflow-x-auto bg-slate-900 px-4 py-3 text-sm text-slate-200 md:hidden">
          {NAV.map((n) => (
            <Link key={n.href} href={n.href} className={pathname === n.href ? "font-bold text-white" : ""}>
              {n.label}
            </Link>
          ))}
          <button onClick={() => signOut(auth)} className="ml-auto text-sky-300">
            Sign out
          </button>
        </nav>
        <main className="mx-auto max-w-6xl p-6">{children}</main>
      </div>
    </div>
  );
}

function Login() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  async function submit(e: FormEvent) {
    e.preventDefault();
    setBusy(true);
    setError(null);
    try {
      await signInWithEmailAndPassword(auth, email.trim(), password);
    } catch {
      setError("Incorrect email or password.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <Centered>
      <form onSubmit={submit} className="w-full max-w-sm rounded-2xl bg-white p-8 shadow-lg ring-1 ring-slate-100">
        <div className="mb-6 text-center">
          <div className="text-4xl">💧</div>
          <h1 className="mt-2 text-xl font-bold text-slate-900">AquaPure Admin</h1>
          <p className="text-sm text-slate-500">Sign in to manage orders, dealers and service</p>
        </div>
        <label className="mb-1 block text-sm font-medium text-slate-700">Email</label>
        <input
          type="email"
          required
          value={email}
          onChange={(e) => setEmail(e.target.value)}
          className="mb-4 w-full rounded-lg border border-slate-300 px-3 py-2 outline-none focus:border-sky-600"
        />
        <label className="mb-1 block text-sm font-medium text-slate-700">Password</label>
        <input
          type="password"
          required
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          className="mb-4 w-full rounded-lg border border-slate-300 px-3 py-2 outline-none focus:border-sky-600"
        />
        {error && <p className="mb-3 text-sm text-red-600">{error}</p>}
        <button
          disabled={busy}
          className="w-full rounded-lg bg-sky-700 py-2.5 font-semibold text-white hover:bg-sky-800 disabled:opacity-60"
        >
          {busy ? "Signing in…" : "Sign in"}
        </button>
      </form>
    </Centered>
  );
}

function Centered({ children }: { children: ReactNode }) {
  return <div className="flex min-h-screen flex-col items-center justify-center bg-slate-50 p-6">{children}</div>;
}
