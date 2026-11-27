#!/usr/bin/env bash
# Builds the web app for /play/ and assembles the whole site in build/site:
#   /            landing page (English)   /ja/   Japanese
#   /privacy/    privacy policy           /play/ the playable web app
# Usage: tool/assemble_site.sh   (then serve build/site, e.g. python3 -m http.server -d build/site 8766)
set -euo pipefail
cd "$(dirname "$0")/.."
python3 tool/build_site.py
flutter build web --release --no-web-resources-cdn --base-href /play/
rm -rf build/site
cp -R site build/site
cp -R build/web build/site/play
echo "OK: build/site"
