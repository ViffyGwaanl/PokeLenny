# Apple 原生 `SwiftUI + SpriteKit` 重构设计

**日期：** 2026-04-06  
**项目：** PokeLenny / LennyRPG  
**状态：** 全量 Apple 平台原生重构的已确认设计基线。后续规划以本设计为准，不再沿用更早的“仅 iOS”版本表述。  
**范围：** 面向 `iPhone`、`iPad`、`macOS` 构建一个可达发布质量的原生 Apple 平台游戏产品，技术路线为 `SwiftUI + SpriteKit`，在保留核心玩法循环的前提下，全面升级产品外壳、内容治理、AI 能力、平台适配和发布标准。

---

## 概述

当前 `Vue + Phaser` 项目不做“源码级移植”，而是重建为一个原生 Apple 平台产品。最终形态不是网页游戏套壳，而是新的产品架构，包含：

- 使用 `SwiftUI` 实现原生应用壳和导航
- 使用 `SpriteKit` 实现地图渲染和实时运行时逻辑
- 一套共享的纯 Swift 游戏规则与内容核心
- `iPhone`、`iPad`、`macOS` 三端原生目标工程，并针对各平台做独立交互打磨
- 以离线优先为原则，但不要求永久禁止联网
- AI 从第一版开始纳入产品设计，可进入核心体验，但必须始终存在非 AI 降级路径

目标不是 MVP，而是一个完整的 Apple 平台原生游戏产品，满足 `App Store / TestFlight` 标准，同时在开发阶段保留本地离线安装和测试能力，并且不依赖自建后端才能运行核心玩法。

---

## 最终产品决策

### 平台范围

- `iPhone` 与 `iPad` 是第一优先级发布质量目标。
- `macOS` 也是正式支持平台，采用原生 `SwiftUI + SpriteKit` target，不使用 `Mac Catalyst`。
- `macOS` 与移动端共享同一套内容、规则和核心模块，但单独补齐键盘、鼠标、焦点、窗口管理和桌面交互体验。

### 交付顺序

- 交付顺序固定为：
  1. `iPhone / iPad` 先达到 release quality
  2. 在移动端基础稳定后，并行补齐 `macOS`

### 视觉方向

- 已选方向：完整的 Apple 平台原生游戏产品
- 允许明显脱离当前 Web 项目的旧视觉包装
- 新版视觉系统的目标是原生、精致、平台感强，而不是“像素风 UI 简单翻新”
- 地图与战斗可保留世界观与内容本体，但主菜单、图鉴、设置、存档、过场、HUD、AI 面板等都应统一到新的原生设计语言中

### 联网与后端策略

- 产品不得依赖自建后端才能运行主流程
- 核心游戏循环必须离线可玩
- 联网能力允许存在，但必须可安全失败
- `外部链接` 可以保留
- `排行榜` 等需要额外后端支撑的功能不进入基础发布范围

### AI 策略

- AI 从一开始就纳入正式范围
- AI 不仅限于边缘功能，可以参与：
  - 遭遇讲解
  - 战斗解释
  - 内容生成或扩写
  - 个性化进度与推荐
- AI 接入第三方大模型 API，不自建 AI 服务端
- 首批支持的 provider 家族：
  - `OpenAI`
  - `Gemini`
  - `Claude`
- 用户自行提供 `API Key`、`Base URL` 和相关 provider 配置
- AI 必须始终可安全降级。即使完全没有 AI 配置，产品也必须是一款完整可玩的游戏

---

## 产品范围

## 必须交付

- 原生启动与加载流程
- 主菜单与会话入口
- 地图探索
- 遭遇确认与过渡流程
- 保持规则对齐的战斗循环
- 存档、自动存档、恢复与迁移
- 图鉴 / 收集系统
- 设置页
- 英文与简体中文本地化
- 有内容来源时的外链能力
- AI provider 配置
- 带确定性 fallback 的 AI 内容层、陪玩层、系统层能力

## 明确不在基础发布范围内

