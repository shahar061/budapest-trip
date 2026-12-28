"use client";

import { useRouter } from "next/navigation";
import { useEffect } from "react";
import { useOnline } from "@/lib/offline/use-online";
import { useIsDesktop } from "@/lib/use-is-desktop";
import { useTripHref } from "@/lib/use-trip-path";
import { DocsWallet } from "./docs-wallet";

/** The documents on a phone. On a computer they are part of the Bookings screen, so this address leads there. */
export function DocumentsScreen() {
  const desktop = useIsDesktop();
  const online = useOnline();
  const router = useRouter();
  const bookings = useTripHref()("/stays");
  // Offline, the copy of this page saved on the device is the one sure to open.
  const leave = desktop && online;
  useEffect(() => {
    if (leave) router.replace(bookings);
  }, [leave, router, bookings]);
  return leave ? null : <DocsWallet />;
}
