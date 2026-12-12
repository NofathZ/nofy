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

## Next

1. **Design doc** in `docs/superpowers/specs/`: drafted 2026-12-13, needs the owner's approval.
2. **Spike: Now Playing on macOS 27.2.** Find out which source works (private MediaRemote vs. AppleScript for Music and Spotify). Results go in `docs/spikes/`.
3. ~~Scaffold~~ done 2026-12-13 (`chore/scaffold-package`).
4. **v1 features:** floating pill, hover to expand, Now Playing, Shelf, Clipboard, menu bar item, Settings window.

## Later

- Volume and brightness pop-up, focus timer, notifications, calendar
- Moving aside when an app's menus reach the center (needs Accessibility)
- Signing with a Developer ID and notarization, if Nofy is shared
