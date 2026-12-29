# Tripalm: mobile app

Flutter app for iOS and Android on the same Supabase project as `apps/web`: same users, trips and data, protected by the same RLS. Hebrew (RTL) and English, "Sunset Pop" look (Rubik; coral `#FF4D6D`, violet `#7B2FF7`, sun `#FFC233`, ink `#1B1036`).

## What's here

- Sign-in: Google (iOS and Android) and Apple (iOS), as native sheets. Each returns an ID token that goes to Supabase `signInWithIdToken` with a nonce. A Google account with the same email as an existing user joins that user, so trips carry over.
- Trip list, then a trip with a bottom tab bar: הטיול (below), לו״ז (days strip, "next up" card on today, the day's stops with travel mode), מאגר (places with category filter and search), מפה and עוד (imports, stays, timeline, expenses, documents, switch trip, sign out).
- הטיול: the trip's home, which the app opens on. It has three states, picked from the trip's dates (`lib/src/home/trip_day.dart`; a night until 04:00 belongs to the day before). Before: countdown, next checklist task, nights without a bed and empty days. During: the stop that is on now with the time left, the next one, the rest of the day, today's documents, spending and tonight's hotel; in the evening the way back and tomorrow. After: recap, who owes whom, places left in the pool. "סיימנו" ends a stop early on this phone only. "מתעכבים" (`lib/src/home/late.dart`) stays longer and moves the day's next stops for everyone, up to the first booked one (a flight, a transfer or a stop with a linked document), says when it gets tight, and can skip the next stop by taking its time off. Opened during a trip, the app skips the trip list. The next stop shows when to leave and how, from the web app's route API (`lib/src/data/legs.dart`): one route at a time, kept on the phone, with a straight-line estimate when there is no route.
- Weather: on הטיול the weather now, each stop's temperature at its own hour, tomorrow in the evening, and before the trip the days in reach; on לו״ז every day's icon and high. A stop gets a line when rain or snow is likely (50% or more) during it, and tapping any weather opens the day by the hour next to its stops. From Open-Meteo, called straight from the phone (no key; free for non-commercial use only, credited where the forecast shows), 16 days ahead, asked again after an hour and kept in the offline cache (`lib/src/data/weather.dart`). Each day uses the city of that night's hotel; a day that moves on shows both cities. The day-before reminder reads the same forecast.
- Adding, from the screen it belongs to. לו״ז: **הוספה ליום N**, and a button in each free gap between two timed stops, open the pool to pick one or more places (nearest first) or make a new one; from a gap they go between its stops, and a single place takes the gap's start time. מאגר: **הוספה למאגר** takes a new place, found by name (the web app's place search) or a Google Maps link, or a TikTok, Instagram or article link (or pasted text) for the web app's import pipeline, which shows its progress and the places found. Expenses and documents are added on their own screens.
- Safety (`lib/src/safety`): the terms everyone agrees to before the app opens, reporting a person, an invitation or something another traveler added, and blocking someone with a choice for each shared trip.
- Settings (from the account circle): language, blocked people, the terms and the privacy policy (pages of the web app) and deleting the account (`lib/src/account`), which also clears everything the app kept on the phone.
- Languages: Hebrew, English, German, Spanish, Brazilian Portuguese (`pt`) and Italian. Every text is in `lib/l10n/app_<code>.arb`, in all six files (run `flutter gen-l10n` after a change); Hebrew is the source and holds the placeholders' types. A new language also needs a value in `LanguagePref`, a row in Settings, `CFBundleLocalizations` in `Info.plist`, `res/values-<code>/strings.xml`, the check on `user_settings.locale` and `apps/web/src/i18n/locales.ts`. Screens read it with `context.l10n`; code outside the screens, such as reminders, uses `l10nProvider`; errors shown to the user extend `AppException`. `test/english_test.dart` fails when Hebrew is written in the code or shows on a screen in English, and when another language misses a text or overflows a screen.
- Sources: a place can be mentioned by several imports. A ready import shows which finds are already in the pool (`lib/src/data/place_match.dart`: same name, a telling word nearby, or the same spot when one name is Hebrew and the other isn't) and which place each will join; the user can change it before saving. A find that joins points its `video_place_candidates` row at the existing place, which stays as it is, and the place's details list every source with its quote and link (`lib/src/data/place_sources.dart`). Typing a place that is already in the pool offers to add a link, a note or a day to it instead.
- Place descriptions: a sentence or two about each place, on its card in the pool and in its details (`lib/src/place/place_about.dart`). Opening the pool or a place asks the web app to write the missing ones, 20 at a time and per language (`POST /api/trips/[tripId]/places/about`, table `place_about`). They come from outside AI, so nothing is sent before the person allows it, separately from imports. A place the AI doesn't know gets no text, and changing a place's name, address or category has it written again.
- מפה: MapLibre on OpenFreeMap tiles (same style as the web, no key). A day shows its stops numbered and joined in order; "כל המאגר" shows every place with a location. Cards along the bottom follow the pins, and each opens directions in Google Maps. **הצגה במפה** in a place's details opens this tab on that place: on the day shown if it is one of its stops, else in "כל המאגר".
- הוצאות: running total in the home currency, the ledger by day, add, edit and delete. Each expense stores the day's ECB rate from Frankfurter (as the web app does), so totals never drift. The summary shows who owes whom (shared expenses split 50/50), totals by payer and category, and each person's name.
- מסמכים: the wallet ("next up", then grouped by kind). Upload a PDF or photo from the phone straight to the private `documents` bucket. Files open in the phone's own viewer (Android `ACTION_VIEW` through a FileProvider, iOS Quick Look; channel `trips/files`). "שמור בטלפון" is the shared `available_offline` flag: every phone keeps a copy in app storage and opens it without signal. Sensitive documents stay hidden until tapped.
- Share to the app (Android): the app is in the system share sheet for text. Sharing a TikTok, Instagram or article link opens a screen that picks the trip (the one open last, else the current or next) and starts the import (channel `trips/share`). iOS needs a share extension, not built yet.
- The app calls the web app's API routes (`WEB_APP_URL`) with the user's Supabase access token as `Authorization: Bearer …`, so the HERE, model and downloader keys stay on the server.
- לינה: the nights bar (which nights have a bed, gaps to fill with a hotel or a night on the way, double bookings), hotel cards by city with dates, address (opens Google Maps), confirmation number (tap to copy), price and payment, linked confirmation PDFs. Add and edit hotels with place search or a Google Maps link. A paid hotel with a price gets its lodging expense, as on the web.
- ציר זמן: the whole trip day by day, timed stops with end times, the walk or ride between them and free time, "any time" items apart.
- Live sync: while a trip is open, Supabase Realtime (`postgres_changes` on places, itinerary_items, stays, expenses, documents, video_imports, video_place_candidates) re-reads what a partner changed. Missed changes are caught when the channel rejoins and when the app returns to the front.
- Offline: trips, schedule, pool, stays, expenses, members and document lists are read through a per-user cache in app storage (`OfflineCache`); when a read fails or takes over 10 seconds the saved copy shows, under a "no connection" banner. Expenses added without signal go to a per-user outbox file with an id made on the phone, show in the ledger as waiting, and are saved (with the rate of their day) every 30 seconds, on resume, and when reads work again.
- Pull to refresh on the lists. Rubik ships in `assets/fonts`, so type works offline.

## Run

Needs Flutter 3.50+ (and Xcode for iOS, Android Studio for Android). The map plugin needs iOS 15.5+, Android API 24+, and Swift Package Manager on for iOS (Flutter's default).

```bash
cd apps/mobile
cp env.example.json env.json                                   # fill in the anon key and the iOS client ID
cp ios/Flutter/GoogleSignIn.example.xcconfig ios/Flutter/GoogleSignIn.xcconfig   # iOS only
flutter pub get
flutter run --dart-define-from-file=env.json
flutter test                                                   # unit + widget tests; goldens in test/goldens
```

Without `env.json` the app opens on a sign-in screen that lists the missing settings.

## One-time setup

**Google Cloud** (project "Trips app", same as the web sign-in): APIs & Services > Credentials > Create OAuth client ID.
- *iOS* client, bundle ID `com.shahar061.trips`. Its client ID goes in `env.json` as `GOOGLE_IOS_CLIENT_ID`, and its "iOS URL scheme" in `ios/Flutter/GoogleSignIn.xcconfig`.
- *Android* client, package `com.shahar061.trips` and the SHA-1 of the test-build key (`keytool -list -v -keystore test-builds.jks`). That key is private: see "Android test builds" below. Add the Play signing key's SHA-1 when the app goes to the Play Store. Android needs no client ID in the app.
- The existing *Web* client stays the `serverClientId` (`GOOGLE_WEB_CLIENT_ID`), because Supabase checks the token is for it.

**Supabase** > Authentication > Sign In / Providers:
- *Google*: add the iOS client ID to "Client IDs" after the web one (comma-separated), so tokens from the iOS client are accepted.
- *Apple*: enable it and add `com.shahar061.trips` to "Client IDs". Native sign-in needs no secret key.

**Apple Developer** (team `25SDULH784`, already set as the Runner target's signing team): the App ID `com.shahar061.trips` is registered with the "Sign in with Apple" capability, matching `ios/Runner/Runner.entitlements`. Xcode creates the development certificate and profile on first build if "Automatically manage signing" is on.

## Android test builds from a phone

`.github/workflows/android-apk.yml` builds a release APK on every push to `main` that touches `apps/mobile`, on every pull request that does, and on demand (Actions > Android APK > Run workflow). Each build is attached to a GitHub pre-release: `android-latest` for `main`, `android-pr-<n>` for a pull request. Open the release on the phone, tap the `.apk` and install it. The workflow needs the repository secret `SUPABASE_ANON_KEY`, the same anon key as the web app. Builds are signed with a private key from the repository secrets `ANDROID_KEYSTORE_BASE64` and `ANDROID_KEYSTORE_PASSWORD` (key alias `testbuilds`), so new versions install over old ones. To sign the same way on a Mac, put the keystore and a `key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`) in `apps/mobile/android/`; both are ignored by Git.

## Store builds

The version people see is `version` in `pubspec.yaml`; raise it for each release. The scripts set the build number. Store builds call the web app at `https://tripalm.app`, because a published app keeps the address it was built with.

**Google Play** takes an app bundle signed with the *upload key*. Google then signs what people download with its own key.
1. Once, on your own computer: `tool/new-upload-key.sh`. The key and its password go to `~/.tripalm`, outside the repository; back that folder up. If it is lost, the Play Console can reset the upload key.
2. `tool/build-bundle.sh` builds `build/app/outputs/bundle/release/app-release.aab` and uploads nothing. Without the upload key an app bundle doesn't build at all, so one signed with the test key can't reach Google Play.
3. To build it on GitHub instead (Actions > Android app bundle > Run workflow), add two repository secrets: `ANDROID_UPLOAD_KEYSTORE_BASE64` (`base64 < ~/.tripalm/upload.jks`) and `ANDROID_UPLOAD_KEYSTORE_PASSWORD` (`storePassword` in `~/.tripalm/upload-key.properties`).
4. After the first upload, copy the SHA-1 of the *app signing key* from the Play Console and add an Android OAuth client with it in Google Cloud. Until then Google sign-in fails in the version from Google Play.

**App Store**: `.github/workflows/ios-testflight.yml` uploads every change on `main` to TestFlight, and a TestFlight build is what goes to review. The app is iPhone only. An update can add iPad later but could not take it away.

**Reviewers** use "App store reviewer sign-in" on the sign-in screen, with an email and password: the stores' review forms ask for a sign-in without a second step. `supabase/review/sample-trip.sql` explains how to make the accounts and gives each a sample trip. The passwords go only in the review forms.

## Usage counts and crash reports

**Usage counts** stay in our database. The app calls `record_usage()` when it opens and when it goes to the background. In the Supabase SQL editor, `select * from usage_weekly();` shows per week: how many people opened the app, new accounts, new trips, and how many of those trips reached a first and a third import. `screen_opens` has the screens. A new screen needs its name added to `record_usage()`; `test/usage_test.dart` fails until it is.

**Crash reports** go from release builds to the Sentry project `tripalm-mobile` (organization `shahar-bb`, stored in the EU; its address is in `lib/src/config.dart`). `lib/src/usage/crash_reports.dart` removes names, emails and trip content from the app's own reports.

People can turn both off in Settings. The stores' privacy forms must say the same as the policy:
- App Store: *Product Interaction*, linked to the person, for analytics; *Crash Data* and *Other Diagnostic Data*, not linked, for app functionality. No tracking.
- Google Play: *App interactions*, for analytics; *Crash logs* and *Diagnostics*, for app functionality. Collection is optional, and nothing is sold.

## Who can get in

The web app's `/auth/callback` turns away emails that aren't in `ALLOWED_EMAILS` or invited to a trip. Native sign-in talks to Supabase directly, so the app can't run that check: anyone can sign in, but RLS shows them only trips they belong to, and they see a "no trips yet" screen. An invitation waits on the trips list until they accept or decline it (`my_invites`, `accept_invite`, `decline_invite`). Apple's "Hide my email" gives a relay address that won't match an invite, so a companion who hides their email needs an invite for that relay address, or should sign in with Google.
