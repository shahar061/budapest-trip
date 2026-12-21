# App icon: "Beach at sunset"

Sources for the app icon (picked 2026-12-21 from the icon concepts canvas).

- `app-icon.svg`: the 1024×1024 icon. iOS `AppIcon.appiconset`, the Android legacy `ic_launcher.png`, the web manifest icons, `apple-icon.png` and `favicon.ico` are rendered from it.
- `app-icon-adaptive.svg`: the same scene with sky, sea and sand carried past the edges, so the icon sits in the middle two thirds. It is the Android adaptive-icon foreground (`ic_launcher_foreground.png`, 108 dp) and the web maskable icon, so any launcher mask crops into scenery.

Colours are the app's Sunset Pop palette (violet `#7B2FF7`, coral `#FF4D6D`, sun `#FFC233`, cream `#FFF6F1`) plus mint `#0E8A5F` for the palm leaves.

To change the icon, edit the SVGs and render each PNG size again from them (any SVG renderer; iOS icons must be opaque, with no alpha channel).
