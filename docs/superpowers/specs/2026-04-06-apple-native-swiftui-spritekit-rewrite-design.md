# Apple Native SwiftUI + SpriteKit Rewrite Design

**Date:** 2026-04-06  
**Project:** PokeLenny / LennyRPG  
**Status:** Approved design baseline for the full Apple-platform rewrite. This supersedes the earlier iOS-only rewrite framing for future planning work.  
**Scope:** Build a release-quality native Apple-platform game product for `iPhone`, `iPad`, and `macOS`, using `SwiftUI + SpriteKit`, preserving the core gameplay loop while upgrading the product shell, content quality, AI capabilities, platform adaptation, and release standards.

---

## Overview

Rebuild the current `Vue + Phaser` game as a native Apple-platform product rather than a web game wrapped in a shell. The result is not a literal source port. It is a new product architecture with:

- native app shell and navigation in `SwiftUI`
- overworld rendering and runtime behavior in `SpriteKit`
- a shared pure-Swift gameplay and content core
- `iPhone`, `iPad`, and `macOS` app targets with platform-specific interaction polish
- offline-first gameplay with no self-hosted backend requirement
- optional AI capabilities that can enter core encounters and battle-adjacent experiences, but always have a non-AI fallback path

The target is not an MVP. The target is a complete Apple-platform game product that is suitable for `App Store / TestFlight` distribution and also remains installable for local development without a custom server dependency.

---

## Final Product Decisions

### Platform Scope

- `iPhone` and `iPad` are the first release-quality targets.
- `macOS` is also an official product target, implemented as a native `SwiftUI + SpriteKit` app target rather than `Mac Catalyst`.
- `macOS` shares the same content, domain, and game-rule core as mobile, but gets distinct keyboard, mouse, focus, and window-management behavior.

### Release Sequencing

- Delivery order:
  1. `iPhone/iPad` reach release quality first
  2. `macOS` is brought to the same quality bar in parallel after the mobile foundation is stable

### Visual Direction

- Chosen direction: a complete Apple-platform native game product
- The rewrite may move materially away from the current web app’s visual identity if needed.
- The new visual system should feel native, premium, and platform-aware rather than “pixel UI polished up.”
- Map and battle content may preserve underlying game art and world identity, but product chrome, HUD framing, navigation, settings, collection, save UI, and AI surfaces should use a modern Apple-native presentation language.

### Networking and Backend Policy

- The product must not depend on a self-hosted backend.
- Core gameplay must remain playable offline.
- Networking is allowed where it adds value and can fail safely.
- External links may remain in the product.
- Leaderboards and any other backend-dependent social feature are not in the base release scope because they would create unnecessary service dependencies.

### AI Policy

- AI is in scope from the start.
- AI is not restricted to side features; it may participate in:
  - encounter context
  - battle explanation
  - content generation or extension
  - progression and recommendation systems
- AI integration uses third-party model APIs only. No custom AI backend is required.
- Supported provider families:
  - `OpenAI`
  - `Gemini`
  - `Claude`
- Users provide their own `API key`, `Base URL`, and related provider configuration.
- AI must always degrade safely. No AI configuration means the product still works as a complete game.

---

## Product Scope

## Must Ship

- native launch and loading flow
- main menu and session entry
- overworld map exploration
- encounter prompt and encounter transition flow
- battle loop with progression parity
- save, autosave, recovery, and migration support
- collection / compendium
- settings
- English and Simplified Chinese localization
- external links where content exists
- AI provider configuration
- AI-enhanced content, companion, and system features with deterministic fallback behavior

## Explicitly Out of the Base Release Scope

- self-hosted service dependencies
- remote leaderboard infrastructure
- mandatory sign-in
- cloud-authoritative progression
- shipping the web app runtime inside the native product

---

## Current-State Inputs

The rewrite starts from four input sources:

1. Current web gameplay implementation in this repository
2. Exported canonical contract in `shared/ios-contract/*`
3. Curated content fixes created during the rewrite
4. Source corpus in `lennys-newsletterpodcastdata-all/`

### Confirmed Current Repository Facts

- `280` playable guest records after current exclusions
- `28` stages in current progression
- `5` playable guest records are not yet mapped into `STAGE_CONFIG`
- `12` playable English records are missing external episode URLs
- `14` localized questions still have unknown or null difficulty values
- `3` English question records currently have answers not present in their choices

These data defects are not acceptable as hidden runtime behavior in the native product. They must be brought under an explicit content-governance workflow.

