"use client";

import { useActionState } from "react";
import { useTranslations } from "next-intl";
import { restoreTrip, type TrashState } from "./actions";

export function RestoreButton({ tripId, tripName }: { tripId: string; tripName: string }) {
  const t = useTranslations("trash");
  const [state, action, pending] = useActionState<TrashState, FormData>(restoreTrip.bind(null, tripId), { failed: false });
  return (
    <form action={action} className="flex flex-col items-end gap-1">
      <button type="submit" disabled={pending} aria-label={t("restoreLabel", { name: tripName })}
        className="btn btn-outline h-11 px-4 text-sm">
        {pending ? t("working") : t("restore")}
      </button>
      {state.failed && <p role="alert" className="text-xs font-semibold text-[#a33a17]">{t("failed")}</p>}
    </form>
  );
}
