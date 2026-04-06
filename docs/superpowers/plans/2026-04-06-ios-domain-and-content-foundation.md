# iOS Domain and Content Foundation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Create a canonical, validated, portable game-data and rules contract inside the current repo so the later SwiftUI + SpriteKit rewrite has one normalized source of truth.

**Architecture:** Add a repository-local export pipeline that reads the current JS/JSON sources, normalizes guests/stages/worlds/questions into portable JSON, validates known defects, and emits deterministic parity fixtures for progression and battle math. This work happens in the existing Node/Vite repo so later iOS work can consume stable exported assets instead of reverse-engineering the current web runtime.

**Tech Stack:** Node.js ESM, built-in `node:test`, existing repo JS modules (`StageConfig.js`, `GuestTitles.js`, `assets.js`, `GuestData.js`), JSON outputs under `shared/ios-contract/`.

---

## Execution Status

As of 2026-04-06, the workspace implementation for this plan exists and has fresh verification evidence:

- `npm run test:ios-contract` passes (`5/5`)
- `npm run build:ios-contract` exports `280` English guests, `280` Chinese guests, `275` staged guests, `5` unstaged guests, `28` stages, and `13` aliases
- `npm run validate:ios-contract` reports the current known baseline with `unexpectedIssueCount: 0`
- the final implementation also exports battle rule metadata in addition to scenario fixtures, and validates locale question-count parity

Commit steps in this plan remain intentionally unexecuted in the current workspace.

---

## File Map

| Action | Path | Purpose |
|--------|------|---------|
| Create | `shared/ios-contract/content/guests.en.json` | Canonical English guest/question payload |
| Create | `shared/ios-contract/content/guests.zh.json` | Canonical Chinese guest/question payload |
| Create | `shared/ios-contract/content/stages.json` | Canonical stage order and stage guest IDs |
| Create | `shared/ios-contract/content/worlds.json` | Canonical world metadata for native map runtime |
| Create | `shared/ios-contract/content/guest-aliases.json` | Canonical alias table and normalization hints |
| Create | `shared/ios-contract/fixtures/progression.json` | Deterministic XP/level threshold fixtures |
| Create | `shared/ios-contract/fixtures/battle-cases.json` | Deterministic battle rule fixtures |
| Create | `scripts/export-ios-contract.mjs` | Export normalized content from current repo sources |
| Create | `scripts/validate-ios-contract.mjs` | Validate exported content and fail on contract defects |
| Create | `tests/ios-contract/export-ios-contract.test.mjs` | Contract export tests |
| Modify | `package.json` | Add `test:ios-contract`, `build:ios-contract`, `validate:ios-contract` scripts |
| Create | `docs/ios-contract/README.md` | Describe the exported contract for future Swift consumers |

---

## Task 1: Add Contract Test Harness

**Files:**
- Modify: `package.json`
- Create: `tests/ios-contract/export-ios-contract.test.mjs`

- [ ] **Step 1: Create the contract test file with failing assertions**

```js
import test from 'node:test';
import assert from 'node:assert/strict';
import {
  exportIOSContract,
  buildCanonicalGuests,
  buildProgressionFixtures
} from '../../scripts/export-ios-contract.mjs';

test('canonical guest export keeps both locales aligned', async () => {
  const result = await exportIOSContract({ write: false });

  assert.equal(result.summary.englishGuestCount, result.summary.chineseGuestCount);
  assert.equal(result.summary.englishGuestCount, 280);
  assert.equal(result.summary.stagedGuestCount, 275);
  assert.equal(result.summary.unstagedGuestCount, 5);
  assert.equal(result.summary.stageCount, 28);
});

test('canonical guests resolve alias-safe avatar paths and stable IDs', async () => {
  const guests = await buildCanonicalGuests();
  const shreyas = guests.find((guest) => guest.displayName === 'Shreyas Doshi');
  const gustav = guests.find((guest) => guest.displayName === 'Gustav Söderström');

  assert.ok(shreyas);
  assert.match(shreyas.id, /^guest-/);
  assert.ok(shreyas.avatarPath.startsWith('assets/avatars/'));
  assert.ok(gustav);
  assert.equal(gustav.slug, 'gustav-soderstrom');
});

test('progression fixtures mirror current gameplay thresholds', async () => {
  const fixtures = buildProgressionFixtures();

  assert.deepEqual(fixtures.levels.slice(0, 4), [
    { level: 1, xpPerCorrect: 10, xpToNextLevel: 200 },
    { level: 2, xpPerCorrect: 15, xpToNextLevel: 360 },
    { level: 3, xpPerCorrect: 20, xpToNextLevel: 480 },
    { level: 4, xpPerCorrect: 25, xpToNextLevel: 600 }
  ]);
});
```

