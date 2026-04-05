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
  // Notify game scenes of language change
  import('./game/EventBus.js').then(({ EventBus }) => {
    EventBus.emit('lang-changed', lang);
  });
}
