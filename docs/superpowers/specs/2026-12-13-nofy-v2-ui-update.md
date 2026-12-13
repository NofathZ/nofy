# Nofy v2: UI update (Home widgets, Focus timer, Shelf trays)

Status note, 2026-12-13: the Focus timer (page, Home widget, idle pill countdown, its settings) was built and then removed at the owner's request. Mentions of it below are the original proposal, kept as history. Home now has three widgets (Now Playing, Clipboard, Shelf), default Now Playing + Shelf, presets "Now Playing + Shelf" and "Shelf + Clipboard".

Status: **draft, waiting for the owner's approval.** Mockup: board "Panel pages v2" in https://claude.ai/artifact/1pWbSVaqrarMr1ejHTSSr3 (private to the owner's claude.ai account). Inspiration: Notchlet (https://notchlet.rizqiramadhan.dev/), read on 2026-12-13; only its ideas are used, none of its code or assets.

## Goal

Make the expanded panel feel like a small dashboard: a Home page with two widgets, a Focus timer, and a Shelf with named trays. Nothing leaves the Mac; no new permission.

## Chosen design: V02 "Bottom dock" (owner's pick, 2026-12-13)

Board "V02 Bottom dock" in the canvas. Content fills the whole panel and navigation is a dock of five icon buttons along the bottom (house, music note, timer, tray, clipboard), each with a tiny label; the selected one has a white pill behind its icon. Black panel, floating style stays the default, Attached still works.

- Expanded panel 640 × 288 pt, corner radius 32, 22 pt side padding (numbers from the mockup, to be fixed in `Sources/NofyCore/Config/`).
- Type: 13 pt body, 12 pt secondary, 11 pt dock labels; one large timer (84 pt) on the Focus page. Cards `#1c1c1e`, 22 pt radius.
- Pages are larger and more graphic than v1: a progress ring on Music, an 84 pt timer on Focus, a tray sidebar on Shelf, a hairline-divided list on Clipboard.
- Every dock button has an accessibility label (VoiceOver). Keyboard shortcuts (⌘1 to ⌘5) were dropped on 2026-12-13: the panel never becomes the key window (a rule of the app), so it cannot receive them.

## Pages (dock)

Home, Music (was Now Playing), Focus, Shelf, Clipboard. Each page can be switched off in Settings (Home and Focus join the existing switches); a switched-off page leaves the dock.

## Home

- Two widget slots side by side.
- Widgets in v2: Now Playing (artwork, title, controls), Focus timer (time left, start/pause/reset), Clipboard (latest item, click to copy), Shelf (recent files). Four, not Notchlet's 22.
- Settings chooses what goes in each slot. Default: Now Playing + Focus timer. Presets: "Music + Focus", "Shelf + Clipboard".
- A widget never needs a permission its own page does not need.

## Focus timer

- Length from 1 minute to 8 hours: presets 15, 25 and 50 minutes plus a custom length.
- Start, pause, reset. Time left is computed from a fixed end time, so it stays right if the Mac sleeps or the app is busy.
- While it runs, the idle pill shows the countdown instead of the media look (a running timer wins over music).
- When it ends: the pill flashes briefly and the system beep plays (setting to turn the sound off). No notification, so no permission.
- Not in v2: teleprompter, dictation, tasks.

## Shelf trays

- Up to 12 named trays; a default tray called Inbox always exists. Create, rename, delete.
- Pin items in a tray so they stay at the front and survive "clear".
- Dropping on the island adds to the selected tray. Still paths only, never copies; limit stays per tray (30 files).
- Existing shelf contents migrate into Inbox.
- Not in v2: a floating window per tray.

## Idle pill

130 pt wide, blank, when nothing happens. While media plays: 200 pt wide, animated lavender bars on the right and nothing on the left, no text (owner's pick, 2026-12-13). Countdown while the timer runs.

## Privacy and permissions

No network, no new permission. `docs/PERMISSIONS.md` does not change. Timer and tray data stay in `UserDefaults`.

## Out of scope (decided with the owner on 2026-12-13)

Synced lyrics (needs the network, forbidden by `CLAUDE.md` rule 4 without a recorded design decision), calendar and reminders, launcher, batch file tools, dictation, AI, Stay Awake.

## Build order (one branch and PR each)

1. `feat/focus-timer`: `FocusTimer` in `NofyCore` (testable with a fake clock), Focus page, countdown in the idle pill, Settings switch.
2. `feat/shelf-trays`: tray model and migration, tray UI, pinning.
3. `feat/home-widgets`: widget protocol, four widgets, Home page, slot choice in Settings.
4. `feat/panel-redesign`: the V02 dock, sizes and card style from the mockup, applied to every page. (Done last on purpose; the first three features land in the current tab bar and move over in this step.)

## Open questions

1. Is a timer ending in the idle pill (flash plus beep) enough, or should it also open the panel?
2. Should Home be the first page on open, or the last page used?
