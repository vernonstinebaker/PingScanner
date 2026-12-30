# PingScanner Agent Guidelines

## Build/Lint/Test Commands

### Build Commands
- **Build macOS app**: `xcodebuild -project PingScanner.xcodeproj -scheme PingScanner -configuration Debug -sdk macosx build`
- **Build iOS app**: `xcodebuild -project PingScanner.xcodeproj -scheme PingScanner -configuration Debug -sdk iphonesimulator build`
- **Build scripts**: `scripts/build-mac.zsh` (macOS), `scripts/run-exec.zsh` (run built app)

### Test Commands
- **Run all tests**: `xcodebuild -project PingScanner.xcodeproj -scheme PingScanner -sdk iphonesimulator -destination "platform=iOS Simulator,name=iPhone 16,OS=26.0" test`
- **Run specific test**: `xcodebuild -project PingScanner.xcodeproj -scheme PingScanner -sdk iphonesimulator -destination "platform=iOS Simulator,name=iPhone 16,OS=26.0" test -only-testing:PingScannerTests/PingScannerTests/example`
- **Run UI tests**: `xcodebuild -project PingScanner.xcodeproj -scheme PingScanner -sdk iphonesimulator -destination "platform=iOS Simulator,name=iPhone 16,OS=26.0" test -only-testing:PingScannerUITests`

### Lint/Type Check
- **Swift compiler warnings**: Enabled by default in Xcode build
- **Type checking**: `xcodebuild -project PingScanner.xcodeproj -scheme PingScanner -configuration Debug -sdk macosx build`

### Platform-Specific Notes
- **macOS**: Sandbox disabled for ICMP ping functionality (SimplePingKit requires raw socket access)
- **iOS/iPadOS**: Keyboard automatically dismissed when Scan button is pressed
- **Statistics Panel**: Shows active/inactive host counts at bottom of screen when scan results exist

## Code Style Guidelines

### Imports
- Group imports by type: Foundation, SwiftUI, Combine, external frameworks
- One import per line
- Alphabetize within groups

### Formatting
- 4-space indentation
- Consistent spacing around operators
- Line length: reasonable, break long lines for readability
- Use trailing closures for single-parameter functions

### Types and Naming
- **Structs**: For data models (e.g., `HostScanResult`)
- **Enums**: For state/status types (e.g., `HostStatus`)
- **Classes**: For view models and services (e.g., `ScannerViewModel`)
- **camelCase**: Variables, functions, methods
- **PascalCase**: Types, protocols, enums
- **Descriptive names**: `maxConcurrentPings`, `isScanning`, `startScan()`

### Error Handling
- Use `Result` types for operations that can fail
- Detailed error logging with OSLog
- Graceful degradation with user-friendly error messages
- Handle cancellation properly in async operations

### Architecture Patterns
- **MVVM**: View models for business logic, views for UI
- **Combine**: `@Published` for reactive state, `ObservableObject` for view models
- **Async/Await**: Modern concurrency with `Task` and `async` functions
- **@MainActor**: Mark UI-related code for main thread execution

### Logging and Debugging
- **OSLog**: Production logging with privacy levels
- **Debug prints**: `#if DEBUG && os(macOS)` for development logging
- **Logger categories**: Group logs by subsystem and category

### Platform-Specific Code
- Use `#if os(iOS)`, `#if os(macOS)` for platform checks
- Runtime detection for UI adaptations (e.g., iPhone vs iPad)
- Conditional compilation for debug features

### Access Control
- `private`: Implementation details and helper methods
- `internal`: Default for module-internal types (can omit)
- `public`: API surface (rare in this app)

### Concurrency
- `@MainActor` for UI updates and view model properties
- `Task` for launching async work
- `withTaskCancellationHandler` for proper cancellation
- `Task.isCancelled` checks in long-running operations

## Skills

Apple-published agent skills are installed in `~/.agents/skills/` (exported from Xcode 27 with `xcrun agent skills export`) and are auto-discovered by OpenCode. Load the relevant skill before working in its area — do not rely on training memory for these topics.

- **`swiftui-whats-new-27`** — SDK 27 SwiftUI changes. **Read before fixing any SwiftUI compile error after an SDK bump** — `@State` became a macro and the obvious fix is wrong (`references/state-macro.md`). Also `reorderable()` drag-to-reorder, `swipeActions()` outside `List`, toolbar overflow/visibility, `sheet(item:)` dialogs, `AsyncImage` caching.
- **`swiftui-specialist`** — Idiomatic SwiftUI — dataflow, `@Observable` invalidation, Environment/`@Entry`, animation, `ForEach`/`List` row identity, localization, soft-deprecated APIs.
- **`uikit-app-modernization`** — UIKit multi-window modernization — `UIScreen.main`, `interfaceOrientation`, app/scene lifecycle, safe-area inset updates.
- **`device-interaction`** — Verify UI on device or simulator — screenshots, UI hierarchy, touch interactions. Use when asked to confirm a UI change actually works.
- **`modernize-tests`** — Modernize tests — migrate XCTest to Swift Testing and adopt current patterns (`@Suite`, `@Test`, `#expect`).
- **`audit-xcode-security-settings`** — Audit and enable Xcode security build settings — compiler warnings, static analyzer checkers, Enhanced Security (pointer authentication, memory tagging, typed allocators, checked pointer arithmetic).

