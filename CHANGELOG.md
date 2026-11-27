# Changelog

All notable changes to this project are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [2.0.1] - 2026-11-27

### Changed
- Settings opens with a quick-navigation bar (Habit configuration, Appearance, About, Backup) that jumps to each section.
- Habit configuration is now the first section of Settings, so adding a habit is easy to find on a fresh install.

## [2.0.0] - 2026-11-26

### Added
- Rewritten in Flutter: one codebase for the web, iOS and Android.
- Ink design system (Paper and Night modes, optional full-range contrast).
- Privacy policy page, iOS privacy manifest, Android and iOS release scripts.
- Renamed to **Hibi** (日々, "day by day").
- English, Japanese (日本語) and Romaji language modes, chosen in Settings.
- Undo button for the last check-in; settings gear replaces the pencil.
- Optional 10-week history grid under each habit, full width on the checklist and Statistics.
- A habit's tick box and the grid turn green when the goal is met.
- Settings Information section: version, license, source, privacy policy and website links.

### Changed
- Delete and import confirmations are shown in the page instead of browser dialogs.
- The footer is gone; its links live in Settings → Information.
- Tally marks are drawn crisply instead of with hand-drawn jitter.

### Compatible
- This is a major release because the app was rewritten from scratch (new name, design and stack), not because data changed.
- Backups (`riverma-habits-*.json`, version 1) import and export unchanged, and the web version reads data saved by the earlier static app.

[Unreleased]: https://github.com/riverma/habits/compare/v2.0.1...HEAD
[2.0.1]: https://github.com/riverma/habits/compare/v2.0.0...v2.0.1
[2.0.0]: https://github.com/riverma/habits/compare/v1.0.1...v2.0.0
[1.0.1]: https://github.com/riverma/habits/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/riverma/habits/releases/tag/v1.0.0
