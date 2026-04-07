# Apple Native Mobile Release Foundation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 把当前 `battle vertical slice` 提升为面向 `iPhone / iPad` 的 release-quality 产品基础层，补齐正式主菜单、手动存档/恢复、设置与语言切换、图鉴信息面、AI provider 本地配置，以及中英双语内容接线。

**Architecture:** 继续保持 `Content -> Domain -> Persistence / AI -> UI / AppStore` 分层。`PokeLennyContent` 负责按语言解析 guest/stage 内容并提供 fallback；`PokeLennyPersistence` 负责 `autosave + manual slots + settings`；`PokeLennyAI` 负责 provider profile / API key 持久化；`PokeLennyUI` 的 `AppStore` 统一编排 route、save/load、settings、locale、collection 和 AI config，不把这些状态散落到视图里。

**Tech Stack:** Xcode 26.3, Swift 6.2, SwiftUI, SpriteKit, Observation, Swift Testing, Swift Package Manager, local JSON contract, file persistence, Apple Security / Keychain APIs.

---

## File Map

| Action | Path | Purpose |
|--------|------|---------|
| Create | `ios/Packages/PokeLennyDomain/Sources/PokeLennyDomain/AppPreferences.swift` | App 语言、AI 开关、动效偏好等共享模型 |
| Modify | `ios/Packages/PokeLennyPersistence/Sources/PokeLennyPersistence/UserSettingsStore.swift` | 让设置持久化承载真正的偏好与 provider 选择 |
| Modify | `ios/Packages/PokeLennyPersistence/Sources/PokeLennyPersistence/FileSessionStore.swift` | 支持 slot 摘要、列出、删除、按槽加载 |
| Create | `ios/Packages/PokeLennyPersistence/Sources/PokeLennyPersistence/SaveSlotSummary.swift` | 主菜单/存档页展示的 save metadata |
| Modify | `ios/Packages/PokeLennyPersistence/Tests/PokeLennyPersistenceTests/FileSessionStoreTests.swift` | 锁定 slot summary / list / delete 行为 |
| Create | `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/LocalizedGuestCatalog.swift` | 中英 guest/profile/question 查询与 English fallback |
| Modify | `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/StageEncounterCatalog.swift` | 输出按语言解析后的遭遇 guest 展示信息 |
| Create | `ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/LocalizedGuestCatalogTests.swift` | 锁定双语内容解析与 fallback |
| Modify | `ios/Packages/PokeLennyAI/Sources/PokeLennyAI/AIProviderProfile.swift` | 扩展 provider profile 到可配置 UI 所需字段 |
| Create | `ios/Packages/PokeLennyAI/Sources/PokeLennyAI/AIProviderConfiguration.swift` | OpenAI / Gemini / Claude 的本地配置模型 |
| Create | `ios/Packages/PokeLennyAI/Sources/PokeLennyAI/KeychainCredentialStore.swift` | Apple 平台 API key 安全存储 |
| Create | `ios/Packages/PokeLennyAI/Tests/PokeLennyAITests/AIProviderConfigurationTests.swift` | 锁定 provider 配置校验 |
| Modify | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AppStore.swift` | 接入 settings、locale、save slots、phase restore、collection summaries |
| Modify | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AppStoreBootstrap.swift` | 初始化 settings / save stores / AI config stores |
| Create | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Localization/AppStrings.swift` | 原生 UI 的中英文字典与可测试文案入口 |
| Modify | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/RootShellView.swift` | 增加 saves route，并给 iPad 布局留出统一壳层 |
| Modify | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Home/HomeView.swift` | 正式主菜单、继续游戏、手动存档入口、会话摘要 |
| Create | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Home/SaveSlotsView.swift` | manual save / load / overwrite / delete UI |
| Modify | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Collection/CollectionView.swift` | 图鉴列表、stage 标签、captured 状态、双语展示 |
| Modify | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Settings/SettingsView.swift` | 语言、动效、AI hints、AI config 入口 |
| Modify | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AI/AIConfigurationView.swift` | provider picker、model/baseURL/API key 表单 |
| Modify | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Encounter/EncounterView.swift` | 按当前语言展示 guest/title/按钮文案 |
| Modify | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Battle/BattleView.swift` | 中英 battle UI 文案和 iPad 版式 |
| Modify | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Battle/BattleResultView.swift` | 中英结果文案和 stats card |
| Modify | `ios/Packages/PokeLennyUI/Tests/PokeLennyUITests/AppStoreTests.swift` | 锁定 settings/save/load/locale/restore 行为 |
| Modify | `ios/README.md` | 记录新的 shell 行为、验证命令、数据目录 |

---

## Task 1: Add Durable App Preferences and Save Slot Persistence

