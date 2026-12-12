import { Suspense } from "react";
import { confirmSignIn } from "./actions";

/**
 * Landing page of a sign-in link made at /access. The token is used only when the button is
 * pressed: chat apps (WhatsApp, Telegram) open links to build a preview, and a GET that verified
 * the token would spend it before the person ever tapped it.
 */
export default function ConfirmPage({ searchParams }: { searchParams: Promise<{ token_hash?: string; type?: string }> }) {
  return (
    <div className="entry-ground flex min-h-dvh items-center justify-center px-4 py-10">
      <main className="entry-panel flex w-full max-w-sm flex-col gap-6 p-7">
        <div className="flex flex-col gap-1">
          <h1 className="font-display text-3xl font-bold">הטיולים שלנו</h1>
          <p className="text-muted">קיבלתם קישור כניסה. לחצו כדי להיכנס.</p>
        </div>
        <Suspense fallback={null}>
          <ConfirmForm searchParams={searchParams} />
        </Suspense>
      </main>
    </div>
  );
}

async function ConfirmForm({ searchParams }: { searchParams: Promise<{ token_hash?: string; type?: string }> }) {
  const { token_hash = "", type = "magiclink" } = await searchParams;
  return (
    <form action={confirmSignIn} className="flex flex-col gap-3">
      <input type="hidden" name="token_hash" value={token_hash} />
      <input type="hidden" name="type" value={type} />
      <button type="submit" className="btn btn-primary h-12">
        כניסה
      </button>
    </form>
  );
}
