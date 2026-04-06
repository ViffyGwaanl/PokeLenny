# iOS Rewrite Program Roadmap

**Goal:** Turn the current Vue + Phaser game into an iOS-native, offline-first `SwiftUI + SpriteKit` product with deterministic gameplay parity and no mandatory network dependencies.

**Architecture:** Treat the current web repo as the source of truth for content and gameplay rules only. Keep future native UI in `SwiftUI`, overworld runtime in `SpriteKit`, and all gameplay/persistence logic in a pure Swift domain module that consumes the exported JSON contract from this repository.

**Tech Stack:** Current repo: Node.js ESM export/validation tooling. Future native repo: Swift 6, SwiftUI, SpriteKit, XCTest, `Codable`, local persistence, and Xcode project tooling.

---

## Current Verified Baseline

- `Subproject 1: Domain + Content Foundation` is implemented in this repository.
- Fresh verification evidence on 2026-04-06:
  - `npm run test:ios-contract` -> pass (`5/5`)
  - `npm run build:ios-contract` -> success with `280` English guests, `280` Chinese guests, `275` staged guests, `5` unstaged guests, `28` stages, `13` aliases
  - `npm run validate:ios-contract` -> success with `unexpectedIssueCount: 0` against the current known defect baseline

## Product Decisions

- iOS-only is the committed target for V1.
- `SwiftUI + SpriteKit` is the chosen rewrite architecture.
- Offline play is mandatory.
- Remote leaderboard is out of V1 scope. V1 may omit leaderboard entirely; if it returns later, it must be isolated and non-fatal.
- External episode links are optional metadata only because `12` playable English records currently have no URL.
- The `5` unstaged playable guests require explicit product disposition during content scale-out; they cannot be silently assumed to fit the current `28`-stage progression.

## Critical Path

1. Keep the JSON content contract stable and verified in the current repo.
2. Create the native app shell and pure Swift domain foundation around that contract.
3. Build one fully playable overworld vertical slice in `SpriteKit`.
4. Build one fully playable battle vertical slice in `SwiftUI` backed by parity fixtures.
5. Scale the native runtime to all shipped content with explicit handling for current content anomalies.
6. Harden save/resume, performance, accessibility, and release packaging.

## Program Milestones

### Milestone A: Contract Locked

- `shared/ios-contract/*` is the only input consumed by native code.
- Contract export, validation, and fixtures are part of CI or pre-release verification.
- Any content drift requires explicit contract/test updates.

### Milestone B: Native Shell Running

- Xcode project builds on simulator and device.
- Contract loads into Swift models.
- Launch, menu, settings, tutorial, and collection surfaces exist without a web runtime.

### Milestone C: First Playable Slice

- One map loads in `SpriteKit`.
- One encounter can transition into battle and back.
- Save/resume works across app background/foreground transitions.

### Milestone D: Content-Complete Beta

- All `28` stages load natively.
- All `280` playable guest records are addressable in the native content layer.
- The `5` unstaged guests have a documented outcome: staged, collection-only, or cut from V1.
- Missing URLs and content defects are either curated or explicitly handled in UI.

### Milestone E: Release Candidate

- No save-loss regressions.
- No major parity regressions against exported fixtures.
- Performance budgets met on target devices.
- App Store privacy, asset rights, and offline behavior are verified.

## Subproject Plan Queue

### Subproject 2: Native App Shell

**Planned file:** `docs/superpowers/plans/2026-04-06-ios-native-app-shell.md`

**Scope**
- Create the iOS app target and package structure.
- Define the Swift domain models that decode `shared/ios-contract`.
- Implement launch flow, menu flow, settings, tutorial, collection, and app-wide state containers.
- Define persistence, audio ownership, and scene routing boundaries.

**Exit criteria**
- Cold launch to playable menu on simulator and one physical device.
- Contract content loads with no runtime decode failures.
- App can start a session, persist it locally, and restore it after relaunch.

### Subproject 3: Overworld Vertical Slice

**Planned file:** `docs/superpowers/plans/2026-04-06-ios-overworld-vertical-slice.md`

**Scope**
- Import one world/segment into `SpriteKit`.
- Implement movement, camera, collisions, NPC spawn placement, encounter trigger, and return-to-map flow.
- Bridge `SpriteKit` scene events to the app/domain store.

**Exit criteria**
- One full encounter can be reached by walking the map.
- Background/foreground transitions do not corrupt state.
- Performance is acceptable on the lowest supported device target.

### Subproject 4: Battle Vertical Slice

**Planned file:** `docs/superpowers/plans/2026-04-06-ios-battle-vertical-slice.md`

**Scope**
- Implement deterministic question flow in `SwiftUI`.
- Port HP/XP/perfect-battle rules into pure Swift.
- Consume the exported progression and battle fixtures as parity tests.

**Exit criteria**
- A battle can be completed end-to-end with correct win/loss outcomes.
- Swift unit tests prove parity for exported progression and battle fixtures.
- Battle result updates save state and collection state correctly.

### Subproject 5: Scale-Out and Content Completion

**Planned file:** `docs/superpowers/plans/2026-04-06-ios-scale-out-and-content-completion.md`

**Scope**
- Extend native content loading to all `28` stages and all `280` playable guest records.
- Ship both English and Simplified Chinese content.
- Resolve the `5` unstaged guests and `12` missing URLs with explicit product rules.
- Decide whether leaderboard remains omitted, becomes local-only, or stays deferred.

**Exit criteria**
- Native build can navigate all shipped stage content without content loader failures.
- Collection completion logic matches the contract.
- No hidden data anomalies remain unclassified.

### Subproject 6: Hardening and Release

**Planned file:** `docs/superpowers/plans/2026-04-06-ios-hardening-and-release.md`

**Scope**
- Device matrix testing, performance budgets, memory profiling, save migration/versioning, crash recovery, accessibility, privacy, attribution, TestFlight, and App Store submission prep.

**Exit criteria**
- Release checklist passes on the defined device matrix.
- Resume, reinstall, and upgrade scenarios do not lose user progress.
- Legal, privacy, and release blockers are closed.

## Cross-Cutting Verification Rules

- Native code must never read the old JS modules directly.
- Every gameplay-rule change must update parity fixtures or explain why parity intentionally changed.
- Every content change must update export and validation baselines.
- Offline launch, play, save, suspend, and resume are mandatory smoke tests for each subproject after Subproject 2.

## Immediate Next Action

Write and execute `Subproject 2: Native App Shell` as the next detailed implementation plan after the current contract foundation changes are reviewed and committed.