---

## Architecture

### Monorepo Structure

Keep the native rewrite in the existing repository. Add an `ios/` root containing one Apple-native workspace and shared Swift packages.

Recommended structure:

```text
PokeLenny/
  shared/ios-contract/...
  lennys-newsletterpodcastdata-all/...
  ios/
    PokeLenny.xcworkspace
    Apps/
      PokeLennyMobile/
      PokeLennyMac/
    Packages/
      PokeLennyDomain/
      PokeLennyContent/
      PokeLennyPersistence/
      PokeLennyGameKit/
      PokeLennyUI/
      PokeLennyAI/
```

### App Targets

#### `PokeLennyMobile`

- one native target for `iPhone` and `iPad`
- touch-first interaction design
- platform-adaptive layouts for compact and regular size classes

#### `PokeLennyMac`

- one native `macOS` target
- keyboard and mouse-first interaction model
- window-aware layouts and focus behavior
- no `Mac Catalyst`

### Shared Packages

#### `PokeLennyDomain`

Owns:

- battle rules
- progression rules
- player/session state
- unlock logic
- collection rules
- non-UI AI fallback policy decisions

Requirements:

- pure Swift
- no `SwiftUI`
- no `SpriteKit`
- deterministic and unit-testable
- `Codable` models

#### `PokeLennyContent`

Owns:

- decoding `shared/ios-contract/*`
- applying curated patch layers
- resource and localization indexing
- content validation at app load time

#### `PokeLennyPersistence`

Owns:

- save slots
- autosave
- migration
- corruption handling
- settings persistence
- AI cache persistence

#### `PokeLennyGameKit`

Owns:

- `SpriteKit` scene runtime
- map loading
- camera and movement
- collision rules
- NPC placement
- encounter triggering
- event bridge between runtime and domain state

#### `PokeLennyUI`

Owns:

- design system tokens
- reusable `SwiftUI` components
- collection and settings presentation
- shared platform-adaptive views where appropriate

#### `PokeLennyAI`

Owns:

- provider adapter abstraction
- `OpenAI` / `Gemini` / `Claude` request translation
- request policy enforcement
- timeout and fallback behavior
- safe-response validation
- AI state management interfaces exposed to the app shell

---

## Product Experience

### Information Architecture

The product shell should organize around four top-level areas:

- `Home`
- `Game Session`
- `Collection`
- `Settings`

`AI configuration` and `AI status` live inside the product shell rather than being hidden as developer-only settings.

### Primary Flow

1. `Launch`
   - load content
   - validate stored settings and saves
   - prepare AI availability state
2. `Home`
   - continue
   - new game / save slot selection
   - collection
   - settings
   - AI configuration
3. `Map`
   - native overworld traversal in `SpriteKit`
4. `Encounter`
   - pre-battle guest context
   - optional AI introduction or commentary
5. `Battle`
   - question loop
   - result feedback
   - optional AI explanation or adaptive content
6. `Result`
   - XP / HP / unlock / collection updates
   - optional AI recap or recommendation
7. return to `Map`, `Collection`, or session transition

### Secondary Flows

- `Collection`
- `Settings`
- `AI Setup`
- `Save Management`
- `Recovery / Corruption Handling`

---

## State Model

State should be explicitly layered:

### `AppState`

- platform context
- scene/window state
- navigation state
- active locale
- global settings

### `ContentState`

- loaded contract bundle
- patched content
- asset indexing
- localization availability

### `SessionState`

- active save slot
- player stats
- stage progression
- collection state
- current encounter context
- current battle context

### `RuntimeState`

- transient `SpriteKit` scene state
- camera position
- map segment
- NPC runtime placement
- collision/runtime-only transient flags

### `AIState`

- provider availability
- active provider profile
- request policy state
- degradation state
- AI cache metadata
- current in-flight AI task status

Core rule:

- `SpriteKit` is not the source of truth for gameplay rules or progression.
- `SwiftUI` is not allowed to redefine game rules.
- Domain state remains authoritative.

---

## Content Governance

### Layer 1: Source Corpus

`lennys-newsletterpodcastdata-all/` is the upstream content source used during production for:

- fact checking
- title and naming normalization
- stage assignment review
- wrong-answer correction
- URL completion
- AI grounding and reference extraction

The native app should not consume this entire corpus directly at runtime.

### Layer 2: Base Contract

`shared/ios-contract/*` remains the stable structured runtime baseline exported from the current repo.

