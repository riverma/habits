<!-- markdownlint-disable MD033 MD041 -->
<hr>

<div align="center">

<img src="web/icons/Icon-192.png" width="96" alt="Hibi app icon: a tally group of five">

<h1 align="center">Hibi</h1>

</div>

<pre align="center">A pocket habit checklist: tally your day, see your streaks.</pre>

[![License: AGPL v3](https://img.shields.io/badge/License-AGPL_v3-blue.svg)](./LICENSE) [![Latest release](https://img.shields.io/github/v/release/riverma/habits)](https://github.com/riverma/habits/releases) [![CI](https://github.com/riverma/habits/actions/workflows/ci.yml/badge.svg)](https://github.com/riverma/habits/actions/workflows/ci.yml) [![SLIM](https://img.shields.io/badge/Best%20Practices%20from-SLIM-blue)](https://nasa-ammos.github.io/slim/)

<img src="docs/screenshot.png" width="360" alt="Screenshot of the Hibi checklist with four sample habits, tally marks and two goals reached in green">

Hibi (日々, "day by day") is a checklist for things you do more than once a day or once a day. Tap a habit to add a tally mark, long-press to take one away, and set a daily goal for each. Statistics show pass rate, streaks and a 10-week heatmap. Everything stays on your device: no account, no tracking, works offline.

It is written in Flutter, so one codebase builds the website, the iOS app and the Android app. The design follows the [Ink design system](https://ink-design.riverma.com/): grays only, no animation, large touch targets, Paper and Night modes.

[Website](https://hibi.riverma.com) | [Play online](https://hibi.riverma.com/play/) | [Privacy](https://hibi.riverma.com/privacy/) | [Releases](https://github.com/riverma/habits/releases) | [Issue Tracker](https://github.com/riverma/habits/issues)

## Features

* Daily checklist with tally marks (groups of five), tap to add and long-press to subtract
* Per-habit daily goal, optional "when or trigger" note, reorder and delete
* Browse any past day; "Back to today" returns you
* Statistics: overall pass rate, per-habit pass rate, current and longest streak, total reps, average per day, tracked days, and a 10-week heatmap
* Backup: export and import a JSON file (compatible with backups from the original web app)
* Paper, Night and System modes, plus a full-range (maximum contrast) option
* Private and offline: no data collected, no network needed

## Contents

* [Quick Start](#quick-start)
* [Changelog](#changelog)
* [FAQ](#frequently-asked-questions-faq)
* [Contributing Guide](#contributing)
* [License](#license)
* [Support](#support)

## Quick Start

### Requirements

* [Flutter](https://docs.flutter.dev/get-started/install) 3.47 or newer (Dart 3.13+)
* For iOS: Xcode and an Apple Developer account (only to run on a device or ship)
* For Android: the Android SDK
* Node.js is only needed to regenerate the compatibility test fixture (optional)

### Setup Instructions

1. Clone the repository: `git clone https://github.com/riverma/habits.git && cd habits`
2. Fetch packages: `flutter pub get`

### Run Instructions

1. Web: `flutter run -d chrome`
2. iOS or Android: connect a device or start a simulator, then `flutter run`

### Usage Examples

* Press **Add habit** at the bottom of the main page, name it and give it a daily goal, then **Save**. Back on the checklist, tap a habit's count box to log it. Long-press, or use the undo button, to take one back.
* The pencil icon opens **Edit habits**: drag the handle to reorder, tick habits and press **Remove** to remove several at once (it asks first, and past history stays in your data), or tap a habit to change its name, note or goal.
* The chart icon opens statistics. Turn on the history grid in Settings → Appearance to see it, with a legend, under every habit.
* The gear icon opens Settings: Appearance (theme, language, full-range contrast, history grid), Backup, and About (version, license, source, privacy policy, website).
* Settings → Backup: **Export backup** saves `riverma-habits-YYYY-MM-DD.json`; **Import backup** restores one (it asks before replacing your data).
* Opening the web app with `#edit` (Edit habits) or `#stats` jumps straight to that screen.

### Build Instructions

1. Web and site: `tool/assemble_site.sh` (builds the app for `/play/` and assembles the landing pages and privacy policy into `build/site`; fonts and engine are bundled, nothing loads from a CDN). Preview with `python3 -m http.server -d build/site 8766`.
2. Android (debug-signed, for trying it out): `flutter build apk --release`. Signed release: `tool/android_release.sh` writes `build/release/Hibi.apk` and its checksum.
3. iOS: `flutter build ios --release --no-codesign`
4. Signed release builds use `tool/android_release.sh` and `tool/ios_release.sh`. They read their signing settings from the environment variables `HABITS_SIGNING_PROPERTIES` (Android settings file with `storeFile`, `storePassword`, `keyAlias`, `keyPassword`) and `HABITS_IOS_SIGNING` (an `.xcconfig` that sets `DEVELOPMENT_TEAM`). Without them, Android builds fall back to the debug key and the scripts refuse to run.

### Test Instructions

1. `flutter analyze`
2. `flutter test` (backup compatibility, statistics parity with the original web app, store behaviour, and layout at small phone, iPad and large-text sizes)
3. `tool/check_rules.sh` (offline-only and hygiene checks)

## Changelog

See our [CHANGELOG.md](CHANGELOG.md) for a history of our changes.

See our [releases page](https://github.com/riverma/habits/releases) for our key versioned releases.

## Frequently Asked Questions (FAQ)

1. Can I move my data between the web app and the phone apps?
   - Yes. Hibi doesn't host any data. Use **Export backup** on one device and **Import backup** on the other.
2. Does it collect anything?
   - No. There is no account, analytics or network use. See the [privacy policy](https://hibi.riverma.com/privacy/).
3. Why is it almost all gray?
   - The Ink design system uses grays only. The one exception is a subdued green that marks a goal as met.

## Contributing

1. Open an issue describing the change (use the bug report or feature forms).
2. [Fork](https://github.com/riverma/habits/fork) this repo and make your change in your fork.
3. Run `flutter analyze`, `flutter test` and `tool/check_rules.sh`.
4. Open a pull request.

Please keep the app offline-only: no CDNs, analytics, or network SDKs.

## License

See our: [LICENSE](LICENSE). Bundled fonts (Lora, Atkinson Hyperlegible Next) are under the SIL Open Font License; their texts are in `assets/fonts/`.

## Support

Key point of contact: [@riverma](https://github.com/riverma)
