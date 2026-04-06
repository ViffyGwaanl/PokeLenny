import crypto from 'node:crypto';
import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { STAGE_CONFIG, STAGE_NAME_ALIASES } from '../src/game/StageConfig.js';
import { GUEST_TITLES } from '../src/game/GuestTitles.js';
import { cleanGuestName, getGuestAvatarAssetPath } from '../src/game/assets.js';
import { WORLD_CONFIGS } from '../src/game/scenes/overworld/worldConfig.js';

const modulePath = fileURLToPath(import.meta.url);
const rootDir = path.resolve(path.dirname(modulePath), '..');
const outputRoot = path.join(rootDir, 'shared', 'ios-contract');
const excludedEpisodes = new Set(['EOY Review', 'Interview Q Compilation', 'Teaser_2021']);

const difficultyMap = new Map([
  ['easy', 'easy'],
  ['medium', 'medium'],
  ['med', 'medium'],
  ['hard', 'hard'],
  ['简单', 'easy'],
  ['中等', 'medium'],
  ['困难', 'hard']
]);

const DEFAULT_BATTLE_QUESTION_COUNT = 3;
const BONUS_QUESTION_CHANCE = 0.05;
const NORMAL_WRONG_ANSWER_HP_PENALTY = 10;
const BOSS_WRONG_ANSWER_HP_PENALTY = 20;
const BONUS_QUESTION_HP_BONUS = 10;
const PERFECT_BATTLE_HP_BONUS = 20;
const PERFECT_BATTLE_XP_MULTIPLIER = 3;
const BONUS_QUESTION_EXTRA_XP_MULTIPLIER = 2;
const WIN_ACCURACY_THRESHOLD = 0.6;
const BOSS_GUEST_NAMES = ['Brian Balfour'];

const readJSON = async (relativePath) => {
  const file = await fs.readFile(path.join(rootDir, relativePath), 'utf8');
  return JSON.parse(file);
};

const ensureDir = async (dirPath) => {
  await fs.mkdir(dirPath, { recursive: true });
};

const writeJSON = async (relativePath, value) => {
  const filePath = path.join(outputRoot, relativePath);
  await ensureDir(path.dirname(filePath));
  await fs.writeFile(filePath, JSON.stringify(value, null, 2) + '\n', 'utf8');
};

const normalizeGuestName = (value) => cleanGuestName(value || '').normalize('NFC');

const slugify = (value) => normalizeGuestName(value)
  .normalize('NFD')
  .replace(/\p{Diacritic}/gu, '')
  .toLowerCase()
  .replace(/[^a-z0-9]+/g, '-')
  .replace(/^-|-$/g, '')
  .replace(/-+/g, '-');

const makeGuestId = (value) => `guest-${slugify(value)}`;

const normalizeDifficulty = (value) => {
  if (!value) return null;
  return difficultyMap.get(String(value).trim().toLowerCase()) || null;
};

const isBossBattle = (guestName) => BOSS_GUEST_NAMES.includes(normalizeGuestName(guestName));
const getXPPerCorrect = (level) => Math.min(10 + 5 * (level - 1), 50);
const getXPToNextLevel = (level) => (level === 1 ? 200 : 24 * getXPPerCorrect(level));
const getBattleXPPerCorrect = ({ playerLevel, guestName }) => (isBossBattle(guestName) ? 30 : getXPPerCorrect(playerLevel));

const buildTitleLookup = () => {
  const lookup = new Map();

  for (const [name, title] of Object.entries(GUEST_TITLES)) {
    lookup.set(slugify(name), title);
  }

  return lookup;
};

const stageSourceNames = new Set(
  STAGE_CONFIG.flat().map((name) => normalizeGuestName(STAGE_NAME_ALIASES[name] || name))
);

const stageIndexByGuestId = new Map(
  STAGE_CONFIG.flatMap((stageGuests, index) =>
    stageGuests.map((name) => {
      const sourceName = normalizeGuestName(STAGE_NAME_ALIASES[name] || name);
      return [makeGuestId(sourceName), index + 1];
    })
  )
);

const buildLocaleGuestMap = (payload, locale, titleLookup) => {
  return payload.episodes
    .filter((episode) => {
      const sourceName = normalizeGuestName(episode.guest || episode.title);
      return !excludedEpisodes.has(sourceName) && Array.isArray(episode.questions) && episode.questions.length > 0;
    })
    .map((episode, episodeIndex) => {
      const displayName = normalizeGuestName(episode.guest || episode.title);
      const id = makeGuestId(displayName);
      const stage = stageIndexByGuestId.get(id) ?? null;
      const avatarPath = getGuestAvatarAssetPath(displayName, { leadingSlash: false });

      return {
        id,
        slug: slugify(displayName),
        locale,
        displayName,
        sourceEpisodeIndex: episodeIndex,
        episodeTitle: normalizeGuestName(episode.title),
        episodeURL: episode.url || null,
        title: titleLookup.get(slugify(displayName)) || null,
        avatarPath,
        stage,
        isStaged: stage !== null,
        questions: episode.questions.map((question, questionIndex) => ({
          id: `${id}-q${questionIndex + 1}`,
          prompt: question.question,
          choices: question.choices,
          answer: question.answer,
          explanation: question.explanation || '',
          difficulty: normalizeDifficulty(question.difficulty),
          difficultyRaw: question.difficulty || null
        }))
      };
    });
};

