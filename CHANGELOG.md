# Changelog

## [Unreleased]

## [0.3.0] - 2027-01-01

### Added

- Now Playing shows what a browser is playing, such as a YouTube tab, and other apps that tell macOS what they play. The tile shows the video or track's picture (the browser's icon when there is none), and play / pause / next / previous control it. Music and Spotify still take priority when they are playing. There is a new switch in Settings, "Show media from browsers and other apps", if you would rather not use it.

### Changed

- The Now Playing empty state now reads "Nothing is playing".

## [0.2.1] - 2026-12-13

### Fixed

- Nofy now has an app icon. Before, Finder and the Applications folder showed a blank generic icon.

## [0.2.0] - 2026-12-13

### Fixed

- Spotify was never shown in Now Playing. It now shows the track that is playing in the Spotify desktop app.

### Changed

- The Shelf and Clipboard widgets on Home match: an empty shelf or clipboard shows a lavender icon with a hint, the shelf shows file tiles with a +N tile, and the clipboard shows the latest item with a Latest tag and a copied check.
- Shelf and Clipboard pages have a new look: lavender tray tabs, rounded file cards with a lavender outline for pinned files, a file count and a trash button, clipboard items as cards in two columns (the newest is tagged Latest, and a copied card flashes lavender with a check), and friendlier empty states.
- The Now Playing page is redesigned the same way: a larger title, bigger lavender play button with previous and next beside it, and the waveform across the bottom instead of the plain progress line. When there is no album art (Spotify), the tile shows the app's icon.
- The Now Playing widget on Home is redesigned: bigger title, a round lavender play / pause button, and a waveform that fills as the song plays, with the time played and the length. The waveform shape is decorative (it is made from the title, not from the audio).
- The slim island no longer shows the word "Nofy"; it is a smaller, plain black pill. While music or media plays it widens a little and shows moving lavender bars on the right instead of the track title. When playback pauses it shrinks back.
- The island's top corners now flare outward into the menu bar with a small curved "tail" on each side, like a notch, in both the slim and the expanded states.

### Removed

- The Floating island style and the Island style setting. The island is always attached to the top edge.

### Added

- New look for the expanded island: a larger panel (640 × 288) where each page fills the space and a row of icons along the bottom switches pages (Home, Now Playing, Shelf, Clipboard). A small arrow at the top right collapses it. Bigger album art and rounder cards.
- Home page: a first tab with two widgets side by side. Choose from Now Playing, Clipboard and Shelf for each slot in Settings, or use a preset (Now Playing + Shelf, Shelf + Clipboard). Click a widget's title to open its page. A widget whose feature is turned off says so.
- Shelf trays: the Shelf now has named trays (an Inbox that is always there, plus up to 11 more). Drops go into the selected tray; pin a file to keep it at the front and safe from "Clear unpinned files" and from being pushed out when a tray is full (30 files per tray). Add a tray with +, delete or clear it from its right-click menu, rename trays in Settings. Your existing shelf moves into Inbox.
- Nofy appears as a menu bar item with a Quit command (first app skeleton, no island yet).
- The island: a black pill at the top center of your main display. Hover over it (after a short delay) or click it to expand it; move away to collapse it. It sits flush against the top edge, like a notch. The tabs are Now Playing, Shelf and Clipboard. The island does not take keyboard focus, hides in full-screen apps, and fades instead of springing when Reduce Motion is on.
- Menu bar item: Show island.
- Settings window (menu bar item > Settings…, or ⌘,): which display, expand on hover or click, hover delay, a switch for each feature, keep clipboard history after quitting (off by default), hide in full-screen apps, open at login.
- Clipboard tab: the last 25 things you copied (text), newest first. Click one to copy it again. It skips passwords and other items apps mark as secret or temporary, keeps the history in memory only (gone when you quit), and never sends it anywhere. Menu bar item: Clipboard history.
- Shelf tab: drop files on the island (it opens the Shelf by itself while you drag), click a file to open it, drag it out to another app or folder, or remove it with the x. The shelf only remembers where the files are; it never copies them, and files you delete or move disappear from it. Holds up to 30. Menu bar item: Open shelf.
- Now Playing tab for Music and the Spotify desktop app: title, artist, album art (Music only), progress, and previous / play-pause / next. When music plays, the slim island shows moving bars. macOS asks once for permission to control each app (System Settings > Privacy & Security > Automation); without it the tab explains what to allow. YouTube and other browser audio are not supported yet.
- Repository setup: `CLAUDE.md` and `AGENTS.md` agent rules (adapted from secangkir-kata for a Swift macOS app), this changelog, the bug register (`docs/BUGS.md`), `docs/PROGRESS.md`, `docs/PERMISSIONS.md`, `docs/PRIVATE-APIS.md`, `docs/RELEASING.md`, the `docs/spikes/` folders, a pull request template, the `CI` workflow (lint, build, test, package on macOS), the `Security` workflow (gitleaks secret scan) and Dependabot for Swift packages and GitHub Actions.
