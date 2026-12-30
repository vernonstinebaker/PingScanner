# PingScanner — Design System

## Identity & Tone
PingScanner is a focused, calm, native network-discovery instrument for macOS, iOS, and iPadOS. It favors crisp telemetry readability over visual clutter: tabular numerals, monospaced IPv4 columns, restrained teal-cyan signal accents, and clean semantic status encoding that reads effortlessly in both Light and Dark appearances.

## Color System
- **Accent (`AccentColor`)**: Refined signal teal (`#0B8487` Light / `#2BD4CC` Dark) for primary actions, active selections, focus rings, and radar sweep accents.
- **Semantic Status**:
  - Reachable / Active: `.green` (`checkmark.circle.fill`)
  - No Response: `.orange` (`minus.circle`)
  - Error: `.red` (`exclamationmark.triangle.fill`)
  - Cancelled: `.secondary` (`pause.circle`)
  - Pending: `.secondary` (`clock`)
- **Surfaces**:
  - Light: clean system grouped/window background with subtle hairline borders (`Color.primary.opacity(0.08)`), soft card elevation, and crisp high-contrast ink.
  - Dark: native elevated dark surfaces with dual hairline/material depth (glass cards inside Settings matching the fleet `llmchat-mac-settings-ui` vocabulary).
- **Latency Signal Bars**: 3-bar miniature indicator alongside reachable hosts:
  - Fast (< 15 ms): 3 bars, green
  - Moderate (15–50 ms): 2 bars, teal/yellow-green
  - Slow (> 50 ms): 1 bar, orange

## Typography
- **IPv4 Addresses**: `.body.monospaced()` so octets stay aligned visually down every row.
- **Metrics & Counters**: `.monospacedDigit()` on every count, percentage, progress indicator, and millisecond latency readout to prevent horizontal jitter during live scans.
- **Section Labels (Settings)**: 10pt bold uppercase tracked micro-labels paired with a 4×14pt accent capsule (`SettingsSubsection`).
- **Headers**: Rounded semibold hierarchy for Settings headers and hero stat values, keeping body and detail text crisp and readable across Dynamic Type sizes.

## Motion
- Purposeful, understated spring/ease transitions when switching filters, showing/hiding the scan progress bar, and selecting Settings sidebar sections.
- Always honors `@Environment(\.accessibilityReduceMotion)` — substituting cross-fades or instant state changes when Reduce Motion is enabled.

## States
- **First-Launch / Empty**: `ContentUnavailableView` with radar SF Symbol, concise one-line explanation, primary **Scan** action, and quick **Detect Local Subnet** / preset chips.
- **Scanning / Loading**: Determinate `ProgressView` with live `completed / total` tabular count, animated signal dot, and instant **Cancel** (`⌘.`).
- **Filtered Empty (No Matches)**: Distinct `ContentUnavailableView` offering a one-click **Clear Filters** button.
- **Error / Validation**: Inline dismissible banner with plain-language cause and recovery suggestion (never raw `NSError` `userInfo` dumps).
- **Summary Strip**: Pinned via `safeAreaInset(edge: .bottom)` so it never overlaps the final result rows.

## Platform Citizenship
- **macOS**: `NavigationSplitView` sidebar (**Scanner**, **Saved Subnets**, **Status Filters** with live counts), menu bar `Commands` (`⌘R` Scan, `⌘.` Cancel, `⌘K` Clear, `⇧⌘D` Detect Subnet, `⇧⌘E` Export CSV), native `Settings` window (`⌘,`) adopting the fleet `llmchat-mac-settings-ui` design (sidebar, glass surfaces, labeled **Add Subnet** button below the list, one Add/Edit sheet, visible pencil and trash row actions, and About page displaying the full fleet version stamp).
- **iOS / iPadOS**: Collapsible navigation layout (single-column stack on iPhone, split view on iPad), no automatic keyboard popup on launch, automatic keyboard dismissal when starting a scan, toolbar Settings/About sheet with saved-subnet CRUD and version stamp.
- **Accessibility**: Explicit VoiceOver labels/values on status rows, latency bars, metric chips, and icon-only buttons; full keyboard navigation; high-contrast semantic colors.

## App Icon
Custom vector-rendered concentric radar pulse on a deep ocean-slate field with luminous aqua-teal sweep arc, crisp beacon center, and three active host node dots (Light, Dark, and Tinted variants). Source script: `scripts/generate-app-icon.swift`; marketing copy: `docs/assets/AppIcon-1024.png`.