- 自建服务端依赖
- 远程排行榜基础设施
- 强制登录
- 云端权威进度
- 在原生产品内继续运行 Web 游戏运行时

---

## 当前输入来源

本次重构依赖四类输入：

1. 当前仓库中的 Web 版玩法实现
2. 已导出的结构化 contract：`shared/ios-contract/*`
3. 重构过程中产生的人工修订内容
4. 源语料库：`lennys-newsletterpodcastdata-all/`

### 当前仓库已确认事实

- 当前 playable guest 记录共 `280` 条
- 当前 progression 共 `28` 个 stage
- 仍有 `5` 条 playable guest 未进入 `STAGE_CONFIG`
- 仍有 `12` 条 playable 英文记录缺少外部 episode URL
- 仍有 `14` 条本地化题目记录存在未知或空 difficulty
- 当前仍有 `3` 条英文题目记录的 `answer` 不在 `choices` 中

这些缺陷在原生版中不能继续以“隐式脏数据”方式存在，必须进入明确的内容治理流程。

---

## 架构设计

### 单仓库结构

原生工程继续放在当前仓库中，在仓库根目录下新增 `ios/`，使用一个 Apple 原生 workspace 与多个共享 Swift package。

推荐结构如下：

```text
PokeLenny/
  shared/ios-contract/...
  lennys-newsletterpodcastdata-all/...
  ios/
    PokeLenny.xcworkspace
    Apps/
      PokeLennyMobile/
      PokeLennyMac/
    Packages/
      PokeLennyDomain/
      PokeLennyContent/
      PokeLennyPersistence/
      PokeLennyGameKit/
      PokeLennyUI/
      PokeLennyAI/
```

### App Targets

#### `PokeLennyMobile`

- 面向 `iPhone` 与 `iPad`
- 触控优先
- 对 compact / regular 尺寸做平台级自适应布局

#### `PokeLennyMac`

- 原生 `macOS` target
- 键盘与鼠标优先
- 窗口尺寸、焦点与桌面交互一等支持
- 明确不走 `Mac Catalyst`

### 共享 Packages

#### `PokeLennyDomain`

负责：

- 战斗规则
- progression 规则
- 玩家与会话状态
- 解锁逻辑
- 图鉴规则
- 非 UI 的 AI fallback 决策

要求：

- 纯 Swift
- 不依赖 `SwiftUI`
- 不依赖 `SpriteKit`
- 可确定性测试
- 核心模型全部 `Codable`

#### `PokeLennyContent`

负责：

- 解码 `shared/ios-contract/*`
- 应用 curated patch layer
- 资源索引与本地化内容装配
- App 启动时的内容有效性检查

#### `PokeLennyPersistence`

负责：

- 存档槽
- 自动存档
- 存档迁移
- 损坏检测与恢复
- 设置项持久化
- AI 缓存持久化

#### `PokeLennyGameKit`

负责：

- `SpriteKit` 运行时
- 地图载入
- 相机与移动
- 碰撞规则
- NPC 放置
- 遭遇触发
- 运行时事件与 domain state 之间的桥接

#### `PokeLennyUI`

负责：

- 设计系统 token
- 可复用 `SwiftUI` 组件
- 图鉴、设置等产品壳视图
- 适合共享的跨平台视图层

#### `PokeLennyAI`

负责：

- provider adapter 抽象
- `OpenAI / Gemini / Claude` 的请求格式适配
- request policy 执行
- timeout 与 fallback 处理
- AI 响应安全校验
- 向产品壳暴露可控的 AI 状态接口

---

## 产品体验设计

### 信息架构

产品壳推荐组织成四个一级区域：

- `Home`
- `Game Session`
- `Collection`
- `Settings`

`AI 配置` 与 `AI 状态` 不应藏在开发者入口中，而应成为正式产品的一部分。

### 主流程

1. `Launch`
   - 加载内容
   - 校验设置与存档
   - 初始化 AI 可用性状态
2. `Home`
   - 继续游戏
   - 新游戏 / 存档槽选择
   - 图鉴
   - 设置
   - AI 配置
