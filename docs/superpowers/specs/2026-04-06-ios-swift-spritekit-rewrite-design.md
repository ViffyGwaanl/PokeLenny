# iOS SwiftUI + SpriteKit Native Rewrite Design

**Date:** 2026-04-06  
**Project:** PokeLenny / LennyRPG  
**Scope:** iOS-only native rewrite with `SwiftUI + SpriteKit`, preserving current game content and core gameplay while targeting App Store-grade touch, audio, and offline quality.

---

## Overview

Rebuild the current `Vue + Phaser` game as an iOS-native application. The target product is not a WebView shell and not a cross-platform codebase. It is an iPhone/iPad-first app with:

- native UI and navigation in `SwiftUI`
- overworld rendering and movement in `SpriteKit`
- a pure Swift domain layer for progression, battle rules, content loading, and persistence
- offline-first gameplay with networking kept optional and isolated

The rewrite should preserve the existing content set and game structure:

- 280 playable guests and localized quiz content after current source exclusions
- 28 map/stage progression
- capture / battle / XP / HP progression loop
- collection, settings, tutorial, and end-of-run flows

The rewrite should **not** attempt a literal source-level port. The current codebase is split across a web UI shell and a web game runtime, so the native project needs a new architecture, not a direct translation.

---

## Decision Record

### Options Considered

#### 1. Keep the web app and wrap it in an iOS shell

**Pros**
- fastest path to installable iOS app
- preserves nearly all existing code
- lowest migration risk in the short term

**Cons**
- iOS touch, audio, memory, resume, and performance ceilings remain web-constrained
- architecture debt remains
- does not achieve the “native final quality” goal

#### 2. Rewrite in Flutter + Flame

**Pros**
- good fit for 2D gameplay
- easier future Android expansion
- strong developer velocity

**Cons**
- still not the highest-quality iOS endpoint
- introduces a second framework/runtime abstraction
- unnecessary if iOS is the only committed target

#### 3. Rewrite in SwiftUI + SpriteKit

**Pros**
- best iOS touch, animation, audio, memory, and lifecycle integration
- clean separation between app shell and game runtime
- best long-term fit for an iOS-only product

**Cons**
- highest rewrite cost
- requires canonicalizing data and rules first
- more upfront architecture work

### Recommendation

Choose **SwiftUI + SpriteKit**.

This is the only option that aligns with the stated priority: maximize final iOS product quality rather than optimize for code reuse or future multi-platform reach.

---

## Current-State Summary

The current project is already split in a way that suggests a native target architecture:

- `Vue` owns most presentation surfaces and app-level state orchestration.
- `Phaser` mainly owns the overworld runtime.
- battle, collection, settings, tutorial, leaderboard, and end-state screens are HTML/Vue overlays rather than true Phaser scenes.
- gameplay rules are spread across `App.vue`, `useBattleState.js`, `GameState.js`, `GuestData.js`, and Phaser scene code.
- most content is already local and offline-capable.

Known content caveats already visible in the repo:

- 5 playable guest records are not mapped into the current `STAGE_CONFIG`
- 12 playable English guest records are missing external episode URLs
- 3 English questions have answers that do not appear in their choices
- 14 localized questions still have null or unknown difficulty labels

### Current Responsibilities

#### Vue shell

- main UI orchestration: `src/App.vue`
- Phaser mount point: `src/PhaserGame.vue`
- battle UI: `src/components/BattleScreen.vue`
- collection / settings / tutorial / share / leaderboard overlays: `src/components/*`

#### Phaser runtime

- game bootstrap: `src/game/main.js`
- boot and asset preload: `src/game/scenes/Boot.js`, `src/game/scenes/Preloader.js`
- main menu scene: `src/game/scenes/MainMenu.js`
- overworld movement, collision, NPC placement, minimap, transitions: `src/game/scenes/Overworld.js`

#### Shared-but-implicit domain logic

- progression formulas and app-level state: `src/App.vue`
- battle formulas and outcomes: `src/components/battle/useBattleState.js`
- save data and persistence: `src/game/GameState.js`
- guest/question loading and guest selection: `src/game/GuestData.js`
- guest titles and stage progression config: `src/game/GuestTitles.js`, `src/game/StageConfig.js`

### Consequence

The rewrite is not “port Phaser to Swift.” It is:

1. extract a canonical game/domain contract from the current implementation
2. reassign presentation ownership to `SwiftUI`
3. rebuild only the overworld runtime in `SpriteKit`
4. move all cross-layer state updates into typed stores rather than an event bus

---

## Goals

- Ship an iOS-native game with better touch feel, audio behavior, lifecycle handling, and overall polish than the current web implementation.
- Preserve the current content universe and core gameplay loop.
- Make offline play first-class.
- Make networked features optional and isolated.
- Create a maintainable architecture where UI, game runtime, rules, content, and persistence are separate layers.
- Establish automated parity checks so the Swift rewrite does not drift from current gameplay rules.

