import Link from "next/link";
import { Suspense } from "react";
import { getTranslations } from "next-intl/server";
import { signInWithGoogle } from "./actions";
import { GoogleButton, LoginError } from "./parts";

export default async function LoginPage() {
  const t = await getTranslations();
  return (
    <div className="entry-ground flex min-h-dvh items-center justify-center px-4 py-10">
      <main className="entry-panel flex w-full max-w-sm flex-col gap-6 p-7">
        <div className="flex flex-col gap-1">
          <h1 className="font-display text-3xl font-bold">{t("app.name")}</h1>
          <p className="text-muted">{t("login.subtitle")}</p>
        </div>
        <Suspense fallback={null}>
          <LoginError />
        </Suspense>
        <form action={signInWithGoogle}>
          <GoogleButton />
        </form>
        <p className="text-center text-sm text-muted">
          {t.rich("login.terms", {
            terms: (c) => <Link href="/terms" className="underline">{c}</Link>,
            privacy: (c) => <Link href="/privacy" className="underline">{c}</Link>,
          })}
        </p>
      </main>
    </div>
  );
}
