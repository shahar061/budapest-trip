import { Suspense } from "react";
import { WithVideos } from "./with-videos";
import { VideosScreen } from "./videos-screen";

export default function Page({ params }: PageProps<"/[locale]/t/[tripId]/videos">) {
  return (
    <Suspense fallback={<div className="h-16 border-b border-line bg-surface md:hidden" aria-hidden="true" />}>
      <WithVideos params={params}>
        <VideosScreen />
      </WithVideos>
    </Suspense>
  );
}
