# AGENTS.md

Guidance for anyone, human or AI agent, working in this repository. Read [`docs/PROGRESS.md`](./docs/PROGRESS.md) for where the project stands and the design doc in `docs/superpowers/specs/` (once written) for product scope before making changes.

## Project state

Repository rules and docs are set up. The package is scaffolded (`Package.swift`, `Nofy` shows a menu bar item with Quit, `NofyCore` holds the island style and size config, first tests pass). Features follow; see `docs/PROGRESS.md`.

## Stack

- Swift 6, SwiftUI + AppKit, macOS 14 or later, Apple silicon
- Swift Package Manager; no Xcode project (the machine has the Command Line Tools only)
- Targets: `Nofy` (executable app), `NofyCore` (library, all testable logic) and `NofyMediaBridge` (a small C dynamic library, the only code that touches the private MediaRemote framework; it is loaded into Apple's perl, never linked into the app)
- Tests: Swift Testing (`import Testing`)
- Lint and format: `swift format` (ships with the toolchain)
- Packaging: `scripts/build-app.sh` wraps the binary, the app icon and `libNofyMediaBridge.dylib` (in `Contents/Frameworks/`) into `build/Nofy.app`, ad hoc signed
- CI: GitHub Actions. `CI` (one macOS job: lint, build, test, package) and `Security` (gitleaks secret scan, blocking; also weekly)
- Dependency updates: Dependabot, weekly on Monday (Asia/Makassar), for Swift packages and GitHub Actions, PRs into `staging`

## Commands

Run these from the repository root.

| Task | Command |
| --- | --- |
| Build | `swift build` |
| Tests | `scripts/test.sh` (plain `swift test` on a full Xcode; with the Command Line Tools only it fails to find the Swift Testing macros, BUG-001) |
| Lint | `scripts/lint.sh` |
| Format | `swift format --in-place --recursive Sources Tests` |
| Build the .app | `scripts/build-app.sh` |
| Regenerate the app icon | `swift scripts/make-icon.swift` (`Packaging/AppIcon.svg` → `Packaging/AppIcon.icns`) |
| Build and launch | `scripts/run.sh` |
| Clear caches | `scripts/clean-cache.sh` |

CI (lint, build, test, `build-app`) and Security (secret scan) must pass before a PR merges.

## Conventions

- **Swift 6 strict concurrency.** No `@unchecked Sendable` or `nonisolated(unsafe)` without a comment saying why it is safe.
- **No comments unless they explain a non-obvious why.**
- **English UI for now.** User-facing text lives in `Sources/Nofy/Shared/Strings.swift`.
- **Native look.** Follow macOS conventions: system fonts, the menu bar status item, a standard Settings window. The island itself is black in both light and dark mode.
- **Stay out of the way.** The island never takes keyboard focus unless the user clicks into it, passes clicks through outside its shape, hides in full-screen apps, and expands on hover only after the configured delay.
- **Respect Reduce Motion.** Spring animations become fades when the system setting is on.
- **Accessibility.** Every control has a label for VoiceOver, and everything reachable by pointer is reachable by keyboard shortcut.

## Where things live

- App target (windows, panel, status item, SwiftUI views): `Sources/Nofy/`
- Core library (models, settings, providers, policies): `Sources/NofyCore/`
- Policy numbers: `Sources/NofyCore/Config/`
- Tests: `Tests/NofyCoreTests/`
- Packaging (`Info.plist`, entitlements, icon): `Packaging/`
- Scripts: `scripts/`
- Docs: `docs/`

## Workflow

1. Check `docs/PROGRESS.md` and the design doc for the relevant requirement or decision.
2. Implement with tests.
3. Run lint, build and tests before considering work done, then run the app and exercise the change.

## Boundaries

- Do not add dependencies without the user's go-ahead.
- Do not send any user data off the Mac. No network code at all without a design decision recorded in the docs.
- Do not use a private Apple API without isolating it and listing it in `docs/PRIVATE-APIS.md`.
- Do not commit secrets, certificates or provisioning files.
