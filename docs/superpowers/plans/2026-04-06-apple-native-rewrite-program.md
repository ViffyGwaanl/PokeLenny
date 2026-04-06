# Apple Native Rewrite Program Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 以 `SwiftUI + SpriteKit` 将当前 Web 项目重构为可达发布质量的 Apple 平台原生游戏产品，按 `iPhone/iPad -> macOS` 顺序交付，核心玩法离线可玩，AI 能力可选增强且始终有确定性 fallback。

**Architecture:** 本计划是“总实施计划”，负责锁定执行顺序、子计划边界、验证门槛与跨阶段约束；实际编码按多个可独立验证的子计划逐个推进，避免把整机重构压成一个不可执行的大计划。现阶段已有 `contract foundation` 与 `app shell` 子计划，因此当前执行入口固定为 `Native App Shell`，后续阶段在前一阶段通过验证后再写并执行下一个 companion plan。

**Tech Stack:** Node.js ESM contract tooling, Swift 6.2, SwiftUI, SpriteKit, Observation, XCTest, Swift Package Manager, xcodegen, Xcode 26.3, Keychain, local file persistence.

---

## File Map

| Action | Path | Purpose |
|--------|------|---------|
| Use | `docs/superpowers/specs/2026-04-06-apple-native-swiftui-spritekit-rewrite-design.md` | 已确认的产品/架构设计基线 |
| Use | `docs/superpowers/plans/2026-04-06-ios-rewrite-program-roadmap.md` | 已确认的里程碑与阶段顺序 |
| Use | `docs/superpowers/plans/2026-04-06-apple-native-app-shell.md` | 当前可直接执行的详细子计划 |
| Create | `docs/superpowers/plans/2026-04-06-apple-native-overworld-vertical-slice.md` | 地图探索、遭遇触发、地图返回的详细子计划 |
| Create | `docs/superpowers/plans/2026-04-06-apple-native-battle-vertical-slice.md` | 战斗循环、讲解面板、战斗结算的详细子计划 |
| Create | `docs/superpowers/plans/2026-04-06-apple-native-content-ai-scale-out.md` | 全量内容治理、本地化、AI 三层接入的详细子计划 |
| Create | `docs/superpowers/plans/2026-04-06-apple-native-macos-adaptation.md` | macOS 键鼠/窗口化适配的详细子计划 |
| Create | `docs/superpowers/plans/2026-04-06-apple-native-hardening-and-release.md` | TestFlight / App Store 标准的收口与发布子计划 |
| Use/Create | `ios/Apps/*` | 原生 app targets |
| Use/Create | `ios/Packages/*` | 共享 domain/content/persistence/AI/game/UI packages |
| Use/Create | `ios/Resources/ios-contract/*` | 原生端消费的 contract 资源 |
| Use | `shared/ios-contract/*` | 当前 Web 侧导出的结构化 contract |
| Use | `lennys-newsletterpodcastdata-all/*` | 内容修订和 AI grounding 的源语料 |

## Cross-Phase Guardrails

- 原生代码只能消费 `shared/ios-contract/*` 或其原生 bundle 副本，不能直接读取旧 JS 运行时模块。
- 每个阶段都必须保持“无 AI 配置仍可完整游玩”的退级路径。
- 任何需要联网的能力都必须可安全失败，且不得阻断启动、探索、战斗、存档、恢复。
- 所有平台共享 `domain/game/content/persistence/AI` 核心模块；`macOS` 只在输入、窗口与桌面交互层单独增强。
- 每个子计划都必须在专用 worktree 中按 TDD 执行，并在完成后通过“实现 -> 规格审查 -> 代码质量审查”三段式检查。
- 每次内容修订都必须同步更新 contract 导出或补丁层基线，不能把脏数据悄悄埋回运行时。

## Task 1: Lock Program Baseline and Execution Rules

