# Chinese Localization Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add bilingual English/Chinese support with auto language detection, language toggle, font selector, and full content translation including all 283 guests' quiz questions.

**Architecture:** Install vue-i18n v9, extract all UI strings to `src/locales/en.json` + `src/locales/zh.json`, load Zpix pixel font for CJK characters via CSS variable, add SettingsModal for language/font preference, update all Vue components to use `$t()`, expose `t()`/`getLanguage()` utilities for Phaser scenes, and generate `public/assets/questions-zh.json` via a translation script.

**Tech Stack:** vue-i18n v9, Zpix pixel font (woff2), Anthropic API (for question translation script), localStorage for language/font preference persistence.

---

## File Map

| Action | Path | Purpose |
|--------|------|---------|
| Create | `src/i18n.js` | vue-i18n instance + standalone `t()`, `getLanguage()`, `setLanguage()` for Phaser |
| Create | `src/locales/en.json` | English locale strings |
| Create | `src/locales/zh.json` | Chinese locale strings |
| Create | `src/components/SettingsModal.vue` | Language + font picker |
| Create | `scripts/translate-questions.js` | Anthropic API batch translation script |
| Modify | `src/main.js` | Mount vue-i18n plugin |
| Modify | `public/style.css` | Zpix @font-face, --cjk-font CSS variable, global font override |
| Modify | `src/App.vue` | `$t()` replacements, settings button, SettingsModal, font class on body |
| Modify | `src/components/BattleScreen.vue` | `$t()` replacements |
| Modify | `src/components/BattleResult.vue` | `$t()` replacements |
| Modify | `src/components/CollectionScreen.vue` | `$t()` replacements |
| Modify | `src/components/EncounterDialog.vue` | `$t()` + `$tm()` replacements |
| Modify | `src/components/GameOver.vue` | `$t()` replacements |
| Modify | `src/components/LeaderboardPanel.vue` | `$t()` replacements |
| Modify | `src/components/LevelComplete.vue` | `$t()` replacements |
| Modify | `src/components/ShareModal.vue` | `$t()` replacements |
| Modify | `src/components/TutorialModal.vue` | `$t()` replacements |
| Modify | `src/game/scenes/MainMenu.js` | Import `t()` + `getLanguage()`, use for canvas text |
| Modify | `src/game/GuestData.js` | Accept questions data as argument (no direct fetch) |
| Modify | `src/game/scenes/Preloader.js` | Load language-specific questions file |
| Generate | `public/assets/questions-zh.json` | Chinese questions (same structure as questions.json) |

---

## Task 1: Install vue-i18n and create i18n.js

**Files:**
- Modify: `package.json` (via npm install)
- Create: `src/i18n.js`

- [ ] **Step 1: Install vue-i18n**

```bash
cd /Users/gwaanl/GitHub/PokeLenny && npm install vue-i18n@9
```

Expected: `added N packages` with vue-i18n in node_modules.

- [ ] **Step 2: Create src/i18n.js**

```js
import { createI18n } from 'vue-i18n';
import en from './locales/en.json';
import zh from './locales/zh.json';

function detectLanguage() {
  const saved = localStorage.getItem('lennyrpg-lang');
  if (saved === 'zh' || saved === 'en') return saved;
  const lang = (navigator.language || navigator.userLanguage || 'en').toLowerCase();
  return lang.startsWith('zh') ? 'zh' : 'en';
}

export const i18n = createI18n({
  legacy: false,
  locale: detectLanguage(),
  fallbackLocale: 'en',
  messages: { en, zh }
});

/** Standalone translation function for Phaser scenes */
export function t(key, params) {
  return i18n.global.t(key, params);
}

export function getLanguage() {
  return i18n.global.locale.value;
}

export function setLanguage(lang) {
  i18n.global.locale.value = lang;
  localStorage.setItem('lennyrpg-lang', lang);
  document.documentElement.lang = lang;
}
```

- [ ] **Step 3: Commit**

```bash
git add src/i18n.js package.json package-lock.json
git commit -m "feat: install vue-i18n and create i18n module"
```

---

## Task 2: Create src/locales/en.json

**Files:**
- Create: `src/locales/en.json`

- [ ] **Step 1: Create directory and file**

```bash
mkdir -p /Users/gwaanl/GitHub/PokeLenny/src/locales
```

- [ ] **Step 2: Write src/locales/en.json**