### Layer 3: Curated Patch Layer

This layer carries approved product-grade fixes:

- question corrections
- naming normalization
- stage mapping fixes
- missing-field completion
- localized copy improvements

This is the official product content layer that overrides base contract data.

### Layer 4: AI Runtime Layer

This layer contains temporary or user-specific AI outputs:

- dynamic explanations
- extended NPC conversation
- recommendations
- optional generated content

It must not silently rewrite official shipped content.

### Content Governance Rules

- every formal content correction must be attributable
- AI-generated runtime content is separate from curated shipped content
- unresolved source-data defects must be tracked explicitly
- the app must always have a complete non-AI content path

---

## AI Integration Design

### AI Capability Areas

#### AI Content Layer

- dynamic questions
- content revision
- expansion and explanation
- personalized recommendation

Fallback:

- fixed local question bank
- curated explanations
- local recommendation heuristics

#### AI Companion Layer

- NPC dialogue
- mentor-style explanation
- guided learning or world interaction

Fallback:

- authored dialogue
- rule-based prompts
- deterministic help text

#### AI System Layer

- adaptive difficulty
- progression personalization
- recap and learning-path suggestions

Fallback:

- rule-driven difficulty adaptation
- deterministic post-battle summaries
- local progression heuristics

### Provider Model

Support a provider abstraction that normalizes:

- credentials
- base URL
- model identifier
- request/response structure
- token and timeout limits
- provider capability flags

The first-class provider families are:

- `OpenAI`
- `Gemini`
- `Claude`

### AI Configuration Rules

- user-provided keys only
- no cloud sync of credentials
- no default export of credentials
- no hidden background upload of saves or full content corpus
- API keys stored in local `Keychain` only

### AI Runtime Modes

- `Configured`
- `Unavailable`
- `Degraded`
- `UnsafeResponseRejected`

### Request Classes

#### `blocking-optional`

- allowed to briefly delay a presentation surface
- automatically falls back after timeout or failure
- must not trap the player in an unrecoverable state

#### `non-blocking`

- runs asynchronously
- never blocks gameplay

### AI Safety Rules

- malformed responses are rejected locally
- output used in gameplay must pass schema validation
- AI may enhance or generate content, but may not directly mutate save truth without local validation
- the product remains fully playable if all provider calls fail

---

## Data Model

Minimum core models:

- `ContentBundle`
- `GuestRecord`
- `QuestionRecord`
- `BattleRuleSet`
- `SessionSave`
- `UserSettings`
- `AIProviderProfile`
- `AIRequestPolicy`
- `AICacheEntry`
- `CurationPatch`

Key constraints:

- all core models use `Codable`
- session saves store references and progression state, not duplicated full content payloads
- AI credentials never enter save files
- AI cache and official content remain separate

---

## Persistence Design

Use layered persistence:

### Bundled App Resources

- base contract
- curated patch layer
- static assets

### `Application Support`

- save slots
- autosave
- migration metadata
- AI cache
- recovery snapshots

### `UserDefaults`

- small preference data

### `Keychain`

- provider credentials
- sensitive AI configuration

### `Caches`

- disposable transient AI content

### Save-System Requirements

- autosave
- at least `3` manual save slots
- versioned save format
- migration support
- corruption detection
- rollback to last stable save

---

## Visual System

### Visual Philosophy

The app should feel like a premium Apple-platform game product, not a web game with nicer styling.

### Shell vs Gameplay

#### Product Shell

Use a native Apple visual language for:

- home
- collection
- settings
- save management
- AI configuration
- modal flows
- result screens

#### Gameplay Presentation

Map and battle preserve the game’s world and mechanics, but HUD framing, overlays, transitions, and state panels should be redesigned into the new system.

### Visual Requirements

- high-quality typography hierarchy
- polished motion and state transitions
- accessible contrast and clarity
- platform-aware layout and chrome
- no dependency on the current pixel-border UI language

---

## Platform Differentiation

### `iPhone`

- touch-first
- tight focus
- minimal on-screen clutter
- most heavily polished first

### `iPad`

- not a stretched `iPhone` build
- larger information surfaces
- richer side panels and overlays
- better use of regular width layouts

### `macOS`

- not a mobile transplant
- keyboard and mouse first
- hover and focus states
- window-size adaptation
- native settings and collection ergonomics

Shared rule:

- same content and gameplay truth
- different input, layout, and presentation polish by platform

---

## Testing Strategy

