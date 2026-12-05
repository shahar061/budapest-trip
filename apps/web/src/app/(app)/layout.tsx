import { OfflineIndicator, ServiceWorker } from "@/components/pwa";
import { NavRail, TabBar } from "./nav";

export default function AppLayout({ children }: LayoutProps<"/">) {
  return (
    <div className="flex min-h-dvh">
      <NavRail />
      <div className="flex min-w-0 flex-1 flex-col pb-[calc(68px+env(safe-area-inset-bottom))] md:pb-0">{children}</div>
      <TabBar />
      <OfflineIndicator />
      <ServiceWorker />
    </div>
  );
}