```json
{
  "header": {
    "title": "LennyRPG",
    "slogan": "Catch 'Em All!"
  },
  "stats": {
    "level": "Level {n}",
    "hp": "HP",
    "captured": "Captured",
    "map": "Map {n}",
    "xp": "XP"
  },
  "nav": {
    "collection": "Collection",
    "leaderboard": "Leaderboard",
    "share": "Share Stats",
    "mute": "Mute",
    "unmute": "Unmute",
    "settings": "Settings",
    "menu": "Menu"
  },
  "howToPlay": {
    "title": "How to Play:",
    "move": "Arrow Keys or WASD to move",
    "battle": "Walk near guests to battle",
    "collection": "Press C to view collection"
  },
  "about": {
    "title": "About this game:",
    "inspiredBy": "Inspired by",
    "podcast": "Lenny's Podcast episodes",
    "madeBy": "Made by",
    "contribute": "Contribute on Github",
    "disclaimer": "Unofficial fan project. Not affiliated. Some art is AI-generated."
  },
  "orientation": {
    "title": "Best on desktop",
    "message": "LennyRPG is designed for desktop play. For the best experience, continue on a computer.",
    "link": "Explore Lenny's Podcast →"
  },
  "lockedArea": {
    "title": "Area Locked",
    "defaultMessage": "Area Locked — level up to continue",
    "ok": "OK"
  },
  "battle": {
    "runAway": "Run away",
    "boss": "BOSS",
    "correct": "CORRECT!",
    "wrong": "WRONG!",
    "next": "Next",
    "finish": "Finish",
    "bonus": "Bonus",
    "easy": "Easy",
    "medium": "Med",
    "hard": "Hard",
    "enter": "ENTER",
    "arrowKeys": "↑↓",
    "xpFloat": "+{n} XP",
    "hpFloat": "{n} HP"
  },
  "result": {
    "victory": "VICTORY!",
    "defeat": "DEFEAT",
    "captured": "You captured {name}!",
    "lost": "You lost to {name}!",
    "questionsAnswered": "Questions Answered:",
    "correctAnswers": "Correct Answers:",
    "wrongAnswers": "Wrong Answers:",
    "accuracy": "Accuracy:",
    "totalXp": "Total XP:",
    "xpGained": "XP Increased:",
    "perfectBattle": "⭐ PERFECT BATTLE! HP +{n} ⭐",
    "tryAgain": "Try Again",
    "continue": "Continue",
    "return": "Return",
    "learnMore": "Learn more from the episode",
    "keyHint": "← → Arrow keys to select | ENTER to confirm"
  },
  "collection": {
    "title": "LennyRPG Collection",
    "progress": "{captured} / {total} Captured",
    "close": "✕",
    "prev": "◀ Prev",
    "next": "Next ▶",
    "page": "Page {current} / {total}",
    "episode": "Episode:",
    "difficulty": "Difficulty:"
  },
  "difficulty": {
    "easy": "Easy",
    "medium": "Medium",
    "hard": "Hard"
  },
  "encounter": {
    "messages": [
      "wants to quiz you!",
      "has a question for you!",
      "is ready for a trivia round!",
      "would like to test your knowledge!",
      "is looking for a sparring partner!",
      "waves you over!",
      "spotted you and smiles!",
      "wants to talk product!",
      "is up for a quick challenge!",
      "invites you to a knowledge duel!",
      "wants to compare notes!",
      "has a 3-question challenge!",
      "is eager to share ideas!",
      "is ready to learn together!",
      "wants to see what you know!",
      "is excited to play!",
      "has a quick prompt for you!",
      "would love your take on this!",
      "is hosting a mini quiz!",
      "is curious what you'd choose!",
      "is ready to brainstorm!",
      "brought a fresh perspective!",
      "is ready for a friendly match!",
      "has a new scenario to explore!",
      "is ready to swap strategies!",
      "has a few insights to test!",
      "has a challenge worth sharing!",
      "is ready for round one!",
      "has a short quiz queued up!",
      "is ready to test ideas!",
      "wants your best answer!",
      "is ready to hear your reasoning!",
      "has a question from the podcast!",
      "is ready for a quick round!",
      "would like your opinion!",
      "is ready to explore an idea!"
    ],
    "battlePrompt": "SPACE to battle",
    "cancelPrompt": "Walk away to cancel"
  },
  "gameOver": {
    "title": "Game Over",
    "subtitle": "You ran out of HP!",
    "guestsCaptured": "Guests Captured",
    "questionsAnswered": "Questions Answered",
    "correctAnswers": "Correct Answers",
    "wrongAnswers": "Wrong Answers",
    "accuracy": "Accuracy",
    "totalXp": "Total XP",
    "encouragement": "Don't give up! Try again and meet more guests!",
    "share": "Share Results",
    "tryAgain": "Try Again"
  },
  "tutorial": {
    "title": "How to play?",
    "step1Title": "Use Arrow keys or WASD to move",
    "step1Desc": "Walk around the map to find podcast guests.",
    "step2Title": "Press Space near a guest to battle",
    "step2Desc": "Each battle has 3 questions. Answer correctly to capture the guest.",
    "step3Title": "Earn XP to level up",
    "step3Desc": "Leveling up unlocks new guests and new maps.",
    "step4Title": "Show off your captures",
    "step4Desc": "Hit C to view your Collection, and share your results whenever you want.",
    "start": "Start playing",
    "skip": "Click anywhere to skip"
  },
  "leaderboard": {
    "title": "Hall of Fame",
    "close": "✕",
    "you": "YOU",
    "xp": "XP",
    "captured": "Captured",
    "correct": "Correct",
    "wrong": "Wrong",
    "refresh": "Refresh",
    "loading": "Loading leaderboard..."
  },
  "levelComplete": {
    "title": "LEVEL UP!",
    "mapUnlocked": "Map {n} Unlocked",
    "newOpponents": "New opponents unlocked",
    "xpPerCorrect": "XP per correct answer",
    "xpNote": "Each correct answer now gives more XP.",
    "continue": "Continue"
  },
  "share": {
    "title": "LennyRPG",
    "subtitle": "Trainer Card",
    "trainer": "Level {n} Trainer",
    "xp": "XP",
    "accuracy": "Accuracy",
    "battles": "Battles",
    "mapsUnlocked": "Maps Unlocked",
    "correct": "Correct",
    "wrong": "Wrong",
    "capturedTitle": "Captured Guests ({n}/{total})",
    "noCaptures": "No guests captured yet!",
    "footer": "Play LennyRPG at www.lennyrpg.fun",
    "linkedin": "Share on LinkedIn",
    "download": "Download Card"
  },
  "mainMenu": {
    "tagline": "CAPTURE LENNY'S PODCAST GUESTS",
    "subtitle": "Prove your product knowledge. Win battles. Capture guests.",
    "enterName": "ENTER YOUR NAME:",
    "startGame": "START GAME",
    "version": "v0.5 • BUILT WITH PHASER 3"
  },
  "settings": {
    "title": "Settings",
    "language": "Language",
    "chineseFont": "Chinese Font",
    "pixelFont": "Pixel (Zpix)",
    "systemFont": "System Font",
    "close": "✕"
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add src/locales/en.json
git commit -m "feat: add English locale file"
```

---

## Task 3: Create src/locales/zh.json

**Files:**
- Create: `src/locales/zh.json`

- [ ] **Step 1: Write src/locales/zh.json**

