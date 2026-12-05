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

/** The rail logo: a sun-yellow tile on navy. `inset` keeps a maskable icon inside its safe zone. */
export function Mark({ size, inset }: { size: number; inset: number }) {
  const tile = size * (1 - inset * 2);
  return (
    <div style={{ width: "100%", height: "100%", display: "flex", alignItems: "center", justifyContent: "center", background: "#14213D" }}>
      <div style={{
        width: tile, height: tile, borderRadius: tile * 0.22, background: "#F5B800", color: "#14213D",
        display: "flex", alignItems: "center", justifyContent: "center", fontSize: tile * 0.34, fontWeight: 700,
        letterSpacing: -tile * 0.01,
      }}>
        BUD
      </div>
    </div>
  );
}