export const buildCanonicalGuests = async () => {
  const titleLookup = buildTitleLookup();
  const englishPayload = await readJSON('public/assets/questions.json');
  const chinesePayload = await readJSON('public/assets/questions-zh.json');
  const englishGuests = buildLocaleGuestMap(englishPayload, 'en', titleLookup);
  const chineseGuests = buildLocaleGuestMap(chinesePayload, 'zh', titleLookup);
  const chineseById = new Map(chineseGuests.map((guest) => [guest.id, guest]));

  return englishGuests.map((guest) => ({
    id: guest.id,
    slug: guest.slug,
    displayName: guest.displayName,
    title: guest.title,
    avatarPath: guest.avatarPath,
    stage: guest.stage,
    isStaged: guest.isStaged,
    episodeURL: guest.episodeURL,
    localeData: {
      en: {
        episodeTitle: guest.episodeTitle,
        questions: guest.questions
      },
      zh: {
        episodeTitle: chineseById.get(guest.id)?.episodeTitle || guest.episodeTitle,
        questions: chineseById.get(guest.id)?.questions || []
      }
    }
  }));
};

export const buildCanonicalStages = () => {
  return STAGE_CONFIG.map((stageGuests, index) => ({
    stage: index + 1,
    guestIDs: stageGuests.map((name) => makeGuestId(normalizeGuestName(STAGE_NAME_ALIASES[name] || name)))
  }));
};