```json
{
  "header": {
    "title": "LennyRPG",
    "slogan": "全部收服！"
  },
  "stats": {
    "level": "等级 {n}",
    "hp": "血量",
    "captured": "已收服",
    "map": "地图 {n}",
    "xp": "经验"
  },
  "nav": {
    "collection": "图鉴",
    "leaderboard": "排行榜",
    "share": "分享成绩",
    "mute": "静音",
    "unmute": "开声",
    "settings": "设置",
    "menu": "菜单"
  },
  "howToPlay": {
    "title": "操作说明：",
    "move": "方向键或WASD移动",
    "battle": "靠近嘉宾发起对战",
    "collection": "按C查看图鉴"
  },
  "about": {
    "title": "关于此游戏：",
    "inspiredBy": "灵感来自",
    "podcast": "Lenny的播客节目",
    "madeBy": "作者",
    "contribute": "在Github上贡献",
    "disclaimer": "非官方粉丝作品，与官方无关，部分图像由AI生成。"
  },
  "orientation": {
    "title": "建议在电脑上游玩",
    "message": "LennyRPG为桌面端设计，建议在电脑上获得最佳体验。",
    "link": "探索Lenny的播客 →"
  },
  "lockedArea": {
    "title": "区域锁定",
    "defaultMessage": "区域已锁定 — 升级后可继续",
    "ok": "确定"
  },
  "battle": {
    "runAway": "逃跑",
    "boss": "首领",
    "correct": "正确！",
    "wrong": "错误！",
    "next": "下一题",
    "finish": "完成",
    "bonus": "奖励",
    "easy": "简单",
    "medium": "中等",
    "hard": "困难",
    "enter": "回车",
    "arrowKeys": "↑↓",
    "xpFloat": "+{n} 经验",
    "hpFloat": "{n} 血量"
  },
  "result": {
    "victory": "胜利！",
    "defeat": "失败",
    "captured": "你收服了 {name}！",
    "lost": "你输给了 {name}！",
    "questionsAnswered": "回答题数：",
    "correctAnswers": "答对题数：",
    "wrongAnswers": "答错题数：",
    "accuracy": "正确率：",
    "totalXp": "总经验：",
    "xpGained": "获得经验：",
    "perfectBattle": "⭐ 完美对战！血量 +{n} ⭐",
    "tryAgain": "再试一次",
    "continue": "继续",
    "return": "返回",
    "learnMore": "收听原期节目",
    "keyHint": "← → 方向键选择 | 回车确认"
  },
  "collection": {
    "title": "LennyRPG 图鉴",
    "progress": "{captured} / {total} 已收服",
    "close": "✕",
    "prev": "◀ 上一页",
    "next": "下一页 ▶",
    "page": "第 {current} / {total} 页",
    "episode": "期数：",
    "difficulty": "难度："
  },
  "difficulty": {
    "easy": "简单",
    "medium": "中等",
    "hard": "困难"
  },
  "encounter": {
    "messages": [
      "想考考你！",
      "有问题要问你！",
      "准备好答题了！",
      "想测试你的知识！",
      "在找切磋对象！",
      "向你招手！",
      "发现你并微笑！",
      "想聊聊产品！",
      "来一场快速挑战！",
      "邀你参加知识对决！",
      "想交流心得！",
      "带来三道挑战题！",
      "迫不及待分享想法！",
      "准备一起学习！",
      "想看看你知道多少！",
      "兴奋地要玩！",
      "有个快速提问！",
      "想听听你的看法！",
      "主持一场小测验！",
      "好奇你会怎么选！",
      "准备好头脑风暴！",
      "带来了新思路！",
      "准备好一场友谊赛！",
      "有新场景要探讨！",
      "准备交流策略！",
      "有几个洞察想测试！",
      "有道值得分享的挑战！",
      "准备好第一轮了！",
      "排好了一套小测验！",
      "准备好检验想法！",
      "想要你最好的答案！",
      "准备听你的推理！",
      "有道来自播客的问题！",
      "准备好快速答题！",
      "想听听你的意见！",
      "准备好探索一个想法！"
    ],
    "battlePrompt": "空格键对战",
    "cancelPrompt": "走开即取消"
  },
  "gameOver": {
    "title": "游戏结束",
    "subtitle": "血量耗尽！",
    "guestsCaptured": "收服嘉宾",
    "questionsAnswered": "回答题数",
    "correctAnswers": "答对题数",
    "wrongAnswers": "答错题数",
    "accuracy": "正确率",
    "totalXp": "总经验",
    "encouragement": "别放弃！再试一次，认识更多嘉宾！",
    "share": "分享成绩",
    "tryAgain": "再试一次"
  },
  "tutorial": {
    "title": "如何游玩？",
    "step1Title": "使用方向键或WASD移动",
    "step1Desc": "在地图上走动，寻找播客嘉宾。",
    "step2Title": "靠近嘉宾按空格键对战",
    "step2Desc": "每场对战有3道题。答对即可收服嘉宾。",
    "step3Title": "获得经验值升级",
    "step3Desc": "升级后可解锁新嘉宾和新地图。",
    "step4Title": "展示你的收服成果",
    "step4Desc": "按C查看图鉴，随时分享你的成绩。",
    "start": "开始游玩",
    "skip": "点击任意处跳过"
  },
  "leaderboard": {
    "title": "名人堂",
    "close": "✕",
    "you": "你",
    "xp": "经验",
    "captured": "收服",
    "correct": "答对",
    "wrong": "答错",
    "refresh": "刷新",
    "loading": "加载排行榜中..."
  },
  "levelComplete": {
    "title": "升级了！",
    "mapUnlocked": "地图 {n} 已解锁",
    "newOpponents": "新对手已解锁",
    "xpPerCorrect": "每题正确经验",
    "xpNote": "每道正确答案现在给予更多经验。",
    "continue": "继续"
  },
  "share": {
    "title": "LennyRPG",
    "subtitle": "训练师卡片",
    "trainer": "等级 {n} 训练师",
    "xp": "经验",
    "accuracy": "正确率",
    "battles": "对战次数",
    "mapsUnlocked": "解锁地图",
    "correct": "答对",
    "wrong": "答错",
    "capturedTitle": "已收服嘉宾（{n}/{total}）",
    "noCaptures": "还没有收服任何嘉宾！",
    "footer": "在 www.lennyrpg.fun 游玩 LennyRPG",
    "linkedin": "分享到LinkedIn",
    "download": "下载卡片"
  },
  "mainMenu": {
    "tagline": "收服LENNY的播客嘉宾",
    "subtitle": "展示你的产品知识。赢得对战。收服嘉宾。",
    "enterName": "输入你的名字：",
    "startGame": "开始游戏",
    "version": "v0.5 • 基于PHASER 3构建"
  },
  "settings": {
    "title": "设置",
    "language": "语言",
    "chineseFont": "中文字体",
    "pixelFont": "像素风（Zpix）",
    "systemFont": "系统字体",
    "close": "✕"
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add src/locales/zh.json
git commit -m "feat: add Chinese locale file"
```

---

## Task 4: Update main.js to mount i18n

**Files:**
- Modify: `src/main.js`

- [ ] **Step 1: Replace src/main.js**

```js
import App from './App.vue';
import { createApp } from 'vue';
import { i18n } from './i18n';

createApp(App).use(i18n).mount('#app');
```

- [ ] **Step 2: Commit**

```bash
git add src/main.js
git commit -m "feat: mount vue-i18n plugin"
```

---

## Task 5: Add Zpix font and update public/style.css

**Files:**
- Create: `public/assets/fonts/` directory + Zpix font
- Modify: `public/style.css`

- [ ] **Step 1: Download Zpix font**

```bash
mkdir -p /Users/gwaanl/GitHub/PokeLenny/public/assets/fonts
curl -L "https://github.com/SolidZORO/zpix-pixel-font/releases/download/v3.1.5/zpix.ttf" \
  -o /Users/gwaanl/GitHub/PokeLenny/public/assets/fonts/zpix.ttf
```

If the above URL fails, use this fallback (check GitHub releases page):
```bash
# Fallback: download from GitHub API
curl -L "https://github.com/SolidZORO/zpix-pixel-font/raw/master/dist/zpix.ttf" \
  -o /Users/gwaanl/GitHub/PokeLenny/public/assets/fonts/zpix.ttf
```

Verify it downloaded (should be ~3-5MB):
```bash
ls -la /Users/gwaanl/GitHub/PokeLenny/public/assets/fonts/
```

- [ ] **Step 2: Update public/style.css**

Replace the entire file with:

```css
@font-face {
  font-family: 'Zpix';
  src: url('/assets/fonts/zpix.ttf') format('truetype');
  font-display: swap;
}

:root {
  --cjk-font: 'Zpix', monospace;
}

body.zh-system-font {
  --cjk-font: 'PingFang SC', 'Microsoft YaHei', 'Noto Sans CJK SC', sans-serif;
}

/* Global font override: inject CJK font fallback for all elements.
   Chinese characters will use var(--cjk-font) since Press Start 2P has no CJK glyphs.
   English characters always use Press Start 2P. */
html body * {
  font-family: 'Press Start 2P', var(--cjk-font), monospace, sans-serif !important;
}

body {
  margin: 0;
  padding: 0;
  color: rgba(255, 255, 255, 0.87);
  background-color: #000000;
}

#app {
  width: 100%;
  height: 100vh;
  overflow: hidden;
  display: flex;
  justify-content: center;
  align-items: center;
}

.button {
  width: 140px;
  margin: 10px;
  padding: 10px;
  background-color: #000000;
  color: rgba(255, 255, 255, 0.87);
  border: 1px solid rgba(255, 255, 255, 0.87);
  cursor: pointer;
  transition: all 0.3s;
}

.button:hover {
  border: 1px solid #0ec3c9;
  color: #0ec3c9;
}

.button:active {
  background-color: #0ec3c9;
}

.button:disabled {
  cursor: not-allowed;
  border: 1px solid rgba(255, 255, 255, 0.3);
  color: rgba(255, 255, 255, 0.3);
}
```

- [ ] **Step 3: Verify dev server renders Chinese text without errors**

Run `npm run dev` and check browser console for font loading errors.

- [ ] **Step 4: Commit**

```bash
git add public/style.css public/assets/fonts/
git commit -m "feat: add Zpix pixel font and CJK font CSS variable"
```

---

## Task 6: Create SettingsModal.vue

**Files:**
- Create: `src/components/SettingsModal.vue`

- [ ] **Step 1: Create the component**