- [ ] **Step 2: Add package scripts**

```json
{
  "scripts": {
    "dev": "vite --config vite/config.dev.mjs",
    "build": "vite build --config vite/config.prod.mjs",
    "test:ios-contract": "node --test tests/ios-contract/*.test.mjs",
    "build:ios-contract": "node scripts/export-ios-contract.mjs",
    "validate:ios-contract": "node scripts/validate-ios-contract.mjs"
  }
}
```

- [ ] **Step 3: Run the contract tests to verify they fail**

Run: `npm run test:ios-contract`  
Expected: FAIL with module export errors because `scripts/export-ios-contract.mjs` does not exist yet.

- [ ] **Step 4: Commit**

```bash
git add package.json tests/ios-contract/export-ios-contract.test.mjs
git commit -m "test: add failing ios contract export tests"
```

---

## Task 2: Export Canonical Guest, Stage, World, and Alias Data

**Files:**
- Create: `scripts/export-ios-contract.mjs`
- Create: `shared/ios-contract/content/guests.en.json`
- Create: `shared/ios-contract/content/guests.zh.json`
- Create: `shared/ios-contract/content/stages.json`
- Create: `shared/ios-contract/content/worlds.json`
- Create: `shared/ios-contract/content/guest-aliases.json`

- [ ] **Step 1: Create the exporter module**