The rewrite should be tested as a product, not only as a codebase.

### 1. Contract Verification

- continue JS-side export validation
- keep content and rule baselines explicit

### 2. Swift Unit Tests

- domain rules
- persistence
- migrations
- AI adapters
- fallback policy
- content assembly

### 3. View / Snapshot Tests

- home
- collection
- settings
- AI configuration
- key progression surfaces

### 4. SpriteKit Integration Tests

- map loading
- movement and collision
- NPC placement
- encounter trigger transitions

### 5. End-to-End UI Tests

- launch to play loop
- battle completion
- collection update
- save/restore

### 6. Release Checklists

- offline play
- no AI key configured
- invalid AI key
- provider timeout
- language switching
- corrupted save recovery
- background/foreground recovery
- iPad layout quality
- macOS keyboard/mouse/window behavior

---

## Release Gates

### Mobile Release Gate

Before `iPhone/iPad` release-quality status is claimed:

- full core gameplay loop works offline
- no AI configuration required for normal play
- content fixes are governed and traceable
- save, migration, and recovery are stable
- key UI and flow tests pass
- no known App Store blocking privacy or crash issues remain

### macOS Release Gate

Before `macOS` release-quality status is claimed:

- desktop input and window behavior are first-class
- no major shared-core regressions
- macOS UX does not feel like a scaled mobile build

### AI Release Gate

- provider adapters work for all three supported families
- credentials are stored locally and safely
- timeout/rate-limit/error handling degrades cleanly
- unsafe responses are rejected locally
- AI may be disabled globally without invalidating the base product

### App Store / TestFlight Gate

- privacy disclosures are accurate
- external-link behavior is explicit
- no self-hosted backend dependency is required for core play
- product still stands as a complete game if AI is disabled

---

## Subproject Decomposition

This program is too large for a single implementation plan. It should be executed as sequential subprojects.

### Subproject 1: Domain + Contract Foundation

- already started in the current repo
- keep export, validation, and rule fixtures authoritative

### Subproject 2: Native App Shell

- create the workspace, app targets, and shared packages
- establish navigation, settings, save selection, collection shell, and AI configuration shell

### Subproject 3: Content Governance and Curated Patch Pipeline

- connect source corpus, base contract, curated patches, and native content packaging
- resolve known data defects under controlled workflow

### Subproject 4: Overworld Vertical Slice

- one playable map in `SpriteKit`
- full encounter transition and save/resume path

### Subproject 5: Battle Vertical Slice + AI Fallback Loop

- battle parity
- AI explanation and fallback architecture
- result screen updates

### Subproject 6: Mobile Scale-Out to Release Quality

- complete content
- polish
- accessibility
- final mobile testing and release prep

### Subproject 7: macOS Native Completion

- desktop-focused interaction layer
- macOS-specific quality pass

### Subproject 8: AI Expansion and Hardening

- provider breadth
- caching
- response validation
- optional advanced features after the base product is stable

---

## Major Risks and Mitigations

### 1. Scope Explosion

**Risk:** Apple multiplatform + AI + content repair becomes too broad.  
**Mitigation:** execute in hard subprojects with release gates and explicit sequencing.

### 2. Rules Drift

**Risk:** native implementation changes core battle/progression behavior accidentally.  
**Mitigation:** keep contract fixtures authoritative and test them continuously.

### 3. Content Ambiguity

**Risk:** current source defects and corpus inconsistencies leak into shipped gameplay.  
**Mitigation:** use curated patches and explicit governance instead of silent fixes.

### 4. AI Reliability

**Risk:** AI failures degrade the product or corrupt runtime decisions.  
**Mitigation:** provider isolation, strict schema validation, and mandatory fallback modes.

### 5. Platform Dilution

**Risk:** `iPad` becomes stretched `iPhone`; `macOS` becomes a scaled tablet build.  
**Mitigation:** separate targets, shared core only, platform-specific UI ownership.

### 6. Release Compliance

**Risk:** privacy, credential handling, or unstable online behavior causes App Store problems.  
**Mitigation:** local-only key storage, explicit disclosures, AI-disable mode, and no custom backend dependency.

---

## Recommended Next Step

Write the first full implementation plan for `Subproject 2: Native App Shell`, then execute it in an isolated worktree using subagent-driven development. That plan should establish the Apple workspace, shared Swift package boundaries, content loading shell, save/config scaffolding, and the non-gameplay product shell needed before overworld or battle implementation.