```vue
<script setup>
import { ref, computed, watch, onMounted } from 'vue';
import { useI18n } from 'vue-i18n';
import { setLanguage, getLanguage } from '../i18n';

const { t } = useI18n();

const props = defineProps({
  isActive: { type: Boolean, default: false }
});

const emit = defineEmits(['close']);

const currentLang = ref(getLanguage());
const zhFont = ref(localStorage.getItem('lennyrpg-zh-font') || 'pixel');

const isZh = computed(() => currentLang.value === 'zh');

function selectLanguage(lang) {
  currentLang.value = lang;
  setLanguage(lang);
  applyFontClass();
}

function selectFont(font) {
  zhFont.value = font;
  localStorage.setItem('lennyrpg-zh-font', font);
  applyFontClass();
}

function applyFontClass() {
  if (currentLang.value === 'zh' && zhFont.value === 'system') {
    document.body.classList.add('zh-system-font');
  } else {
    document.body.classList.remove('zh-system-font');
  }
}

onMounted(() => {
  applyFontClass();
});

watch(() => props.isActive, (val) => {
  if (val) {
    currentLang.value = getLanguage();
  }
});
</script>

<template>
  <div v-if="isActive" class="settings-overlay" @click="$emit('close')">
    <div class="settings-modal" @click.stop>
      <div class="settings-header">
        <h2 class="settings-title">{{ t('settings.title') }}</h2>
        <button class="close-btn" @click="$emit('close')">{{ t('settings.close') }}</button>
      </div>

      <div class="settings-section">
        <div class="section-label">{{ t('settings.language') }}</div>
        <div class="option-group">
          <button
            class="option-btn"
            :class="{ active: currentLang === 'en' }"
            @click="selectLanguage('en')"
          >
            English
          </button>
          <button
            class="option-btn"
            :class="{ active: currentLang === 'zh' }"
            @click="selectLanguage('zh')"
          >
            中文
          </button>
        </div>
      </div>

      <div class="settings-section" v-if="isZh">
        <div class="section-label">{{ t('settings.chineseFont') }}</div>
        <div class="option-group">
          <button
            class="option-btn"
            :class="{ active: zhFont === 'pixel' }"
            @click="selectFont('pixel')"
          >
            {{ t('settings.pixelFont') }}
          </button>
          <button
            class="option-btn"
            :class="{ active: zhFont === 'system' }"
            @click="selectFont('system')"
          >
            {{ t('settings.systemFont') }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.settings-overlay {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.75);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 9000;
}

.settings-modal {
  background: #1a1a2e;
  border: 4px solid #FFD700;
  border-radius: 12px;
  padding: 28px 32px;
  min-width: 320px;
  max-width: 400px;
  box-shadow: 0 8px 32px rgba(0,0,0,0.5);
}

.settings-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 24px;
}

.settings-title {
  font-size: 14px;
  color: #FFD700;
  margin: 0;
}

.close-btn {
  background: none;
  border: 2px solid #FFD700;
  color: #FFD700;
  cursor: pointer;
  padding: 4px 10px;
  border-radius: 4px;
  font-size: 12px;
}

.settings-section {
  margin-bottom: 20px;
}

.section-label {
  font-size: 10px;
  color: #aaa;
  margin-bottom: 10px;
  letter-spacing: 1px;
}

.option-group {
  display: flex;
  gap: 10px;
}

.option-btn {
  flex: 1;
  padding: 10px 0;
  background: rgba(255,255,255,0.05);
  border: 2px solid rgba(255,255,255,0.2);
  color: rgba(255,255,255,0.7);
  border-radius: 6px;
  cursor: pointer;
  font-size: 10px;
  transition: all 0.2s;
}

.option-btn:hover {
  border-color: #FFD700;
  color: #FFD700;
}

.option-btn.active {
  background: #FFD700;
  border-color: #FFD700;
  color: #000;
}
</style>
```

- [ ] **Step 2: Commit**

```bash
git add src/components/SettingsModal.vue
git commit -m "feat: add SettingsModal component for language and font selection"
```

---

## Task 7: Update App.vue

Replace all hardcoded English strings with `$t()` calls, add settings button, import and use SettingsModal, and apply font class on mount.

**Files:**
- Modify: `src/App.vue`

- [ ] **Step 1: Add imports and settings state to the script section**

In `src/App.vue`, in the `<script setup>` block, add these imports after the existing imports:

```js
import SettingsModal from './components/SettingsModal.vue';
import { useI18n } from 'vue-i18n';
import settingsIcon from '@iconify/icons-pixelarticons/sliders';
```

And add this state variable alongside the other refs:
```js
const { t } = useI18n();
const showSettings = ref(false);
```

- [ ] **Step 2: Add font initialization in onMounted**

In the `onMounted` block, add font class initialization BEFORE the existing code:

```js
// Apply saved font preference on mount
const savedFont = localStorage.getItem('lennyrpg-zh-font') || 'pixel';
const savedLang = localStorage.getItem('lennyrpg-lang') || '';
if (savedLang === 'zh' && savedFont === 'system') {
  document.body.classList.add('zh-system-font');
}
```

- [ ] **Step 3: Update the orientation lock section in template**

Find and replace:
```html
<div class="orientation-title">Best on desktop</div>
<div class="orientation-subtitle">
  LennyRPG is designed for desktop play. For the best experience, continue on a computer.
</div>
<a ... >
  Explore Lenny's Podcast →
</a>
```

Replace with:
```html
<div class="orientation-title">{{ t('orientation.title') }}</div>
<div class="orientation-subtitle">{{ t('orientation.message') }}</div>
<a ... >
  {{ t('orientation.link') }}
</a>
```

- [ ] **Step 4: Update locked area modal**

Find and replace:
```html
<div class="locked-title">Area Locked</div>
<div class="locked-message">{{ lockedModalMessage }}</div>
<button class="locked-btn" @click="showLockedModal = false">OK</button>
```

Replace with:
```html
<div class="locked-title">{{ t('lockedArea.title') }}</div>
<div class="locked-message">{{ lockedModalMessage }}</div>
<button class="locked-btn" @click="showLockedModal = false">{{ t('lockedArea.ok') }}</button>
```

Also update the default locked message in the EventBus listener:
```js
EventBus.on('locked-area', ({ message }) => {
  lockedModalMessage.value = message || t('lockedArea.defaultMessage');
  showLockedModal.value = true;
});
```

- [ ] **Step 5: Update mobile menu panel**

Find and replace all hardcoded strings in the mobile menu panel:
```html
<div class="mobile-menu-title">Menu</div>
```
→ `<div class="mobile-menu-title">{{ t('nav.menu') }}</div>`

```html
Collection
```
→ `{{ t('nav.collection') }}`

```html
Leaderboard
```
→ `{{ t('nav.leaderboard') }}`

```html
Share Stats
```
→ `{{ t('nav.share') }}`

```html
{{ isMuted ? 'Unmute' : 'Mute' }}
```
→ `{{ isMuted ? t('nav.unmute') : t('nav.mute') }}`

The How to Play section in mobile menu:
```html
<div class="controls-title">How to Play:</div>
...
Arrow Keys or WASD to move
...
Walk near guests to battle
...
Press C to view collection
```
→
```html
<div class="controls-title">{{ t('howToPlay.title') }}</div>
...
{{ t('howToPlay.move') }}
...
{{ t('howToPlay.battle') }}
...
{{ t('howToPlay.collection') }}
```