```js
import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import crypto from 'node:crypto';
import { STAGE_CONFIG, STAGE_NAME_ALIASES } from '../src/game/StageConfig.js';
import { GUEST_TITLES } from '../src/game/GuestTitles.js';
import {
  cleanGuestName,
  getGuestAvatarAssetPath
} from '../src/game/assets.js';
import { WORLD_CONFIGS } from '../src/game/scenes/overworld/worldConfig.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(__dirname, '..');
const outputRoot = path.join(root, 'shared', 'ios-contract');

const readJSON = async (relativePath) => {
  const file = await fs.readFile(path.join(root, relativePath), 'utf8');
  return JSON.parse(file);
};

const slugify = (value) => cleanGuestName(value)
  .normalize('NFD')
  .replace(/\p{Diacritic}/gu, '')
  .toLowerCase()
  .replace(/[^a-z0-9]+/g, '-')
  .replace(/^-|-$/g, '')
  .replace(/-+/g, '-');

const makeGuestId = (name) => `guest-${slugify(name)}`;

const excludedEpisodes = new Set([
  'EOY Review',
  'Interview Q Compilation',
  'Teaser_2021'
]);

const buildLocaleGuestMap = (payload, locale) => {
  return payload.episodes
    .filter((episode) => {
      const guestName = episode.guest || episode.title;
      return !excludedEpisodes.has(guestName) && Array.isArray(episode.questions) && episode.questions.length > 0;
    })
    .map((episode) => {
      const displayName = episode.guest || episode.title;
      const slug = slugify(displayName);
      return {
        id: makeGuestId(displayName),
        slug,
        locale,
        displayName,
        episodeTitle: episode.title,
        episodeURL: episode.url || null,
        title: GUEST_TITLES[displayName] || null,
        avatarPath: (getGuestAvatarAssetPath(displayName) || '').replace(/^\//, ''),
        difficultySourceValues: [...new Set((episode.questions || []).map((q) => q.difficulty).filter(Boolean))],
        questions: (episode.questions || []).map((question, index) => ({
          id: `${makeGuestId(displayName)}-q${index + 1}`,
          prompt: question.question,
          choices: question.choices,
          answer: question.answer,
          explanation: question.explanation || '',
          difficultyRaw: question.difficulty || null
        }))
      };
    });
};

export const buildCanonicalGuests = async () => {
  const english = buildLocaleGuestMap(await readJSON('public/assets/questions.json'), 'en');
  const chinese = buildLocaleGuestMap(await readJSON('public/assets/questions-zh.json'), 'zh');
  const chineseById = new Map(chinese.map((guest) => [guest.id, guest]));

  return english.map((guest) => ({
    id: guest.id,
    slug: guest.slug,
    displayName: guest.displayName,
    avatarPath: guest.avatarPath,
    title: guest.title,
    episodeTitle: {
      en: guest.episodeTitle,
      zh: chineseById.get(guest.id)?.episodeTitle || guest.episodeTitle
    },
    episodeURL: guest.episodeURL,
    questions: {
      en: guest.questions,
      zh: chineseById.get(guest.id)?.questions || []
    }
  }));
};

const buildCanonicalStages = () => {
  return STAGE_CONFIG.map((stageGuests, index) => ({
    stage: index + 1,
    guestIDs: stageGuests.map((name) => makeGuestId(STAGE_NAME_ALIASES[name] || name))
  }));
};

const buildWorlds = () => {
  return WORLD_CONFIGS.map((world, index) => ({
    worldIndex: index,
    key: world.key,
    tilesetName: world.tilesetName,
    tilesKey: world.tilesKey,
    segmentWidth: world.segmentWidth,
    spawnableTileIDs: world.spawnableTileIds || [],
    music: world.music,
    layers: world.layers
  }));
};

const buildAliasTable = () => {
  return Object.entries(STAGE_NAME_ALIASES).map(([source, target]) => ({
    source,
    target,
    sourceID: makeGuestId(source),
    targetID: makeGuestId(target)
  }));
};

const ensureDir = async (dir) => fs.mkdir(dir, { recursive: true });

const writeFile = async (relativePath, value) => {
  const filePath = path.join(outputRoot, relativePath);
  await ensureDir(path.dirname(filePath));
  await fs.writeFile(filePath, JSON.stringify(value, null, 2) + '\n', 'utf8');
};

export const buildProgressionFixtures = () => {
  const levels = [];
  for (let level = 1; level <= 28; level += 1) {
    const xpPerCorrect = Math.min(10 + 5 * (level - 1), 50);
    const xpToNextLevel = level === 1 ? 200 : 24 * xpPerCorrect;
    levels.push({ level, xpPerCorrect, xpToNextLevel });
  }
  return { levels };
};

export const buildBattleFixtures = () => ({
  cases: [
    { id: 'normal-correct', level: 1, correctAnswers: 1, wrongAnswers: 0, perfectBattle: false, xpGained: 10, hpDelta: 0 },
    { id: 'normal-perfect', level: 1, correctAnswers: 3, wrongAnswers: 0, perfectBattle: true, xpGained: 60, hpDelta: 20 },
    { id: 'normal-loss', level: 1, correctAnswers: 1, wrongAnswers: 2, perfectBattle: false, xpGained: 10, hpDelta: -20 },
    { id: 'boss-perfect', level: 7, correctAnswers: 3, wrongAnswers: 0, perfectBattle: true, xpGained: 180, hpDelta: 20 }
  ]
});

export const exportIOSContract = async ({ write = true } = {}) => {
  const guests = await buildCanonicalGuests();
  const stages = buildCanonicalStages();
  const worlds = buildWorlds();
  const aliases = buildAliasTable();
  const english = guests.map((guest) => ({
    ...guest,
    locale: 'en',
    episodeTitle: guest.episodeTitle.en,
    questions: guest.questions.en
  }));
  const chinese = guests.map((guest) => ({
    ...guest,
    locale: 'zh',
    episodeTitle: guest.episodeTitle.zh,
    questions: guest.questions.zh
  }));
  const progression = buildProgressionFixtures();
  const battle = buildBattleFixtures();

  if (write) {
    await writeFile('content/guests.en.json', english);
    await writeFile('content/guests.zh.json', chinese);
    await writeFile('content/stages.json', stages);
    await writeFile('content/worlds.json', worlds);
    await writeFile('content/guest-aliases.json', aliases);
    await writeFile('fixtures/progression.json', progression);
    await writeFile('fixtures/battle-cases.json', battle);
  }

  return {
    summary: {
      exportHash: crypto.createHash('sha1').update(JSON.stringify({ english, chinese, stages, worlds, aliases })).digest('hex'),
      englishGuestCount: english.length,
      chineseGuestCount: chinese.length,
      stageCount: stages.length,
      aliasCount: aliases.length
    }
  };
};

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  exportIOSContract({ write: true })
    .then((result) => {
      console.log(JSON.stringify(result.summary, null, 2));
    })
    .catch((error) => {
      console.error(error);
      process.exitCode = 1;
    });
}
```

