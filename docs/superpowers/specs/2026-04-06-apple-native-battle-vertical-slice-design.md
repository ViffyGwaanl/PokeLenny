# Apple Native Battle Vertical Slice Design

**Status:** Approved-by-roadmap assumptions

**Goal:** 在已完成的原生 overworld slice 基础上，交付第一段可玩的原生 battle slice：从遭遇卡进入题目战斗，完成答题、结算、捕获、返回地图，并把进度与中断恢复写入 `autosave`。

## Scope

本 battle slice 明确包含：

- `Encounter -> Battle -> Result -> Overworld` 的完整原生流程
- 每场战斗固定 3 题，题目来自合同里的 guest question pool
- 胜负、HP、XP、bonus、perfect battle、boss 规则与现有 Web 版 `battle-cases.json` 对齐
- 胜利后把 guest 标记为已捕获，并在当前地图原型里移除该 NPC
- 战斗进行中和结算后都写入 `autosave`，`Continue Game` 能恢复到正确流程
- iPhone/iPad/macOS 共用 battle domain/runtime；macOS 先跟随同一交互模型

本 slice 明确不包含：

- Web 版的像素漩涡转场、音效总线、战斗背景特效、复杂键盘导航动画
- 完整 collection 展示重做
- 多 stage、多地图扩展
- AI 介入战斗讲解或动态出题

## Recommended Approach

推荐继续沿用“`Content + Domain + GameKit runtime + UI/AppStore`”的原生分层：

1. `PokeLennyContent` 负责把 guest battle questions 和 battle fixture 规则读进来。
2. `PokeLennyDomain` 承载可持久化的 `BattleState / BattleOutcome / BattleQuestionSnapshot` 等 session 模型。
3. `PokeLennyGameKit` 提供纯 Swift battle rules engine，直接用 fixture 锁定行为，不把规则散落到 SwiftUI 里。
4. `PokeLennyUI` 负责 encounter、battle、result 三段原生界面和 `AppStore` 路由 / autosave / restore。

这条路径和已完成的 overworld slice 一致，能复用现有工程结构，也便于后续把 battle 规则扩到更多 guest 与 AI 辅助讲解。

## Why This Approach

还有两条备选路径，但都不如推荐方案稳妥：

- 方案 B：把 battle 规则直接写进 SwiftUI `View` 和 `AppStore`
  - 优点：落地快
  - 缺点：规则不可单测，battle 逻辑和 UI 强耦合，后面做 AI 调节 / macOS 适配会很脆
- 方案 C：用 SpriteKit 重做整场 battle scene
  - 优点：视觉可控
  - 缺点：当前 battle 核心是题目答题与结算，不是实时动作；先上 SpriteKit 只会增加复杂度，不提升第一段 battle slice 的可验证价值

所以 battle 第一版继续用“纯 Swift runtime + SwiftUI 呈现”最合理。

## Product Definition

battle slice 的用户流程定义如下：

1. 玩家在 overworld 靠近 `Elena Verna`
2. 进入 `EncounterView`
3. 点击 `Start Battle`
4. 进入 `BattleView`
5. 依次回答 3 道四选一题
6. 进入 `BattleResultView`
7. 若失败，可 `Retry`
8. 若胜利或选择离开结果页，返回 overworld
9. 若胜利，Elena 从地图原型中移除，`capturedGuestIDs` 更新

恢复定义如下：

- 若 `autosave` 中存在未完成 battle，`Continue Game` 直接恢复到 battle
- 若 `autosave` 中存在未确认的 result，`Continue Game` 恢复到 result
- 若只有探索状态，则恢复到 overworld

## Rules Definition

battle rules 以 `shared/ios-contract/fixtures/battle-cases.json` 为真值，当前 battle slice 必须保留：

- 默认每场 3 题
- 题目从该 guest 的 question pool 随机抽取；若 pool 不足 3 题则允许重复补齐
- `bonusQuestionChance = 0.05`
- `minimumAccuracy = 0.6`
- 普通战每题基础 XP：`min(10 + 5 * (playerLevel - 1), 50)`
- boss 战每题基础 XP 固定 `30`
- bonus 题答对：额外 `2x xpPerCorrect`，并给玩家 `+10 HP`，但不超过 `maxHP`
- 普通战答错：`-10 HP`
- boss 战答错：`-20 HP`
- perfect battle：胜利且 `wrongAnswers == 0`
- perfect battle 奖励：额外 `3 * xpPerCorrect`，并给玩家 `+20 HP`，但不超过 `maxHP`
- 胜利时写入 capture；失败不 capture

