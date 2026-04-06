import test from 'node:test';
import assert from 'node:assert/strict';
import {
  exportIOSContract,
  buildCanonicalGuests,
  buildProgressionFixtures,
  buildBattleFixtures
} from '../../scripts/export-ios-contract.mjs';

test('canonical guest export keeps both locales aligned', async () => {
  const result = await exportIOSContract({ write: false });

  assert.deepEqual(
    {
      englishGuestCount: result.summary.englishGuestCount,
      chineseGuestCount: result.summary.chineseGuestCount,
      stagedGuestCount: result.summary.stagedGuestCount,
      unstagedGuestCount: result.summary.unstagedGuestCount,
      stageCount: result.summary.stageCount,
      aliasCount: result.summary.aliasCount
    },
    {
      englishGuestCount: 280,
      chineseGuestCount: 280,
      stagedGuestCount: 275,
      unstagedGuestCount: 5,
      stageCount: 28,
      aliasCount: 13
    }
  );
  assert.match(result.summary.exportHash, /^[a-f0-9]{40}$/);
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
  assert.ok(guests.every((guest) => guest.localeData.en.questions.length === guest.localeData.zh.questions.length));
});

test('progression fixtures mirror current gameplay thresholds', () => {
  const fixtures = buildProgressionFixtures();

  assert.deepEqual(fixtures.levels.slice(0, 4), [
    { level: 1, xpPerCorrect: 10, xpToNextLevel: 200 },
    { level: 2, xpPerCorrect: 15, xpToNextLevel: 360 },
    { level: 3, xpPerCorrect: 20, xpToNextLevel: 480 },
    { level: 4, xpPerCorrect: 25, xpToNextLevel: 600 }
  ]);
});

test('canonical export surfaces known content defects explicitly', async () => {
  const { collectValidationReport } = await import('../../scripts/validate-ios-contract.mjs');
  const report = await collectValidationReport();
  const answerMismatches = report.issues
    .filter((issue) => issue.code === 'ANSWER_NOT_IN_CHOICES')
    .map(({ guestID, questionID, locale }) => ({ guestID, questionID, locale }))
    .sort((left, right) => left.questionID.localeCompare(right.questionID));

  assert.equal(report.unexpectedIssueCount, 0);
  assert.deepEqual(report.issueCounts, {
    MISSING_EPISODE_URL: 12,
    NON_STAGE_GUEST: 5,
    UNKNOWN_DIFFICULTY: 14,
    ANSWER_NOT_IN_CHOICES: 3
  });
  assert.deepEqual(answerMismatches, [
    {
      guestID: 'guest-graham-weaver',
      questionID: 'guest-graham-weaver-q5',
      locale: 'en'
    },
    {
      guestID: 'guest-julie-zhuo',
      questionID: 'guest-julie-zhuo-q3',
      locale: 'en'
    },
    {
      guestID: 'guest-madhavan-ramanujam',
      questionID: 'guest-madhavan-ramanujam-q1',
      locale: 'en'
    }
  ]);
});

test('battle fixtures preserve core reward and damage semantics', () => {
  const fixtures = buildBattleFixtures();

  assert.deepEqual(fixtures.rules, {
    bossGuestNames: ['Brian Balfour'],
    defaultQuestionCount: 3,
    bonusQuestionChance: 0.05,
    winThreshold: {
      minimumAccuracy: 0.6
    },
    rewards: {
      progressionXpPerCorrectCappedAt: 50,
      bossCorrectXpOverride: 30,
      bonusQuestionExtraXpMultiplier: 2,
      bonusQuestionHpBonus: 10,
      perfectBattleXpMultiplier: 3,
      perfectBattleHpBonus: 20
    },
    penalties: {
      normalWrongAnswerHp: 10,
      bossWrongAnswerHp: 20
    }
  });
  assert.deepEqual(fixtures.cases, [
    {
      id: 'normal-threshold-win',
      playerLevel: 1,
      guestName: 'Shreyas Doshi',
      isBossBattle: false,
      playerStartingHP: 100,
      playerMaxHP: 100,
      questionResults: [
        { correct: true, bonus: false },
        { correct: true, bonus: false },
        { correct: false, bonus: false }
      ],
      correctAnswers: 2,
      wrongAnswers: 1,
      accuracy: 0.6667,
      won: true,
      perfectBattle: false,
      xpPerCorrect: 10,
      xpGained: 20,
      hpDelta: -10
    },
    {
      id: 'normal-bonus-perfect',
      playerLevel: 1,
      guestName: 'Shreyas Doshi',
      isBossBattle: false,
      playerStartingHP: 70,
      playerMaxHP: 100,
      questionResults: [
        { correct: true, bonus: true },
        { correct: true, bonus: false },
        { correct: true, bonus: false }
      ],
      correctAnswers: 3,
      wrongAnswers: 0,
      accuracy: 1,
      won: true,
      perfectBattle: true,
      xpPerCorrect: 10,
      xpGained: 80,
      hpDelta: 30
    },
    {
      id: 'normal-loss',
      playerLevel: 1,
      guestName: 'Shreyas Doshi',
      isBossBattle: false,
      playerStartingHP: 100,
      playerMaxHP: 100,
      questionResults: [
        { correct: true, bonus: false },
        { correct: false, bonus: false },
        { correct: false, bonus: false }
      ],
      correctAnswers: 1,
      wrongAnswers: 2,
      accuracy: 0.3333,
      won: false,
      perfectBattle: false,
      xpPerCorrect: 10,
      xpGained: 10,
      hpDelta: -20
    },
    {
      id: 'boss-perfect',
      playerLevel: 1,
      guestName: 'Brian Balfour',
      isBossBattle: true,
      playerStartingHP: 80,
      playerMaxHP: 100,
      questionResults: [
        { correct: true, bonus: false },
        { correct: true, bonus: false },
        { correct: true, bonus: false }
      ],
      correctAnswers: 3,
      wrongAnswers: 0,
      accuracy: 1,
      won: true,
      perfectBattle: true,
      xpPerCorrect: 30,
      xpGained: 180,
      hpDelta: 20
    },
    {
      id: 'boss-loss',
      playerLevel: 1,
      guestName: 'Brian Balfour',
      isBossBattle: true,
      playerStartingHP: 100,
      playerMaxHP: 100,
      questionResults: [
        { correct: false, bonus: false },
        { correct: false, bonus: false },
        { correct: true, bonus: false }
      ],
      correctAnswers: 1,
      wrongAnswers: 2,
      accuracy: 0.3333,
      won: false,
      perfectBattle: false,
      xpPerCorrect: 30,
      xpGained: 30,
      hpDelta: -40
    }
  ]);
});
