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
## Round 1 & Round 2 UI QA Findings (2026-12-30)

| ID | Severity | Area | Summary | Status |
|---|---|---|---|---|
| ISS-013 | Critical | iOS Layout | `.frame(minWidth: 640, minHeight: 480)` in `PingScannerApp` was applied on iOS, clipping 100pt off each side on iPhone | Fixed (Round 1) |
| ISS-014 | High | iOS Empty UX | `.searchable` showed an idle bottom search pill on the empty first-launch screen | Fixed (Round 1) |
| ISS-015 | Medium | iOS Layout | Vertically stacked steppers had ragged trailing edges | Fixed (Round 1) |
| ISS-016 | Medium | iOS Layout | Compact CIDR + actions row crowded phone widths | Fixed (Round 1) |
| ISS-017 | Medium | Visual Craft | Empty state radar glyph looked flat gray instead of subtle teal beacon halo | Fixed (Round 1) |
| ISS-018 | Medium | Visual Craft | Preset chips clipped horizontally (`203.0.113.`) on iPhone | Fixed (Round 2) |
| ISS-019 | Low | Visual Craft | `No response` toggle used `.controlSize(.small)` on iOS | Fixed (Round 1) |
| ISS-021 | High | iOS Bug | `.toolbar` attached outside `NavigationStack` caused Settings, Export, and Clear buttons to vanish on iPhone | Fixed (Round 2) |
| ISS-022 | High | Dark Contrast | White text on luminous Dark-mode cyan `#2BD4CC` primary button failed contrast target | Fixed (Round 2 — deep slate ink in Dark mode) |
| ISS-024 | Medium | UX Clarity | Empty state repeated competing `Start Scan` and `Detect Subnet` CTAs below the scan card | Fixed (Round 2 — clean preset list cards) |
| ISS-025 | Medium | iOS Density | Large title + always-visible steppers + redundant `No response` switch consumed ~50% height (only 5 rows visible) | Fixed (Round 2 — inline title, collapsible tuning pill, single filter row) |
| ISS-026 | Medium | Footer Polish | Added subtle bottom hairline on `SummaryFooterBar` separating it cleanly from iOS 26 search pill | Fixed (Round 2) |
| ISS-029 | Low | Scanning UX | Pending rows lacked an active spinner indicator during scans | Fixed (Round 2) |

## Round 3, Round 4 & Round 5 UI QA Findings (2026-12-30)

| ID | Severity | Area | Summary | Status |
|---|---|---|---|---|
| ISS-031 | Medium | iPad Chrome | Sidebar and detail column both showed "Ping Scanner" and duplicated the status filter picker | Fixed (Round 3) |
| ISS-032 | Low | Visual Craft | Slow reachable host (`89.4 ms`) showed 1 orange signal bar beside a green latency pill | Fixed (Round 3 — latency badge tint matches tier) |
| ISS-034 | Low | Fixture UX | `--demo-scanning` completed 8/14 rows, hiding pending spinners below the iPhone fold | Fixed (Round 3 — 4/14 completed so spinners appear on screen) |
| ISS-035 | Low | Wide Footer | Added min–max RTT range readout on regular-width (iPad/macOS) footers | Fixed (Round 3) |
| ISS-036 | Low | UI Tests | Stale background app briefly hijacked simulator foreground during Round 3 test transition | Fixed (Round 3 — added foreground checks & simulator cleanup) |
| ISS-038 | High | Versioning | Incremental test run on remote Mac displayed `1.0 (1, unknown)` in About | Verified Fixed (Round 5 clean `build-for-testing` + `test-without-building` rendered `2026.12.30 (2026123005, 46e4e58)`) |
| ISS-039 | Medium | iOS Settings | `Picker("Default Sort Order", ...)` hid its label inside a `VStack` on iOS | Fixed (Round 4 — explicit label + `.labelsHidden()`) |
| ISS-040 | Low | Preset Sheet | Add/Edit sheet stretched to full height on iPhone | Fixed (Round 4 — `.presentationDetents([.medium, .large])`) |
| ISS-041 | Low | Brand Polish | About icon used a plain SF Symbol instead of matching the midnight-slate radar App Icon | Fixed (Round 4) |

## Final Status
- **Round 5 result:** 0 functional bugs, 0 visual flaws, 2/2 UI tests passed, `2026.12.30 (2026123005, 46e4e58)` verified live inside Settings About.