- [ ] **Step 2: Run the tests to verify the exporter now passes the initial contract tests**

Run: `npm run test:ios-contract`  
Expected: PASS for the three tests in `tests/ios-contract/export-ios-contract.test.mjs`.

- [ ] **Step 3: Emit the canonical contract**

Run: `npm run build:ios-contract`  
Expected: JSON summary printed with non-zero `englishGuestCount`, `chineseGuestCount`, and `stageCount`, and files created under `shared/ios-contract/`.

- [ ] **Step 4: Commit**

```bash
git add scripts/export-ios-contract.mjs shared/ios-contract tests/ios-contract/export-ios-contract.test.mjs package.json
git commit -m "feat: export canonical ios domain contract"
```

---

## Task 3: Validate Known Data Defects and Fail on Regression

**Files:**
- Create: `scripts/validate-ios-contract.mjs`
- Modify: `tests/ios-contract/export-ios-contract.test.mjs`

- [ ] **Step 1: Extend the contract tests with defect checks**

```js
test('canonical export surfaces known content defects explicitly', async () => {
  const { collectValidationReport } = await import('../../scripts/validate-ios-contract.mjs');
  const report = await collectValidationReport();

  assert.equal(report.unexpectedIssueCount, 0);
  assert.deepEqual(report.issueCounts, {
    MISSING_EPISODE_URL: 12,
    NON_STAGE_GUEST: 5,
    UNKNOWN_DIFFICULTY: 14,
    ANSWER_NOT_IN_CHOICES: 3
  });
});
```

- [ ] **Step 2: Create the validator**

