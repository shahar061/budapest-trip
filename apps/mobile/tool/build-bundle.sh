#!/usr/bin/env bash
# Builds the app bundle for Google Play, signed with the upload key (tool/new-upload-key.sh).
# It uploads nothing. GitHub Actions runs the same script (android-bundle.yml).
set -euo pipefail
cd "$(dirname "$0")/.."

[ -f env.json ] || { echo "No env.json (see README.md)." >&2; exit 1; }

# Google Play refuses a build number it has seen, whichever computer it came from, so it is the
# time in minutes: always higher than the last one.
build=$(( $(date +%s) / 60 ))
# Last one wins: a published app keeps calling the address it was built with, so it is our domain.
flutter build appbundle --release --build-number="$build" \
  --dart-define-from-file=env.json --dart-define=WEB_APP_URL=https://tripalm.app

aab=build/app/outputs/bundle/release/app-release.aab
echo "Signed by:"
keytool -printcert -jarfile "$aab" | grep -E 'Owner:|SHA1:'
echo "Built $aab, version $(sed -n 's/^version: \([^+]*\).*/\1/p' pubspec.yaml) ($build)"
