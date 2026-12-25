"use client";

import { useEffect, useState } from "react";
import {
  collection,
  onSnapshot,
  orderBy,
  query,
  where,
  type DocumentData,
  type Query,
  Timestamp,
} from "firebase/firestore";
import { db } from "./firebase";

export type Order = {
  id: string;
  userName: string;
  userEmail: string;
  businessName?: string | null;
  orderType: "retail" | "bulk";
  items: { name: string; qty: number; unitPrice: number }[];
  total: number;
  status: string;
  address: string;
  phone: string;
  paymentId: string;
  createdAt?: Date;
};

export type Dealer = {
  id: string;
  name: string;
  email: string;
  phone: string;
  businessName: string;
  gstNumber: string;
  dealerStatus: "pending" | "approved" | "rejected";
  createdAt?: Date;
};

export type Booking = {
  id: string;
  userName: string;
  phone: string;
  type: string;
  productName: string;
  description: string;
  preferredDate?: Date;
  timeSlot: string;
  address: string;
  lat?: number | null;
  lng?: number | null;
  status: string;
  technician?: string | null;
  createdAt?: Date;
};

export const ORDER_STATUSES = ["placed", "confirmed", "shipped", "delivered", "cancelled"];
export const BOOKING_STATUSES = ["open", "assigned", "in_progress", "resolved", "cancelled"];

/** Converts Firestore Timestamps to Dates so pages can format them. */
function toPlain(id: string, data: DocumentData) {
  const out: Record<string, unknown> = { id };
  for (const [k, v] of Object.entries(data)) {
    out[k] = v instanceof Timestamp ? v.toDate() : v;
  }
  return out;
}

/** Live list from a Firestore query. */
function useLive<T>(q: Query): { rows: T[]; loading: boolean; error: string | null } {
  const [state, setState] = useState<{ rows: T[]; loading: boolean; error: string | null }>({
    rows: [],
    loading: true,
    error: null,
  });
  useEffect(
    () =>
      onSnapshot(
        q,
        (snap) =>
          setState({
            rows: snap.docs.map((d) => toPlain(d.id, d.data()) as T),
            loading: false,
            error: null,
          }),
        (err) => setState({ rows: [], loading: false, error: err.message }),
      ),
    // The query is built once per hook call site below.
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [],
  );
  return state;
}

export const useOrders = () =>
  useLive<Order>(query(collection(db, "orders"), orderBy("createdAt", "desc")));

export const useDealers = () =>
  useLive<Dealer>(query(collection(db, "users"), where("role", "==", "dealer")));

export const useBookings = () =>
  useLive<Booking>(query(collection(db, "serviceBookings"), orderBy("createdAt", "desc")));

const inr = new Intl.NumberFormat("en-IN", { style: "currency", currency: "INR", maximumFractionDigits: 0 });
export const rupees = (n: number) => inr.format(n || 0);

export const fmtDate = (d?: Date) =>
  d ? d.toLocaleString("en-IN", { day: "numeric", month: "short", hour: "numeric", minute: "2-digit" }) : "—";

export const fmtDay = (d?: Date) =>
  d ? d.toLocaleDateString("en-IN", { day: "numeric", month: "short", year: "numeric" }) : "—";

export const label = (s: string) => s.replace(/_/g, " ").replace(/^\w/, (c) => c.toUpperCase());