**Files:**
- Create: `ios/Packages/PokeLennyDomain/Sources/PokeLennyDomain/AppPreferences.swift`
- Modify: `ios/Packages/PokeLennyPersistence/Sources/PokeLennyPersistence/UserSettingsStore.swift`
- Modify: `ios/Packages/PokeLennyPersistence/Sources/PokeLennyPersistence/FileSessionStore.swift`
- Create: `ios/Packages/PokeLennyPersistence/Sources/PokeLennyPersistence/SaveSlotSummary.swift`
- Modify: `ios/Packages/PokeLennyPersistence/Tests/PokeLennyPersistenceTests/FileSessionStoreTests.swift`
- Test: `cd ios/Packages/PokeLennyPersistence && swift test`

- [ ] **Step 1: 先写失败测试，锁定 settings 与 save slot 摘要行为**
- [ ] **Step 2: 运行 `cd ios/Packages/PokeLennyPersistence && swift test`，确认因缺少 summary/list/delete 或 settings 字段而失败**
- [ ] **Step 3: 添加 `AppLanguage`、`AppPreferences`、`SaveSlotSummary`，扩展 `UserSettingsStore` 和 `FileSessionStore`**
- [ ] **Step 4: 重新运行 `cd ios/Packages/PokeLennyPersistence && swift test`，确认持久化层全绿**
- [ ] **Step 5: 提交**

```bash
git add ios/Packages/PokeLennyDomain/Sources/PokeLennyDomain/AppPreferences.swift \
  ios/Packages/PokeLennyPersistence/Sources/PokeLennyPersistence/UserSettingsStore.swift \
  ios/Packages/PokeLennyPersistence/Sources/PokeLennyPersistence/FileSessionStore.swift \
  ios/Packages/PokeLennyPersistence/Sources/PokeLennyPersistence/SaveSlotSummary.swift \
  ios/Packages/PokeLennyPersistence/Tests/PokeLennyPersistenceTests/FileSessionStoreTests.swift
git commit -m "feat: add native save slot and preferences persistence"
```

## Task 2: Add Locale-Aware Content Catalogs and AI Provider Configuration Models

**Files:**
- Create: `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/LocalizedGuestCatalog.swift`
- Modify: `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/StageEncounterCatalog.swift`
- Create: `ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/LocalizedGuestCatalogTests.swift`
- Modify: `ios/Packages/PokeLennyAI/Sources/PokeLennyAI/AIProviderProfile.swift`
- Create: `ios/Packages/PokeLennyAI/Sources/PokeLennyAI/AIProviderConfiguration.swift`
- Create: `ios/Packages/PokeLennyAI/Sources/PokeLennyAI/KeychainCredentialStore.swift`
- Create: `ios/Packages/PokeLennyAI/Tests/PokeLennyAITests/AIProviderConfigurationTests.swift`
- Test: `cd ios/Packages/PokeLennyContent && swift test`
- Test: `cd ios/Packages/PokeLennyAI && swift test`

- [ ] **Step 1: 先写失败测试，锁定双语 guest/profile 解析、English fallback、provider 配置校验**
- [ ] **Step 2: 运行 `cd ios/Packages/PokeLennyContent && swift test` 和 `cd ios/Packages/PokeLennyAI && swift test`，确认当前实现无法满足这些约束**
- [ ] **Step 3: 实现 `LocalizedGuestCatalog`、多语言 `StageEncounterCatalog`、provider configuration / keychain store**
- [ ] **Step 4: 重新运行 content 与 AI tests，确认按语言读取内容、AI 配置模型校验通过**
- [ ] **Step 5: 提交**

```bash
git add ios/Packages/PokeLennyContent/Sources/PokeLennyContent/LocalizedGuestCatalog.swift \
  ios/Packages/PokeLennyContent/Sources/PokeLennyContent/StageEncounterCatalog.swift \
  ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/LocalizedGuestCatalogTests.swift \
  ios/Packages/PokeLennyAI/Sources/PokeLennyAI/AIProviderProfile.swift \
  ios/Packages/PokeLennyAI/Sources/PokeLennyAI/AIProviderConfiguration.swift \
  ios/Packages/PokeLennyAI/Sources/PokeLennyAI/KeychainCredentialStore.swift \
  ios/Packages/PokeLennyAI/Tests/PokeLennyAITests/AIProviderConfigurationTests.swift
git commit -m "feat: add localized content catalogs and AI provider configuration"
```

## Task 3: Upgrade AppStore Bootstrap, Resume Logic, and UI Localization