当前 Web 实现与 fixture 没发现关键规则冲突，差异主要在展示效果层，不在数值规则层。

## Data Model

`PokeLennyContent` 需要扩展 guest payload，至少暴露：

- `title`
- `avatarPath`
- `episodeURL`
- `questions`

其中每道题至少包含：

- `id`
- `prompt`
- `choices`
- `answer`
- `explanation`
- `difficulty`

`PokeLennyDomain` 需要新增或扩展：

- `BattleQuestionSnapshot`
- `BattleGuestSnapshot`
- `BattleQuestionResult`
- `BattleRewardSummary`
- `BattleResolution`
- `BattleState`

`SessionSnapshot` 需要可持久化 battle，建议新增 `battle: BattleState?`。  
`CollectionState` 继续使用 `capturedGuestIDs` 作为 capture 真值，不重复维护第二份 capture 状态。

## Runtime Boundaries

`PokeLennyGameKit` 的 battle runtime 只负责规则和状态迁移，不负责界面：

- 用输入 `BattleState + answer selection`
- 输出 `updated BattleState`
- 提供确定性结果，能用 fixture case 单测

`PokeLennyUI` 负责：

- 根据 `BattleState.phase` 呈现 question / feedback / result
- 调用 `AppStore` action 更新 session
- 在正确时显示 explanation 和 XP / HP 变化摘要
- 在 result 页提供 `Retry` / `Continue`

`AppStore` 负责：

- `.encounter / .battle / .battleResult / .overworld` 路由
- 组装 guest content 与 runtime 所需 battle seed
- 把 battle 更新写回 `SessionSnapshot`
- 每步自动 `autosave`

## Overworld Integration

battle slice 不能只做一个独立屏幕，必须回写 overworld：

- 进入 battle 时保留当前 `OverworldState`
- 胜利时把 guest ID 加入 `collection.capturedGuestIDs`
- 地图原型层根据 `capturedGuestIDs` 过滤已捕获 NPC
- 返回 overworld 时，如果当前 prototype map 已无该 NPC，则不会立即再次触发 encounter

## UI Direction

battle 视觉方向先用更现代的 Apple 平台原生表达，而不是照搬 Web 版像素风：

- `EncounterView`：卡片式 guest 介绍，含 `Start Battle` 与可选 `Open Episode`
- `BattleView`：上半区显示 player/opponent 状态，下半区显示题目、四个答案按钮、解释区
- `BattleResultView`：胜负标题、统计、XP/HP 变化、capture 结果、`Retry` / `Continue`

第一版要追求完整、清晰、稳定，不追求 Web 版那套特效一比一复刻。

## Testing Strategy

battle slice 的测试分四层：

1. `PokeLennyContent`
   - 锁定 guest question 解码
   - 锁定 battle fixture 解码
2. `PokeLennyDomain`
   - 锁定 `SessionSnapshot` 的 battle 持久化结构
3. `PokeLennyGameKit`
   - 用 fixture case 锁定规则引擎
   - 锁定 deck 组装、胜负、奖励和 retry 行为
4. `PokeLennyUI`
   - 锁定 `Encounter -> Battle -> Result -> Overworld`
   - 锁定 autosave / restore 到 battle 或 result
   - 锁定 capture 后 NPC 不再回到地图

## Risks And Guardrails

- 风险：把规则写散到 UI，后续难维护
  - 约束：所有数值逻辑进入 `PokeLennyGameKit`
- 风险：battle 只更新 UI，不回写 session
  - 约束：所有 battle action 都经过 `AppStore` 并触发 autosave
- 风险：capture 后地图仍显示 NPC
  - 约束：prototype map 必须以 `capturedGuestIDs` 过滤 NPC
- 风险：运行时 bundle 资源路径再度出错
  - 约束：继续沿用当前已验证的 `NativeContractLoader` 双布局兼容策略

## Exit Criteria

当以下条件全部满足时，battle vertical slice 视为完成：

- 可以从 encounter 进入原生 battle
- 可以完成 3 题战斗并进入结果页
- 胜负、HP、XP、bonus、perfect、boss 规则与 fixture 一致
- 胜利后 guest 被 capture，返回地图后 NPC 消失
- `autosave` 可恢复 overworld / battle / result 三种状态
- `npm run test:apple-shell` 通过
- `PokeLennyMobile` 独立 simulator build 通过
