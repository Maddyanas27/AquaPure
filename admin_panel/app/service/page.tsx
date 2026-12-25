"use client";

import { useState } from "react";
import { doc, updateDoc } from "firebase/firestore";
import { db } from "@/lib/firebase";
import { BOOKING_STATUSES, fmtDate, fmtDay, label, useBookings, type Booking } from "@/lib/data";
import { PageHeader, State, Tabs } from "@/components/ui";

type Filter = "all" | (typeof BOOKING_STATUSES)[number];

export default function ServicePage() {
  const { rows, loading, error } = useBookings();
  const [filter, setFilter] = useState<Filter>("open");

  const shown = filter === "all" ? rows : rows.filter((b) => b.status === filter);
  const counts = Object.fromEntries(
    ["all", ...BOOKING_STATUSES].map((s) => [s, s === "all" ? rows.length : rows.filter((b) => b.status === s).length]),
  );

  return (
    <>
      <PageHeader title="Service desk" subtitle="Installation, repair and filter-change requests from customers." />
      <Tabs value={filter} options={["all", ...BOOKING_STATUSES] as Filter[]} counts={counts} onChange={setFilter} />
      <div className="grid gap-4 lg:grid-cols-2">
        {shown.map((b) => (
          <BookingCard key={b.id} b={b} />
        ))}
      </div>
      <State loading={loading} error={error} empty={shown.length === 0} />
    </>
  );
}

function BookingCard({ b }: { b: Booking }) {
  const [tech, setTech] = useState(b.technician ?? "");
  const ref = doc(db, "serviceBookings", b.id);

  const assign = () => updateDoc(ref, { technician: tech.trim(), status: b.status === "open" ? "assigned" : b.status });

  return (
    <div className="rounded-2xl bg-white p-5 ring-1 ring-slate-200">
      <div className="flex items-start justify-between gap-3">
        <div>
          <p className="text-lg font-semibold">{b.type}</p>
          <p className="text-sm text-slate-600">{b.productName}</p>
        </div>
        <select
          value={b.status}
          onChange={(e) => updateDoc(ref, { status: e.target.value })}
          className="rounded-lg border border-slate-300 bg-white px-2 py-1 text-sm"
        >
          {BOOKING_STATUSES.map((s) => (
            <option key={s} value={s}>
              {label(s)}
            </option>
          ))}
        </select>
      </div>
      {b.description && <p className="mt-3 rounded-lg bg-slate-50 p-3 text-sm text-slate-700">{b.description}</p>}
      <dl className="mt-3 grid grid-cols-[90px_1fr] gap-y-1 text-sm">
        <dt className="text-slate-500">Customer</dt>
        <dd>
          {b.userName} · +91 {b.phone}
        </dd>
        <dt className="text-slate-500">Visit</dt>
        <dd>
          {fmtDay(b.preferredDate)} · {b.timeSlot}
        </dd>
        <dt className="text-slate-500">Address</dt>
        <dd>
          {b.address}
          {b.lat != null && b.lng != null && (
            <a
              href={`https://www.openstreetmap.org/?mlat=${b.lat}&mlon=${b.lng}#map=17/${b.lat}/${b.lng}`}
              target="_blank"
              rel="noreferrer"
              className="ml-2 text-sky-700 underline"
            >
              Map
            </a>
          )}
        </dd>
        <dt className="text-slate-500">Booked</dt>
        <dd>{fmtDate(b.createdAt)}</dd>
      </dl>
      <div className="mt-4 flex gap-2">
        <input
          value={tech}
          onChange={(e) => setTech(e.target.value)}
          placeholder="Technician name"
          className="flex-1 rounded-lg border border-slate-300 px-3 py-2 text-sm outline-none focus:border-sky-600"
        />
        <button
          onClick={assign}
          disabled={!tech.trim()}
          className="rounded-lg bg-sky-700 px-4 py-2 text-sm font-semibold text-white hover:bg-sky-800 disabled:opacity-50"
        >
          {b.technician ? "Update" : "Assign"}
        </button>
      </div>
    </div>
  );
}
