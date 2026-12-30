# Xcode Security Settings — Decision Log

**Project:** `PingScanner`
**Updated:** 2026-12-30
**Languages detected:** Swift (app + `PingScannerKit`); Objective-C inside external dependency `SimplePingKit`.

## Summary of Build Settings

| Setting | Value | Rationale |
|---|---|---|
| `GCC_WARN_ABOUT_RETURN_TYPE` | `YES_ERROR` | Already hardened at project level |
| `GCC_WARN_UNINITIALIZED_AUTOS` | `YES_AGGRESSIVE` | Already hardened at project level |
| `GCC_WARN_64_TO_32_BIT_CONVERSION` | `YES` | Already hardened at project level |
| `CLANG_WARN_EMPTY_BODY` | `YES` | Already hardened at project level |
| `SWIFT_VERSION` | `6.0` | Upgraded from `5.0` to enforce Swift 6 strict concurrency |
| `ENABLE_HARDENED_RUNTIME` | `YES` | Enabled on `PingScanner` app target |
| `ENABLE_APP_SANDBOX` | `NO` | Intentionally disabled on macOS so `SimplePingKit` can open raw ICMP sockets |
| `com.apple.security.network.client` | `true` | Retained in `PingScanner.entitlements` |
| `com.apple.security.network.server` | removed | Unused by outbound ICMP echo client |
| `ENABLE_USER_SCRIPT_SANDBOXING` | `NO` | Required for the `Inject Git Version` Run Script phase to read `.git` metadata and update the built `Info.plist` (matching sibling fleet repos `LLMChat` and `llmserverplus`) |
| `ENABLE_ENHANCED_SECURITY` | Deferred | Not enabled automatically to avoid provisioning-profile conflicts with `hardened-process` entitlements across macOS/iOS/visionOS; evaluate during a future dedicated signing audit |
