#!/usr/bin/env bash
# Builds a signed release APK from the committed HEAD.
#
# Needs one environment variable:
#   HABITS_SIGNING_PROPERTIES  a settings file with storeFile, storePassword,
#                              keyAlias, keyPassword
# The expected signer fingerprint is read from tool/android_cert_sha256.txt
# (published on the website) or from HABITS_EXPECT_CERT_SHA256.
#
# Fails closed: it never produces a release signed with the debug key.
set -euo pipefail

cd "$(dirname "$0")/.."
REPO="$PWD"
APP=Hibi
WORK="/tmp/habits-android-build"
OUT="${1:-$REPO/build/release}"

: "${HABITS_SIGNING_PROPERTIES:?Set HABITS_SIGNING_PROPERTIES to the signing settings file.}"
PROPS="$HABITS_SIGNING_PROPERTIES"

# Settings files are kept at mode 000 at rest: unlock now, lock again on exit.
KEYSTORE=""
lock() { chmod 000 "$PROPS" 2>/dev/null || true; [ -n "$KEYSTORE" ] && chmod 000 "$KEYSTORE" 2>/dev/null || true; rm -rf "$WORK"; }
trap lock EXIT
chmod 600 "$PROPS"
KEYSTORE="$(sed -n 's/^storeFile=//p' "$PROPS")"
[ -n "$KEYSTORE" ] || { echo "storeFile missing from the signing settings." >&2; exit 1; }
chmod 600 "$KEYSTORE"

EXPECT="${HABITS_EXPECT_CERT_SHA256:-}"
[ -z "$EXPECT" ] && [ -f tool/android_cert_sha256.txt ] && EXPECT="$(tr -d ' :\n' < tool/android_cert_sha256.txt | tr 'A-F' 'a-f')"
[ -n "$EXPECT" ] || { echo "No expected signer fingerprint (tool/android_cert_sha256.txt)." >&2; exit 1; }

[ -z "$(git status --porcelain)" ] || { echo "Working tree is not clean: commit first (the build uses HEAD)." >&2; exit 1; }

# Build from a clean export in a neutral folder so no home path is recorded.
rm -rf "$WORK"; mkdir -p "$WORK"
git archive HEAD | tar -x -C "$WORK"
( cd "$WORK" && flutter pub get >/dev/null && flutter build apk --release --no-tree-shake-icons >/dev/null )

mkdir -p "$OUT"
APK="$OUT/$APP.apk"
cp "$WORK/build/app/outputs/flutter-apk/app-release.apk" "$APK"
( cd "$OUT" && shasum -a 256 "$APP.apk" > "$APP.apk.sha256" )

# Verify who signed it.
# apksigner and keytool need a JDK. Use JAVA_HOME if set, else a Homebrew JDK 17.
if ! command -v java >/dev/null 2>&1 || ! java -version >/dev/null 2>&1; then
  for J in "${JAVA_HOME:-}" /opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home /usr/local/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home; do
    [ -n "$J" ] && [ -x "$J/bin/java" ] && { export JAVA_HOME="$J"; export PATH="$J/bin:$PATH"; break; }
  done
fi
APKSIGNER="$(ls -d "${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"/build-tools/*/apksigner 2>/dev/null | sort -V | tail -1)"
[ -x "$APKSIGNER" ] || { echo "apksigner not found (install Android SDK Build-Tools)." >&2; exit 1; }
GOT="$("$APKSIGNER" verify --print-certs "$APK" | sed -n 's/.*certificate SHA-256 digest: //p' | head -1)"
if [ "$GOT" != "$EXPECT" ]; then
  rm -f "$APK" "$APK.sha256"
  echo "Signer fingerprint mismatch. Expected $EXPECT, got $GOT. APK deleted." >&2
  exit 1
fi

# Scan the artefact for personal paths.
SCAN="$(mktemp -d)"
unzip -qo "$APK" -d "$SCAN"
if grep -rlaE "/Users/|/home/[a-z]" "$SCAN" >/dev/null; then
  rm -rf "$SCAN" "$APK" "$APK.sha256"
  echo "The APK contains a user path. APK deleted." >&2
  exit 1
fi
rm -rf "$SCAN"
echo "OK: $APK"; cat "$OUT/$APP.apk.sha256"; echo "signer: $GOT"
