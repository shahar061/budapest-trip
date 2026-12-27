import nodemailer from "nodemailer";
import { CONTACT_EMAIL } from "@/lib/legal";
import { createAdminClient } from "@/lib/supabase/admin";

type Report = { id: string; created_at: string; kind: string; reason: string };

/** The most reports one email lists; the rest go in the next one. */
const PER_EMAIL = 50;

/**
 * Emails the contact address about reports it hasn't heard of yet, in one email, and marks them.
 * Sent through that Gmail account itself, with an app password. The email says only what kind of
 * thing was reported and why: names and content stay in the database.
 *
 * Returns how many reports it covered. Throws when the email can't be sent; the reports then stay
 * unmarked for the next try. Two calls at once may send the same email twice, never none.
 */
export async function alertNewReports(): Promise<number> {
  const admin = createAdminClient();
  const { data, error } = await admin
    .from("content_reports")
    .select("id, created_at, kind, reason")
    .is("alerted_at", null)
    .is("handled_at", null)
    .order("created_at")
    .limit(PER_EMAIL);
  if (error) throw new Error(`list reports: ${error.message}`);
  const reports = data as Report[];
  if (reports.length === 0) return 0;

  const password = process.env.REPORT_ALERT_GMAIL_APP_PASSWORD;
  if (!password || !CONTACT_EMAIL) throw new Error("REPORT_ALERT_GMAIL_APP_PASSWORD is not set");
  const project = new URL(process.env.NEXT_PUBLIC_SUPABASE_URL!).hostname.split(".")[0];
  await nodemailer
    .createTransport({ service: "gmail", auth: { user: CONTACT_EMAIL, pass: password }, connectionTimeout: 10_000, socketTimeout: 15_000 })
    .sendMail({
      from: CONTACT_EMAIL,
      to: process.env.REPORT_ALERT_TO || CONTACT_EMAIL,
      subject: reports.length === 1 ? "New report to review" : `${reports.length} new reports to review`,
      text: [
        ...reports.map((r) => `${r.created_at.slice(0, 16).replace("T", " ")} UTC: ${r.kind}, ${r.reason} (${r.id})`),
        "",
        `Open them: https://supabase.com/dashboard/project/${project}/sql/new`,
        "select * from content_reports where handled_at is null order by created_at;",
      ].join("\n"),
    });

  const marked = await admin.from("content_reports").update({ alerted_at: new Date().toISOString() }).in("id", reports.map((r) => r.id));
  if (marked.error) throw new Error(`mark reports: ${marked.error.message}`);
  return reports.length;
}
