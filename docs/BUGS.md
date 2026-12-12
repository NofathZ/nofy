# Bug register

Next number: BUG-002

Levels: **Critical** (app crashes on launch, data leaves the Mac, or the island blocks the screen and cannot be dismissed), **High** (a main feature is broken), **Medium** (broken with a workaround), **Low** (cosmetic or minor).

Status: Open, Fixed, Won't fix. Newest first.

| ID | Level | Status | Date | Where | Title | Fix |
| --- | --- | --- | --- | --- | --- | --- |
| BUG-001 | Medium | Open | 2026-12-13 | Tooling, `swift test` | Tests do not compile with the Command Line Tools: Swift Testing macro plugin not found | Workaround: `scripts/test.sh` |

## Details

### BUG-001

With only the Command Line Tools selected (Swift 6.4.2), `swift test` fails with `external macro implementation type 'TestingMacros.TestDeclarationMacro' could not be found`. The plugin exists at `/Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing/libTestingMacros.dylib` but SwiftPM does not pass it to the compiler. Passing `-Xswiftc -plugin-path -Xswiftc <that folder>` makes all tests pass. `scripts/test.sh` does this only when the Command Line Tools are selected. CI uses Xcode and plain `swift test`. The same applies to SwiftUI's own macros (for example `@State`: `plugin for module 'SwiftUIMacros' not found`), so the app target uses `@StateObject` / `ObservableObject` instead. Close this when plain `swift build` and `swift test` use the macros with the Command Line Tools again.
