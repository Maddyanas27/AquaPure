"use client";

import Link from "next/link";
import { rupees, useBookings, useDealers, useOrders, fmtDate } from "@/lib/data";
import { PageHeader, StatusBadge } from "@/components/ui";

export default function Dashboard() {
  const orders = useOrders();
  const dealers = useDealers();
  const bookings = useBookings();

  const paid = orders.rows.filter((o) => o.status !== "cancelled");
  const cards = [
    { label: "Total orders", value: orders.rows.length, href: "/orders" },
    { label: "Revenue", value: rupees(paid.reduce((s, o) => s + o.total, 0)), href: "/orders" },
    { label: "Orders to process", value: orders.rows.filter((o) => o.status === "placed").length, href: "/orders" },
    { label: "Dealers awaiting approval", value: dealers.rows.filter((d) => d.dealerStatus === "pending").length, href: "/dealers" },
    { label: "Open service requests", value: bookings.rows.filter((b) => b.status === "open").length, href: "/service" },
  ];

  return (
    <>
      <PageHeader title="Dashboard" subtitle="Live overview of the AquaPure store" />
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-5">
        {cards.map((c) => (
          <Link key={c.label} href={c.href} className="rounded-2xl bg-white p-5 ring-1 ring-slate-200 hover:ring-sky-300">
            <p className="text-xs font-medium uppercase tracking-wide text-slate-500">{c.label}</p>
            <p className="mt-2 text-2xl font-bold text-slate-900">{orders.loading ? "…" : c.value}</p>
          </Link>
        ))}
      </div>

      <h2 className="mb-3 mt-10 text-lg font-semibold">Latest orders</h2>
      <div className="overflow-hidden rounded-2xl bg-white ring-1 ring-slate-200">
        {orders.rows.slice(0, 5).map((o) => (
          <div key={o.id} className="flex items-center gap-4 border-b border-slate-100 px-5 py-3 last:border-0">
            <span className="font-mono text-sm text-slate-500">#{o.id.slice(0, 8).toUpperCase()}</span>
            <span className="flex-1 truncate">{o.businessName || o.userName}</span>
            <span className="text-sm text-slate-500">{fmtDate(o.createdAt)}</span>
            <span className="w-24 text-right font-semibold">{rupees(o.total)}</span>
            <StatusBadge status={o.status} />
          </div>
        ))}
        {!orders.loading && orders.rows.length === 0 && (
          <p className="px-5 py-8 text-center text-slate-500">No orders yet.</p>
        )}
      </div>
    </>
  );
}
