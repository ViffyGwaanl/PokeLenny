import { buildCanonicalGuests } from './export-ios-contract.mjs';

export const KNOWN_ISSUE_SIGNATURES = [
  'MISSING_EPISODE_URL|guest-aishwarya-naresh-reganti-kiriti-badam|||',
  'NON_STAGE_GUEST|guest-aishwarya-naresh-reganti-kiriti-badam|||',
  'MISSING_EPISODE_URL|guest-alex-hardimen|||',
  'MISSING_EPISODE_URL|guest-bret-taylor|||',
  'MISSING_EPISODE_URL|guest-chip-huyen|||',
  'MISSING_EPISODE_URL|guest-failure|||',
  'NON_STAGE_GUEST|guest-failure|||',
  'UNKNOWN_DIFFICULTY|guest-gina-gotthilf|en|guest-gina-gotthilf-q3|',
  'UNKNOWN_DIFFICULTY|guest-gina-gotthilf|zh|guest-gina-gotthilf-q3|',
  'ANSWER_NOT_IN_CHOICES|guest-graham-weaver|en|guest-graham-weaver-q5|',
  'MISSING_EPISODE_URL|guest-gustav-soderstrom|||',
  'UNKNOWN_DIFFICULTY|guest-jake-knapp-john-zeratsky|en|guest-jake-knapp-john-zeratsky-q4|',
  'UNKNOWN_DIFFICULTY|guest-jake-knapp-john-zeratsky|en|guest-jake-knapp-john-zeratsky-q5|',
  'UNKNOWN_DIFFICULTY|guest-jake-knapp-john-zeratsky|zh|guest-jake-knapp-john-zeratsky-q4|',
  'UNKNOWN_DIFFICULTY|guest-jake-knapp-john-zeratsky|zh|guest-jake-knapp-john-zeratsky-q5|',
  'ANSWER_NOT_IN_CHOICES|guest-julie-zhuo|en|guest-julie-zhuo-q3|',
  'MISSING_EPISODE_URL|guest-keith-coleman-jay-baxter|||',
  'MISSING_EPISODE_URL|guest-kim-scott|||',
  'ANSWER_NOT_IN_CHOICES|guest-madhavan-ramanujam|en|guest-madhavan-ramanujam-q1|',
  'NON_STAGE_GUEST|guest-melissa-perri-denise-tilles|||',
  'NON_STAGE_GUEST|guest-melissa|||',
  'UNKNOWN_DIFFICULTY|guest-michael-truell|en|guest-michael-truell-q4|',
  'UNKNOWN_DIFFICULTY|guest-michael-truell|zh|guest-michael-truell-q4|',
  'UNKNOWN_DIFFICULTY|guest-patrick-campbell|en|guest-patrick-campbell-q3|',
  'UNKNOWN_DIFFICULTY|guest-patrick-campbell|en|guest-patrick-campbell-q4|',
  'UNKNOWN_DIFFICULTY|guest-patrick-campbell|en|guest-patrick-campbell-q5|',
  'UNKNOWN_DIFFICULTY|guest-patrick-campbell|zh|guest-patrick-campbell-q3|',
  'UNKNOWN_DIFFICULTY|guest-patrick-campbell|zh|guest-patrick-campbell-q4|',
  'UNKNOWN_DIFFICULTY|guest-patrick-campbell|zh|guest-patrick-campbell-q5|',
  'NON_STAGE_GUEST|guest-shreyas-doshi-live|||',
  'MISSING_EPISODE_URL|guest-tobi-lutke|||',
  'MISSING_EPISODE_URL|guest-yuhki-yamashata|||',
  'MISSING_EPISODE_URL|guest-dr-fei-fei-li|||',
  'MISSING_EPISODE_URL|guest-gustaf-alstromer|||'
];

const knownIssueSignatureSet = new Set(KNOWN_ISSUE_SIGNATURES);

export const getIssueSignature = (issue) => [
  issue.code,
  issue.guestID || '',
  issue.locale || '',
  issue.questionID || '',
  issue.difficultyRaw == null ? '' : String(issue.difficultyRaw)
].join('|');

export const summarizeIssueCounts = (issues) => issues.reduce((summary, issue) => {
  summary[issue.code] = (summary[issue.code] || 0) + 1;
  return summary;
}, {});

export const collectValidationIssues = async () => {
  const guests = await buildCanonicalGuests();
  const issues = [];

  for (const guest of guests) {
    const englishQuestions = guest.localeData.en.questions;
    const chineseQuestions = guest.localeData.zh.questions;

    if (!guest.episodeURL) {
      issues.push({
        severity: 'warning',
        code: 'MISSING_EPISODE_URL',
        guestID: guest.id,
        displayName: guest.displayName
      });
    }

    if (!guest.isStaged) {
      issues.push({
        severity: 'warning',
        code: 'NON_STAGE_GUEST',
        guestID: guest.id,
        displayName: guest.displayName
      });
    }

    if (englishQuestions.length !== chineseQuestions.length) {
      issues.push({
        severity: 'error',
        code: 'LOCALE_QUESTION_COUNT_MISMATCH',
        guestID: guest.id,
        displayName: guest.displayName,
        englishQuestionCount: englishQuestions.length,
        chineseQuestionCount: chineseQuestions.length
      });
    }

    for (const locale of ['en', 'zh']) {
      for (const question of guest.localeData[locale].questions) {
        if (!question.choices.includes(question.answer)) {
          issues.push({
            severity: 'error',
            code: 'ANSWER_NOT_IN_CHOICES',
            guestID: guest.id,
            displayName: guest.displayName,
            locale,
            questionID: question.id
          });
        }

        if (!question.difficulty) {
          issues.push({
            severity: 'warning',
            code: 'UNKNOWN_DIFFICULTY',
            guestID: guest.id,
            displayName: guest.displayName,
            locale,
            questionID: question.id,
            difficultyRaw: question.difficultyRaw
          });
        }
      }
    }
  }

  return issues;
};

export const collectValidationReport = async () => {
  const issues = await collectValidationIssues();
  const currentIssueSignatureSet = new Set(issues.map(getIssueSignature));
  const unexpectedIssues = issues.filter((issue) => !knownIssueSignatureSet.has(getIssueSignature(issue)));
  const resolvedIssueSignatures = KNOWN_ISSUE_SIGNATURES.filter(
    (signature) => !currentIssueSignatureSet.has(signature)
  );

  return {
    issueCount: issues.length,
    issueCounts: summarizeIssueCounts(issues),
    unexpectedIssueCount: unexpectedIssues.length,
    unexpectedIssues,
    resolvedIssueCount: resolvedIssueSignatures.length,
    resolvedIssueSignatures,
    issues
  };
};

if (import.meta.url === `file://${process.argv[1]}`) {
  collectValidationReport()
    .then((report) => {
      console.log(JSON.stringify(report, null, 2));
      if (report.unexpectedIssueCount > 0) {
        process.exitCode = 1;
      }
    })
    .catch((error) => {
      console.error(error);
      process.exitCode = 1;
    });
}
