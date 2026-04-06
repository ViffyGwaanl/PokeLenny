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
  - 构建 `PokeLennyMobile`
  - 构建 `PokeLennyMac`

## 维护约定

- 修改 `ios/project.yml` 后，先执行 `npm run generate:apple-shell`
- 修改共享包或 app 壳后，提交前执行 `npm run test:apple-shell`
- 原生资源合同来自 `shared/ios-contract/`，更新内容后先执行 `npm run build:ios-contract`，再同步原生 bundle 副本
