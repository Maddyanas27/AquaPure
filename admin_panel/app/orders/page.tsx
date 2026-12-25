"use client";

import { Fragment, useState } from "react";
import { doc, updateDoc } from "firebase/firestore";
import { db } from "@/lib/firebase";
import { ORDER_STATUSES, fmtDate, label, rupees, useOrders } from "@/lib/data";
import { PageHeader, State, StatusBadge, Tabs } from "@/components/ui";

type Filter = "all" | (typeof ORDER_STATUSES)[number];

export default function OrdersPage() {
  const { rows, loading, error } = useOrders();
  const [filter, setFilter] = useState<Filter>("all");
  const [open, setOpen] = useState<string | null>(null);

  const shown = filter === "all" ? rows : rows.filter((o) => o.status === filter);
  const counts = Object.fromEntries(
    ["all", ...ORDER_STATUSES].map((s) => [s, s === "all" ? rows.length : rows.filter((o) => o.status === s).length]),
  );

  const setStatus = (id: string, status: string) => updateDoc(doc(db, "orders", id), { status });

  return (
    <>
      <PageHeader title="Orders" subtitle="Customer and dealer orders. Change the status as an order moves along." />
      <Tabs value={filter} options={["all", ...ORDER_STATUSES] as Filter[]} counts={counts} onChange={setFilter} />
      <div className="overflow-x-auto rounded-2xl bg-white ring-1 ring-slate-200">
        <table className="w-full text-sm">
          <thead className="bg-slate-50 text-left text-xs uppercase tracking-wide text-slate-500">
            <tr>
              <th className="px-4 py-3">Order</th>
              <th className="px-4 py-3">Placed</th>
              <th className="px-4 py-3">Customer</th>
              <th className="px-4 py-3">Type</th>
              <th className="px-4 py-3 text-right">Total</th>
              <th className="px-4 py-3">Status</th>
            </tr>
          </thead>
          <tbody>
            {shown.map((o) => (
              <Fragment key={o.id}>
                <tr
                  onClick={() => setOpen(open === o.id ? null : o.id)}
                  className="cursor-pointer border-t border-slate-100 hover:bg-slate-50"
                >
                  <td className="px-4 py-3 font-mono">#{o.id.slice(0, 8).toUpperCase()}</td>
                  <td className="px-4 py-3 text-slate-600">{fmtDate(o.createdAt)}</td>
                  <td className="px-4 py-3">
                    <div className="font-medium">{o.businessName || o.userName}</div>
                    <div className="text-xs text-slate-500">{o.userEmail}</div>
                  </td>
                  <td className="px-4 py-3">
                    {o.orderType === "bulk" ? (
                      <span className="rounded bg-violet-100 px-2 py-0.5 text-xs font-semibold text-violet-800">Bulk</span>
                    ) : (
                      "Retail"
                    )}
                  </td>
                  <td className="px-4 py-3 text-right font-semibold">{rupees(o.total)}</td>
                  <td className="px-4 py-3" onClick={(e) => e.stopPropagation()}>
                    <select
                      value={o.status}
                      onChange={(e) => setStatus(o.id, e.target.value)}
                      className="rounded-lg border border-slate-300 bg-white px-2 py-1"
                    >
                      {ORDER_STATUSES.map((s) => (
                        <option key={s} value={s}>
                          {label(s)}
                        </option>
                      ))}
                    </select>
                  </td>
                </tr>
                {open === o.id && (
                  <tr className="bg-slate-50">
                    <td colSpan={6} className="px-6 py-4">
                      <div className="grid gap-6 md:grid-cols-2">
                        <div>
                          <p className="mb-2 font-semibold">Items</p>
                          {o.items.map((i, n) => (
                            <p key={n} className="flex justify-between text-slate-700">
                              <span>
                                {i.qty} × {i.name}
                              </span>
                              <span>{rupees(i.qty * i.unitPrice)}</span>
                            </p>
                          ))}
                        </div>
                        <div className="text-slate-700">
                          <p className="mb-2 font-semibold">Delivery</p>
                          <p>{o.address}</p>
                          <p>+91 {o.phone}</p>
                          <p className="mt-2 text-xs text-slate-500">Razorpay payment: {o.paymentId || "—"}</p>
                          <div className="mt-2">
                            <StatusBadge status={o.status} />
                          </div>
                        </div>
                      </div>
                    </td>
                  </tr>
                )}
              </Fragment>
            ))}
          </tbody>
        </table>
        <State loading={loading} error={error} empty={shown.length === 0} />
      </div>
    </>
  );
}
