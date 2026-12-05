"use client";

import { useActionState } from "react";
import { createTrip, type SetupState } from "./actions";

const field = "h-12 rounded-xl border border-line bg-surface px-4";

export default function SetupPage() {
  const [state, action, pending] = useActionState<SetupState, FormData>(createTrip, {});

  return (
    <main className="mx-auto flex min-h-dvh max-w-sm flex-col justify-center gap-6 px-4 py-10">
      <div className="flex flex-col gap-1">
        <h1 className="font-display text-3xl font-bold">יוצרים את הטיול</h1>
        <p className="text-muted">פעם אחת בלבד. אפשר לשנות אחר כך.</p>
      </div>
      <form action={action} className="flex flex-col gap-4">
        <div className="flex flex-col gap-1.5">
          <label htmlFor="name" className="text-sm font-medium">שם הטיול</label>
          <input id="name" name="name" required defaultValue="בודפשט בחג המולד" className={field} />
        </div>
        <div className="grid grid-cols-2 gap-3">
          <div className="flex flex-col gap-1.5">
            <label htmlFor="start" className="text-sm font-medium">יציאה</label>
            <input id="start" name="start" type="date" required defaultValue="2026-12-23" className={field} />
          </div>
          <div className="flex flex-col gap-1.5">
            <label htmlFor="end" className="text-sm font-medium">חזרה</label>
            <input id="end" name="end" type="date" required defaultValue="2026-12-28" className={field} />
          </div>
        </div>
        <div className="flex flex-col gap-1.5">
          <label htmlFor="partner" className="text-sm font-medium">המייל של בת הזוג</label>
          <input id="partner" name="partner" type="email" dir="ltr" className={`${field} text-left`} />
          <span className="text-xs text-muted">היא תצטרף לטיול ברגע שתיכנס עם המייל הזה.</span>
        </div>
        {state.message && <p role="alert" className="text-sm text-[#8F3414]">{state.message}</p>}
        <button type="submit" disabled={pending} className="h-12 rounded-xl bg-teal font-bold text-white disabled:opacity-60">
          {pending ? "יוצר…" : "יצירת הטיול"}
        </button>
      </form>
    </main>
  );
}
