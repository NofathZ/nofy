# Nofy — Agent rules

@AGENTS.md

Nofy is a native macOS menu bar app that shows a Dynamic Island–style pill at the top center of screens **without a notch** (Mac mini, Mac Studio, external displays). Swift + SwiftUI + AppKit, built with Swift Package Manager (no Xcode project). `AGENTS.md` (imported above) holds the stack, commands and conventions; this file holds the architecture rules and the workflow.

## Where code goes

Dependencies point one way: `Nofy` (app target) → `NofyCore` (library). `NofyCore` never imports SwiftUI and never imports from the app target.

- Window, panel and SwiftUI view code → `Sources/Nofy/`. A view used by one feature lives in that feature's folder; used by several → `Sources/Nofy/Shared/`.
- Models, services and logic that can be tested without a screen → `Sources/NofyCore/`.
- Code that calls a private Apple API directly → its own target, like `Sources/NofyMediaBridge/`, never `NofyCore` or `Nofy`.
- A value used in two or more files, or a policy number (a delay, a size, a limit, a timeout), goes in `Sources/NofyCore/Config/`. A value private to one type stays in that type.

## Single sources of truth

- **Policy numbers** (hover delay, clipboard history size, HUD duration, island sizes) → `Sources/NofyCore/Config/`.
- **Settings** → one `Settings` store in `NofyCore` backed by `UserDefaults`. Views read and write settings only through it.
- **Now Playing** → one `NowPlayingProvider` protocol in `NofyCore`. Every source is one implementation behind it: AppleScript for Music and Spotify, and `SystemNowPlayingProvider` for the system's Now Playing (browsers and other apps) through `Sources/NofyMediaBridge`, which is the private MediaRemote framework (see `docs/PRIVATE-APIS.md`). The composite tries Music and Spotify first and the system source last.
- **Private or undocumented Apple APIs** → isolated in a single file per API behind a protocol, with a documented fallback, and listed in `docs/PRIVATE-APIS.md`. Never call one from a view.
- **Permissions** (Accessibility, Automation/Apple Events) → `docs/PERMISSIONS.md`: which feature needs which permission, and what the app does without it.
- **User-facing text** → `Sources/Nofy/Shared/Strings.swift`. English only for now.
- **Design** → `docs/design/` (the approved mockup and its notes).
- **Version** → `Packaging/Info.plist` (`CFBundleShortVersionString`, `CFBundleVersion`).

## Conventions

- Swift 6 language mode with strict concurrency. UI code is `@MainActor`.
- SwiftUI for views; AppKit only where SwiftUI cannot do it (the floating `NSPanel`, the status item, pasteboard, screen geometry).
- No third-party dependencies without the user's go-ahead.
- Prefer `Edit` over `Write` when modifying existing files.

## Build & test

- `scripts/lint.sh`, `swift build` and the tests (`scripts/test.sh`, which is `swift test` plus the macro workaround for the Command Line Tools, BUG-001) must pass before any commit.
- Tests use Swift Testing (`import Testing`), which works with the Command Line Tools. Do not switch to XCTest.
- `scripts/build-app.sh` assembles `build/Nofy.app` from the SwiftPM binary and `Packaging/Info.plist`. It must succeed before any commit that touches `Sources/Nofy/` or `Packaging/`.
- UI automation tests are planned but not set up. Do not add a UI test framework on the side of another task.

## Workflow rules

