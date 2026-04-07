# Apple 原生工程壳

这个目录承载 PokeLenny 的 Apple 平台原生工程壳，当前包含：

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

## 当前切片

- 当前已交付 `Home -> Overworld -> Encounter -> Overworld` 的原生纵切
- `Home` 在没有存档时显示 `New Game`，有 `autosave` 时显示 `Continue Game`
- 进入地图后使用屏幕上的 `Up / Down / Left / Right` 按钮移动
- 玩家靠近 `Elena Verna` 时会触发 stage 1 遭遇卡片
- 在遭遇卡片点击 `Back To Map` 会回到地图

## 当前 battle slice

- `Encounter -> Start Battle -> Battle -> Result -> Back To Map`
- 每场战斗固定 3 题，题目来自 guest 合同内容
- battle 使用本地规则引擎结算 HP、XP、bonus、perfect 和 boss 逻辑
- 胜利后会 capture guest，并从当前原型地图移除
- `autosave` 会恢复 `overworld / encounter / battle / result` 四种状态
- 遭遇卡支持 `Open Episode` 外链按钮；battle 结果页失败时支持 `Retry`

## 存档与资源

- 当前切片使用 `autosave` 恢复探索状态
- `continueGame()`、地图移动状态更新、进入遭遇、离开遭遇、进入战斗、战斗答题、结算页，都会刷新 `autosave`
- 运行时存档目录位于 `Application Support/<bundle id>/Saves`
- 原生合同资源源码位于 `Resources/ios-contract/content`
- app 构建产物里的 JSON 资源会平铺到 bundle resources 根目录；当前 loader 同时兼容仓库内层级布局和运行时平铺布局

## 维护约定

- 修改 `ios/project.yml` 后，先执行 `npm run generate:apple-shell`
- 修改共享包或 app 壳后，提交前执行 `npm run test:apple-shell`
- 原生资源合同来自 `shared/ios-contract/`，更新内容后先执行 `npm run build:ios-contract`，再同步原生 bundle 副本
