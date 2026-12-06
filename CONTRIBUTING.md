# Contributing to WipeMode

Thanks for taking the time to contribute.

## Before you start

- For anything larger than a small fix, open an issue first so we can agree on the approach.
- WipeMode must keep working inside the App Sandbox without Accessibility or Input Monitoring permissions.
  Changes that need extra entitlements or privacy permissions are unlikely to be accepted.
- Never weaken the escape hatches: every session must end when its timer expires, and the timer is capped.

## Development setup

You need macOS 13 or later and the Swift 5.9 or later toolchain (Xcode 16 or later recommended).

```sh
make check   # swift format lint, unit tests, universal app bundle
make run     # build and open the app
make format  # apply swift-format
```

Install the [pre-commit](https://pre-commit.com/) hooks to run the same checks as CI before each commit:

```sh
pre-commit install
```

Logic that does not need AppKit lives in the `WipeModeCore` target and must come with tests in
`Tests/WipeModeCoreTests`. Code that drives windows or events lives in the `WipeMode` target; describe in the pull
request how you tested it by hand.

## Pull requests

- Branch from `main` with a short, typed name: `feat/…`, `fix/…`, `docs/…`, `ci/…`, `refactor/…`.
- Use [Conventional Commits](https://www.conventionalcommits.org/) for commit messages,
  for example `fix: restore presentation options when a session ends`.
- Keep pull requests focused, update `CHANGELOG.md` under *Unreleased*, and make sure CI is green.
- Every source file starts with `// SPDX-License-Identifier: Apache-2.0`.

By contributing you agree that your contributions are licensed under the [Apache License 2.0](LICENSE).

## Releases

Maintainers release by moving the *Unreleased* changelog entries under a new version heading and pushing a signed
tag `vX.Y.Z`. The release workflow builds, signs and publishes the artifacts.