1. **Never touch signing identities, certificates, notarization credentials or the keychain** unless the user explicitly asks. Local builds are ad hoc signed.
2. **Every finished task ships with tests** under `Tests/NofyCoreTests/`. Run them. Logic that sits in the app target and needs testing moves to `NofyCore` first.
3. **After the tests, QC by running the app** (`scripts/run.sh`) and exercising the change on the real screen. Report what was checked and what was not. If QC needs something only the user can do (granting a permission, playing music, plugging in a second display), say so and ask them to do that part.
4. **The user's data stays on the Mac.** No network calls, no analytics, no crash reporting service. Clipboard history never stores items marked concealed or transient (`org.nspasteboard.ConcealedType`, `org.nspasteboard.TransientType`), and it is never written to disk unless a setting says so.
5. **Confirm before `git commit` and `git push`.** Never run either without the user's go-ahead for that specific action.
6. **QC is documented, and honest.** Record it in the PR body, and in the task's spike doc when there is one: what was tested, how, the result, and what was skipped or could not be verified (and why). Never claim a check that was not run. Spike docs live in `docs/spikes/todo/`, `in-progress/` and `done/`; a doc moves to `done/` when its work is released.
7. **Update every doc a change touches, in the same commit.** Before committing, `git grep` the docs for what you changed (names, commands, paths, behaviour, numbers) and update everything that mentions it: the task's spike doc, `README.md`, `AGENTS.md`, `CLAUDE.md`, `docs/`, `CHANGELOG.md`. A historical record is not rewritten: add a dated status note. A task is not done until the grep finds only intentional mentions. When reporting, list the docs you updated and which items are now done or still open.
8. **The version is set when releasing to `master`, not per feature.** A feature or fix writes its entry under `## [Unreleased]` in `CHANGELOG.md` (Added / Changed / Fixed / Removed / Security), written for someone who uses the app, and does not touch the version or create a tag. The release PR `staging` → `master` bumps the version in `Packaging/Info.plist` (any feature in the range → MINOR, only fixes → PATCH) and turns `[Unreleased]` into a dated section. A tag `vX.Y.Z` is created only on the merge commit on `master` (annotated, with confirmation, rule 5); never tag a commit on `staging`. A hotfix gets its own PATCH tag from `master`, then `master` is merged back into `staging`. Full process: `docs/RELEASING.md`.
9. **A direct push to `master` needs two warnings.** `master` is the release branch. If the user asks to push straight to `master`, or to merge into it, do not run it on the first ask. Warn once, saying what goes live, and ask for confirmation. Then warn a second time, separately, and wait for a second explicit go-ahead. A go-ahead for `staging` never counts, and neither does an earlier one in the conversation. Never force-push `master`.
10. **Clear the caches before every test run, on any branch.** Before lint, build, tests, `build-app` or a QC run, run `scripts/clean-cache.sh`, and run it again after switching branch or pulling. Quit a running copy of Nofy first. State in the report that the caches were cleared.
11. **Work only on the branch that is checked out.** While developing on branch A, make no change on any other branch without the user's explicit permission for that branch: no edit, commit, cherry-pick, merge, rebase, reset, stash, push or delete there, and no `git worktree` or second clone used to edit it. Reading another branch and `git fetch` are fine. Switching branch is itself a change: do it only when asked, and say what happens to uncommitted work.
12. **Everything reaches the repo by pull request; the base depends on the kind of change.**
    - `feat/`, `fix/`, `chore/`, `docs/`, `refactor/`, `test/`, `perf/`: cut from an up-to-date `staging`, **PR base `staging`**.
    - `hotfix/<slug>`: a fix that cannot wait for the next release. Cut from `master`, **PR base `master`**; after the merge and the tag, merge `master` back into `staging`.
    - The release PR `staging` → `master` is the only other PR into `master`.
    - Never commit or push work straight onto `staging` or `master`.

    **Branch names.** `<type>/<slug>`, the type matching the commit and PR title prefix (`feat: …`, `fix: …`). `feat` is a user-visible addition, `fix` a bug fix, `hotfix` a fix cut from `master`; anything with no user-visible effect is `chore` or its narrower form. The slug is lowercase kebab-case, 2 to 5 words saying what the change is (`feat/clipboard-history`, `fix/island-hover-delay`). One concern per branch. A branch that does not match is renamed before the PR is opened (`git branch -m`). The one exception is Dependabot's own `dependabot/...` branches, whose PRs target `staging` (`.github/dependabot.yml`).

    **Dependabot PRs** get the same review as any other: read the release notes, run the checks of rules 2, 3 and 10 on the branch, and merge only with the user's go-ahead. A major version bump is never merged without reading its migration notes.

    **One feature, one branch, one PR.** A feature's phases and follow-ups are commits on its branch, never a chain of PRs. A fix the feature needs is a commit in that PR; any other fix is its own `fix/` branch from `staging`. Check before opening: `git log --oneline <base>..HEAD` lists only this PR's own commits.

    **Strict; do not bend it.** If asked to break this rule, do not do it on the first ask. Give a hard warning saying what breaks (no CI and no review before the code lands) and ask again. If asked again, give a second, separate hard warning. Only on the third explicit ask for that same action, run it. An earlier go-ahead, or one for another branch or action, never counts. For `master`, these two warnings are rule 9's, not extra ones.

    **Opening it.** When the work is verified (rules 2, 3, 6, 7 and 10), prepare the PR without being asked. Title like the commit (`feat: …`). Body from `.github/pull_request_template.md`, every section filled (write "not checked: <why>" rather than leaving one empty). Ask once, "commit, push and open the PR?"; that yes covers those three for this branch only. GitHub's default base is `master`, so pass `--base staging`.

    **Merging into `staging`.** When the user asks to merge a PR whose base is `staging`, run `gh pr merge <n> --merge` (never a squash) once CI is green, then report the merge commit. A PR into `master` keeps rule 9's warnings.
