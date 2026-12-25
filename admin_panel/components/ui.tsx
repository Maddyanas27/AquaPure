import { label } from "@/lib/data";

const statusColors: Record<string, string> = {
  placed: "bg-amber-100 text-amber-800",
  open: "bg-amber-100 text-amber-800",
  pending: "bg-amber-100 text-amber-800",
  confirmed: "bg-teal-100 text-teal-800",
  assigned: "bg-indigo-100 text-indigo-800",
  shipped: "bg-indigo-100 text-indigo-800",
  in_progress: "bg-indigo-100 text-indigo-800",
  delivered: "bg-green-100 text-green-800",
  resolved: "bg-green-100 text-green-800",
  approved: "bg-green-100 text-green-800",
  cancelled: "bg-red-100 text-red-800",
  rejected: "bg-red-100 text-red-800",
};

export function StatusBadge({ status }: { status: string }) {
  return (
    <span
      className={`inline-block rounded-full px-2.5 py-0.5 text-xs font-semibold ${
        statusColors[status] ?? "bg-slate-100 text-slate-700"
      }`}
    >
      {label(status)}
    </span>
  );
}

export function PageHeader({ title, subtitle }: { title: string; subtitle?: string }) {
  return (
    <div className="mb-6">
      <h1 className="text-2xl font-bold text-slate-900">{title}</h1>
      {subtitle && <p className="mt-1 text-sm text-slate-500">{subtitle}</p>}
    </div>
  );
}

export function State({ loading, error, empty }: { loading: boolean; error: string | null; empty: boolean }) {
  if (loading) return <p className="py-10 text-center text-slate-500">Loading…</p>;
  if (error) return <p className="py-10 text-center text-red-600">Could not load: {error}</p>;
  if (empty) return <p className="py-10 text-center text-slate-500">Nothing here yet.</p>;
  return null;
}

export function Tabs<T extends string>({
  value,
  options,
  counts,
  onChange,
}: {
  value: T;
  options: T[];
  counts?: Partial<Record<T, number>>;
  onChange: (v: T) => void;
}) {
  return (
    <div className="mb-4 flex flex-wrap gap-2">
      {options.map((o) => (
        <button
          key={o}
          onClick={() => onChange(o)}
          className={`rounded-full px-3.5 py-1.5 text-sm font-medium transition ${
            value === o ? "bg-sky-700 text-white" : "bg-white text-slate-700 ring-1 ring-slate-200 hover:bg-slate-50"
          }`}
        >
          {label(o)}
          {counts?.[o] !== undefined && <span className="ml-1.5 opacity-70">{counts[o]}</span>}
        </button>
      ))}
    </div>
  );
}
