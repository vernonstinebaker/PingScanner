# PingScanner — Issues & QA Log

## Pre-existing Issues Found During Preflight Audit (2026-12-30)

| ID | Severity | Area | Summary | Status |
|---|---|---|---|---|
| ISS-001 | High | Repo / Privacy | `xcodebuild-test-output.txt` tracked in git contained a signing `application-identifier`; `.DS_Store`, `default.profraw`, and `xcuserdata/` also tracked | Open (Phase 1) |
| ISS-002 | High | Packaging | Root `Package.swift` references nonexistent `PingCLI` target — `swift build && swift test` fails | Open (Phase 2) |
| ISS-003 | High | Correctness / Crash | `CIDRBlock` allows `/0`–`/8` expansion (OOM crash), overflows `UInt32` on `/0`, accepts `"192.0.2.0//24"` and `"+24"`, returns `[]` for `/31`, and uses floating-point `pow()` for host count | Open (Phase 2) |
| ISS-004 | High | Concurrency / Races | `ScannerViewModel.pingHost` mutates captured vars across `@Sendable` closures (`SWIFT_VERSION = 5.0`), risks leaked continuation if cancelled before start, and lets a cancelled `performScan` clear `isScanning`/`scanTask` of a newly started scan | Open (Phase 2) |
| ISS-005 | High | App Behavior | `PingScannerApp` auto-starts a LAN scan 0.5s after launch in `#if DEBUG && os(macOS)` (including during `TEST_HOST` unit test runs) | Open (Phase 1) |
| ISS-006 | Medium | Architecture | `ScannerViewModel` uses legacy `ObservableObject` / Combine instead of `@MainActor @Observable` | Open (Phase 2) |
| ISS-007 | Medium | SwiftUI Identity / Perf | `updateResult` creates a new `HostScanResult` UUID on every update (destroys `ForEach` identity), `ContentView` filters inline in `body`, uses closure `Binding` for timeout, and does $O(N^2)$ linear lookup per host | Open (Phase 2) |
| ISS-008 | Medium | UI / Layout | Nested `List` inside `ScrollView`, floating `statisticsPanel` overlaps final list rows (`ZStack`), hardcoded `maxWidth: 420` for iPhone, unconditional keyboard focus on iOS launch, raw `NSError` `userInfo` shown in UI | Open (Phase 3) |
| ISS-009 | Medium | Features / Craft | Missing App Icon, Light/Dark polish, empty/error/no-match states, search/filter/sort, CSV/JSON export, saved subnet presets, Detect Local Subnet, macOS Settings window (`llmchat-mac-settings-ui`), keyboard shortcuts, VoiceOver labels, and About version stamp | Open (Phase 3) |
| ISS-010 | Medium | Fleet Compliance | Missing `Inject Git Version` build phase, `README.md`, MIT `LICENSE`, `.swiftlint.yml`, `.swiftformat`, `Makefile`, `DESIGN.md` | Open (Phase 1–3) |
| ISS-011 | Low | Cleanup | `scripts/open-and-log.zsh` contains Swift source code instead of a shell script | Open (Phase 1) |
| ISS-012 | Low | Entitlements | `PingScanner.entitlements` enables unused `com.apple.security.network.server` | Open (Phase 1) |
