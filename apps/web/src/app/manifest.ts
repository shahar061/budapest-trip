import type { MetadataRoute } from "next";

export default function manifest(): MetadataRoute.Manifest {
  return {
    name: "בודפשט בחג המולד",
    short_name: "בודפשט",
    lang: "he",
    dir: "rtl",
    start_url: "/",
    display: "standalone",
    background_color: "#F3F5F8",
    theme_color: "#14213D",
    // TODO(phase 3): add 192/512 PNG icons and a service worker for offline documents.
    icons: [{ src: "/favicon.ico", sizes: "any", type: "image/x-icon" }],
  };
}
