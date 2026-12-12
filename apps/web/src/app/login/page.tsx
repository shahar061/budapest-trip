"use client";

import { useSearchParams } from "next/navigation";
import { Suspense, useActionState, useState } from "react";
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
      <Suspense fallback={null}>
        <LinkError />
      </Suspense>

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

/** Shown when a sign-in link failed (expired, already used), with Supabase's reason for debugging. */
function LinkError() {
  const params = useSearchParams();
  if (params.get("error") !== "link") return null;
  const reason = params.get("reason");
  return (
    <p role="alert" className="rounded-xl bg-[#FBE9E2] p-4 text-sm text-[#8F3414]">
      קישור הכניסה לא עבד (אולי פג תוקפו או שכבר נוצל). בקשו קישור חדש.
      {reason && <span dir="ltr" className="mt-1 block text-xs opacity-80">{reason}</span>}
    </p>
  );
}