**Files:**
- Modify: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AppStore.swift`
- Modify: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AppStoreBootstrap.swift`
- Create: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Localization/AppStrings.swift`
- Modify: `ios/Packages/PokeLennyUI/Tests/PokeLennyUITests/AppStoreTests.swift`
- Test: `cd ios/Packages/PokeLennyUI && swift test`

- [ ] **Step 1: 先写失败测试，覆盖 `encounter/battle/result` 恢复、save slot load/save、locale 切换、settings 持久化**
- [ ] **Step 2: 运行 `cd ios/Packages/PokeLennyUI && swift test`，确认当前 `AppStore` 缺少这些能力而失败**
- [ ] **Step 3: 扩展 `AppStore` 状态机和 bootstrap，把 settings、active language、manual save/load、phase restore、错误退级都接通**
- [ ] **Step 4: 引入 `AppStrings`，让 UI 文案有可测试的中英入口，不把字符串散在各个 View**
- [ ] **Step 5: 重新运行 `cd ios/Packages/PokeLennyUI && swift test`**
- [ ] **Step 6: 提交**

```bash
git add ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AppStore.swift \
  ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AppStoreBootstrap.swift \
  ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Localization/AppStrings.swift \
  ios/Packages/PokeLennyUI/Tests/PokeLennyUITests/AppStoreTests.swift
git commit -m "feat: add localized app store state and resume flows"
```

## Task 4: Ship Release-Quality Home, Save Slots, Settings, Collection, and AI Config Surfaces

**Files:**
- Modify: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/RootShellView.swift`
- Modify: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Home/HomeView.swift`
- Create: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Home/SaveSlotsView.swift`
- Modify: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Collection/CollectionView.swift`
- Modify: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Settings/SettingsView.swift`
- Modify: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AI/AIConfigurationView.swift`
- Modify: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Encounter/EncounterView.swift`
- Modify: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Battle/BattleView.swift`
- Modify: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Battle/BattleResultView.swift`
- Test: `cd ios/Packages/PokeLennyUI && swift test`
- Test: `npm run test:apple-shell`

- [ ] **Step 1: 先写/扩充 UI store tests，锁定 save slots、双语文案、collection summary、AI config 表单状态**
- [ ] **Step 2: 运行 `cd ios/Packages/PokeLennyUI && swift test`，确认新 UI surface 还不存在而失败**
- [ ] **Step 3: 重写 `HomeView` 为正式主菜单，并新增 `SaveSlotsView`**
- [ ] **Step 4: 把 `CollectionView`、`SettingsView`、`AIConfigurationView` 从占位页升级成真正可用的产品界面**
- [ ] **Step 5: 让 `Encounter / Battle / BattleResult` 使用 `AppStrings` 与当前语言内容，并适配 iPad 宽布局**
- [ ] **Step 6: 运行 `cd ios/Packages/PokeLennyUI && swift test` 与 `npm run test:apple-shell`**
- [ ] **Step 7: 提交**

```bash
git add ios/Packages/PokeLennyUI/Sources/PokeLennyUI/RootShellView.swift \
  ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Home/HomeView.swift \
  ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Home/SaveSlotsView.swift \
  ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Collection/CollectionView.swift \
  ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Settings/SettingsView.swift \
  ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AI/AIConfigurationView.swift \
  ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Encounter/EncounterView.swift \
  ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Battle/BattleView.swift \
  ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Battle/BattleResultView.swift
git commit -m "feat: upgrade native mobile shell to release foundation"
```

## Task 5: Document and Verify the New Mobile Foundation

**Files:**
- Modify: `ios/README.md`
- Test: `npm run test:apple-shell`

- [ ] **Step 1: 更新 `ios/README.md`，记录 save slots、settings、AI config、locale、resume 行为**
- [ ] **Step 2: 运行 `npm run test:apple-shell`**
- [ ] **Step 3: 如有需要，再单独运行 iOS 构建命令复核**

```bash
xcodebuild -workspace ios/PokeLenny.xcworkspace -scheme PokeLennyMobile -destination "platform=iOS Simulator,name=iPhone 17" build
```

- [ ] **Step 4: 提交**

```bash
git add ios/README.md
git commit -m "docs: record native mobile release foundation behavior"
```

---

## Exit Criteria

- `Home / Save Slots / Collection / Settings / AI Configuration / Overworld / Encounter / Battle / Result` 都能通过统一 `AppStore` 路由访问。
- `autosave` 与 `slot1-3` 都可安全保存、加载、覆盖、删除。
- `continueGame()` 能正确恢复到 `overworld / encounter / battle / result`。
- 主菜单、设置、图鉴、遭遇、战斗、结果页都支持中英双语文案与内容切换。
- 未配置 AI provider 时，所有核心流程仍完整可玩；已配置时，本地配置与 API key 能持久化。
- `npm run test:apple-shell` 在本分支上通过。