export const buildWorlds = () => {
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

export const buildAliasTable = () => {
  return Object.entries(STAGE_NAME_ALIASES).map(([stageName, sourceName]) => ({
    stageName: normalizeGuestName(stageName),
    sourceName: normalizeGuestName(sourceName),
    stageGuestID: makeGuestId(normalizeGuestName(stageName)),
    sourceGuestID: makeGuestId(normalizeGuestName(sourceName))
  }));
};

export const buildProgressionFixtures = () => {
  const levels = [];

  for (let level = 1; level <= STAGE_CONFIG.length; level += 1) {
    const xpPerCorrect = getXPPerCorrect(level);
    const xpToNextLevel = getXPToNextLevel(level);
    levels.push({ level, xpPerCorrect, xpToNextLevel });
  }

  return { levels };
};

export const buildBattleRules = () => ({
  bossGuestNames: [...BOSS_GUEST_NAMES],
  defaultQuestionCount: DEFAULT_BATTLE_QUESTION_COUNT,
  bonusQuestionChance: BONUS_QUESTION_CHANCE,
  winThreshold: {
    minimumAccuracy: WIN_ACCURACY_THRESHOLD
  },
  rewards: {
    progressionXpPerCorrectCappedAt: 50,
    bossCorrectXpOverride: 30,
    bonusQuestionExtraXpMultiplier: BONUS_QUESTION_EXTRA_XP_MULTIPLIER,
    bonusQuestionHpBonus: BONUS_QUESTION_HP_BONUS,
    perfectBattleXpMultiplier: PERFECT_BATTLE_XP_MULTIPLIER,
    perfectBattleHpBonus: PERFECT_BATTLE_HP_BONUS
  },
  penalties: {
    normalWrongAnswerHp: NORMAL_WRONG_ANSWER_HP_PENALTY,
    bossWrongAnswerHp: BOSS_WRONG_ANSWER_HP_PENALTY
  }
});

const buildBattleCase = ({
  id,
  playerLevel,
  guestName,
  questionResults,
  playerStartingHP = 100,
  playerMaxHP = 100
}) => {
  const xpPerCorrect = getBattleXPPerCorrect({ playerLevel, guestName });
  const wrongAnswerHpPenalty = isBossBattle(guestName)
    ? BOSS_WRONG_ANSWER_HP_PENALTY
    : NORMAL_WRONG_ANSWER_HP_PENALTY;
  let playerHP = playerStartingHP;
  let xpGained = 0;
  let correctAnswers = 0;
  let wrongAnswers = 0;

  for (const result of questionResults) {
    if (result.correct) {
      correctAnswers += 1;
      xpGained += xpPerCorrect;

      if (result.bonus) {
        xpGained += BONUS_QUESTION_EXTRA_XP_MULTIPLIER * xpPerCorrect;
        playerHP = Math.min(playerMaxHP, playerHP + BONUS_QUESTION_HP_BONUS);
      }
      continue;
    }

    wrongAnswers += 1;
    playerHP = Math.max(0, playerHP - wrongAnswerHpPenalty);
  }

  const accuracy = questionResults.length === 0 ? 0 : correctAnswers / questionResults.length;
  const won = accuracy >= WIN_ACCURACY_THRESHOLD;
  const perfectBattle = won && wrongAnswers === 0;

  if (perfectBattle) {
    xpGained += PERFECT_BATTLE_XP_MULTIPLIER * xpPerCorrect;
    playerHP = Math.min(playerMaxHP, playerHP + PERFECT_BATTLE_HP_BONUS);
  }

  return {
    id,
    playerLevel,
    guestName,
    isBossBattle: isBossBattle(guestName),
    playerStartingHP,
    playerMaxHP,
    questionResults,
    correctAnswers,
    wrongAnswers,
    accuracy: Number(accuracy.toFixed(4)),
    won,
    perfectBattle,
    xpPerCorrect,
    xpGained,
    hpDelta: playerHP - playerStartingHP
  };
};

export const buildBattleFixtures = () => ({
  rules: buildBattleRules(),
  cases: [
    buildBattleCase({
      id: 'normal-threshold-win',
      playerLevel: 1,
      guestName: 'Shreyas Doshi',
      questionResults: [
        { correct: true, bonus: false },
        { correct: true, bonus: false },
        { correct: false, bonus: false }
      ]
    }),
    buildBattleCase({
      id: 'normal-bonus-perfect',
      playerLevel: 1,
      guestName: 'Shreyas Doshi',
      playerStartingHP: 70,
      questionResults: [
        { correct: true, bonus: true },
        { correct: true, bonus: false },
        { correct: true, bonus: false }
      ]
    }),
    buildBattleCase({
      id: 'normal-loss',
      playerLevel: 1,
      guestName: 'Shreyas Doshi',
      questionResults: [
        { correct: true, bonus: false },
        { correct: false, bonus: false },
        { correct: false, bonus: false }
      ]
    }),
    buildBattleCase({
      id: 'boss-perfect',
      playerLevel: 1,
      guestName: 'Brian Balfour',
      playerStartingHP: 80,
      questionResults: [
        { correct: true, bonus: false },
        { correct: true, bonus: false },
        { correct: true, bonus: false }
      ]
    }),
    buildBattleCase({
      id: 'boss-loss',
      playerLevel: 1,
      guestName: 'Brian Balfour',
      questionResults: [
        { correct: false, bonus: false },
        { correct: false, bonus: false },
        { correct: true, bonus: false }
      ]
    })
  ]
});

const flattenGuestsForLocale = (guests, locale) => {
  return guests.map((guest) => ({
    id: guest.id,
    slug: guest.slug,
    displayName: guest.displayName,
    title: guest.title,
    avatarPath: guest.avatarPath,
    stage: guest.stage,
    isStaged: guest.isStaged,
    episodeURL: guest.episodeURL,
    episodeTitle: guest.localeData[locale].episodeTitle,
    locale,
    questions: guest.localeData[locale].questions
  }));
};

export const exportIOSContract = async ({ write = true } = {}) => {
  const guests = await buildCanonicalGuests();
  const english = flattenGuestsForLocale(guests, 'en');
  const chinese = flattenGuestsForLocale(guests, 'zh');
  const stages = buildCanonicalStages();
  const worlds = buildWorlds();
  const aliases = buildAliasTable();
  const progression = buildProgressionFixtures();
  const battle = buildBattleFixtures();

  if (write) {
    await writeJSON('content/guests.en.json', english);
    await writeJSON('content/guests.zh.json', chinese);
    await writeJSON('content/stages.json', stages);
    await writeJSON('content/worlds.json', worlds);
    await writeJSON('content/guest-aliases.json', aliases);
    await writeJSON('fixtures/progression.json', progression);
    await writeJSON('fixtures/battle-cases.json', battle);
  }

  return {
    summary: {
      exportHash: crypto
        .createHash('sha1')
        .update(JSON.stringify({ english, chinese, stages, worlds, aliases, progression, battle }))
        .digest('hex'),
      englishGuestCount: english.length,
      chineseGuestCount: chinese.length,
      stagedGuestCount: english.filter((guest) => guest.isStaged).length,
      unstagedGuestCount: english.filter((guest) => !guest.isStaged).length,
      stageCount: stages.length,
      aliasCount: aliases.length
    }
  };
};

if (process.argv[1] === modulePath) {
  exportIOSContract({ write: true })
    .then((result) => {
      console.log(JSON.stringify(result.summary, null, 2));
    })
    .catch((error) => {
      console.error(error);
      process.exitCode = 1;
    });
}
