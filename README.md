# PingScanner

A native multi-platform (macOS, iOS, iPadOS, and visionOS) network discovery utility built with Swift 6, SwiftUI, and `@Observable`. PingScanner scans IPv4 CIDR subnets with bounded concurrency, displays live round-trip latencies and status summaries, manages saved subnet presets, and exports results as CSV or JSON.

![PingScanner App Icon](docs/assets/AppIcon-1024.png)

## Architecture

```text
PingScanner/
├── Package.swift                 SwiftPM package defining PingScannerKit (Foundation-only)
├── Sources/PingScannerKit/       UI-free core: IPv4Address, CIDRBlock, HostScanResult,
│                                 HostStatus, ScanSummary, ScanConfiguration, ScanPreset,
│                                 ScanPreferencesStore, ScanEngine, ScanResultsQuery,
│                                 ResultExporter, BuildVersionInfo, LocalSubnetCalculator,
│                                 and RFC 5737 GoldenFixtures
├── Tests/PingScannerKitTests/    Swift Testing unit suites for PingScannerKit
├── PingScanner/                  SwiftUI app target (Swift 6 strict concurrency)
│   ├── Services/                 SimplePingHostPinger, SyntheticFixtureHostPinger,
│   │                             LocalSubnetService
│   ├── ViewModels/               @MainActor @Observable ScannerViewModel (+ Execution/Presets)
│   ├── Views/                    NavigationSplitView workspace, unary-row List,
│   │                             safeAreaInset summary bar, macOS Settings window,
│   │                             and Add/Edit preset sheet
│   └── Assets.xcassets/          Light, Dark, and Tinted AppIcon + AccentColor
├── PingScannerTests/             Swift Testing suite for app orchestration & persistence
├── PingScannerUITests/           XCTest UI automation suite (deterministic fixture mode)
├── Config/                       Signing.xcconfig (#include? "Local.xcconfig") + example
└── PingScanner.xcodeproj/        Xcode 27.2 JSON project.xcproj (source of truth)
```

## Features

- **Strict IPv4 CIDR parsing & safety caps:** Pure-Swift parser supporting `/32` single-host and RFC 3021 `/31` point-to-point blocks, canonical host-bit masking, overflow-safe address counts, and a 4,096-host scan cap (`/20` maximum) to prevent runaway allocations.
- **Bounded concurrent scanning:** Async `ScanEngine` stream with configurable concurrency (`1...64`), timeout (`0.5...5.0 s`), single-host rescan, and generation-guarded cancellation so rapid cancel-and-restart cycles never corrupt newer scans.
- **Live filtering, sorting & summaries:** Cached derived views for status filters (`All`, `Active`, `No Response`, `Issues`), search by IP or status, numeric IP / status / latency sorting, a `No response` toggle, and a non-overlapping bottom summary strip with tabular numerals and average RTT.
- **Saved subnet presets & local subnet detection:** Add, edit, and delete validated CIDR presets persisted locally via `UserDefaults`, plus one-click active IPv4 subnet detection via `getifaddrs`.
- **CSV & JSON export:** RFC 4180-escaped CSV sharing/copying and ISO-8601 JSON payload export including scan summary metadata.
- **Deterministic fixture mode:** Pass `--demo-fixtures`, `--demo-empty`, `--demo-scanning`, or `--demo-error` to launch with synthetic RFC 5737 (`192.0.2.0/24`) data for previews, UI tests, and screenshots.
- **Native macOS Settings & About:** Sidebar settings shell (`⌘,`) with General defaults, Saved Subnets CRUD, and an About pane displaying the stamped `CFBundleShortVersionString (CFBundleVersion, GitCommit)` build version.
- **Keyboard shortcuts:** `⌘R` start/cancel scan, `⌘.` stop immediately, `⇧⌘D` detect local subnet, `⌘K` clear results, `⌘,` settings (macOS).

## Building & Testing

### Requirements
- Xcode 27 / Swift 6
- Optional local signing overrides copied from `Config/Local.xcconfig.example` to gitignored `Config/Local.xcconfig`

### Commands

```bash
# Core library unit tests (SwiftPM, zero external dependencies)
swift test

# Quality gates
make lint        # swiftlint --strict + swiftformat --lint
make check       # swift build + macOS & iOS Simulator builds
make test        # swift test + macOS unit tests (skips UI tests)

# Direct Xcode builds
xcodebuild -project PingScanner.xcodeproj -scheme PingScanner -configuration Debug -sdk macosx build
xcodebuild -project PingScanner.xcodeproj -scheme PingScanner -configuration Debug -destination 'generic/platform=iOS Simulator' build
```

## Versioning & Signing

- Signing lives in `Config/Signing.xcconfig`, which optionally includes a gitignored `Config/Local.xcconfig` (`DEVELOPMENT_TEAM` is never committed in `project.xcproj`).
- An `Inject Git Version` build phase writes `CFBundleShortVersionString` (`YYYY.M.D`), `CFBundleVersion` (`YYYYMMDDNN`), and `GitCommit` (short hash) into the built `Info.plist` **only when changed**, preserving the incremental code-signing seal.
- On macOS, deploy Release bundles with `ditto` (never `cp -R`) and verify with `codesign --verify --deep --strict`.

## Honest Strengths & Limitations

- **Strengths:** Clean separation between the UI-free `PingScannerKit` library and the SwiftUI app; strict Swift 6 concurrency; comprehensive Swift Testing coverage for CIDR edge cases, concurrency ceilings, cancellation races, persistence, and export formatting; polished Light/Dark UI with zero nested-scroll or footer-overlap bugs.
- **Limitations:**
  - macOS builds run outside the App Sandbox (`ENABLE_APP_SANDBOX = NO`) so `SimplePingKit` can open raw ICMP sockets.
  - iOS and iPadOS builds require approving the Local Network permission prompt when scanning your LAN.
  - IPv4 CIDR scanning is supported today; IPv6 scanning is not yet implemented.
  - External builds of the full Xcode app require access to the `SimplePingKit` Swift package dependency (see `NEEDS_HUMAN.md` for mirroring notes). `PingScannerKit` itself has zero external dependencies and runs `swift test` standalone.
  - Live ICMP replies have not been exercised on physical hardware during unattended QA; see `NEEDS_HUMAN.md`.

## License

MIT License — see [LICENSE](LICENSE).
