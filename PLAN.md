# PingScanner — Active Modernization Plan

This file is the single source of truth for fleet modernization and remediation of **PingScanner**. Read `AGENTS.md` first.

<!-- FLEET-LEDGER-BEGIN -->
## Session Recovery & Status Ledger — read this first

| Field | Value |
|---|---|
| Status | `in_progress` |
| Current phase | Phase 4: Release Deploy & Visibility-Compliant Publishing |
| Next step | Commit curated screenshots, build/deploy Release macOS + iOS, push Gitea, create GitHub mirror, update portfolio |
| Last verified commit | `46e4e58` |
| Build/Test gate | `swift test` (22/22); macOS unit tests (6/6); iOS UI tests (2/2 on remote Mac); `swiftlint --strict` (0); `swiftformat --lint` (0) |
| Last verification | 2026-12-30 — Round 5 clean UI test pass + `2026.12.30 (2026123005, 46e4e58)` rendered in About + Release macOS/iOS builds & seals OK |
| Files currently dirty | `docs/screenshots/*`, `ISSUES.md`, `PROGRESS.md`, `PLAN.md` |
| Blockers | None (`SimplePingKit` public mirror noted in `NEEDS_HUMAN.md`) |

**Status values:** `not_started` · `in_progress` · `blocked` · `phase_complete` · `done`.

### Agent handoff / recovery protocol

1. Read `AGENTS.md`, then this ledger.
2. Run `git status -sb` and `git log -5 --oneline`. Compare HEAD with **Last verified commit**.
3. If the tree is dirty, inspect the diff before changing anything; never discard unknown work.
4. Run the baseline build/test gate before making edits.
5. Work phase by phase following TDD (failing test → minimal fix → refactor → mutation check), updating this ledger and committing each working milestone.
<!-- FLEET-LEDGER-END -->

<!-- FLEET-MODERNIZATION-CHECKLIST-BEGIN -->
## Fleet Modernization & Compliance Checklist (2026-12-29)

### Phase 0: Preflight & Baseline
- [x] Read `AGENTS.md`, `~/Programming/Swift/AGENTS.md`, and the Status Ledger above
- [x] Inspect `git status -sb`, `git log -5 --oneline`, and any pre-existing dirty files
- [x] Record baseline build/test results in `PROGRESS.md` (and load relevant `~/.agents/skills/`)

### Phase 1: Standards, Signing & Tooling Gaps
- [x] Wire conditional `Inject Git Version` build phase (`YYYY.M.D`, `YYYYMMDDNN`, `GitCommit`) and display in Settings/About
- [x] Migrate `ObservableObject` / Combine view models to `@MainActor @Observable`
- [x] Finish migrating remaining `XCTest` tests to Swift Testing (`@Suite`, `@Test`, `#expect`)
- [x] Add/update `README.md` (purpose, build/run instructions, honest status)
- [x] Add MIT `LICENSE`
- [x] Add `.swiftlint.yml` matching `LLMChat` / `llmserverplus` strict baseline
- [x] Add `.swiftformat` matching `LLMChat` / `llmserverplus`
- [x] Add `Makefile` targets (`lint`, `check`, `test`, `dead-code`) matching `LLMChat`

### Phase 2: Architecture & Test Modernization (TDD)
- [x] Audit existing features/tests before planning code changes (do not rewrite working logic needlessly)
- [x] Complete any `@Observable` and Swift Testing migrations with failing-test-first TDD + mutation checks
- [x] Remove unused code / compiler warnings; run `swiftlint --strict` and `swiftformat --lint`

### Phase 3: Craft, QA & Polish
- [x] Run 5 full test/fix/polish rounds: clean Release builds (0 warnings, `codesign --verify --deep --strict`), synthetic-fixture screenshots (Light/Dark, small/large windows, iPhone/iPad where supported), edge/error/offline stress tests, `ISSUES.md` fixes
- [x] Keep `README.md`, `DESIGN.md` (if UI app), `ISSUES.md`, `DECISIONS.md`, `PROGRESS.md`, and `NEEDS_HUMAN.md` current

### Phase 4: Visibility-Compliant Publishing
- [ ] Push `main` to Gitea (`orangepi`) source of truth
- [ ] Create/verify public GitHub push mirror (`sync_on_commit: true`, `interval: "8h0m0s"`) and confirm matching HEAD
- [ ] Update `~/Programming/Websites/portfolio` (`index.html`, `projects/`, `assets/`, `data/stats-config.json`, `data/stats.js`) following `portfolio/AGENTS.md` and `portfolio/PLAN.md`
<!-- FLEET-MODERNIZATION-CHECKLIST-END -->