3. `Map`
   - 在 `SpriteKit` 中进行地图探索
4. `Encounter`
   - 展示遭遇对象的战前上下文
   - 可选 AI 引导或讲解
5. `Battle`
   - 问题循环
   - 答题反馈
   - 可选 AI 解释、扩展或动态调节
6. `Result`
   - XP / HP / 解锁 / 图鉴更新
   - 可选 AI 复盘与建议
7. 回到 `Map`、`Collection` 或进入下一段会话流

### 辅助流程

- `Collection`
- `Settings`
- `AI Setup`
- `Save Management`
- `Recovery / Corruption Handling`

---

## 状态模型

状态必须显式分层：

### `AppState`

- 平台上下文
- scene / window 状态
- 导航状态
- 当前语言
- 全局设置

### `ContentState`

- 已加载的 contract bundle
- 已应用的 patch 内容
- 资源索引
- 本地化可用性

### `SessionState`

- 当前存档槽
- 玩家数值
- stage progression
- 图鉴状态
- 当前遭遇上下文
- 当前战斗上下文

### `RuntimeState`

- `SpriteKit` 场景临时态
- 相机位置
- 地图段落
- NPC 运行时放置状态
- 仅运行时存在的碰撞与短期标记

### `AIState`

- provider 可用性
- 当前激活 provider profile
- request policy 状态
- 降级状态
- AI 缓存元数据
- 当前 AI 请求状态

核心原则：

- `SpriteKit` 不是游戏规则真相来源
- `SwiftUI` 不允许重定义游戏规则
- Domain state 才是权威数据源

---

## 内容治理

### 第 1 层：Source Corpus

`lennys-newsletterpodcastdata-all/` 是制作期的上游内容语料，用于：

- 事实校对
- 标题和命名统一
- stage 归属审查
- 错题修正
- 外链补全
- AI grounding 与引用提取

原生 App 运行时不直接消费整套语料。

### 第 2 层：Base Contract

`shared/ios-contract/*` 是当前仓库导出的稳定结构化运行时基线。

### 第 3 层：Curated Patch Layer

这层承接正式产品级修正：

- 错题修正
- 命名统一
- stage 归属补齐
- 缺字段补全
- 中英文文案润色

这层是“最终发版内容”的正式来源，优先级高于 base contract。

### 第 4 层：AI Runtime Layer

这层承接运行时或用户维度的 AI 输出：

- 动态解释
- NPC 扩展对话
- 推荐
- 可选生成内容

不得静默覆写正式发版内容。

### 内容治理规则

- 所有正式内容修订必须可追踪
- AI 运行时内容必须与正式 shipped content 分层
- 尚未修复的源数据问题必须进入明确清单
- 必须始终保留完整非 AI 内容路径

---

## AI 集成设计

### AI 能力层

#### AI 内容层

- 动态题目
- 内容修订
- 内容扩写与解释
- 个性化推荐

Fallback：

- 固定本地题库
- 人工修订解释
- 本地推荐规则

#### AI 陪玩层

- NPC 对话
- 导师式讲解
- 引导与世界观互动

Fallback：

- 预写对话
- 规则驱动提示
- 确定性帮助文案

#### AI 系统层

- 智能难度调节
- 个性化 progression
- 战后复盘与学习路径建议

Fallback：

- 规则驱动难度曲线
- 确定性复盘模板
- 本地 progression 策略

### Provider 抽象

需要定义统一 provider abstraction，统一处理：

- 凭证
- Base URL
- Model 标识
- 请求 / 响应结构
- token 与 timeout 限制
- provider 能力标记

首批支持的 provider 家族：

- `OpenAI`
- `Gemini`
- `Claude`

### AI 配置规则

- 仅允许用户自己提供 key
- 不做云同步
- 不默认导出 key
- 不默认上传完整存档或完整语料
- `API Key` 只存本地 `Keychain`

### AI 运行状态

- `Configured`
- `Unavailable`
- `Degraded`
- `UnsafeResponseRejected`

### AI 请求类型

