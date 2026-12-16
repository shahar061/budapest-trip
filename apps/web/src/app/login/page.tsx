import { Suspense } from "react";
import { signInWithGoogle } from "./actions";
import { GoogleButton, LoginError } from "./parts";

export default function LoginPage() {
  return (
    <div className="entry-ground flex min-h-dvh items-center justify-center px-4 py-10">
      <main className="entry-panel flex w-full max-w-sm flex-col gap-6 p-7">
        <div className="flex flex-col gap-1">
          <h1 className="font-display text-3xl font-bold">הטיולים שלנו</h1>
          <p className="text-muted">נכנסים עם חשבון Google.</p>
        </div>
        <Suspense fallback={null}>
          <LoginError />
        </Suspense>
        <form action={signInWithGoogle}>
          <GoogleButton />
        </form>
      </main>
    </div>
  );
}
