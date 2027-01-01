# Nofy v1 design

Status: **draft, waiting for the owner's approval.** Mockup: https://claude.ai/artifact/1pWbSVaqrarMr1ejHTSSr3 (private to the owner's claude.ai account). Decisions in `docs/design/README.md`.

## Goal

A native macOS menu bar app that shows a Dynamic Island–style pill at the top center of screens without a notch (Mac mini, Mac Studio, external displays). Swift 6, SwiftUI + AppKit, macOS 14+, Apple silicon.

## Scope of v1

1. **Floating pill** at the top center of the chosen display, over the menu bar.
2. **Expand** on hover after a delay, or on click (setting).
3. **Now Playing** tab: artwork, title, artist, progress, previous / play-pause / next.
4. **Shelf** tab: drop files in, drag them out again.
5. **Clipboard** tab: history of copied text, in memory only.
6. **Menu bar item** with: Show island, Open shelf, Clipboard history, Settings, Quit.
7. **Settings window**.

Out of scope for v1: volume and brightness pop-up, focus timer, notifications, calendar, moving aside for app menus (see `docs/PROGRESS.md`, Later).

## Island style (setting)

Status note, 2026-12-13: the Floating style (a few points below the top edge, fully rounded, soft shadow) and the setting were removed; the owner did not like it. The island is always Attached: it touches the top edge and only the bottom corners are rounded, like a notch.

## Behaviour

- Black in light and dark mode.
- Idle: slim pill, about the height of the menu bar, so it never covers window content. Whether it hides completely when nothing is happening is **open** (see below).
- Never takes keyboard focus unless the user clicks into it; passes clicks through outside its shape; hides in full-screen apps (setting).
- Expands only after the hover delay. With Reduce Motion on, spring animations become fades.
- Every control has a VoiceOver label.

## Settings

Which display; expand on hover or click; hover delay; one switch per feature (Now Playing, Shelf, Clipboard); hide in full-screen apps; open at login. All through one `Settings` store in `NofyCore` backed by `UserDefaults`.

## Sizes (draft numbers, to be fixed in `Sources/NofyCore/Config/`)

| Item | Value |
| --- | --- |
| Idle pill | 130 × 28 pt |
| Expanded panel | 640 × 288 pt, corner radius 32 (V02 dock design, v2 spec) |
| Hover delay default | 300 ms |

## Privacy and permissions

Nothing leaves the Mac; no network code. Clipboard history skips items marked concealed or transient and is never written to disk unless a setting says so. Permissions are listed in `docs/PERMISSIONS.md`.

## Open questions

1. Idle: stay visible but slim (drawn in the mockup), or hide completely when nothing is happening?
2. Now Playing source on macOS 27.2: private MediaRemote or AppleScript for Music and Spotify. Decided by the spike in `docs/spikes/todo/now-playing-source.md`. (2027-01-01 status note: the spike now lives in `docs/spikes/in-progress/now-playing-source.md`; v1 shipped AppleScript for Music and Spotify, and `feat/browser-now-playing` adds the system source through MediaRemote, see `docs/PRIVATE-APIS.md`.)
3. Clipboard history size and the setting for saving it to disk.
