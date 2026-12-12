# Design

Interactive mockup (private to the owner's claude.ai account): https://claude.ai/artifact/2nMW3WnAaTGT3Ua4JvWD4i

v1 interface proposal (island states, menu and Settings, attached vs floating): https://claude.ai/artifact/1pWbSVaqrarMr1ejHTSSr3

Full scope: `docs/superpowers/specs/2026-12-13-nofy-v1-design.md`.

## Decisions so far

- The island is a black pill at the top center of the screen, over the menu bar. When idle it is about as tall as the menu bar, so it never covers window content.
- Hover expands it after a short delay. A setting switches to expanding on click.
- The expanded panel has three tabs in v1: Now Playing, Shelf, Clipboard.
- A status item in the menu bar opens a menu: Show island, Open shelf, Clipboard history, Settings, Quit.
- Island style is a setting with two options: **Floating** (default; gap above, fully round, soft shadow) and **Attached** (touches the top edge, notch-like).
- Settings: which display, island style, expand on hover or click, hide in full-screen apps, open at login, one switch per feature.

## v2 (proposed, 2026-12-13)

Home page with two widgets, Focus timer, Shelf trays and the V02 bottom-dock layout (the owner's pick of ten directions): see `docs/superpowers/specs/2026-12-13-nofy-v2-ui-update.md` and the "Panel pages v2" board of the canvas above.

## Open

- Idle behaviour: stay visible but slim (proposed), or hide completely when nothing is happening.
