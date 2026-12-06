<p align="center">
  <img src="docs/logo.png" alt="WipeMode icon" width="128" height="128">
</p>

<h1 align="center">WipeMode</h1>

<p align="center">
  A small macOS menu bar app that locks the keyboard, trackpad and mouse and blanks every screen,
  so you can clean your Mac without typing, clicking or waking anything by accident.
</p>

<p align="center">
  <a href="https://github.com/felicerosella/WipeMode/actions/workflows/ci.yml"><img src="https://github.com/felicerosella/WipeMode/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="https://scorecard.dev/viewer/?uri=github.com/felicerosella/WipeMode"><img src="https://api.scorecard.dev/projects/github.com/felicerosella/WipeMode/badge" alt="OpenSSF Scorecard"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache--2.0-blue" alt="License: Apache-2.0"></a>
</p>

<p align="center">
  <img src="docs/demo.gif" alt="WipeMode demo: pick a duration and a screen colour, start cleaning mode, hold both Command keys to exit" width="720">
</p>

## Features

- **One shortcut**: press <kbd>⌃</kbd><kbd>⌥</kbd><kbd>⌘</kbd><kbd>K</kbd> or pick *Start Cleaning Mode* from the menu bar.
- **Blocks keyboard, trackpad, mouse and the app area of the Touch Bar**, on every connected display.
- **Black or white screen**: black shows dust, white shows smudges and fingerprints.
- **Timer you choose**: 30 seconds to 5 minutes. The countdown turns orange and beeps 5 seconds before the end.
- **More time without unlocking**: hold both <kbd>⌥</kbd> keys for 1 second to add 30 seconds (10 minutes per session at most).
- **Deliberate exit**: hold both <kbd>⌘</kbd> keys for 3 seconds. A two-handed chord is hard to hit while wiping.
- **Never locks you out**: the timer always ends the session, and because input is only filtered inside the app,
  a crash gives control back immediately.
- **No permissions**: runs in the App Sandbox. No Accessibility, no Input Monitoring, no network access,
  no data collected.
- Optional *Open at Login*.

## Requirements

- macOS 13 Ventura or later, Apple silicon or Intel.

## Installation

1. Download `WipeMode-<version>.zip` from the [latest release](https://github.com/felicerosella/WipeMode/releases/latest)
   and unzip it.
2. Move `WipeMode.app` to `/Applications`.
3. Open it. Release builds are not notarized by Apple yet, so the first launch is blocked:
   open **System Settings → Privacy & Security**, scroll to the message about WipeMode and click **Open Anyway**.

The sparkles icon then appears in the menu bar.

### Verifying a release

Every release ships a `SHA256SUMS` file, an SPDX SBOM and a [Sigstore](https://www.sigstore.dev/) signature
produced by the release workflow. To check that a download was built from this repository:

```sh
shasum -a 256 -c SHA256SUMS --ignore-missing
cosign verify-blob WipeMode-0.1.0.zip \
  --bundle WipeMode-0.1.0.zip.sigstore.json \
  --certificate-identity "https://github.com/felicerosella/WipeMode/.github/workflows/release.yml@refs/tags/v0.1.0" \
  --certificate-oidc-issuer "https://token.actions.githubusercontent.com"
```

## Usage

| Action | How |
| --- | --- |
| Start cleaning mode | <kbd>⌃</kbd><kbd>⌥</kbd><kbd>⌘</kbd><kbd>K</kbd>, or menu bar → *Start Cleaning Mode* |
| Exit | Hold both <kbd>⌘</kbd> keys for 3 seconds, or wait for the timer |
| Add 30 seconds | Hold both <kbd>⌥</kbd> keys for 1 second |
| Change duration | Menu bar → *Duration* |
| Change screen colour | Menu bar → *Screen* |
| Start with macOS | Menu bar → *Open at Login* |

## Building from source

Requires the Swift 5.9 or later toolchain (Xcode 16 or later recommended).

```sh
git clone https://github.com/felicerosella/WipeMode.git
cd WipeMode
make check   # lint, unit tests, universal app bundle
make run     # build and open build/WipeMode.app
```

`make app` accepts `BUNDLE_ID`, `VERSION`, `BUILD` and `SIGN_ID` (default `-`, ad-hoc signing).

## How it works

WipeMode does not install an event tap, so it needs no privacy permission. While a session is active it:

- covers each display with a borderless window above the menu bar and Dock;
- switches the app to kiosk presentation options, which disable app switching, Force Quit, the Apple menu
  and log out;
- drops every keyboard, mouse and gesture event delivered to the app with a local event monitor;
- reads the device-specific modifier bits to detect the left and right <kbd>⌘</kbd> and <kbd>⌥</kbd> keys.

## Known limitations

- Keys handled directly by the system stay active: power button, Touch ID, and brightness, volume and media keys,
  including the Touch Bar Control Strip.
- On some macOS versions the Spotlight or Mission Control shortcuts can still fire. WipeMode takes focus back
  within a fraction of a second and keeps blocking input.
- The global shortcut is fixed to <kbd>⌃</kbd><kbd>⌥</kbd><kbd>⌘</kbd><kbd>K</kbd>. If another app already uses it,
  start from the menu bar.

## Contributing

Bug reports and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) and the
[Code of Conduct](CODE_OF_CONDUCT.md). Report security issues as described in [SECURITY.md](SECURITY.md).

## License

[Apache License 2.0](LICENSE).
