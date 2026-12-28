"use client";

import { useIsDesktop } from "@/lib/use-is-desktop";
import { DocsPanel } from "../documents/docs-panel";
import { StaysScreen } from "./stays-screen";

/** What is booked: the hotels, and on a computer the trip's documents beside them. A phone has a documents tab. */
export function BookingsScreen() {
  const desktop = useIsDesktop();
  return (
    <div className="md:flex md:items-start md:gap-5 md:px-5 md:pb-8 lg:gap-8 lg:px-7">
      <div className="min-w-0 md:flex-1"><StaysScreen /></div>
      {desktop && (
        <aside className="sticky top-4 z-10 -mt-[60px] max-h-[calc(100dvh-32px)] w-[260px] shrink-0 overflow-y-auto rounded-[20px] shadow-float lg:w-[384px]">
          <DocsPanel />
        </aside>
      )}
    </div>
  );
}
