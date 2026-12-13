# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Fixed

- The session timer and the exit and extend chords now use a monotonic clock. A backwards change of the system
  clock during a session could keep input blocked past the 10-minute cap and stall the exit chord.

## [0.1.0] - 2026-12-06

### Added

- Menu bar app with a global shortcut (Control-Option-Command-K) that starts cleaning mode.
- Cleaning mode blanks every display and blocks keyboard, trackpad, mouse and the app area of the Touch Bar.
- Exit by holding both Command keys for 3 seconds, or when the timer ends.
- Selectable duration (30 seconds to 5 minutes) and +30 seconds by holding both Option keys, capped at 10 minutes.
- Orange countdown and a beep 5 seconds before the end of a session.
- Black or white screen.
- Open at Login.
- Runs in the App Sandbox without Accessibility or Input Monitoring permissions.

[Unreleased]: https://github.com/felicerosella/WipeMode/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/felicerosella/WipeMode/releases/tag/v0.1.0
