#!/usr/bin/env bash
# Makes the Google Play upload key, once, on the computer of whoever publishes the app.
# The key and its password stay outside the repository; the build finds them through
# android/upload-key.properties, which Git ignores. Keep a copy of the folder somewhere safe.
set -euo pipefail
cd "$(dirname "$0")/.."

dir="${1:-$HOME/.tripalm}"
key="$dir/upload.jks"
props=android/upload-key.properties
[ ! -e "$key" ] || { echo "There already is a key at $key; nothing changed." >&2; exit 1; }
[ ! -e "$props" ] || { echo "There already is a $props; nothing changed." >&2; exit 1; }

umask 077
mkdir -p "$dir"
UPLOAD_PASSWORD=$(openssl rand -hex 24)
export UPLOAD_PASSWORD
keytool -genkeypair -keystore "$key" -storetype PKCS12 -alias upload \
  -keyalg RSA -keysize 4096 -validity 10950 -dname "CN=Tripalm" \
  -storepass:env UPLOAD_PASSWORD -keypass:env UPLOAD_PASSWORD
printf 'storeFile=%s\nstorePassword=%s\nkeyAlias=upload\nkeyPassword=%s\n' \
  "$key" "$UPLOAD_PASSWORD" "$UPLOAD_PASSWORD" > "$props"
cp "$props" "$dir/upload-key.properties"

echo "Made $key. Back up $dir: it holds the key and its password."
echo "Fingerprint of the upload key:"
keytool -list -v -keystore "$key" -storepass:env UPLOAD_PASSWORD | grep 'SHA1:'
