# Nofy

A Dynamic Island–style pill for Macs **without a notch**: Mac mini, Mac Studio, iMac and external displays. Nofy sits at the top center of the screen and grows when you hover over it or when something happens.

Planned for the first version:

- **Now Playing:** track, artwork and playback controls for Music, Spotify and whatever a browser is playing
- **Shelf:** drop files on the island to keep them handy
- **Clipboard:** your recent copies, one click to copy again

Status: v1 features are built on `staging` and waiting for hands-on testing; nothing is released yet. See [`docs/PROGRESS.md`](./docs/PROGRESS.md).

## Requirements

- macOS 14 or later on Apple silicon
- To build: Swift 6 (Command Line Tools or Xcode)

## Development

Read [`AGENTS.md`](./AGENTS.md) and [`CLAUDE.md`](./CLAUDE.md) first. They hold the stack, commands and the rules for contributing, including the branch and pull request flow (`feature` → `staging` → `master`).

## Privacy

Nofy runs entirely on your Mac. It makes no network calls and collects nothing.