#### `blocking-optional`

- 允许轻微阻塞某个展示节点
- 超时或失败后自动 fallback
- 不允许把玩家卡死在不可恢复状态

#### `non-blocking`

- 异步执行
- 不阻断主流程

### AI 安全规则

- 响应结构错误必须本地拒绝
- 参与玩法逻辑的 AI 输出必须通过 schema 验证
- AI 可以增强或生成内容，但不能绕过本地校验直接改写存档真相
- 即使全部 provider 调用失败，产品也必须完整可玩

---

## 数据模型

最低限度的核心模型包括：

- `ContentBundle`
- `GuestRecord`
- `QuestionRecord`
- `BattleRuleSet`
- `SessionSave`
- `UserSettings`
- `AIProviderProfile`
- `AIRequestPolicy`
- `AICacheEntry`
- `CurationPatch`

关键约束：

- 核心模型全部 `Codable`
- `SessionSave` 只存引用和状态，不重复存整份内容
- AI 凭证绝不进入 save file
- AI cache 与正式内容严格分层

---

## 持久化设计

采用分层持久化，而不是把所有数据塞进同一种数据库。

### Bundled App Resources

- base contract
- curated patch layer
- 静态资源

### `Application Support`

- 正式存档
- 自动存档
- 迁移元数据
- AI 本地缓存
- 恢复快照

### `UserDefaults`

- 轻量级偏好设置

### `Keychain`

- provider 凭证
- 敏感 AI 配置

### `Caches`

- 可丢弃的 AI 临时结果

### 存档系统要求

- 自动存档
- 至少 `3` 个手动存档槽
- 版本化存档格式
- 迁移支持
- 损坏检测
- 最近一次稳定存档回退能力

---

## 视觉系统

### 视觉哲学

产品应当像一款高质量 Apple 平台原生游戏，而不是“网页游戏换皮成原生 App”。

### Product Shell 与 Gameplay 的关系

#### Product Shell

以下区域优先采用现代 Apple 原生视觉语言：

- Home
- Collection
- Settings
- Save Management
- AI 配置
- Modal 流程
- Result 页面

#### Gameplay Presentation

地图与战斗保留游戏内容本体，但 HUD、overlays、transitions、state panels 必须进入新的设计系统，不沿用旧项目强像素边框 UI。

### 视觉要求

- 高质量字体层级
- 流畅的状态转场和层级展开
- 可访问性友好的对比度和清晰度
- 明显的平台布局与 chrome 差异
- 不依赖旧项目的像素边框 UI 语言

---

## 平台差异化体验

### `iPhone`

- 触控优先
- 聚焦单主任务
- 视觉与信息密度克制
- 第一优先级打磨对象

### `iPad`

- 不是 `iPhone` 拉伸版
- 可展示更宽的信息布局
- 图鉴、设置、AI 配置、存档可采用更原生的双栏或浮层结构

### `macOS`

- 不是移动端移植壳
- 键盘、鼠标、hover、focus、窗口尺寸变化一等支持
- 菜单、设置、图鉴、AI 配置需要更接近桌面产品体验

共享原则：

- 功能一致
- 表达不同
- 规则完全一致
- 输入、布局、导航和信息密度按平台分别优化

---

## 测试策略

本次重构必须以“产品级测试”思维推进，而不是最后补测试。

### 1. Contract Verification

- 持续维护当前 JS 导出与校验链路
- 内容与规则基线保持明确且可回归

### 2. Swift Unit Tests

- domain 规则
- 存档与迁移
- AI adapter
- fallback policy
- 内容装配

### 3. View / Snapshot Tests

- Home
- Collection
- Settings
- AI 配置
- 关键状态页

### 4. SpriteKit Integration Tests

- 地图载入
- 移动与碰撞
- NPC 放置
- 遭遇触发与回到地图

### 5. End-to-End UI Tests

- 启动到进入游戏
- 战斗完成
- 图鉴更新
- 存档与恢复

### 6. Release Checklists

