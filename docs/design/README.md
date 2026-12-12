# Design

Interactive mockup (private to the owner's claude.ai account): https://claude.ai/artifact/2nMW3WnAaTGT3Ua4JvWD4i

## Decisions so far

- The island is a black pill at the top center of the screen, over the menu bar. When idle it is about as tall as the menu bar, so it never covers window content.
- Hover expands it after a short delay. A setting switches to expanding on click.
- The expanded panel has three tabs in v1: Now Playing, Shelf, Clipboard.
- A status item in the menu bar opens a menu: Show island, Open shelf, Clipboard history, Settings, Quit.
- Settings: which display, expand on hover or click, hide in full-screen apps, open at login, one switch per feature.

## Open

- Idle behaviour: stay visible but slim (proposed), or hide completely when nothing is happening.
