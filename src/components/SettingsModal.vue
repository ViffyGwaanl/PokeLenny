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
