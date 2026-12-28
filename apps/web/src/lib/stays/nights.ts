import type { NightCover, Stay } from "@trip/core";

/** Nights in a row spent in the same place; `stays` is empty when nobody booked a bed for them. */
export type NightRun = { start: number; length: number; night: string; stays: Stay[]; color: string };

const RIBBON = ["#1B1036", "#4A1FA0"];

/** The trip's nights as ribbons, hotels in alternating colors. `start` counts nights from the first one. */
export function nightRuns(cover: NightCover[]): NightRun[] {
  const runs: NightRun[] = [];
  let hotels = 0;
  const key = (stays: Stay[]) => stays.map((s) => s.id).join();
  cover.forEach((c, i) => {
    const last = runs.at(-1);
    // Each night without a bed stays on its own, so it can be filled on its own.
    if (last && c.stays.length && key(last.stays) === key(c.stays)) last.length += 1;
    else runs.push({ start: i, length: 1, night: c.night, stays: c.stays, color: c.stays.length ? RIBBON[hotels++ % RIBBON.length] : "" });
  });
  return runs;
}