- 离线游玩
- 无 AI key
- 错误 AI key
- provider timeout
- 语言切换
- 存档损坏恢复
- 后台切前台恢复
- iPad 布局
- macOS 键鼠与窗口体验

---

## 发布门槛

### Mobile Release Gate

在声称 `iPhone / iPad` 达到 release quality 前，必须满足：

- 核心流程完整离线可玩
- 无 AI 配置也能完整游玩
- 内容修订有治理与追踪
- 存档、迁移、恢复稳定
- 关键 UI 与主流程测试通过
- 不存在会阻断审核的隐私或崩溃问题

### macOS Release Gate

在声称 `macOS` 达到 release quality 前，必须满足：

- 桌面输入和窗口体验达到一等支持
- 不引入共享核心回退
- 整体体验不能呈现“移动端拉伸版”质感

### AI Release Gate

- 三家 provider family 适配通过
- 凭证本地安全存储
- 超时、限流、错误都能平滑降级
- 不安全响应必须本地拒绝
- 即使整体关闭 AI，产品仍成立

### App Store / TestFlight Gate

- 隐私说明准确
- 外链行为明确
- 核心游玩不依赖自建后端
- 即使关闭 AI，产品仍然是完整游戏

---

## 子项目拆分

这项工程过大，必须按子项目顺序推进，不能一口气实现。

### Subproject 1: Domain + Contract Foundation

- 已在当前仓库启动
- 持续维护 export、validation 与 rule fixtures 的权威性

### Subproject 2: Native App Shell

- 建立 workspace、app targets、shared packages
- 搭建导航、设置、存档选择、图鉴壳层与 AI 配置壳层

### Subproject 3: Content Governance + Curated Patch Pipeline

- 打通 source corpus、base contract、curated patches 与原生打包链路
- 在受控流程下修复已知内容问题

### Subproject 4: Overworld Vertical Slice

- 实现一张可玩的 `SpriteKit` 地图
- 跑通遭遇与存档恢复路径

### Subproject 5: Battle Vertical Slice + AI Fallback Loop

- 战斗规则对齐
- AI 解释与 fallback 机制打通
- 结果页与进度更新联动

### Subproject 6: Mobile Scale-Out to Release Quality

- 完整内容铺开
- 视觉与可访问性打磨
- 移动端最终测试和发布准备

### Subproject 7: macOS Native Completion

- 补齐桌面输入和窗口体验
- 完成 macOS 原生质量打磨

### Subproject 8: AI Expansion and Hardening

- 扩展 provider 能力
- AI 缓存与安全校验加强
- 在基础产品稳定后再继续扩展高级 AI 能力

---

## 主要风险与对应缓解

### 1. Scope Explosion

**风险：** Apple 多平台 + AI + 内容修订导致范围膨胀。  
**缓解：** 严格按子项目与 release gate 推进。

### 2. Rules Drift

**风险：** 原生实现不小心改变 battle / progression 规则。  
**缓解：** 持续把 contract fixtures 作为权威对照。

### 3. Content Ambiguity

**风险：** 当前源内容问题继续泄漏到原生版。  
**缓解：** 使用 curated patch 与治理流程，而不是静默修补。

### 4. AI Reliability

**风险：** AI 失败拖垮主流程或污染核心状态。  
**缓解：** provider 隔离、schema 验证、强制 fallback。

### 5. Platform Dilution

**风险：** `iPad` 成为大号 `iPhone`，`macOS` 成为放大版移动端。  
**缓解：** 独立 target、共享核心、分平台交互 ownership。

### 6. Release Compliance

**风险：** 隐私、凭证处理或联网行为导致审核风险。  
**缓解：** 本地 key 存储、明确 disclosures、AI 可关闭、无自建后端依赖。

---

## 推荐下一步

先为 `Subproject 2: Native App Shell` 编写第一份完整实施计划，然后在隔离 worktree 中使用 subagent-driven development 执行。该计划应优先建立 Apple workspace、共享 Swift package 边界、content loading shell、save/config 基础设施，以及后续地图与战斗真正落地前必须存在的原生产品壳。
