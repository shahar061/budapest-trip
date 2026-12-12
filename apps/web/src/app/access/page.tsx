import Link from "next/link";
import { Suspense } from "react";
import { AccessForms } from "./access-forms";

/** Sign-in without email: a hand-delivered sign-in link for a companion, and a password for yourself. */
export default function AccessPage({ searchParams }: { searchParams: Promise<{ welcome?: string }> }) {
  return (
    <div className="entry-ground flex min-h-dvh items-center justify-center px-4 py-10">
      <main className="entry-panel flex w-full max-w-sm flex-col gap-6 p-7">
        <div className="flex flex-col gap-1">
          <h1 className="font-display text-3xl font-bold">כניסה בלי מייל</h1>
          <Suspense fallback={null}>
            <Welcome searchParams={searchParams} />
          </Suspense>
        </div>
        <AccessForms />
        <Link href="/" className="btn h-12">
          לטיולים
        </Link>
      </main>
    </div>
  );
}

async function Welcome({ searchParams }: { searchParams: Promise<{ welcome?: string }> }) {
  const { welcome } = await searchParams;
  if (!welcome) return null;
  return (
    <p role="status" className="rounded-xl bg-teal-tint p-4 text-teal-ink">
      נכנסתם! כדי לא להזדקק לקישור בפעם הבאה, קבעו סיסמה כאן.
    </p>
  );
}
