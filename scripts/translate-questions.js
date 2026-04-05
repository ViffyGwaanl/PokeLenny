#!/usr/bin/env node
/**
 * Translate questions.json to Chinese using Anthropic API
 * Usage: ANTHROPIC_API_KEY=your_key node scripts/translate-questions.js
 * Output: public/assets/questions-zh.json
 *
 * Supports resuming: re-run after interruption to continue from where it stopped.
 */

import Anthropic from '@anthropic-ai/sdk';
import { readFileSync, writeFileSync, existsSync } from 'fs';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';

const __dirname = dirname(fileURLToPath(import.meta.url));
const client = new Anthropic({ apiKey: process.env.ANTHROPIC_API_KEY });

const DIFFICULTY_MAP = { 'Easy': '简单', 'Medium': '中等', 'Hard': '困难' };
const BATCH_SIZE = 5;
const DELAY_MS = 800;

function sleep(ms) {
  return new Promise(r => setTimeout(r, ms));
}

async function translateBatch(episodes) {
  const prompt = `Translate these product management quiz questions from English to Simplified Chinese.

Rules:
- Translate ONLY these fields: question, choices (array), answer, explanation
- Do NOT translate: title, guest, category, url, difficulty
- Keep JSON structure identical
- The answer field must exactly match one of the translated choices
- Return ONLY valid JSON array, no markdown fences, no explanation

${JSON.stringify(episodes, null, 2)}`;

  const message = await client.messages.create({
    model: 'claude-haiku-4-5-20251001',
    max_tokens: 8000,
    messages: [{ role: 'user', content: prompt }]
  });

  const text = message.content[0].text.trim();
  const cleaned = text.replace(/^```json\n?/, '').replace(/^```\n?/, '').replace(/\n?```$/, '').trim();
  return JSON.parse(cleaned);
}

async function main() {
  if (!process.env.ANTHROPIC_API_KEY) {
    console.error('Error: ANTHROPIC_API_KEY environment variable is required');
    process.exit(1);
  }

  const inputPath = join(__dirname, '../public/assets/questions.json');
  const outputPath = join(__dirname, '../public/assets/questions-zh.json');

  console.log('Reading questions.json...');
  const data = JSON.parse(readFileSync(inputPath, 'utf8'));
  const episodes = data.episodes;
  console.log(`Total episodes: ${episodes.length}`);

  // Resume support: load existing output if it exists
  let translated = [];
  if (existsSync(outputPath)) {
    try {
      const existing = JSON.parse(readFileSync(outputPath, 'utf8'));
      translated = existing.episodes || [];
      if (translated.length > 0) {
        console.log(`Resuming from ${translated.length} already translated episodes`);
      }
    } catch {
      translated = [];
    }
  }

  const startFrom = translated.length;

  for (let i = startFrom; i < episodes.length; i += BATCH_SIZE) {
    const batch = episodes.slice(i, i + BATCH_SIZE);
    const end = Math.min(i + BATCH_SIZE, episodes.length);
    console.log(`Translating episodes ${i + 1}-${end} of ${episodes.length}...`);

    try {
      const result = await translateBatch(batch);

      // Translate difficulty labels in questions
      result.forEach(ep => {
        if (ep.questions) {
          ep.questions.forEach(q => {
            if (q.difficulty && DIFFICULTY_MAP[q.difficulty]) {
              q.difficulty = DIFFICULTY_MAP[q.difficulty];
            }
          });
        }
      });

      translated.push(...result);
      writeFileSync(outputPath, JSON.stringify({ episodes: translated }, null, 2));
      console.log(`  ✓ Progress saved: ${translated.length}/${episodes.length} episodes`);
    } catch (err) {
      console.error(`  ✗ Batch failed at episode ${i + 1}:`, err.message);
      if (translated.length > 0) {
        writeFileSync(outputPath, JSON.stringify({ episodes: translated }, null, 2));
        console.log(`  Progress saved at ${translated.length} episodes. Re-run to continue.`);
      }
      process.exit(1);
    }

    if (i + BATCH_SIZE < episodes.length) {
      await sleep(DELAY_MS);
    }
  }

  console.log(`\n✅ Done! ${translated.length} episodes written to questions-zh.json`);
}

main().catch(err => {
  console.error('Fatal error:', err);
  process.exit(1);
});
