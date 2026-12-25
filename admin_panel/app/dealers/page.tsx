"use client";

import { useState } from "react";
import { doc, updateDoc } from "firebase/firestore";
import { db } from "@/lib/firebase";
import { fmtDay, useDealers, type Dealer } from "@/lib/data";
import { PageHeader, State, StatusBadge, Tabs } from "@/components/ui";

type Filter = Dealer["dealerStatus"];

export default function DealersPage() {
  const { rows, loading, error } = useDealers();
  const [filter, setFilter] = useState<Filter>("pending");

  const shown = rows.filter((d) => d.dealerStatus === filter);
  const counts = {
    pending: rows.filter((d) => d.dealerStatus === "pending").length,
    approved: rows.filter((d) => d.dealerStatus === "approved").length,
    rejected: rows.filter((d) => d.dealerStatus === "rejected").length,
  };

  const decide = (id: string, dealerStatus: Filter) => updateDoc(doc(db, "users", id), { dealerStatus });

  return (
    <>
      <PageHeader
        title="Dealers"
        subtitle="Approve a dealer to unlock wholesale prices in their app. The change shows on their phone at once."
      />
      <Tabs value={filter} options={["pending", "approved", "rejected"] as Filter[]} counts={counts} onChange={setFilter} />
      <div className="grid gap-4 md:grid-cols-2">
        {shown.map((d) => (
          <div key={d.id} className="rounded-2xl bg-white p-5 ring-1 ring-slate-200">
            <div className="flex items-start justify-between gap-3">
              <div>
                <p className="text-lg font-semibold">{d.businessName || "—"}</p>
                <p className="text-sm text-slate-600">{d.name}</p>
              </div>
              <StatusBadge status={d.dealerStatus} />
            </div>
            <dl className="mt-3 grid grid-cols-[90px_1fr] gap-y-1 text-sm">
              <dt className="text-slate-500">GSTIN</dt>
              <dd className="font-mono">{d.gstNumber || "—"}</dd>
              <dt className="text-slate-500">Email</dt>
              <dd>{d.email}</dd>
              <dt className="text-slate-500">Phone</dt>
              <dd>+91 {d.phone}</dd>
              <dt className="text-slate-500">Applied</dt>
              <dd>{fmtDay(d.createdAt)}</dd>
            </dl>
            <div className="mt-4 flex gap-2">
              {d.dealerStatus !== "approved" && (
                <button
                  onClick={() => decide(d.id, "approved")}
                  className="rounded-lg bg-green-600 px-4 py-2 text-sm font-semibold text-white hover:bg-green-700"
                >
                  Approve
                </button>
              )}
              {d.dealerStatus !== "rejected" && (
                <button
                  onClick={() => decide(d.id, "rejected")}
                  className="rounded-lg bg-white px-4 py-2 text-sm font-semibold text-red-700 ring-1 ring-red-200 hover:bg-red-50"
                >
                  {d.dealerStatus === "approved" ? "Revoke" : "Reject"}
                </button>
              )}
            </div>
          </div>
        ))}
      </div>
      <State loading={loading} error={error} empty={shown.length === 0} />
    </>
  );
}