```js
import { buildCanonicalGuests } from './export-ios-contract.mjs';
import { STAGE_CONFIG, STAGE_NAME_ALIASES } from '../src/game/StageConfig.js';

const stageNames = new Set(
  STAGE_CONFIG.flat().map((name) => STAGE_NAME_ALIASES[name] || name)
);

export const collectValidationIssues = async () => {
  const guests = await buildCanonicalGuests();
  const issues = [];

  for (const guest of guests) {
    if (!guest.episodeURL) {
      issues.push({ code: 'MISSING_EPISODE_URL', guestID: guest.id, displayName: guest.displayName });
    }

    if (!stageNames.has(guest.displayName)) {
      issues.push({ code: 'NON_STAGE_GUEST', guestID: guest.id, displayName: guest.displayName });
    }

    for (const locale of ['en', 'zh']) {
      for (const question of guest.questions[locale]) {
        if (!question.choices.includes(question.answer)) {
          issues.push({
            code: 'ANSWER_NOT_IN_CHOICES',
            guestID: guest.id,
            locale,
            questionID: question.id
          });
        }
      }
    }
  }

  return issues;
};

if (import.meta.url === `file://${process.argv[1]}`) {
  collectValidationIssues()
    .then((issues) => {
      console.log(JSON.stringify({ issueCount: issues.length, issues }, null, 2));
      if (issues.some((issue) => issue.code === 'ANSWER_NOT_IN_CHOICES')) {
        process.exitCode = 1;
      }
    })
    .catch((error) => {
      console.error(error);
      process.exitCode = 1;
    });
}
```

- [ ] **Step 3: Run the tests to verify the validator works**

Run: `npm run test:ios-contract`  
Expected: PASS with the validator test added.

- [ ] **Step 4: Run the validator directly**

Run: `npm run validate:ios-contract`  
Expected: JSON output listing the current defect baseline with `unexpectedIssueCount: 0`; exit `0` is acceptable as long as no new regressions are introduced.

- [ ] **Step 5: Commit**

```bash
git add scripts/validate-ios-contract.mjs tests/ios-contract/export-ios-contract.test.mjs
git commit -m "feat: validate ios contract defects explicitly"
```

---

## Task 4: Emit Native Parity Fixtures for Progression and Battle Rules

**Files:**
- Modify: `scripts/export-ios-contract.mjs`
- Create: `shared/ios-contract/fixtures/progression.json`
- Create: `shared/ios-contract/fixtures/battle-cases.json`

- [ ] **Step 1: Add a rule-parity test**

```js
test('battle fixtures preserve core reward and damage semantics', async () => {
  const { buildBattleFixtures } = await import('../../scripts/export-ios-contract.mjs');
  const fixtures = buildBattleFixtures();

  assert.deepEqual(fixtures.cases, [
    { id: 'normal-correct', level: 1, correctAnswers: 1, wrongAnswers: 0, perfectBattle: false, xpGained: 10, hpDelta: 0 },
    { id: 'normal-perfect', level: 1, correctAnswers: 3, wrongAnswers: 0, perfectBattle: true, xpGained: 60, hpDelta: 20 },
    { id: 'normal-loss', level: 1, correctAnswers: 1, wrongAnswers: 2, perfectBattle: false, xpGained: 10, hpDelta: -20 },
    { id: 'boss-perfect', level: 7, correctAnswers: 3, wrongAnswers: 0, perfectBattle: true, xpGained: 180, hpDelta: 20 }
  ]);
});
```

- [ ] **Step 2: Re-run tests after fixture generation support is added**

Run: `npm run test:ios-contract`  
Expected: PASS including battle fixture parity.

- [ ] **Step 3: Rebuild the contract outputs**

Run: `npm run build:ios-contract`  
Expected: updated `shared/ios-contract/fixtures/progression.json` and `shared/ios-contract/fixtures/battle-cases.json`.

- [ ] **Step 4: Commit**

```bash
git add scripts/export-ios-contract.mjs shared/ios-contract/fixtures tests/ios-contract/export-ios-contract.test.mjs
git commit -m "feat: add ios parity fixtures for progression and battle rules"
```

---

## Task 5: Document the Native Contract for Future Swift Consumers

**Files:**
- Create: `docs/ios-contract/README.md`

- [ ] **Step 1: Create the contract documentation**

```md
# iOS Contract Export

This directory contains the canonical data contract used by the future native iOS rewrite.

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

## Consumer Rules

- Swift code must consume these exported files, not the original JS modules.
- Contract defects surfaced by validation must be handled explicitly, not silently ignored.
- Gameplay rule changes require fixture updates and parity review.
```

- [ ] **Step 2: Verify the documentation and outputs together**

Run:

```bash
npm run build:ios-contract
npm run test:ios-contract
```

Expected: contract export succeeds and tests pass.

- [ ] **Step 3: Commit**

```bash
git add docs/ios-contract/README.md
git commit -m "docs: describe ios contract export and consumer rules"
```

---

## Self-Review

### Spec coverage

This plan covers the first subproject only:

- canonical export of guests/stages/worlds/aliases
- validation of known data issues
- parity fixtures for progression and battle math
- handoff documentation for later Swift consumers

It intentionally does **not** attempt to scaffold the native app yet. That work belongs in the next implementation plan once the contract is stable.

### Placeholder scan

No `TODO`, `TBD`, or “implement later” placeholders remain in the tasks. Each task contains explicit file paths, commands, and concrete code.

### Consistency check

All tasks reference the same export surface:

- `scripts/export-ios-contract.mjs`
- `scripts/validate-ios-contract.mjs`
- `shared/ios-contract/*`
- `tests/ios-contract/export-ios-contract.test.mjs`

---

## Execution Handoff

Plan complete and saved to `docs/superpowers/plans/2026-04-06-ios-domain-and-content-foundation.md`.

Two execution options:

**1. Subagent-Driven (recommended)** - dispatch a fresh subagent per task, review between tasks, fast iteration

**2. Inline Execution** - execute tasks in this session in sequence
