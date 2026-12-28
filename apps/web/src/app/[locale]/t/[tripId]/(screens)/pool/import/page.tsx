import { Suspense } from "react";
import { WithVideos } from "../../videos/with-videos";
import { VideoShareScreen } from "./video-share-screen";

/** Phone import screen, reached from the pool tab (and from the OS share sheet on Android). */
export default function Page({ params, searchParams }: PageProps<"/[locale]/t/[tripId]/pool/import">) {
  return (
    <Suspense fallback={<div className="h-16 border-b border-line bg-surface md:hidden" aria-hidden="true" />}>
      <WithVideos params={params}>
        <SharedLink searchParams={searchParams} />
      </WithVideos>
    </Suspense>
  );
}

async function SharedLink({ searchParams }: Pick<PageProps<"/[locale]/t/[tripId]/pool/import">, "searchParams">) {
  const sp = await searchParams;
  const first = (v: string | string[] | undefined) => (Array.isArray(v) ? v[0] : v) ?? "";
  // Share sheets put the link in `url` or somewhere inside `text`.
  const shared = first(sp.url) || first(sp.text).match(/https?:\/\/\S+/)?.[0] || "";
  return <VideoShareScreen sharedUrl={shared} />;
}
