"use client";

import { useActionState } from "react";
import { sendMagicLink, type LoginState } from "./actions";

const initial: LoginState = { status: "idle" };

export default function LoginPage() {
  const [state, action, pending] = useActionState(sendMagicLink, initial);

  return (
    <main className="mx-auto flex min-h-dvh max-w-sm flex-col justify-center gap-6 px-4">
      <div className="flex flex-col gap-1">
        <h1 className="font-display text-3xl font-bold">בודפשט בחג המולד</h1>
        <p className="text-muted">נשלח לכם קישור כניסה למייל. אין צורך בסיסמה.</p>
      </div>

      {state.status === "sent" ? (
        <p role="status" className="rounded-xl bg-teal-tint p-4 text-teal-ink">
          אם הכתובת מורשית, קישור כניסה בדרך אליה. פתחו אותו מהמכשיר הזה.
        </p>
      ) : (
        <form action={action} className="flex flex-col gap-3">
          <label htmlFor="email" className="text-sm font-medium">
            מייל
          </label>
          <input
            id="email"
            name="email"
            type="email"
            dir="ltr"
            required
            autoComplete="email"
            className="h-12 rounded-xl border border-line bg-surface px-4 text-left"
          />
          {state.status === "error" && (
            <p role="alert" className="text-sm text-[#8F3414]">
              {state.message}
            </p>
          )}
          <button
            type="submit"
            disabled={pending}
            className="h-12 rounded-xl bg-teal font-bold text-white disabled:opacity-60"
          >
            {pending ? "שולח…" : "שליחת קישור כניסה"}
          </button>
        </form>
      )}
    </main>
  );
}
