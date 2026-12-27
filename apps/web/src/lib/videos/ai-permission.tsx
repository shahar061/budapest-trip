"use client";

import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { createClient } from "@/lib/supabase/client";

/** Saves whether outside AI may read this person's imports. Answers whether it was saved. */
export async function saveAiPermission(allowed: boolean): Promise<boolean> {
  const supabase = createClient();
  const { data: claims } = await supabase.auth.getClaims();
  const userId = claims?.claims.sub;
  if (!userId) return false;
  const now = new Date().toISOString();
  const { error } = await supabase
    .from("user_settings")
    .upsert({ user_id: userId, ai_import_allowed_at: allowed ? now : null, updated_at: now });
  if (error) console.error("save ai permission failed", { error: error.message });
  return !error;
}

/** Whether they agreed, or null when it couldn't be read. */
export async function readAiPermission(): Promise<boolean | null> {
  const { data, error } = await createClient().from("user_settings").select("ai_import_allowed_at").maybeSingle();
  return error ? null : !!data?.ai_import_allowed_at;
}

/**
 * Asks before a person's first import goes to outside AI. `ensureAllowed` answers true right away
 * once they have agreed; otherwise it opens `dialog` and waits for the answer. The import route
 * checks the same setting, so this is only the question.
 */
export function useAiPermission(onError: (message: string) => void) {
  const [open, setOpen] = useState(false);
  const answer = useRef<((yes: boolean) => void) | null>(null);

  const ensureAllowed = useCallback(async () => {
    const allowed = await readAiPermission();
    if (allowed) return true;
    if (allowed === null) {
      onError("אין חיבור כרגע. נסו שוב.");
      return false;
    }
    // A second import while the question is open takes its place.
    answer.current?.(false);
    const yes = await new Promise<boolean>((resolve) => {
      answer.current = resolve;
      setOpen(true);
    });
    if (!yes) return false;
    if (await saveAiPermission(true)) return true;
    onError("האישור לא נשמר. בדקו את החיבור ונסו שוב.");
    return false;
  }, [onError]);

  const close = useCallback((yes: boolean) => {
    answer.current?.(yes);
    answer.current = null;
    setOpen(false);
  }, []);

  const dialog = useMemo(() => (open ? <AiPermissionDialog onAnswer={close} /> : null), [open, close]);
  return { ensureAllowed, dialog };
}

/** Keep it true to extract.ts and to the privacy policy. */
const FACTS = [
  ["מה נשלח", "הסרטון והכיתוב שלו, או הכתבה או הטקסט שהדבקת, ויעד הטיול"],
  ["מי מקבל", "OpenRouter ו־Google, שירותי בינה מלאכותית חיצוניים"],
  ["מה לא נשלח", "השם, המייל והמסמכים שלך"],
] as const;

function AiPermissionDialog({ onAnswer }: { onAnswer: (yes: boolean) => void }) {
  const ref = useRef<HTMLDialogElement>(null);
  useEffect(() => ref.current?.showModal(), []);
  return (
    // Escape counts as "not now".
    <dialog ref={ref} onCancel={() => onAnswer(false)} aria-labelledby="ai-permission-title"
      className="m-auto w-[min(26rem,calc(100vw-2rem))] rounded-2xl bg-ground p-5 text-ink shadow-float backdrop:bg-ink/50">
      <h2 id="ai-permission-title" className="font-display text-xl font-bold">לשלוח את זה לבינה מלאכותית?</h2>
      <p className="mt-2 text-sm text-muted">כך נמצא את המקומות. לא כדאי לשלוח תוכן עם פרטים אישיים.</p>
      <dl className="mt-4 flex flex-col gap-3 rounded-2xl border border-line bg-surface p-4 text-sm">
        {FACTS.map(([title, text]) => (
          <div key={title}>
            <dt className="font-bold">{title}</dt>
            <dd className="text-muted">{text}</dd>
          </div>
        ))}
      </dl>
      <div className="mt-4 flex flex-col gap-2">
        <button type="button" onClick={() => onAnswer(true)} className="btn btn-primary h-12 px-4">לאשר ולחפש מקומות</button>
        <button type="button" onClick={() => onAnswer(false)} className="btn btn-soft h-12 px-4">לא עכשיו</button>
      </div>
      <p className="mt-3 text-center text-xs text-muted">
        נשאל פעם אחת. אפשר לשנות בהגדרות.{" "}
        <a href="/privacy?lang=he" target="_blank" className="text-teal-ink underline">מדיניות הפרטיות</a>
      </p>
    </dialog>
  );
}