**Files:**
- Use: `docs/superpowers/specs/2026-04-06-apple-native-swiftui-spritekit-rewrite-design.md`
- Use: `docs/superpowers/plans/2026-04-06-ios-rewrite-program-roadmap.md`
- Use: `docs/superpowers/plans/2026-04-06-apple-native-app-shell.md`
- Test: `npm run test:ios-contract`
- Test: `npm run build:ios-contract`
- Test: `npm run validate:ios-contract`

- [ ] **Step 1: 在专用 worktree 中确认起始状态**

Run:

```bash
git status --short --branch
```

Expected: 只显示当前 feature branch，工作区干净。

- [ ] **Step 2: 跑 contract 基线验证，确认后续原生重构有稳定输入**

Run:

```bash
npm run test:ios-contract
npm run build:ios-contract
npm run validate:ios-contract
```

Expected:
- `test:ios-contract` 全绿
- `build:ios-contract` 输出 `280/280` guests、`28` stages、`13` aliases
- `validate:ios-contract` 的 `unexpectedIssueCount` 为 `0`

- [ ] **Step 3: 明确当前执行入口是 App Shell，而不是跳过基础设施直接做玩法**

Record this execution rule in controller context:

```text
Current implementation entrypoint:
1. Execute docs/superpowers/plans/2026-04-06-apple-native-app-shell.md
2. Only after Task 5 verification passes, write the overworld companion plan
3. Continue subproject-by-subproject with fresh detailed plans
```

- [ ] **Step 4: 提交或保留文档变更时，不修改用户主工作区的脏文件**

Honor this protected set:

```text
.vscode/extensions.json
index.html
public/style.css
src/App.vue
src/components/LeaderboardPanel.vue
src/game/scenes/Boot.js
src/game/scenes/Overworld.js
src/services/leaderboard.js
```

Expected: 所有原生重构工作都发生在专用 worktree 和 `ios/` / `docs/superpowers/` 范围。

## Task 2: Execute the Native App Shell Companion Plan

**Files:**
- Use: `docs/superpowers/plans/2026-04-06-apple-native-app-shell.md`
- Modify/Create: `.gitignore`
- Modify/Create: `package.json`
- Modify/Create: `ios/**`
- Test: `npm run test:apple-shell`
- Test: `npm run build:apple-shell`

- [ ] **Step 1: 按 companion plan 执行 Task 1-5，不跳步**

Execution unit:

```text
Plan file: docs/superpowers/plans/2026-04-06-apple-native-app-shell.md
Required workflow: fresh implementer subagent per task, then spec review, then code-quality review
```

- [ ] **Step 2: 每个 task 都必须保留以下最小验证闭环**

Per-task gate:

```text
1. Write failing test or failing smoke command first
2. Run it and verify it fails for the expected reason
3. Implement the minimum change
4. Re-run task-level verification and the aggregate shell verification
5. Commit only after both reviews approve
```

- [ ] **Step 3: 在 App Shell 阶段交付以下可用产品骨架**

Expected runtime surface:

```text
- Mobile app target + macOS app target can both build
- Shared Swift packages compile and own their declared boundaries
- Contract bundle loads natively
- Home / Collection / Settings / AI Config / placeholder Overworld surface exist
- Local save/settings plumbing works
- Native shell test script becomes the repo-standard smoke command
```

- [ ] **Step 4: App Shell 通过后，冻结当前阶段的验收快照**

Run:

```bash
npm run test:apple-shell
npm run build:apple-shell
```

Expected:
- shell smoke script 通过
- `PokeLennyMobile` 可在目标 simulator 构建
- 若脚本中已纳入 `PokeLennyMac` 或 package tests，则它们也全绿

## Task 3: Plan and Execute the Overworld Vertical Slice

**Files:**
- Create: `docs/superpowers/plans/2026-04-06-apple-native-overworld-vertical-slice.md`
- Modify/Create: `ios/Packages/PokeLennyGameKit/**`
- Modify/Create: `ios/Packages/PokeLennyUI/**`
- Modify/Create: `ios/Packages/PokeLennyDomain/**`
- Modify/Create: `ios/Apps/PokeLennyMobile/**`
- Test: `swift test` in affected packages
- Test: `xcodebuild` simulator build and slice smoke flow

