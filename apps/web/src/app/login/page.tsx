"use client";

import { useActionState, useState } from "react";
import { sendMagicLink, signInWithPassword, type LoginState } from "./actions";

const initial: LoginState = { status: "idle" };

export default function LoginPage() {
  const [state, action, pending] = useActionState(sendMagicLink, initial);
  const [pwState, pwAction, pwPending] = useActionState(signInWithPassword, initial);
  const [withPassword, setWithPassword] = useState(false);

  return (
    <div className="entry-ground flex min-h-dvh items-center justify-center px-4 py-10">
    <main className="entry-panel flex w-full max-w-sm flex-col gap-6 p-7">
      <div className="flex flex-col gap-1">
        <h1 className="font-display text-3xl font-bold">הטיולים שלנו</h1>
        <p className="text-muted">נשלח לכם קישור כניסה למייל. אין צורך בסיסמה.</p>
      </div>

      {withPassword ? (
        <form action={pwAction} className="flex flex-col gap-3">
          <label htmlFor="pw-email" className="text-sm font-medium">
            מייל
          </label>
          <input id="pw-email" name="email" type="email" dir="ltr" required autoComplete="email"
            className="h-12 rounded-xl border border-line bg-surface px-4 text-left" />
          <label htmlFor="pw-password" className="text-sm font-medium">
            סיסמה
          </label>
          <input id="pw-password" name="password" type="password" dir="ltr" required autoComplete="current-password"
            className="h-12 rounded-xl border border-line bg-surface px-4 text-left" />
          {pwState.status === "error" && (
            <p role="alert" className="text-sm text-[#8F3414]">
              {pwState.message}
            </p>
          )}
          <button type="submit" disabled={pwPending} className="btn btn-primary h-12">
            {pwPending ? "נכנס…" : "כניסה"}
          </button>
        </form>
      ) : state.status === "sent" ? (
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
            className="btn btn-primary h-12"
          >
            {pending ? "שולח…" : "שליחת קישור כניסה"}
          </button>
        </form>
      )}

      <button type="button" onClick={() => setWithPassword((v) => !v)} className="text-sm text-muted underline">
        {withPassword ? "כניסה עם קישור במייל" : "כניסה עם סיסמה"}
      </button>
    </main>
    </div>
  );
}
