"use client";

import { useActionState } from "react";
import { useTranslations } from "next-intl";
import { answerInvitation, type AnswerState } from "./actions";

export function AnswerForm({ tripId }: { tripId: string }) {
  const t = useTranslations("invitations");
  const [state, action, pending] = useActionState<AnswerState, FormData>(answerInvitation.bind(null, tripId), { failed: false });
  return (
    <form action={action} className="flex flex-col gap-2">
      <div className="flex gap-2">
        <button type="submit" name="answer" value="join" disabled={pending} className="btn btn-primary h-11 flex-1">{t("join")}</button>
        <button type="submit" name="answer" value="decline" disabled={pending} className="btn btn-outline h-11 flex-1">{t("decline")}</button>
      </div>
      {state.failed && <p role="alert" className="text-sm font-semibold text-[#a33a17]">{t("failed")}</p>}
    </form>
  );
}
