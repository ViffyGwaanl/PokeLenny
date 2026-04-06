# iOS Contract Export

This directory describes the canonical data contract used by the future native iOS rewrite.

## Inputs

- `public/assets/questions.json`
- `public/assets/questions-zh.json`
- `src/game/StageConfig.js`
- `src/game/GuestTitles.js`
- `src/game/assets.js`
- `src/game/scenes/overworld/worldConfig.js`

## Outputs

- `shared/ios-contract/content/guests.en.json`
- `shared/ios-contract/content/guests.zh.json`
- `shared/ios-contract/content/stages.json`
- `shared/ios-contract/content/worlds.json`
- `shared/ios-contract/content/guest-aliases.json`
- `shared/ios-contract/fixtures/progression.json`
- `shared/ios-contract/fixtures/battle-cases.json`

## Commands

- `npm run build:ios-contract`
- `npm run validate:ios-contract`
- `npm run test:ios-contract`

## Current Verified Baseline

- Export summary:
  - `280` English guests
  - `280` Chinese guests
  - `275` staged guests
  - `5` unstaged guests
  - `28` stages
  - `13` stage aliases
- Validation baseline:
  - `12` `MISSING_EPISODE_URL`
  - `5` `NON_STAGE_GUEST`
  - `14` `UNKNOWN_DIFFICULTY`
  - `3` `ANSWER_NOT_IN_CHOICES`

`npm run validate:ios-contract` is green when the current issue set is unchanged or improved and only fails when new contract regressions appear.

## Battle Contract Notes

- `shared/ios-contract/fixtures/battle-cases.json` now exports both battle rule metadata and deterministic scenario fixtures.
- Boss rules are keyed by guest name (`Brian Balfour`), not by stage or player level.
- The contract exposes the current `3`-question default, `5%` bonus-question chance, `60%` win threshold, per-correct XP rules, and HP bonus/penalty semantics.

## Consumer Rules

- Swift code should consume these exported files, not the original JS modules.
- Validation output must be reviewed explicitly; do not silently ignore contract defects.
- Gameplay rule changes require fixture updates and parity review.
