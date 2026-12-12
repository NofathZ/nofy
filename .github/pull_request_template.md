<!-- Base branch: `staging` for feat/fix/chore/docs/refactor/test/perf. `master` only for a hotfix or the release PR.
     GitHub defaults to `master`: check the "base:" box above before creating. -->

## What and why

## Tests added

- Unit (`Tests/NofyCoreTests/`):

## QC

- Checked (how, result):
- **Not checked** (and why; write "not checked: <why>", do not leave it empty):

## Docs updated

## CHANGELOG

- [ ] Entry under `[Unreleased]` (a hotfix: its dated section and the version bump in `Packaging/Info.plist`)

## Bugs recorded or fixed

## Before merging

- [ ] Branch is named `<type>/<slug>` (feat, fix, chore, docs, refactor, test, perf, hotfix); Dependabot's `dependabot/...` branches are the one exception
- [ ] Cut from up-to-date `staging` (`master` for a hotfix); `git log --oneline <base>..HEAD` shows only this PR's commits
- [ ] Any new `BUG-NNN` is still free on `staging`
- [ ] CI and Security are green
- [ ] `scripts/clean-cache.sh` was run before the last test run
- [ ] `docs/PERMISSIONS.md` and `docs/PRIVATE-APIS.md` updated, if a permission or private API changed
