# Progress

## Done

- 2026-12-12: Repository rules and docs set up (`CLAUDE.md`, `AGENTS.md`, changelog, bug register, PR template). CI, Security (gitleaks) and Dependabot copied from gilijet and adapted for Swift.
- 2026-12-12: Interactive UI mockup of the island, menu bar menu and settings window (see `docs/design/README.md`).

- 2026-12-13: Interface proposal made (floating or attached island style as a setting). Design doc drafted in `docs/superpowers/specs/`, waiting for the owner's approval. Now Playing spike written up in `docs/spikes/todo/`, not run.

- 2026-12-13: Design doc merged (PR #1). Package scaffolded on `chore/scaffold-package`.

- 2026-12-13: Scaffold merged (PR #2). `feat/floating-island`: floating or attached island, hover/click expand, `Settings` store, tabs as placeholders.

- 2026-12-13: Floating island merged (PR #3). `feat/now-playing`: Music and Spotify desktop via AppleScript, behind `NowPlayingProvider`.

- 2026-12-13: Now Playing merged (PR #4). `feat/shelf`: shelf store (paths only, in UserDefaults), drop and drag-out UI, `AppServices` bundle.

- 2026-12-13: Shelf merged (PR #5). `feat/clipboard`: in-memory text history, skips concealed and transient items, optional disk saving setting (`saveClipboardHistory`, default off, no switch in the UI yet).

- 2026-12-13: Clipboard merged (PR #6). `feat/settings-window`: Settings window with every v1 setting, login item through `SMAppService`.

- 2026-12-13: Idle pill made smaller and blank (PR #8). Started v2 (Home widgets, Focus timer, Shelf trays, panel redesign): spec drafted in `docs/superpowers/specs/2026-12-13-nofy-v2-ui-update.md`, waiting for approval.

- 2026-12-13: Idle pill (PR #8) and v2 spec with the V02 dock (PR #9) merged. `feat/focus-timer`: `FocusTimer` in `NofyCore`, Focus tab, countdown in the idle pill, sound setting. Still in the current tab bar; the dock comes in `feat/panel-redesign`.

- 2026-12-13: Focus timer merged (PR #10). `feat/shelf-trays`: trays, pinning, migration of the old shelf into Inbox, tray names in Settings (no text entry in the panel because it never takes keyboard focus).

- 2026-12-13: Shelf trays merged (PR #11). `feat/home-widgets`: Home tab with two widgets (Now Playing, Focus, Clipboard, Shelf), slot choice and presets in Settings, panel 560 × 220 until the dock redesign.

- 2026-12-13: Home widgets merged (PR #12). `feat/panel-redesign`: V02 bottom dock, 640 × 288 panel. v2 features complete on `staging` once this merges.

## Next

1. **Owner testing of everything on a real screen** (nothing below was checked by eye; see each PR's "Not checked"): the island on the external display, hover and click expand, Floating vs Attached, Reduce Motion, full-screen hiding, Now Playing with Music (and Spotify once installed; its script is unverified), Shelf drop and drag-out, Clipboard list, Settings window, open at login.
2. **Approve the design doc** in `docs/superpowers/specs/` (draft since 2026-12-13) and answer its open questions (idle behaviour, clipboard size).
3. Fix what testing finds (record each in `docs/BUGS.md`), then the release PR `staging` → `master` (`docs/RELEASING.md`, the release gate in `CLAUDE.md` rule 14).
4. **v2 testing:** same list as item 1 plus shelf trays (rename in Settings), Home widgets and presets, and the dock.
5. Install Spotify and verify the Spotify script. Browser media: `feat/browser-now-playing` (see the 2027-01-01 entry below); check it in Safari, Chrome and Firefox too.

## Later

- Volume and brightness pop-up, focus timer, notifications, calendar
- Moving aside when an app's menus reach the center (needs Accessibility)
- Signing with a Developer ID and notarization, if Nofy is shared

- 2026-12-13: V02 panel redesign merged (PR #13). `feat/attached-only-island`: the Floating style and its setting are removed; the island is always attached to the top edge.

- 2026-12-13: `feat/remove-focus-timer`: the Focus timer (tab, Home widget, idle pill countdown, settings) is removed; the owner did not like it. Home defaults are now Now Playing + Shelf.
- 2026-12-13: Floating style removed (PR #15), Spotify detection fixed (PR #14, BUG-003). `feat/media-idle-pill`: while media plays the idle pill shows moving bars instead of the title.

- 2026-12-13: `feat/shelf-clipboard-ui`: Shelf and Clipboard pages redesigned with the lavender accent.
- 2026-12-13: `feat/music-widget-card`: Home Now Playing widget redesigned (round play button, waveform progress).

- 2026-12-13: accent color: one lavender (#C0AFF8) in `Palette`, used by the Music widget play button and the media bars. Dock and other controls stay white.
- 2026-12-13: `feat/notch-ears`: the top corners of the island flare outward with a curved tail.

- 2026-12-13: Release 0.2.0 prepared (`chore/release-0.2.0`): version bump and dated changelog section. The `staging` → `master` release PR follows.
- 2026-12-13: Release 0.2.1 prepared (`chore/release-0.2.1`): version bump and dated changelog section (the app icon fix). The `staging` → `master` release PR follows.
- 2027-01-01: `feat/browser-now-playing`: Now Playing also shows what a browser (or any app that publishes to macOS Now Playing) plays. `NofyMediaBridge` (C, private MediaRemote) runs inside Apple's perl; `SystemNowPlayingProvider` reads it behind `NowPlayingProvider`, last in the composite. Settings switch added. Spike: `docs/spikes/in-progress/now-playing-source.md`; API entry: `docs/PRIVATE-APIS.md`.
- 2027-01-01: Browser media merged (PR #27). Release 0.3.0 prepared (`chore/release-0.3.0`): version bump and dated changelog section. The `staging` → `master` release PR follows.
