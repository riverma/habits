#!/usr/bin/env bash
# Project rules: offline only, no personal paths, no tracked packages or keys.
set -uo pipefail
cd "$(dirname "$0")/.."
fail=0
bad() { echo "RULE BROKEN: $1" >&2; fail=1; }

# 1. Offline only: no network packages in pubspec, no http use in lib/.
grep -nE '^\s+(http|dio|firebase_[a-z_]*|google_mobile_ads|sentry[a-z_]*):' pubspec.yaml && bad "network package in pubspec.yaml"
grep -rnE "dart:io.*HttpClient|package:http/|WebSocket|XMLHttpRequest|fetch\(" lib && bad "network code in lib/"

# 2. Android main manifest must not request INTERNET (debug/profile may).
grep -n "android.permission.INTERNET" android/app/src/main/AndroidManifest.xml && bad "INTERNET permission in main manifest"

# 3. No CDN or third-party hosts in the web shell or app code.
grep -rnE "https?://(cdn|fonts\.g|www\.gstatic|unpkg|cdnjs|ajax\.)" web lib --include=*.html --include=*.js --include=*.dart && bad "third-party host referenced"

# 4. No personal paths in tracked files (checked against the user running this).
if git rev-parse --git-dir >/dev/null 2>&1; then
  git ls-files -co --exclude-standard -z | xargs -0 grep -InE "/Users/[A-Za-z]|/home/[a-z]+/|C:\\\\Users" 2>/dev/null | grep -v "^tool/check_rules.sh" && bad "personal path in a tracked file"
  git ls-files -co --exclude-standard | grep -iE '\.(apk|ipa|aab|jks|keystore|p12|pem|p8|mobileprovision)$' && bad "package or signing file tracked"
  git ls-files -co --exclude-standard | grep -iE 'Signing\.xcconfig|key\.properties|local\.properties' && bad "signing settings tracked"
fi

# 5. Version strings agree.
pv=$(sed -n 's/^version: \([0-9.]*\)+.*/\1/p' pubspec.yaml)
sv=$(sed -n "s/^const appVersion = '\(.*\)';/\1/p" lib/src/strings.dart)
[ "$pv" = "$sv" ] || bad "pubspec version $pv != strings.dart appVersion $sv"

[ $fail = 0 ] && echo "All rule checks passed."
exit $fail