About section in mobile menu:
```html
<div class="credits-title">About this game:</div>
...
<span>Inspired by</span>
...
Lenny's Podcast episodes
...
Made by ...
...
Contribute on Github
...
Unofficial fan project. Not affiliated. Some art is AI-generated.
```
→
```html
<div class="credits-title">{{ t('about.title') }}</div>
...
<span>{{ t('about.inspiredBy') }}</span>
...
{{ t('about.podcast') }}
...
{{ t('about.madeBy') }} ...
...
{{ t('about.contribute') }}
...
{{ t('about.disclaimer') }}
```

- [ ] **Step 6: Update game header**

```html
<h1 class="game-title">LennyRPG</h1>
<p class="game-subtitle">Catch 'Em All!</p>
```
→
```html
<h1 class="game-title">{{ t('header.title') }}</h1>
<p class="game-subtitle">{{ t('header.slogan') }}</p>
```

- [ ] **Step 7: Update stats bar**

```html
<span class="stat-label">Level {{ playerStats.level }}</span>
```
→ `<span class="stat-label">{{ t('stats.level', { n: playerStats.level }) }}</span>`

```html
<span class="stat-label">HP</span>
```
→ `<span class="stat-label">{{ t('stats.hp') }}</span>`

```html
<span class="stat-label">Captured</span>
```
→ `<span class="stat-label">{{ t('stats.captured') }}</span>`

- [ ] **Step 8: Update map indicator**

```html
Map {{ currentMapInfo.level }}
```
→ `{{ t('stats.map', { n: currentMapInfo.level }) }}`

- [ ] **Step 9: Update action buttons bar**

```html
Collection
```
→ `{{ t('nav.collection') }}`

```html
Leaderboard
```
→ `{{ t('nav.leaderboard') }}`

```html
Share Stats
```
→ `{{ t('nav.share') }}`

```html
{{ isMuted ? 'Unmute' : 'Mute' }}
```
→ `{{ isMuted ? t('nav.unmute') : t('nav.mute') }}`

Also add the settings button in the action-buttons div alongside the other buttons:
```html
<button class="action-btn settings-btn" @click="showSettings = true">
  <Icon class="btn-icon" :icon="settingsIcon" />
  {{ t('nav.settings') }}
</button>
```

- [ ] **Step 10: Update footer How to Play and About sections**

Same replacements as in Step 5 (mobile menu), applied to the `.game-footer` section.

- [ ] **Step 11: Add SettingsModal to template**

Add before the closing `</div>` of the root element:
```html
<SettingsModal
  :isActive="showSettings"
  @close="showSettings = false"
/>
```

- [ ] **Step 12: Verify in browser**

Start dev server, switch language via settings button, verify all strings update.

- [ ] **Step 13: Commit**

```bash
git add src/App.vue
git commit -m "feat: localize App.vue with vue-i18n and add settings button"
```

---

## Task 8: Update BattleScreen.vue

**Files:**
- Modify: `src/components/BattleScreen.vue`

- [ ] **Step 1: Add useI18n import**

In `<script setup>`, add:
```js
import { useI18n } from 'vue-i18n';
const { t } = useI18n();
```

- [ ] **Step 2: Replace template strings**

```html
title="Run away"
```
→ `:title="t('battle.runAway')"`

```html
<span v-if="isBossBattle" class="boss-badge">BOSS</span>
```
→ `<span v-if="isBossBattle" class="boss-badge">{{ t('battle.boss') }}</span>`

```html
<div class="hp-label-small">HP</div>
```
→ `<div class="hp-label-small">{{ t('battle.hp', {}, { default: 'HP' }) }}</div>` 

Actually use: `<div class="hp-label-small">{{ t('stats.hp') }}</div>` (reuse existing key)

