"use client";

import { useIsDesktop } from "@/lib/use-is-desktop";
import { DocsWallet } from "../documents/docs-wallet";
import { StaysScreen } from "./stays-screen";

/** What is booked: the hotels, and on a computer the trip's documents beside them. A phone has a documents tab. */
export function BookingsScreen() {
  const desktop = useIsDesktop();
  return (
    <div className="md:flex md:items-start md:gap-5 md:p-5 lg:gap-6 lg:p-6">
      <div className="min-w-0 md:flex-1"><StaysScreen /></div>
      {desktop && (
        <aside className="sticky top-[88px] max-h-[calc(100dvh-108px)] w-[300px] shrink-0 overflow-y-auto rounded-3xl bg-accent-tint lg:w-[380px]">
          <DocsWallet inPanel />
        </aside>
      )}
    </div>
  );
}