- [ ] **Step 1: 先写详细子计划，再开始编码**

Companion plan must cover:

```text
- map asset loading and scene bootstrap
- touch movement, camera, collision, encounter trigger
- overworld -> encounter transition -> return to map
- suspend/resume correctness for an active exploration session
```

- [ ] **Step 2: 以一张地图、一次可达遭遇作为完整切片**

Acceptance slice:

```text
Player can launch -> enter session -> walk one native map -> trigger one encounter -> exit back to map without state corruption.
```

- [ ] **Step 3: 所有 SpriteKit 事件都必须经由 domain/app store bridge**

Required boundary:

```text
SpriteKit runtime emits domain-safe events.
SwiftUI shell owns navigation/session orchestration.
No gameplay rule is hidden only inside the scene graph.
```

- [ ] **Step 4: 完成后保留可重复的地图切片 smoke 命令**

Expected verification:

```text
- package tests green
- simulator smoke flow documented and repeatable
- background/foreground transition does not corrupt active session
```

## Task 4: Plan and Execute the Battle Vertical Slice

**Files:**
- Create: `docs/superpowers/plans/2026-04-06-apple-native-battle-vertical-slice.md`
- Modify/Create: `ios/Packages/PokeLennyDomain/**`
- Modify/Create: `ios/Packages/PokeLennyUI/**`
- Modify/Create: `ios/Packages/PokeLennyContent/**`
- Modify/Create: `ios/Packages/PokeLennyPersistence/**`
- Test: parity tests + package tests + simulator battle smoke flow

- [ ] **Step 1: 先写详细子计划，再实现战斗**

Companion plan must cover:

```text
- question/choice flow
- HP / XP / perfect battle rules
- battle explanation panel with non-AI fallback
- victory / defeat resolution and persistence update
```

- [ ] **Step 2: 战斗逻辑必须以 contract/parity fixture 为准**

Required rule:

```text
Any intentional gameplay divergence must update fixtures and explain why the native version changed.
```

- [ ] **Step 3: 把 AI 讲解能力作为增强层嵌入，但不能成为战斗完成前提**

Expected UX:

```text
- No API config: deterministic local explanation path
- Valid API config: async AI explanation/review can enrich the battle
- Network/API failure: battle loop still completes without dead-end
```

- [ ] **Step 4: 形成可重复的战斗端到端验证**

Expected verification:

```text
- deterministic unit tests cover win/loss/perfect cases
- battle flow smoke test passes on simulator
- battle result updates save state and collection state correctly
```

## Task 5: Plan and Execute Content, Localization, and AI Scale-Out

**Files:**
- Create: `docs/superpowers/plans/2026-04-06-apple-native-content-ai-scale-out.md`
- Modify/Create: `ios/Packages/PokeLennyContent/**`
- Modify/Create: `ios/Packages/PokeLennyAI/**`
- Modify/Create: `ios/Packages/PokeLennyPersistence/**`
- Modify/Create: `ios/Packages/PokeLennyUI/**`
- Modify/Create: `shared/ios-contract/*`
- Modify/Create: `scripts/export-ios-contract.mjs`
- Modify/Create: `scripts/validate-ios-contract.mjs`
- Use: `lennys-newsletterpodcastdata-all/*`

- [ ] **Step 1: 先写详细子计划，再处理全量内容治理**

Companion plan must cover:

```text
- stage归属修正
- 命名/文案统一
- 不完整字段清理
- 中英文本地化收口
- external link graceful handling
```

- [ ] **Step 2: AI 三层能力一起规划，但按“本地 fallback 先成立”原则实现**

Required AI layers:

```text
A. 内容层：动态题目、修订、扩写、个性化推荐
B. 陪玩层：NPC 对话、导师/讲解、引导、世界观互动
C. 系统层：难度调节、进度建议、复盘、学习路径
```

