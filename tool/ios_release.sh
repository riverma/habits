#!/usr/bin/env bash
# Builds a signed iOS .ipa from the committed HEAD, ready for Transporter.
#
# Needs one environment variable:
#   HABITS_IOS_SIGNING  an .xcconfig file that sets DEVELOPMENT_TEAM
# Remember: the build number after "+" in pubspec.yaml must go up with every
# upload (commit the bump before running this).
set -euo pipefail

cd "$(dirname "$0")/.."
REPO="$PWD"
WORK="/tmp/habits-ios-build"
OUT="${1:-$REPO/build/release}"

: "${HABITS_IOS_SIGNING:?Set HABITS_IOS_SIGNING to the iOS signing settings file.}"

lock() { chmod 000 "$HABITS_IOS_SIGNING" 2>/dev/null || true; rm -rf "$WORK"; }
trap lock EXIT
chmod 600 "$HABITS_IOS_SIGNING"

[ -z "$(git status --porcelain)" ] || { echo "Working tree is not clean: commit first (the build uses HEAD)." >&2; exit 1; }

rm -rf "$WORK"; mkdir -p "$WORK"
git archive HEAD | tar -x -C "$WORK"
cp "$HABITS_IOS_SIGNING" "$WORK/ios/Flutter/Signing.xcconfig"
( cd "$WORK" && flutter pub get >/dev/null && flutter build ipa --release --no-tree-shake-icons )

mkdir -p "$OUT"
cp "$WORK"/build/ios/ipa/*.ipa "$OUT/Hibi.ipa"

# Debug symbols (Symbols/) record the build machine's package-cache paths and
# are optional for App Store upload, so remove them.
zip -qd "$OUT/Hibi.ipa" 'Symbols/*' >/dev/null 2>&1 || true

# Scan the extracted contents (a streamed scan can silently miss data).
SCAN="$(mktemp -d)"
unzip -q "$OUT/Hibi.ipa" -d "$SCAN"
if grep -rlaE "/Users/|/home/[a-z]" "$SCAN" >/dev/null; then
  rm -rf "$SCAN" "$OUT/Hibi.ipa"
  echo "The IPA contains a user path. IPA deleted." >&2
  exit 1
fi
rm -rf "$SCAN"
echo "OK: $OUT/Hibi.ipa"
