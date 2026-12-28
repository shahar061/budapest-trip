import type { ReactNode } from "react";
import { CONTACT_EMAIL } from "@/lib/legal";

/** A public page of text: the privacy policy, and how to delete an account. */
export function InfoPage({ title, note, children }: { title: string; note?: string; children: ReactNode }) {
  return (
    <main className="mx-auto flex min-h-dvh max-w-2xl flex-col gap-8 px-5 py-10">
      <header className="flex flex-col gap-1">
        <h1 className="font-display text-3xl font-bold">{title}</h1>
        {note && <p className="text-sm text-muted">{note}</p>}
      </header>
      {children}
    </main>
  );
}

export function InfoSection({ id, title, children }: { id?: string; title: string; children: ReactNode }) {
  return (
    <section id={id} className="flex scroll-mt-6 flex-col gap-3 leading-relaxed">
      <h2 className="font-display text-xl font-bold">{title}</h2>
      {children}
    </section>
  );
}

export function InfoList({ items, ordered }: { items: ReactNode[]; ordered?: boolean }) {
  const List = ordered ? "ol" : "ul";
  return (
    <List className={`flex flex-col gap-2 ps-5 ${ordered ? "list-decimal" : "list-disc"}`}>
      {items.map((item, i) => <li key={i}>{item}</li>)}
    </List>
  );
}

/** The contact address, or a visible gap until it is filled in (lib/legal.ts). */
export function ContactEmail({ subject }: { subject?: string }) {
  if (!CONTACT_EMAIL) return <mark dir="ltr">[contact email]</mark>;
  const query = subject ? `?subject=${encodeURIComponent(subject)}` : "";
  return <a dir="ltr" href={`mailto:${CONTACT_EMAIL}${query}`} className="font-medium text-accent-ink underline">{CONTACT_EMAIL}</a>;
}