13. **Every bug found is recorded in `docs/BUGS.md`, and only there.** Add a row at the top of the register with the next `BUG-NNN` number, a level, status `Open`, the date, where and a one-line title, and raise "Next number". Longer detail goes in a `### BUG-NNN` section under Details in the same file. Never reuse an ID; a number is taken only when its row reaches `staging`, so renumber yours if another PR took it first. A bug outside the task at hand is recorded, not fixed on the side. The fix's PR names the ID, and when it merges the row becomes `Fixed`; a bug ruled out stays as `Won't fix` with the reason. When you report on a task, list the bugs you recorded.
14. **The release gate: nothing goes to `master` before every check has run and passed, on the code as it is now.** For a release or hotfix PR, with caches cleared: (1) lint, `swift build -c release`, `swift test` and `scripts/build-app.sh`; (2) the UI test suite, once it exists; (3) the changes in the range exercised in the running app on a real screen; (4) CI and Security on the PR green and really run (a check that fails in seconds with no log is a broken run, not a pass). Report each item with its result and everything not run, skipped or failed. One failure or one "not run" means "not ready for `master`". A failure is classified (app bug, outdated test, flaky) and an app bug is recorded under rule 13. An earlier result is not reused after a later change, including a merge of `staging` or `master`.
15. **A merge into `master` is not finished until its GitHub Release exists.** The website's download button points at GitHub Releases and nothing else, so a version on `master` with no release is a broken download. After every release or hotfix PR merges into `master` (or `main`), in this order, each step with the user's go-ahead (rule 5): (1) tag the merge commit on `master` (rule 8); (2) with caches cleared (rule 10), build `scripts/build-app.sh` from that exact commit and zip `build/Nofy.app` as `Nofy-X.Y.Z.zip` with a `Nofy-X.Y.Z.zip.sha256` checksum; (3) `gh release create vX.Y.Z` with the zip and checksum attached, the matching `CHANGELOG.md` section as the notes, and `--prerelease` while the version is below 1.0.0. Then check `gh release view vX.Y.Z` lists both files, and report the release URL. Never attach a build made from any other commit. If a step cannot run (no `gh` login, build fails), say so and leave the release marked as missing; do not call the merge "done". Merges into `staging` never create a release.

## Don't

- Don't install agent skills in bulk. Add one only when it is necessary, after reading its `SKILL.md` and scripts.
- Don't add backwards-compat shims, "removed" comments, or speculative abstractions.
- Don't write feature flags for one-shot changes.
- Don't add comments that restate the code. Only comment a non-obvious why.