---

## Non-Goals

- Android, web, or desktop parity in this project phase
- literal 1:1 port of every current implementation detail
- real-time multiplayer or live backend dependencies
- shipping cloud-only progression
- preserving the current `EventBus` pattern
- importing Phaser scene code into iOS in any direct form

---

## Scope Decomposition

This rewrite is too large for a single implementation plan. It must be split into subprojects.

### Subproject 0: Scope Freeze + Canonical Spec

- freeze gameplay expansion in the web app
- define the native target parity matrix
- agree on what counts as V1 parity vs optional polish

### Subproject 1: Domain + Content Foundation

- canonicalize content and rule data
- export normalized portable assets/contracts from the current repo
- create parity fixtures for progression and battle rules

### Subproject 2: Native App Shell

- create `SwiftUI` app structure
- implement launch flow, menu flow, settings, collection, tutorial, and state containers

### Subproject 3: Overworld Vertical Slice

- render one playable overworld in `SpriteKit`
- player movement, collisions, NPC spawn, encounter trigger, save/resume

### Subproject 4: Battle Vertical Slice

- native battle flow with deterministic rules from the shared model layer
- answer selection, HP/XP updates, result handling

### Subproject 5: Scale-Out + Content Completion

- all `28` maps/stages and all `280` playable guest records
- explicit product handling for the current `5` unstaged guests and `12` missing URLs
- localized content, audio, collection completion, and any optional local-only leaderboard work

### Subproject 6: Hardening + Release

- device profiling
- save migration/versioning
- crash and resume stability
- App Store packaging and TestFlight

The first detailed implementation plan should cover **Subproject 1**. That is the highest-leverage work and de-risks every later phase.

---

## Target Architecture

## 1. App Shell: `SwiftUI`

`SwiftUI` should own:

- launch and content-loading flow
- main menu
- tutorial
- settings
- collection
- encounter confirmation
- battle screen
- level-up modal
- game-over screen
- leaderboard screen
- share/export flows

### Why

These are already effectively app-shell overlays in the current project. Rebuilding them in `SwiftUI` preserves their current role while improving state flow, accessibility, and lifecycle control.

---

## 2. Overworld Runtime: `SpriteKit`

`SpriteKit` should own:

- tilemap rendering
- camera movement
- minimap
- player movement
- walkability/collision
- NPC node placement
- world/segment transitions
- tap/proximity interaction detection

### Why

This is the one part of the current app that is truly “game runtime” oriented and benefits from a scene graph, render loop, and native touch handling.

---

## 3. Shared Domain Layer: Pure Swift

Create a pure Swift module that owns:

- player state
- save-game model
- guest/question/stage/world models
- XP thresholds and level progression
- HP changes
- bonus/perfect battle rules
- battle outcomes and result payloads
- collection state
- session state
- current encounter / current battle context

### Requirements

- no UI dependencies
- no SpriteKit dependencies
- deterministic and unit-testable
- fully serializable with `Codable`

This layer becomes the single source of truth that replaces the current split logic between `App.vue`, `useBattleState.js`, and `GameState.js`.

---

## 4. Content Pipeline

The native project should not ingest today’s JS modules directly. Instead, create a canonical content contract exported from the current repo.

### Reusable Content

- `public/assets/questions.json`
- `public/assets/questions-zh.json`
- `public/assets/avatars/*`
- `public/assets/audio/music/*`
- `public/assets/fonts/*`
- `public/assets/tilemaps/*`
- major image assets in `public/assets/*`

### Reusable But Needing Conversion

- `src/game/StageConfig.js`
- `src/game/GuestTitles.js`
- `src/game/scenes/overworld/worldConfig.js`

These should become JSON or Swift-native constants generated from a canonical export step.

### Required Normalization

The exporter must resolve and/or flag:

- guest alias mismatches and typo mappings
- derived IDs currently created at load time
- avatar path derivation rules
- difficulty enum normalization
- missing `url` fields
- answers that do not exactly match any choice
- non-person episodes excluded by current game logic
- differences between English and Chinese difficulty labels

This normalization step is mandatory. Without it, the Swift app will inherit hidden data ambiguity.

---

## 5. Persistence Layer

Replace browser `localStorage` usage with repositories backed by iOS storage.

### Target Stores

- `SaveRepository`: player progress, captures, unlocked stages, NPC state, preferences
- `SessionStore`: in-memory observable runtime state
- `LeaderboardRepository`: local-first records and optional remote sync

### Requirements

- `Codable` persistence
- schema versioning
- explicit migration strategy
- save corruption handling

---

## 6. Audio and Haptics

Create a native application audio policy layer that owns:

- mute/unmute preference
- world vs battle vs result track policy
- interruption handling
- background/foreground resume behavior
- optional haptic feedback for battle outcomes, captures, and level-up moments

Networking and SpriteKit scenes may request audio actions, but should not own audio policy.

