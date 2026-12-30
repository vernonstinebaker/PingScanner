# PingScanner — Decisions Log

## D-001 (2026-12-30): Replace broken `ping-cli` `Package.swift` with `PingScannerKit`
- **Context:** Root `Package.swift` declared an executable `ping-cli` targeting a nonexistent `Sources/PingCLI` directory, breaking `swift build && swift test`.
- **Decision:** Repurpose root `Package.swift` as a pure-Foundation, zero-dependency `PingScannerKit` Swift 6 library with Swift Testing tests (`Tests/PingScannerKitTests`). Link it as a local package inside `PingScanner.xcodeproj`.
- **Rationale:** Keeps core IPv4/CIDR math, models, summary statistics, scan engine/coordinator, preset persistence, CSV/JSON export, version info parsing, and subnet calculation UI-free and rapidly testable via `swift test`, while leaving `SimplePingKit` confined to the app adapter layer.

## D-002 (2026-12-30): Pure-Swift IPv4 parsing and RFC 3021 / scan-cap semantics
- **Context:** `CIDR.swift` used `Darwin.inet_pton` and `Int(pow(2.0, ...))` with no overflow protection or scan-size guard; `/0`–`/8` could OOM-crash the app, and `/31` yielded zero usable hosts.
- **Decision:** Implement strict pure-Swift IPv4 parsing/formatting in `PingScannerKit` (no Darwin C dependency, rejects empty segments, leading zeros, whitespace, and `+` signs). Support `/32` (1 host) and RFC 3021 `/31` (2 usable hosts). Guard enumeration with a configurable scan host cap (default 4,096 hosts, `/20` max for full subnet scan) and safe saturating/UInt64 display counts for larger prefixes.
- **Rationale:** Eliminates OOM crashes, makes `PingScannerKit` portable across Apple platforms and Linux, and handles every valid IPv4 prefix cleanly.

## D-003 (2026-12-30): RFC 5737 (`192.0.2.0/24`) for defaults, placeholders, fixtures, and screenshots
- **Context:** Fleet privacy standards forbid exposing private LAN/Tailscale IPs or hostnames in code, fixtures, screenshots, or docs.
- **Decision:** Use RFC 5737 documentation subnet `192.0.2.0/24` (and `198.51.100.0/24`, `203.0.113.0/24`) for placeholders, tests, synthetic golden fixtures (`--demo-fixtures`), documentation, and screenshots. Provide a live **Detect Local Subnet** action using `getifaddrs` so real users get their actual subnet at runtime without any hardcoded private range.
- **Rationale:** Zero risk of leaking private network topology while giving real users immediate one-click usability.

## D-004 (2026-12-30): Keep `SimplePingKit` dependency working; document external mirror gap
- **Context:** `PingScanner.xcodeproj` resolves `SimplePingKit` from the internal Gitea host (`vds/SimplePingKit`), which is not yet mirrored on GitHub. Modifying `SimplePingKit` is outside repo scope.
- **Decision:** Do not fabricate a non-existent GitHub URL or alter unrelated repos. Keep the working package dependency in `PingScanner.xcodeproj`, omit internal hostnames from `README.md` / portfolio copy, and record mirroring `SimplePingKit` in `NEEDS_HUMAN.md`.

## D-005 (2026-12-30): Keep `PingScannerUITests` on XCTest
- **Context:** `modernize-tests` states XCUIAutomation UI tests cannot run on Swift Testing.
- **Decision:** Write all unit/integration tests (`Tests/PingScannerKitTests` and `PingScannerTests`) in Swift Testing (`@Suite`, `@Test`, `#expect`). Keep `PingScannerUITests` on XCTest and run it only on the remote desktop Mac over SSH.

## D-006 (2026-12-30): Remove `com.apple.security.network.server` entitlement & DEBUG auto-scan
- **Context:** `PingScanner` only sends outbound ICMP echo requests via `SimplePing` (macOS sandbox disabled for raw sockets). `PingScannerApp` also launched a LAN scan automatically 0.5s after launch in `#if DEBUG && os(macOS)`.
- **Decision:** Remove the DEBUG auto-scan completely (fixes unwanted network traffic and test-host interference). Remove unused `com.apple.security.network.server` entitlement while keeping `com.apple.security.network.client`.

## D-007 (2026-12-30): Programmatic geometric App Icon + Light/Dark/Tinted variants
- **Context:** `Assets.xcassets/AppIcon.appiconset/` has zero image assets.
- **Decision:** Render a crisp custom geometric radar/pulse icon programmatically at 1024×1024 (Light, Dark, and Tinted iOS variants plus all macOS 16–512 1x/2x sizes) and export `docs/assets/AppIcon-1024.png`.
- **Rationale:** Pixel-exact vector geometry stays sharp from 16×16 menu/Finder icons up to 1024×1024 marketing assets, with zero generative artifacts.

## D-008 (2026-12-30): Mutate `project.xcproj` via `xcodeproj` CLI + `xcprojformatter`
- **Context:** Project rules require JSON `project.xcproj` with canonical formatting and no direct hand-edits of the project file.
- **Decision:** Use `/Applications/Xcode.app/Contents/Developer/usr/bin/xcodeproj` for all build settings, script build phases, and local package linking, followed by `xcprojformatter --update PingScanner.xcodeproj`.