- [ ] **Step 3: provider 支持必须统一抽象为用户可配的本地设置**

Required provider envelope:

```text
- OpenAI
- Gemini
- Claude
- custom base URL + API key + model
- credentials stored locally in Keychain only
```

- [ ] **Step 4: 完成后重新锁定 contract/content 基线**

Run:

```bash
npm run test:ios-contract
npm run build:ios-contract
npm run validate:ios-contract
```

Expected: 数据异常要么被修复，要么被显式分类并被原生 UI 正确处理。

## Task 6: Plan and Execute macOS Adaptation

**Files:**
- Create: `docs/superpowers/plans/2026-04-06-apple-native-macos-adaptation.md`
- Modify/Create: `ios/Apps/PokeLennyMac/**`
- Modify/Create: `ios/Packages/PokeLennyUI/**`
- Modify/Create: `ios/Packages/PokeLennyGameKit/**`
- Test: `xcodebuild` macOS build and interaction smoke flow

- [ ] **Step 1: 先写详细子计划，再开始 macOS 平台化补齐**

Companion plan must cover:

```text
- keyboard movement
- mouse hover/click affordances
- focus management
- resizable window behavior
- desktop-first menu/collection/settings ergonomics
```

- [ ] **Step 2: macOS 必须复用移动端共享核心，而不是 fork 玩法**

Required boundary:

```text
Shared: domain/content/persistence/AI/game rules
macOS-specific: input mapping, focus, menus, window presentation
```

- [ ] **Step 3: macOS 通过后保留独立 smoke 验证**

Expected verification:

```text
- native macOS target builds
- one exploration flow and one battle flow can be completed with keyboard/mouse
- save/resume behavior matches mobile semantics
```

## Task 7: Plan and Execute Hardening and Release Readiness

**Files:**
- Create: `docs/superpowers/plans/2026-04-06-apple-native-hardening-and-release.md`
- Modify/Create: `ios/**`
- Modify/Create: `docs/**`
- Test: unit/integration/simulator/device/reinstall/upgrade/recovery checks

- [ ] **Step 1: 先写详细子计划，再做 RC 收口**

Companion plan must cover:

```text
- save migration/versioning
- crash-safe autosave/recovery
- performance and memory budgets
- accessibility
- privacy / attribution / App Store metadata
- TestFlight and local offline install workflow
```

- [ ] **Step 2: 围绕 App Store / TestFlight 标准补齐质量门槛**

Required release gates:

```text
- cold launch works offline
- no save-loss on suspend/resume, relaunch, reinstall-upgrade scenarios
- AI settings and external links have clear privacy/permission copy
- required assets, legal copy, and submission metadata are complete
```

- [ ] **Step 3: 发布前做一次整机最终审查**

Expected verification:

```text
- all companion plans complete
- all defined smoke commands green
- final cross-platform review approved
- branch is ready for merge/TestFlight packaging
```

## Commands

Program baseline:

```bash
git status --short --branch
npm run test:ios-contract
npm run build:ios-contract
npm run validate:ios-contract
```

Current execution entrypoint:

```bash
bash ios/Scripts/test-native-shell.sh
npm run test:apple-shell
npm run build:apple-shell
```

## Self-Review

- Spec coverage: 本总计划已覆盖设计文档中的平台范围、离线优先、AI 三层能力、内容治理、iPhone/iPad 先发布、macOS 后补齐、App Store / TestFlight 标准、外链允许、无自建后端依赖等核心要求；当前可直接执行的编码入口固定为 `Native App Shell`。
- Placeholder scan: 未来阶段没有用 “TBD/TODO” 占位，而是显式要求先写 companion plan 再编码；每一阶段都给出了边界、验收目标和验证命令/预期。
- Type consistency: 本文只定义项目级阶段边界与文件职责，不引入与现有 Swift 实现冲突的具体类型名；具体 API 命名留给对应 companion plan 锁定。
