# Versioning and releases

One version covers the whole app. It lives in `Packaging/Info.plist` (`CFBundleShortVersionString`; `CFBundleVersion` is raised by one on every release) and is described in [`CHANGELOG.md`](../CHANGELOG.md).

## Version numbers

[Semantic Versioning](https://semver.org/): `MAJOR.MINOR.PATCH`.

| Bump | When |
| --- | --- |
| **MAJOR** | Users must change how they use Nofy: a feature removed or replaced, settings that do not carry over |
| **MINOR** | A feature: anything new a user can see or use |
| **PATCH** | A bug fix |
| none | Docs, tests, refactors, tooling with no user-visible effect (listed under `[Unreleased]`, ships with the next bump) |

A range with both a feature and fixes takes the larger bump.

## Every feature or fix (into `staging`)

Branch from `staging`, PR into `staging` (`CLAUDE.md` rule 12). In the task's own commit, add the entry under `## [Unreleased]` in `CHANGELOG.md`. Do not change the version and do not tag.

## Releasing a version (the release PR, `staging` → `master`)

1. Pick the bump from the `[Unreleased]` entries.
2. In the release PR: set the version in `Packaging/Info.plist`, and turn `[Unreleased]` into `## [X.Y.Z] - YYYY-MM-DD` with an empty `[Unreleased]` above it.
3. Run the release gate (`CLAUDE.md` rule 14). One failure or one check not run means the release is not ready.
4. After the merge (each step with the user's go-ahead): `git fetch origin master`, then `git tag -a vX.Y.Z <merge-sha> -m "vX.Y.Z: <summary>"` on the merge commit on `master`, then `git push origin vX.Y.Z`.
5. Create the GitHub Release (`CLAUDE.md` rule 15), each step with the user's go-ahead: build `build/Nofy.app` from the tagged commit with the caches cleared, zip it as `Nofy-X.Y.Z.zip`, write `Nofy-X.Y.Z.zip.sha256`, then `gh release create vX.Y.Z Nofy-X.Y.Z.zip Nofy-X.Y.Z.zip.sha256 --title "vX.Y.Z" --notes-file <the CHANGELOG section> --prerelease` (drop `--prerelease` from 1.0.0). Check with `gh release view vX.Y.Z`. The website downloads from here, so a merge without a release is not done.
6. Move the spike docs of the shipped work to `docs/spikes/done/` and mark them "released vX.Y.Z".

**Tags exist only on `master`.** `git tag --merged origin/master 'v*'` lists what has been released.

## Hotfix

`hotfix/<slug>` from `master`, PR base `master` (rule 9's two warnings apply). It adds its own dated PATCH section and the version bump. After the merge, tag it, then merge `master` back into `staging` through a PR.
