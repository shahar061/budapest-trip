"use client";

import { useActionState, useState } from "react";
import { useTranslations } from "next-intl";
import { deleteTrip, leaveTrip, type TrashState } from "@/app/[locale]/trash/actions";

/**
 * The bottom of the edit page: "Delete trip" for its creator, "Leave trip" for everyone else.
 * The first press opens a confirm panel that says what happens; only its button acts.
 */
export function TripDangerZone({ tripId, tripName, isCreator }: { tripId: string; tripName: string; isCreator: boolean }) {
  const t = useTranslations("trash");
  const [open, setOpen] = useState(false);
  const act = (isCreator ? deleteTrip : leaveTrip).bind(null, tripId);
  const [state, action, pending] = useActionState<TrashState, FormData>(act, { failed: false });
  const kind = isCreator ? "delete" : "leave";

  return (
    <section className="flex flex-col gap-3 border-t border-line pt-5">
      {!open ? (
        <button type="button" onClick={() => setOpen(true)}
          className="btn h-11 border border-[#f3c4b6] bg-[#fdeee9] px-5 text-sm text-[#a33a17] hover:bg-[#fbe2da]">
          {t(`${kind}.button`)}
        </button>
      ) : (
        <form action={action} className="flex flex-col gap-3 rounded-2xl border border-[#f3c4b6] bg-[#fdf4f1] p-4">
          <h2 className="font-display text-lg font-bold">{t(`${kind}.title`, { name: tripName })}</h2>
          <p className="text-sm text-muted">{t(`${kind}.body`)}</p>
          {state.failed && <p role="alert" className="text-sm font-semibold text-[#a33a17]">{t("failed")}</p>}
          <button type="submit" disabled={pending} className="btn btn-danger h-11 px-5 text-sm">
            {pending ? t("working") : t(`${kind}.confirm`)}
          </button>
          <button type="button" onClick={() => setOpen(false)} disabled={pending} className="btn btn-soft h-11 px-5 text-sm">
            {t("cancel")}
          </button>
        </form>
      )}
    </section>
  );
}
