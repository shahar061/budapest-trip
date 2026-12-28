import Link from "next/link";
import { getTranslations } from "next-intl/server";
import { listDeletedTrips } from "@/lib/trip";

/** "Recently deleted (2)", shown only while there is something to restore. */
export async function RecentlyDeletedLink() {
  const [t, deleted] = await Promise.all([getTranslations("trash"), listDeletedTrips()]);
  if (deleted.length === 0) return null;
  return (
    <Link href="/trash" className="self-center py-2 text-sm text-muted hover:text-accent">
      {t("link", { count: deleted.length })}
    </Link>
  );
}
