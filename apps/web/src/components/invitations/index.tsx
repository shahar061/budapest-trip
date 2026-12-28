import { getTranslations } from "next-intl/server";
import { tripDateRange } from "@/lib/days";
import { listInvitations } from "@/lib/invitations";
import { AnswerForm } from "./answer-form";

/** Trip invitations waiting for the user's answer. Nothing when there are none. */
export async function Invitations() {
  const [t, invitations] = await Promise.all([getTranslations("invitations"), listInvitations()]);
  if (invitations.length === 0) return null;
  return (
    <section className="flex flex-col gap-3">
      <h2 className="font-display text-lg font-bold">{t("title")}</h2>
      <ul className="flex flex-col gap-3">
        {invitations.map((i) => (
          <li key={i.trip_id} className="flex flex-col gap-3 rounded-2xl border-2 border-accent bg-surface p-4 shadow-card">
            <div className="flex flex-col gap-0.5">
              {i.inviter_name && <span className="text-sm text-muted">{t("from", { name: i.inviter_name })}</span>}
              {i.inviter_email && <span dir="ltr" className="self-start text-sm break-all text-muted">{i.inviter_email}</span>}
              <span className="font-display text-lg font-bold">{i.trip_name}</span>
              <span className="text-sm text-muted tabular-nums">{tripDateRange(i.start_date, i.end_date)}</span>
            </div>
            <p className="text-sm text-muted">{t("visible")}</p>
            <AnswerForm tripId={i.trip_id} />
          </li>
        ))}
      </ul>
    </section>
  );
}