## Xcode project format

`PingScanner.xcodeproj` uses the Xcode 27.2 JSON project format (`project.xcproj`, not
`project.pbxproj`) — the preferred format across this workspace. `project.xcproj` is the
source of truth: edit it directly (hierarchical JSON, no UUID wrangling), then canonicalize
with `xcprojformatter --update PingScanner.xcodeproj`. For build settings,
targets, and groups prefer the `xcodeproj` CLI. Full reference: the workspace root `AGENTS.md`.


<!-- FLEET-STANDARDS-BEGIN -->
## Fleet Standards & Alignment (2026-12-29)

Reference repositories: `~/Programming/Swift/AGENTS.md`, `~/Programming/Swift/LLMChat`, `~/Programming/Swift/llmserverplus`, `~/Programming/Swift/Stationhouse`, and `~/Programming/Swift/fleet-docs`.

### Visibility & Privacy
- **Visibility tier:** Public + Portfolio-eligible (verify Gitea → GitHub mirror; add to portfolio if ready)
- **Source of truth:** Gitea (`orangepi`) with GitHub push mirror (`sync_on_commit: true`, `interval: "8h0m0s"`).
- **Portfolio:** Eligible for `~/Programming/Websites/portfolio` — follow `portfolio/AGENTS.md` and `portfolio/PLAN.md` (use synthetic fixtures only, never expose private hostnames/IPs/Gitea/local paths).
- **License:** MIT (add `LICENSE` if missing and no upstream conflict).
- **Redaction:** Never expose private hostnames, LAN/Tailscale IPs, team IDs, tokens, or personal paths.
- **Current remotes:** `git@orangepi:vds/PingScanner.git`

### Skills to Consult
Load the relevant skills from `~/.agents/skills/` before editing code or tests:
`swiftui-specialist`, `swiftui-whats-new-27`, `modernize-tests`, `audit-xcode-security-settings`, `device-interaction`, `llmchat-mac-settings-ui` (for macOS Settings screens).

### Architecture & Code Style
- **Swift 6 strict concurrency**; target SDK 27 / current macOS & iOS deployment targets where feasible.
- **State management:** `@MainActor @Observable` (avoid `ObservableObject` and Combine for new/migrated state).
- **UI-free core logic:** Keep reusable parsers, models, networking, and DTOs Foundation-only (e.g., `<App>Kit` SwiftPM library) with zero SwiftUI/UIKit imports.
- **Testing:** Prefer **Swift Testing** (`@Suite`, `@Test`, `#expect`) following a strict TDD loop (Red → Green → Refactor) plus mutation checks on critical invariants.
- **Lint & format:** Match sibling Swift repos with `.swiftlint.yml` (`swiftlint --strict`) and `.swiftformat` (`swiftformat --lint`). One primary type per file; no force-unwraps in production code.
- **Authoritative plan:** Keep `PLAN.md` (including its Session Recovery & Status Ledger) updated at every milestone.
- **UI testing & screenshots:** Skip macOS/iOS UI tests (`*UITests` / `*MacUITests`) and interactive Simulator launches on the headless build host (to avoid taking over the screen); run UI tests and screenshot capture on the remote desktop Mac over SSH, staging in `/tmp`, and shut down booted simulators immediately afterward.

### Xcode Project, Signing & Versioning
- **Xcode project format:** Xcode 27.2 JSON `project.xcproj` (never `project.pbxproj`, never XcodeGen). Canonicalize with `xcprojformatter --update` after edits; use `xcodeproj` CLI for settings/targets/groups.
- **Signing:** Never commit `DEVELOPMENT_TEAM` in the project file. Use `Config/Signing.xcconfig` (`#include? "Local.xcconfig"`), a gitignored `Config/Local.xcconfig` symlink to `/Users/vds/Config/Local.xcconfig`, and a committed `Config/Local.xcconfig.example` placeholder (see `fleet-docs/docs/xcode-local-xcconfig.md`).
- **App versioning (`Inject Git Version`):** Conditional build phase writing `CFBundleShortVersionString` = `YYYY.M.D`, `CFBundleVersion` = `YYYYMMDDNN`, and `GitCommit` = short hash **only when changed** (preserving the incremental CodeSign seal). Display all three in Settings/About (see `fleet-docs/docs/app-versioning.md`). Deploy macOS bundles with `ditto` and verify `codesign --verify --deep --strict`.
- **App icon:** Add a custom app icon (`Assets.xcassets/AppIcon.appiconset/` + `docs/assets/AppIcon-1024.png`) if missing; **leave existing app icons untouched**.
- **Mandatory Release & deploy (nothing ends up tested but not deployed):** Build macOS Release with `-allowProvisioningUpdates`, verify `codesign --verify --deep --strict` and `Info.plist` version stamp, deploy to `/Applications/<AppName>.app` via `ditto` (never `cp -R`), and re-verify the seal. Build iOS/iPadOS Release for `generic/platform=iOS` with `-allowProvisioningUpdates`, verify the seal, and install onto every appropriate connected/paired physical device via `xcrun devicectl device install app` (logging in `NEEDS_HUMAN.md` only with exact errors if a device is offline/locked or portal signing fails). Never commit personal device names/UDIDs.
<!-- FLEET-STANDARDS-END -->
