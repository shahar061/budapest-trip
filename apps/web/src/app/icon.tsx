import { ImageResponse } from "next/og";

/** Home-screen icons for the manifest: /icon/192, /icon/512 and a full-bleed maskable 512. */
export function generateImageMetadata() {
  return [
    { id: "192", size: { width: 192, height: 192 }, contentType: "image/png" },
    { id: "512", size: { width: 512, height: 512 }, contentType: "image/png" },
    { id: "maskable", size: { width: 512, height: 512 }, contentType: "image/png" },
  ];
}

export default async function Icon({ id }: { id: Promise<string | number> }) {
  const which = String(await id);
  const px = which === "192" ? 192 : 512;
  return new ImageResponse(<Mark size={px} inset={which === "maskable" ? 0.2 : 0.1} />, { width: px, height: px });
}

/** A plane seen from above, nose up (Material "flight" glyph, 24×24). */
const PLANE =
  "M21 16v-2l-8-5V3.5c0-.83-.67-1.5-1.5-1.5S10 2.67 10 3.5V9l-8 5v2l8-2.5V19l-2 1.5V22l3.5-1 3.5 1v-1.5L13 19v-5.5l8 2.5z";

/** The rail logo: a sun-yellow tile on navy. `inset` keeps a maskable icon inside its safe zone. */
export function Mark({ size, inset }: { size: number; inset: number }) {
  const tile = size * (1 - inset * 2);
  return (
    <div style={{ width: "100%", height: "100%", display: "flex", alignItems: "center", justifyContent: "center", background: "#14213D" }}>
      <div style={{
        width: tile, height: tile, borderRadius: tile * 0.22, background: "#F5B800", color: "#14213D",
        display: "flex", alignItems: "center", justifyContent: "center",
      }}>
        <svg width={tile * 0.62} height={tile * 0.62} viewBox="0 0 24 24" style={{ transform: "rotate(-45deg)" }}>
          <path fill="#14213D" d={PLANE} />
        </svg>
      </div>
    </div>
  );
}
