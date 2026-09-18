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
