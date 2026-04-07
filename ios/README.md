# Apple 原生工程壳

这个目录承载 PokeLenny 的 Apple 平台原生工程壳，当前面向 `iPhone / iPad` 的 release foundation，并同步保留 `macOS` target 的构建能力。目录包含：

- `PokeLennyMobile`：iPhone / iPad 原生 app target
- `PokeLennyMac`：macOS 原生 app target
- `Packages/*`：共享的 domain、content、persistence、AI、game runtime、UI Swift packages
- `Resources/ios-contract`：从 Web 版内容导出的原生合同数据

## 环境要求

- Xcode 26.3 或更高版本
- `xcodegen`
- 本机存在 `iPhone 17` 模拟器运行时

## 常用命令

- 首次拉取仓库或修改 `ios/project.yml` 后，先执行 `npm run generate:apple-shell`
- `npm run generate:apple-shell`
  - 重新生成 `ios/PokeLenny.xcodeproj`
- `npm run build:apple-shell`
  - 基于已生成的 `ios/PokeLenny.xcodeproj` 构建 `PokeLennyMobile`
- `npm run test:apple-shell`
  - 依次执行 Swift package 单元测试
  - 包含 `PokeLennyGameKit` 的地图运行时测试
  - 构建 `PokeLennyMobile`
  - 构建 `PokeLennyMac`

## 当前产品基础层

- 已交付统一的 `Home / Save Slots / Collection / Settings / AI Configuration / Overworld / Encounter / Battle / Result` 路由壳层
- `Home` 现在是正式主菜单：
  - 无活跃进度时显示 `New Game`
  - 有活跃进度时显示 `Continue Game`
  - 已有进度时再次开始新游戏会先弹确认
- `Save Slots` 支持：
  - `autosave`
  - `slot1 / slot2 / slot3`
  - 加载、覆盖保存、删除
  - 显示 stage / level / HP / captured / 更新时间摘要
- `Settings` 支持：
  - 中英语言切换
  - reduced motion 偏好
  - AI hints 开关
  - 进入 AI provider 配置页
- `Collection` 支持 stage 标签、题量、captured 状态，并按当前语言展示 guest 元数据
- `Encounter / Battle / Result` 已接入当前语言内容，并带 iPad / 宽屏布局分支

## 当前战斗与恢复行为

- 主流程为 `Encounter -> Start Battle -> Battle -> Result -> Back To Map`
- 每场战斗固定 3 题，题目来自 guest 合同内容
- battle 使用本地规则引擎结算 HP、XP、bonus、perfect 和 boss 逻辑
- 胜利后会 capture guest，并从当前原型地图移除
- `autosave` 会恢复 `overworld / encounter / battle / result` 四种状态
- `continueGame()` 会根据当前快照自动恢复正确 phase
- 遭遇卡支持 `Open Episode` 外链按钮；battle 结果页失败时支持 `Retry`

## 持久化位置

- `continueGame()`、地图移动状态更新、进入遭遇、离开遭遇、进入战斗、战斗答题、结算页，都会刷新 `autosave`
- 手动存档与 `autosave` 存在：
  - `Application Support/<bundle id>/Saves`
- 用户设置文件存在：
  - `Application Support/<bundle id>/Settings/user-settings.json`
- AI provider 配置文件存在：
  - `Application Support/<bundle id>/Settings/ai-provider-configurations.json`
- API key 不写入 JSON，而是写入 Apple Keychain

## 本地化与内容

- 当前 `Home / Save Slots / Collection / Settings / Encounter / Battle / Result` 都支持中英文案切换
- `GuestBattleCatalog` 与 `StageEncounterCatalog` 会按当前语言读取内容
- `LocalizedGuestCatalog` 支持逐 guest English fallback，所以部分中文内容缺失时不会让图鉴或战斗掉项

## 资源与合同

- 原生合同资源源码位于 `Resources/ios-contract/content`
- app 构建产物里的 JSON 资源会平铺到 bundle resources 根目录；当前 loader 同时兼容仓库内层级布局和运行时平铺布局

## 维护约定

- 修改 `ios/project.yml` 后，先执行 `npm run generate:apple-shell`
- 修改共享包或 app 壳后，提交前执行 `npm run test:apple-shell`
- 原生资源合同来自 `shared/ios-contract/`，更新内容后先执行 `npm run build:ios-contract`，再同步原生 bundle 副本
