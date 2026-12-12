"use client";

import { useActionState, useState } from "react";
import { createSignInLink, setPassword, type AccessState } from "./actions";

const initial: AccessState = { status: "idle" };
const input = "h-12 rounded-xl border border-line bg-surface px-4 text-left";

export function AccessForms() {
  const [pw, pwAction, pwPending] = useActionState(setPassword, initial);
  const [ln, lnAction, lnPending] = useActionState(createSignInLink, initial);
  const [copied, setCopied] = useState(false);

  return (
    <>
      <form action={pwAction} className="flex flex-col gap-3">
        <h2 className="font-display text-xl font-bold">הסיסמה שלי</h2>
        <label htmlFor="password" className="text-sm font-medium">
          סיסמה חדשה (8 תווים לפחות)
        </label>
        <input id="password" name="password" type="password" dir="ltr" required minLength={8}
          autoComplete="new-password" className={input} />
        {pw.message && (
          <p role={pw.status === "error" ? "alert" : "status"}
            className={pw.status === "error" ? "text-sm text-[#8F3414]" : "text-sm text-teal-ink"}>
            {pw.message}
          </p>
        )}
        <button type="submit" disabled={pwPending} className="btn btn-primary h-12">
          {pwPending ? "שומר…" : "שמירת סיסמה"}
        </button>
      </form>

      <form action={lnAction} className="flex flex-col gap-3">
        <h2 className="font-display text-xl font-bold">קישור כניסה לשותף</h2>
        <p className="text-sm text-muted">יוצר קישור חד-פעמי (תקף לשעה) בלי לשלוח מייל. שלחו אותו בוואטסאפ.</p>
        <label htmlFor="email" className="text-sm font-medium">
          המייל של השותף
        </label>
        <input id="email" name="email" type="email" dir="ltr" required autoComplete="off" className={input} />
        {ln.status === "error" && (
          <p role="alert" className="text-sm text-[#8F3414]">
            {ln.message}
          </p>
        )}
        <button type="submit" disabled={lnPending} className="btn btn-primary h-12">
          {lnPending ? "יוצר…" : "יצירת קישור"}
        </button>
        {ln.link && (
          <div className="flex flex-col gap-2">
            <input readOnly value={ln.link} dir="ltr" className={`${input} text-xs`}
              onFocus={(e) => e.currentTarget.select()} />
            <div className="flex gap-2">
              <button type="button" className="btn h-11 flex-1"
                onClick={async () => {
                  await navigator.clipboard?.writeText(ln.link!).catch(() => {});
                  setCopied(true);
                }}>
                {copied ? "הועתק" : "העתקה"}
              </button>
              <a className="btn h-11 flex-1" target="_blank" rel="noreferrer"
                href={`https://wa.me/?text=${encodeURIComponent(ln.link)}`}>
                וואטסאפ
              </a>
            </div>
          </div>
        )}
      </form>
    </>
  );
}