---

## 7. State Flow

### Current Problem

The current repo uses `EventBus` as the contract between the Phaser world and Vue overlays.

### Target

Native state should be typed and observable:

- `AppStore` or `SessionStore` as the observable app state container
- strongly typed actions / reducers or equivalent mutation methods
- `SwiftUI` views observe store state
- `SpriteKit` scene reads and dispatches typed actions through a narrow bridge

This removes today’s ad hoc event coupling and makes battle/overworld transitions deterministic.

---

## UX Ownership Mapping

| Current Surface | Current Owner | Native Owner |
|----------------|---------------|--------------|
| Boot / preload | Phaser | SwiftUI launcher + content loader |
| Main menu | Phaser scene | SwiftUI |
| Overworld map | Phaser scene | SpriteKit |
| Encounter prompt | Vue overlay | SwiftUI |
| Battle | Vue overlay | SwiftUI |
| Collection | Vue overlay | SwiftUI |
| Settings | Vue overlay | SwiftUI |
| Tutorial | Vue overlay | SwiftUI |
| Level-up modal | Vue overlay | SwiftUI |
| Game over | Vue overlay | SwiftUI |
| Leaderboard | Vue overlay | SwiftUI |

---

## Offline and Network Policy

The native app should be **offline-first**.

### Offline by Default

- all content bundled locally
- all core gameplay available without network
- local save system authoritative for play progression
- V1 may omit leaderboard entirely; if retained, it must work without network

### Network Optional

- remote leaderboard submission and fetch, if ever reintroduced after V1
- external episode/article links
- share/export integrations

If network is unavailable, the app must still be fully playable.

---

## Verification Strategy

Verification must be phase-gated, not deferred to the end.

### Required Verification Assets

- parity matrix for feature ownership and behavior
- canonical content validation step
- deterministic battle/progression fixtures generated from current rules
- unit tests for domain rules
- integration tests for save/load, encounter, and battle progression
- UI tests for launch/menu/battle/collection flows
- manual playtest scripts on real devices

### Most Important Rule

Do not let the native UI layer redefine game rules. Port the rules once into the shared model layer and verify them against fixtures from the current JS implementation.

---

## Milestones

### Milestone 1: Approved Native Spec + Parity Matrix

- scope frozen
- parity matrix agreed
- data risks and licensing risks visible

### Milestone 2: Canonical Domain and Content Contract

- normalized portable game data exported from this repo
- parity fixtures for battle and progression rules
- no hidden alias/difficulty/path ambiguity

### Milestone 3: Native App Shell Working

- launch -> menu -> settings -> collection -> tutorial flow in `SwiftUI`

### Milestone 4: First Playable Native Vertical Slice

- one map
- one guest encounter
- one complete battle
- one save/resume loop

### Milestone 5: Feature-Complete Beta

- all content available
- explicit handling for unstaged guests and missing episode URLs
- offline stable
- leaderboard omitted or fully isolated and non-fatal

### Milestone 6: Release Candidate

- acceptable performance on target devices
- no save-loss bugs
- no major parity regressions

---

## Major Risks and Mitigations

### 1. Rules Drift

**Risk:** Swift rewrite changes gameplay behavior accidentally.  
**Mitigation:** create deterministic fixtures from current JS logic before UI rewrite.

### 2. Data Ambiguity

**Risk:** aliases, typos, missing URLs, answer mismatches, and localized difficulty labels create inconsistent native behavior.  
**Mitigation:** build canonical export + validation pipeline first.

### 3. Scope Collapse

**Risk:** trying to port all screens and all maps before validating the native runtime.  
**Mitigation:** ship one end-to-end vertical slice before scale-out.

### 4. Asset/Content Rights

**Risk:** current repo shows inconsistent rights statements and incomplete attribution around third-party assets and sourced content.  
**Mitigation:** legal/content audit before release candidate; do not assume current repo is App Store-ready from a rights perspective.

### 5. Map Porting Complexity

**Risk:** Tiled/Phaser-specific assumptions do not map cleanly to SpriteKit runtime behavior.  
**Mitigation:** prototype one map early and treat tilemap import as its own risk track.

---

## Out of Scope

- Android implementation
- macOS native app
- server-authoritative progression
- live multiplayer
- a direct Phaser runtime bridge
- preserving existing web-only SEO/PWA metadata

---

## Assumptions

- iOS is the only committed native target for now.
- English and Simplified Chinese both remain supported.
- Current guest/question content remains the source of truth unless explicitly curated.
- Offline play is more important than cloud leaderboard parity.
- V1 may ship without any leaderboard feature.

---

## Recommended Next Step

Write the first implementation plan for **Subproject 1: Domain + Content Foundation** inside the current repository. That work produces:

- a canonical portable content contract
- normalized assets/guest/stage metadata
- rule fixtures for parity testing

This is the highest-leverage foundation for the native rewrite and the safest first place to invest engineering effort.
