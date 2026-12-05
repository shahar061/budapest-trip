export function ComingSoon({ title, phase, children }: { title: string; phase: string; children: React.ReactNode }) {
  return (
    <>
      <header className="border-b border-line bg-surface px-4 py-4 md:px-5">
        <h1 className="font-display text-xl font-bold">{title}</h1>
      </header>
      <section className="flex flex-1 flex-col items-center justify-center gap-2 p-8 text-center">
        <span className="rounded-full bg-sun-tint px-3 py-0.5 text-xs font-medium text-sun-ink">{phase}</span>
        <p className="max-w-sm text-muted">{children}</p>
      </section>
    </>
  );
}