XP float (it currently shows `+{{ xpDelta }} XP` - keep the XP abbreviation as-is since it's a universally understood abbreviation, or use the locale):
```html
+{{ xpDelta }} XP
```
→ `{{ t('battle.xpFloat', { n: xpDelta }) }}`

Difficulty badge labels in the question header (`Easy`, `Med`, `Hard`):
```html
<span class="difficulty-badge easy">Easy</span>
<span class="difficulty-badge medium">Med</span>
<span class="difficulty-badge hard">Hard</span>
```
→
```html
<span class="difficulty-badge easy">{{ t('battle.easy') }}</span>
<span class="difficulty-badge medium">{{ t('battle.medium') }}</span>
<span class="difficulty-badge hard">{{ t('battle.hard') }}</span>
```

Bonus badge:
```html
<span class="bonus-badge">Bonus</span>
```
→ `<span class="bonus-badge">{{ t('battle.bonus') }}</span>`

CORRECT / WRONG feedback:
```html
CORRECT!
```
→ `{{ t('battle.correct') }}`

```html
WRONG!
```
→ `{{ t('battle.wrong') }}`

Control instructions footer:
```html
<span>↑↓</span>
<span>ENTER</span>
```
→
```html
<span>{{ t('battle.arrowKeys') }}</span>
<span>{{ t('battle.enter') }}</span>
```

Continue bar `Next` / `Finish`:
```html
Next
```
→ `{{ t('battle.next') }}`

```html
Finish
```
→ `{{ t('battle.finish') }}`

- [ ] **Step 3: Commit**

```bash
git add src/components/BattleScreen.vue
git commit -m "feat: localize BattleScreen.vue"
```

---

## Task 9: Update BattleResult.vue

**Files:**
- Modify: `src/components/BattleResult.vue`

- [ ] **Step 1: Add useI18n**

```js
import { useI18n } from 'vue-i18n';
const { t } = useI18n();
```

- [ ] **Step 2: Replace template strings**

```html
<h1 class="result-title">{{ won ? 'VICTORY!' : 'DEFEAT' }}</h1>
```
→ `<h1 class="result-title">{{ won ? t('result.victory') : t('result.defeat') }}</h1>`

```html
<div class="result-subtitle">{{ won ? 'You captured' : 'You lost to' }} {{ guestName }}!</div>
```
→ `<div class="result-subtitle">{{ won ? t('result.captured', { name: guestName }) : t('result.lost', { name: guestName }) }}</div>`

```html
<span class="stat-label">Questions Answered:</span>
```
→ `<span class="stat-label">{{ t('result.questionsAnswered') }}</span>`

```html
<span class="stat-label">Correct Answers:</span>
```
→ `<span class="stat-label">{{ t('result.correctAnswers') }}</span>`

```html
<span class="stat-label">Wrong Answers:</span>
```
→ `<span class="stat-label">{{ t('result.wrongAnswers') }}</span>`

```html
<span class="stat-label">Accuracy:</span>
```
→ `<span class="stat-label">{{ t('result.accuracy') }}</span>`

```html
<span class="stat-label">Total XP:</span>
```
→ `<span class="stat-label">{{ t('result.totalXp') }}</span>`

```html
<span class="stat-label">XP Increased:</span>
```
→ `<span class="stat-label">{{ t('result.xpGained') }}</span>`

```html
⭐ PERFECT BATTLE! HP +{{ stats.hpGained || 20 }} ⭐
```
→ `{{ t('result.perfectBattle', { n: stats.hpGained || 20 }) }}`

```html
Try Again
```
→ `{{ t('result.tryAgain') }}`

```html
{{ won ? 'Continue' : 'Return' }}
```
→ `{{ won ? t('result.continue') : t('result.return') }}`

```html
Learn more from the episode
```
→ `{{ t('result.learnMore') }}`

```html
← → Arrow keys to select | ENTER to confirm
```
→ `{{ t('result.keyHint') }}`

- [ ] **Step 3: Commit**

```bash
git add src/components/BattleResult.vue
git commit -m "feat: localize BattleResult.vue"
```

---

## Task 10: Update CollectionScreen.vue

**Files:**
- Modify: `src/components/CollectionScreen.vue`

- [ ] **Step 1: Add useI18n**

```js
import { useI18n } from 'vue-i18n';
const { t } = useI18n();
```

- [ ] **Step 2: Replace template strings**

```html
<h1 class="collection-title">LennyRPG Collection</h1>
```
→ `<h1 class="collection-title">{{ t('collection.title') }}</h1>`

```html
{{ capturedCount }} / {{ totalGuests }} Captured
```
→ `{{ t('collection.progress', { captured: capturedCount, total: totalGuests }) }}`

```html
<button class="close-btn" @click="$emit('close')">✕</button>
```
→ `<button class="close-btn" @click="$emit('close')">{{ t('collection.close') }}</button>`

```html
◀ Prev
```
→ `{{ t('collection.prev') }}`

```html
Page {{ currentPage }} / {{ totalPages }}
```
→ `{{ t('collection.page', { current: currentPage, total: totalPages }) }}`

```html
Next ▶
```
→ `{{ t('collection.next') }}`

For the difficulty display in the guest detail panel, find where difficulty is shown and replace:
```html
<span>Episode:</span>
<span>Difficulty:</span>
<span>Easy</span>  (or Medium/Hard - these come from guest.difficulty)
```
→
```html
<span>{{ t('collection.episode') }}</span>
<span>{{ t('collection.difficulty') }}</span>
<span>{{ t('difficulty.' + (guest.difficulty || 'easy').toLowerCase()) }}</span>
```

- [ ] **Step 3: Commit**

```bash
git add src/components/CollectionScreen.vue
git commit -m "feat: localize CollectionScreen.vue"
```

---

## Task 11: Update EncounterDialog.vue

**Files:**
- Modify: `src/components/EncounterDialog.vue`

- [ ] **Step 1: Add useI18n**

```js
import { useI18n } from 'vue-i18n';
const { t, tm } = useI18n();
```

- [ ] **Step 2: Replace hardcoded encounter messages array**

Remove the hardcoded `encounterMessages` array entirely. Replace `getRandomMessage()` with:

```js
function getRandomMessage() {
  const messages = tm('encounter.messages');
  return messages[Math.floor(Math.random() * messages.length)];
}
```

(`tm()` returns the raw value — arrays are returned as arrays in vue-i18n v9 composition mode.)

- [ ] **Step 3: Replace template footer strings**

```html
<span class="key-prompt">SPACE</span> to battle
<span class="divider">•</span>
Walk away to cancel
```
→
```html
<span class="key-prompt">SPACE</span> {{ t('encounter.battlePrompt').replace('SPACE ', '') }}
<span class="divider">•</span>
{{ t('encounter.cancelPrompt') }}
```

Actually, since the battlePrompt is "SPACE to battle" / "空格键对战", and SPACE is rendered separately as a styled key, restructure as:

```html
<span class="key-prompt">SPACE</span>
<span>{{ t('encounter.battleAction') }}</span>
<span class="divider">•</span>
{{ t('encounter.cancelPrompt') }}
```

Add `"battleAction": "to battle"` to en.json encounter section and `"battleAction": "对战"` to zh.json.

Then the template becomes:
```html
<div class="instruction-text">
  <span class="key-prompt">SPACE</span>
  <span>{{ t('encounter.battleAction') }}</span>
  <span class="divider">•</span>
  {{ t('encounter.cancelPrompt') }}
</div>
```

Also update both locale files:

In `src/locales/en.json`, add inside `"encounter"`:
```json
"battleAction": "to battle"
```

In `src/locales/zh.json`, add inside `"encounter"`:
```json
"battleAction": "对战"
```

And remove `"battlePrompt"` key from both files (no longer needed since SPACE is hardcoded).

- [ ] **Step 4: Commit**

```bash
git add src/components/EncounterDialog.vue src/locales/en.json src/locales/zh.json
git commit -m "feat: localize EncounterDialog.vue with dynamic message array"
```

---

## Task 12: Update GameOver.vue

**Files:**
- Modify: `src/components/GameOver.vue`

- [ ] **Step 1: Add useI18n**

```js
import { useI18n } from 'vue-i18n';
const { t } = useI18n();
```

- [ ] **Step 2: Replace template strings**

```html
<h1 class="game-over-title">Game Over</h1>
<p class="game-over-subtitle">You ran out of HP!</p>
```
→
```html
<h1 class="game-over-title">{{ t('gameOver.title') }}</h1>
<p class="game-over-subtitle">{{ t('gameOver.subtitle') }}</p>
```

Stat labels:
```html
<div class="stat-label">Guests Captured</div>
<div class="stat-label">Questions Answered</div>
<div class="stat-label">Correct Answers</div>
<div class="stat-label">Wrong Answers</div>
<div class="stat-label">Accuracy</div>
<div class="stat-label">Total XP</div>
```
→ Replace each with the corresponding `t('gameOver.xxx')` key.

```html
Don't give up! Try again and meet more guests!
```
→ `{{ t('gameOver.encouragement') }}`

```html
Share Results
```
→ `{{ t('gameOver.share') }}`

```html
Try Again
```
→ `{{ t('gameOver.tryAgain') }}`

- [ ] **Step 3: Commit**

```bash
git add src/components/GameOver.vue
git commit -m "feat: localize GameOver.vue"
```

---

## Task 13: Update LeaderboardPanel.vue

**Files:**
- Modify: `src/components/LeaderboardPanel.vue`

- [ ] **Step 1: Add useI18n**

```js
import { useI18n } from 'vue-i18n';
const { t } = useI18n();
```

- [ ] **Step 2: Replace template strings**

```html
Hall of Fame
```
→ `{{ t('leaderboard.title') }}`

Close button `✕` → `{{ t('leaderboard.close') }}`

```html
<span v-if="player.isCurrentPlayer" class="current-badge">YOU</span>
```
→ `<span v-if="player.isCurrentPlayer" class="current-badge">{{ t('leaderboard.you') }}</span>`

```html
<span class="stat stat-xp"><Icon .../> XP {{ player.xp }}</span>
```
→ `<span class="stat stat-xp"><Icon .../> {{ t('leaderboard.xp') }} {{ player.xp }}</span>`

Loading text:
```html
Loading leaderboard...
```
→ `{{ t('leaderboard.loading') }}`

Refresh button:
```html
Refresh
```
→ `{{ t('leaderboard.refresh') }}`

- [ ] **Step 3: Commit**

```bash
git add src/components/LeaderboardPanel.vue
git commit -m "feat: localize LeaderboardPanel.vue"
```

---

## Task 14: Update LevelComplete.vue

**Files:**
- Modify: `src/components/LevelComplete.vue`

- [ ] **Step 1: Add useI18n**

```js
import { useI18n } from 'vue-i18n';
const { t } = useI18n();
```

- [ ] **Step 2: Replace template strings**

```html
<h1 class="level-title">LEVEL UP!</h1>
<p class="level-subtitle">Map {{ currentLevel }} Unlocked</p>
```
→
```html
<h1 class="level-title">{{ t('levelComplete.title') }}</h1>
<p class="level-subtitle">{{ t('levelComplete.mapUnlocked', { n: currentLevel }) }}</p>
```

```html
<div class="stat-label">New opponents unlocked</div>
```
→ `<div class="stat-label">{{ t('levelComplete.newOpponents') }}</div>`

```html
<div class="stat-label">XP per correct answer</div>
```
→ `<div class="stat-label">{{ t('levelComplete.xpPerCorrect') }}</div>`

```html
<div class="stat-list">Each correct answer now gives more XP.</div>
```
→ `<div class="stat-list">{{ t('levelComplete.xpNote') }}</div>`

```html
Continue
```
→ `{{ t('levelComplete.continue') }}`

- [ ] **Step 3: Commit**

```bash
git add src/components/LevelComplete.vue
git commit -m "feat: localize LevelComplete.vue"
```

---

## Task 15: Update ShareModal.vue

**Files:**
- Modify: `src/components/ShareModal.vue`

- [ ] **Step 1: Add useI18n**

```js
import { useI18n } from 'vue-i18n';
const { t } = useI18n();
```

- [ ] **Step 2: Replace template strings**

```html
<h2 class="card-title">LennyRPG</h2>
<p class="card-subtitle">Trainer Card</p>
```
→
```html
<h2 class="card-title">{{ t('share.title') }}</h2>
<p class="card-subtitle">{{ t('share.subtitle') }}</p>
```

```html
<p class="player-level">Level {{ stats.level }} Trainer</p>
```
→ `<p class="player-level">{{ t('share.trainer', { n: stats.level }) }}</p>`

Stat labels: XP, Accuracy, Battles, Maps Unlocked → use share.xp, share.accuracy, share.battles, share.mapsUnlocked

```html
<span class="answer-label">Correct</span>
<span class="answer-label">Wrong</span>
```
→ `share.correct`, `share.wrong`

```html
<h4 class="section-title">Captured Guests ({{ capturedCount }}/{{ totalGuests }})</h4>
```
→ `{{ t('share.capturedTitle', { n: capturedCount, total: totalGuests }) }}`

```html
<p ...>No guests captured yet!</p>
```
→ `{{ t('share.noCaptures') }}`

```html
<p ...>Play LennyRPG at www.lennyrpg.fun</p>
```
→ `{{ t('share.footer') }}`

```html
Share on LinkedIn
```
→ `{{ t('share.linkedin') }}`

```html
Download Card
```
→ `{{ t('share.download') }}`

- [ ] **Step 3: Commit**

```bash
git add src/components/ShareModal.vue
git commit -m "feat: localize ShareModal.vue"
```

---

## Task 16: Update TutorialModal.vue

**Files:**
- Modify: `src/components/TutorialModal.vue`

- [ ] **Step 1: Add useI18n**

```js
import { useI18n } from 'vue-i18n';
const { t } = useI18n();
```

- [ ] **Step 2: Replace template strings**

```html
<h2 class="tutorial-title">How to play?</h2>
```
→ `<h2 class="tutorial-title">{{ t('tutorial.title') }}</h2>`

Step titles and descriptions:
```html
<h3>Use Arrow keys or WASD to move</h3>
<p>Walk around the map to find podcast guests.</p>
```
→
```html
<h3>{{ t('tutorial.step1Title') }}</h3>
<p>{{ t('tutorial.step1Desc') }}</p>
```

Repeat for steps 2, 3, 4 with keys `step2Title/step2Desc`, `step3Title/step3Desc`, `step4Title/step4Desc`.

```html
Start playing
```
→ `{{ t('tutorial.start') }}`

```html
<p class="skip-hint">Click anywhere to skip</p>
```
→ `<p class="skip-hint">{{ t('tutorial.skip') }}</p>`

- [ ] **Step 3: Commit**

```bash
git add src/components/TutorialModal.vue
git commit -m "feat: localize TutorialModal.vue"
```

---

## Task 17: Update MainMenu.js Phaser scene

**Files:**
- Modify: `src/game/scenes/MainMenu.js`

- [ ] **Step 1: Import t() and getLanguage() at top of file**

Add imports after existing imports:
```js
import { t, getLanguage } from '../../../src/i18n.js';
```

Wait — Phaser scenes are in `src/game/scenes/`, so the import path is:
```js
import { t, getLanguage } from '../../i18n.js';
```

Add this line at the top of `src/game/scenes/MainMenu.js`:
```js
import { t } from '../../i18n.js';
```

- [ ] **Step 2: Replace hardcoded strings in createMainMenu()**

Find:
```js
this.add.text(this.scale.width / 2, 250, 'CAPTURE LENNY\'S PODCAST GUESTS', {
```
Replace with:
```js
this.add.text(this.scale.width / 2, 250, t('mainMenu.tagline'), {
```

Find:
```js
this.add.text(this.scale.width / 2, 280, 'Prove your product knowledge. Win battles. Capture guests.', {
```
Replace with:
```js
this.add.text(this.scale.width / 2, 280, t('mainMenu.subtitle'), {
```

Find:
```js
this.add.text(this.scale.width / 2, 345, 'ENTER YOUR NAME:', {
```
Replace with:
```js
this.add.text(this.scale.width / 2, 345, t('mainMenu.enterName'), {
```

Find:
```js
const newGameText = this.add.text(this.scale.width / 2, buttonY, 'START GAME', {
```
Replace with:
```js
const newGameText = this.add.text(this.scale.width / 2, buttonY, t('mainMenu.startGame'), {
```

Find:
```js
this.add.text(this.scale.width / 2, 610, 'v0.5 • BUILT WITH PHASER 3', {
```
Replace with:
```js
this.add.text(this.scale.width / 2, 610, t('mainMenu.version'), {
```

- [ ] **Step 3: Commit**

```bash
git add src/game/scenes/MainMenu.js
git commit -m "feat: localize MainMenu.js Phaser scene"
```

---

## Task 18: Check and update Preloader.js for language-aware question loading

**Files:**
- Modify: `src/game/scenes/Preloader.js`

- [ ] **Step 1: Read current Preloader.js to understand how questions.json is loaded**

```bash
cat /Users/gwaanl/GitHub/PokeLenny/src/game/scenes/Preloader.js
```

- [ ] **Step 2: Update questions file loading to be language-aware**

Find the line that loads `questions.json` (it will look like):
```js
this.load.json('questions', 'assets/questions.json');
```

Replace with:
```js
import { getLanguage } from '../../i18n.js';
// ... inside preload() or create():
const lang = getLanguage();
const questionsFile = lang === 'zh' ? 'assets/questions-zh.json' : 'assets/questions.json';
this.load.json('questions', questionsFile);
```

Note: The import goes at the top of the file, the questionsFile logic goes inside the method where the load call is.

- [ ] **Step 3: Also listen for lang-changed and reload questions if needed**

In `src/App.vue`, after language switch in SettingsModal, emit a `lang-changed` event on EventBus so future battles use the new language questions. Questions reload on the NEXT battle start (not mid-battle).

In `src/i18n.js`, update `setLanguage()` to also emit the EventBus event:
```js
import { EventBus } from './game/EventBus.js';

export function setLanguage(lang) {
  i18n.global.locale.value = lang;
  localStorage.setItem('lennyrpg-lang', lang);
  document.documentElement.lang = lang;
  EventBus.emit('lang-changed', lang);
}
```

In `src/App.vue`, listen to `lang-changed` and reload questions data into guestDataManager:
```js
EventBus.on('lang-changed', async (lang) => {
  const questionsFile = lang === 'zh' ? '/assets/questions-zh.json' : '/assets/questions.json';
  const response = await fetch(questionsFile);
  const questionsData = await response.json();
  guestDataManager.loadQuestionsData(questionsData);
  // Re-init collection
  collection.value = guestDataManager.selectAllGuestsForFixedStages();
});
```

- [ ] **Step 4: Commit**

```bash
git add src/game/scenes/Preloader.js src/i18n.js src/App.vue
git commit -m "feat: load language-specific questions on language switch"
```

---

## Task 19: Write translation script for questions.json

**Files:**
- Create: `scripts/translate-questions.js`

- [ ] **Step 1: Install @anthropic-ai/sdk as devDependency**

```bash
npm install --save-dev @anthropic-ai/sdk
```

- [ ] **Step 2: Create scripts/translate-questions.js**

```js
#!/usr/bin/env node
/**
 * Translate questions.json to Chinese using Anthropic API
 * Usage: ANTHROPIC_API_KEY=your_key node scripts/translate-questions.js
 * Output: public/assets/questions-zh.json
 */

import Anthropic from '@anthropic-ai/sdk';
import { readFileSync, writeFileSync } from 'fs';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';

const __dirname = dirname(fileURLToPath(import.meta.url));
const client = new Anthropic({ apiKey: process.env.ANTHROPIC_API_KEY });

const DIFFICULTY_MAP = { 'Easy': '简单', 'Medium': '中等', 'Hard': '困难' };
const BATCH_SIZE = 5; // episodes per API call
const DELAY_MS = 1000; // delay between batches

function sleep(ms) {
  return new Promise(r => setTimeout(r, ms));
}

async function translateBatch(episodes) {
  const prompt = `Translate the following product management quiz questions from English to Simplified Chinese.
Rules:
- Translate ONLY the fields: question, choices (array), answer, explanation
- Do NOT translate: title, guest, category, url, difficulty (keep difficulty value as-is)
- Keep the JSON structure identical
- The answer field must match one of the translated choices exactly
- Return ONLY valid JSON, no markdown, no explanation

Input:
${JSON.stringify(episodes, null, 2)}`;

  const message = await client.messages.create({
    model: 'claude-haiku-4-5-20251001',
    max_tokens: 8000,
    messages: [{ role: 'user', content: prompt }]
  });

  const text = message.content[0].text.trim();
  // Strip markdown code blocks if present
  const cleaned = text.replace(/^```json\n?/, '').replace(/\n?```$/, '').trim();
  return JSON.parse(cleaned);
}

async function main() {
  const inputPath = join(__dirname, '../public/assets/questions.json');
  const outputPath = join(__dirname, '../public/assets/questions-zh.json');

  console.log('Reading questions.json...');
  const data = JSON.parse(readFileSync(inputPath, 'utf8'));
  const episodes = data.episodes;
  console.log(`Total episodes: ${episodes.length}`);

  // Check for existing output to resume interrupted runs
  let existing = { episodes: [] };
  try {
    existing = JSON.parse(readFileSync(outputPath, 'utf8'));
    console.log(`Resuming from ${existing.episodes.length} already translated episodes`);
  } catch {}

  const translated = [...existing.episodes];
  const startFrom = translated.length;

  for (let i = startFrom; i < episodes.length; i += BATCH_SIZE) {
    const batch = episodes.slice(i, i + BATCH_SIZE);
    console.log(`Translating episodes ${i + 1}-${Math.min(i + BATCH_SIZE, episodes.length)} of ${episodes.length}...`);

    try {
      const result = await translateBatch(batch);
      // Translate difficulty labels
      result.forEach(ep => {
        if (ep.questions) {
          ep.questions.forEach(q => {
            if (q.difficulty) q.difficulty = DIFFICULTY_MAP[q.difficulty] || q.difficulty;
          });
        }
      });
      translated.push(...result);

      // Save progress after each batch
      writeFileSync(outputPath, JSON.stringify({ episodes: translated }, null, 2));
      console.log(`  ✓ Saved progress: ${translated.length} episodes done`);
    } catch (err) {
      console.error(`  ✗ Batch failed at episode ${i + 1}:`, err.message);
      console.log('  Saving progress and stopping...');
      writeFileSync(outputPath, JSON.stringify({ episodes: translated }, null, 2));
      process.exit(1);
    }

    if (i + BATCH_SIZE < episodes.length) {
      await sleep(DELAY_MS);
    }
  }

  console.log(`\n✅ Translation complete! ${translated.length} episodes written to questions-zh.json`);
}

main().catch(err => {
  console.error('Fatal error:', err);
  process.exit(1);
});
```

- [ ] **Step 3: Commit**

```bash
git add scripts/translate-questions.js package.json package-lock.json
git commit -m "feat: add question translation script using Anthropic API"
```

---

## Task 20: Run translation script to generate questions-zh.json

**Files:**
- Generate: `public/assets/questions-zh.json`

- [ ] **Step 1: Set API key and run the script**

```bash
export ANTHROPIC_API_KEY="your_key_here"
node scripts/translate-questions.js
```

The script translates in batches of 5 episodes and saves progress after each batch. If interrupted, re-running picks up where it left off.

Expected output:
```
Reading questions.json...
Total episodes: 283
Translating episodes 1-5 of 283...
  ✓ Saved progress: 5 episodes done
Translating episodes 6-10 of 283...
...
✅ Translation complete! 283 episodes written to questions-zh.json
```

- [ ] **Step 2: Verify output structure**

```bash
node -e "const d=JSON.parse(require('fs').readFileSync('public/assets/questions-zh.json')); console.log('Episodes:', d.episodes.length); console.log('Sample question:', d.episodes[0].questions[0].question);"
```

Expected: 283 episodes, first question in Chinese.

- [ ] **Step 3: Commit**

```bash
git add public/assets/questions-zh.json
git commit -m "feat: add Chinese translated questions (questions-zh.json)"
```

---

## Task 21: Final integration test and fix

- [ ] **Step 1: Start dev server**

```bash
npm run dev
```

- [ ] **Step 2: Test English mode**

- Load game, verify all text is English
- Enter player name, start game
- Encounter a guest, verify encounter dialog is English
- Start battle, verify all battle UI is English
- Win/lose a battle, verify result screen is English
- Open Collection, Leaderboard — verify English
- Level up — verify level complete screen is English

- [ ] **Step 3: Test Chinese mode**

- Click Settings gear button
- Switch to 中文
- Verify header, stats, nav buttons update immediately
- Walk to guest — verify encounter messages are Chinese
- Start battle — verify battle UI is Chinese
- Win/lose — verify result is Chinese
- Verify questions themselves are now in Chinese

- [ ] **Step 4: Test font switching**

- In Settings, switch Chinese font from Pixel to System
- Verify Chinese text renders in system font (no pixel font)
- Switch back to Pixel — verify Zpix renders
- Reload page — verify preferences persist

- [ ] **Step 5: Test language persistence**

- Set language to 中文, close browser
- Reopen — verify Chinese is still active
- Set to English, repeat

- [ ] **Step 6: Fix any issues found**

Address any broken text, layout overflow, or missing translations.

- [ ] **Step 7: Final commit**

```bash
git add -A
git commit -m "feat: complete Chinese localization - bilingual UI, Zpix font, translated questions"
```
