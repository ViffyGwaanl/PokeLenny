# Apple Native Overworld Vertical Slice Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 交付第一段可玩的 Apple 原生地图探索切片：从 `Home` 进入一张 `SpriteKit` 地图，完成四方向移动、触发一个 `stage 1` 遭遇卡片、返回地图，并通过 `autosave` 恢复探索状态。

**Architecture:** 扩展 `PokeLennyContent` 读取 `worlds.json` 并提供 `stage -> guest` 查询；`PokeLennyDomain` 新增 `OverworldState` 持有地图、坐标、朝向与活动遭遇；`PokeLennyGameKit` 用“纯 Swift runtime + SpriteKit scene + SwiftUI 外壳”实现本地占位地图切片；`PokeLennyUI` 的 `AppStore` 负责 `home / overworld / encounter` 路由与 `autosave / restore`。第一张地图不直接从 contract 读取 tilemap，因为当前 contract 只有世界元数据、没有地图几何和对象层。

**Tech Stack:** Xcode 26.3, Swift 6.2, SwiftUI, SpriteKit, Observation, Swift Testing, Swift Package Manager, local JSON contract, local file persistence.

---

## File Map

| Action | Path | Purpose |
|--------|------|---------|
| Modify | `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/ContractBundle.swift` | 把 `worlds.json` 暴露给原生内容层 |
| Modify | `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/NativeContractLoader.swift` | 原生加载器同时读取 guests / stages / worlds |
| Create | `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/StageEncounterCatalog.swift` | 为 UI / GameKit 提供 `stage -> guest` 查询 |
| Modify | `ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/NativeContractLoaderTests.swift` | 锁定 worlds 解码 |
| Create | `ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/StageEncounterCatalogTests.swift` | 锁定 stage 1 guest 查询 |
| Create | `ios/Packages/PokeLennyDomain/Sources/PokeLennyDomain/OverworldState.swift` | 纯 Swift 地图状态、坐标、朝向、遭遇模型 |
| Modify | `ios/Packages/PokeLennyDomain/Sources/PokeLennyDomain/SessionSnapshot.swift` | `SessionSnapshot` 持有 `overworld` 聚合 |
| Create | `ios/Packages/PokeLennyDomain/Tests/PokeLennyDomainTests/OverworldStateTests.swift` | 锁定 `newGame` 的探索初始状态 |
| Modify | `ios/Packages/PokeLennyGameKit/Package.swift` | 增加 `PokeLennyDomain` 依赖与测试 target |
| Create | `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/OverworldMapDefinition.swift` | 本地占位地图几何、阻挡格、遭遇 NPC 布局 |
| Create | `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/OverworldRuntime.swift` | 可测试的移动/碰撞/遭遇半径核心 |
| Create | `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/OverworldMapScene.swift` | `SpriteKit` 场景渲染与 runtime 桥接 |
| Create | `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/OverworldView.swift` | `SpriteView` 外壳与触控方向键 |
| Delete | `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/OverworldPlaceholderView.swift` | 移除占位地图视图 |
| Create | `ios/Packages/PokeLennyGameKit/Tests/PokeLennyGameKitTests/OverworldRuntimeTests.swift` | 锁定移动、碰撞、遭遇逻辑 |
| Modify | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AppStore.swift` | 持有活动会话、遭遇状态、autosave、restore |
| Create | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AppStoreBootstrap.swift` | 从 bundle + save root 创建真实 `AppStore` |
| Modify | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Home/HomeView.swift` | `New Game / Continue Game` 文案与动作 |
| Modify | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/RootShellView.swift` | `home / overworld / encounter` 路由 |
| Create | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Encounter/EncounterView.swift` | 原生遭遇卡片与“返回地图”动作 |
| Modify | `ios/Packages/PokeLennyUI/Tests/PokeLennyUITests/AppStoreTests.swift` | 锁定 autosave / restore / encounter 路由 |
| Modify | `ios/Apps/PokeLennyMobile/Sources/PokeLennyMobileApp.swift` | 启动时加载真实 contract + autosave |
| Modify | `ios/Apps/PokeLennyMac/Sources/PokeLennyMacApp.swift` | macOS 启动使用同一 bootstrap |
| Modify | `ios/Scripts/test-native-shell.sh` | 把 `PokeLennyGameKit` 测试纳入标准 smoke |
| Modify | `ios/README.md` | 记录 overworld slice 的控制与 autosave 行为 |

---

## Task 1: Extend Contract Loading and Domain Session State

**Files:**
- Modify: `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/ContractBundle.swift`
- Modify: `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/NativeContractLoader.swift`
- Create: `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/StageEncounterCatalog.swift`
- Modify: `ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/NativeContractLoaderTests.swift`
- Create: `ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/StageEncounterCatalogTests.swift`
- Create: `ios/Packages/PokeLennyDomain/Sources/PokeLennyDomain/OverworldState.swift`
- Modify: `ios/Packages/PokeLennyDomain/Sources/PokeLennyDomain/SessionSnapshot.swift`
- Create: `ios/Packages/PokeLennyDomain/Tests/PokeLennyDomainTests/OverworldStateTests.swift`
- Test: `cd ios/Packages/PokeLennyContent && swift test`
- Test: `cd ios/Packages/PokeLennyDomain && swift test`

- [ ] **Step 1: 先写会失败的 content / domain 测试**

Create `ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/NativeContractLoaderTests.swift`:

```swift
import Foundation
import Testing
@testable import PokeLennyContent

@Test func contractLoaderDecodesExportedGuestStageAndWorldCounts() throws {
    let loader = NativeContractLoader(
        bundleRootURL: URL(fileURLWithPath: "../../Resources/ios-contract", isDirectory: true)
    )

    let bundle = try loader.load()

    #expect(bundle.guestsEn.count == 280)
    #expect(bundle.guestsZh.count == 280)
    #expect(bundle.stages.count == 28)
    #expect(bundle.worlds.count == 2)
    #expect(bundle.worlds.first?.key == "large-map")
}
```

Create `ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/StageEncounterCatalogTests.swift`:

```swift
import Foundation
import Testing
@testable import PokeLennyContent

@Test func stageEncounterCatalogResolvesStageOneEncounterGuests() throws {
    let loader = NativeContractLoader(
        bundleRootURL: URL(fileURLWithPath: "../../Resources/ios-contract", isDirectory: true)
    )

    let bundle = try loader.load()
    let catalog = StageEncounterCatalog(bundle: bundle)
    let guests = catalog.guests(for: 1)

    #expect(guests.count == 10)
    #expect(guests.contains(where: { $0.id == "guest-elena-verna" }))
}
```

Create `ios/Packages/PokeLennyDomain/Tests/PokeLennyDomainTests/OverworldStateTests.swift`:

```swift
import Testing
@testable import PokeLennyDomain

@Test func newGameSeedsStageOneOverworldState() {
    let snapshot = SessionSnapshot.newGame(playerName: "Player")

    #expect(snapshot.currentStage == 1)
    #expect(snapshot.overworld.worldIndex == 0)
    #expect(snapshot.overworld.segmentIndex == 0)
    #expect(snapshot.overworld.playerTile == TilePosition(x: 6, y: 4))
    #expect(snapshot.overworld.facing == .down)
    #expect(snapshot.overworld.unlockedStage == 1)
    #expect(snapshot.overworld.activeEncounter == nil)
}
```

- [ ] **Step 2: 跑测试并确认它们因为缺少 `worlds` / `OverworldState` 而失败**

Run: `cd ios/Packages/PokeLennyContent && swift test`  
Expected: FAIL with missing `worlds` or missing `StageEncounterCatalog`.

Run: `cd ios/Packages/PokeLennyDomain && swift test`  
Expected: FAIL with missing `OverworldState`, `TilePosition`, or `SessionSnapshot.overworld`.

- [ ] **Step 3: 用最小实现补齐 contract + domain**

Update `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/ContractBundle.swift`:

```swift
public struct NativeContractBundle: Sendable {
    public let guestsEn: [GuestPayload]
    public let guestsZh: [GuestPayload]
    public let stages: [StagePayload]
    public let worlds: [WorldPayload]

    public init(
        guestsEn: [GuestPayload],
        guestsZh: [GuestPayload],
        stages: [StagePayload],
        worlds: [WorldPayload]
    ) {
        self.guestsEn = guestsEn
        self.guestsZh = guestsZh
        self.stages = stages
        self.worlds = worlds
    }

    public static let empty = NativeContractBundle(
        guestsEn: [],
        guestsZh: [],
        stages: [],
        worlds: []
    )
}

public struct WorldPayload: Codable, Equatable, Sendable {
    public let worldIndex: Int
    public let key: String
    public let tilesetName: String
    public let tilesKey: String
    public let segmentWidth: Int?
    public let spawnableTileIDs: [Int]
    public let music: String
    public let layers: WorldLayerPayload

    public init(
        worldIndex: Int,
        key: String,
        tilesetName: String,
        tilesKey: String,
        segmentWidth: Int?,
        spawnableTileIDs: [Int],
        music: String,
        layers: WorldLayerPayload
    ) {
        self.worldIndex = worldIndex
        self.key = key
        self.tilesetName = tilesetName
        self.tilesKey = tilesKey
        self.segmentWidth = segmentWidth
        self.spawnableTileIDs = spawnableTileIDs
        self.music = music
        self.layers = layers
    }
}

public struct WorldLayerPayload: Codable, Equatable, Sendable {
    public let below: String?
    public let world: String
    public let above: String?
    public let objects: String?

    public init(below: String?, world: String, above: String?, objects: String?) {
        self.below = below
        self.world = world
        self.above = above
        self.objects = objects
    }
}
```

Update `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/NativeContractLoader.swift`:

```swift
import Foundation

public struct NativeContractLoader: Sendable {
    public var bundleRootURL: URL

    public init(bundleRootURL: URL) {
        self.bundleRootURL = bundleRootURL
    }

    public func load() throws -> NativeContractBundle {
        let decoder = JSONDecoder()
        let guestsEn = try decoder.decode(
            [GuestPayload].self,
            from: try Data(contentsOf: bundleRootURL.appendingPathComponent("content/guests.en.json"))
        )
        let guestsZh = try decoder.decode(
            [GuestPayload].self,
            from: try Data(contentsOf: bundleRootURL.appendingPathComponent("content/guests.zh.json"))
        )
        let stages = try decoder.decode(
            [StagePayload].self,
            from: try Data(contentsOf: bundleRootURL.appendingPathComponent("content/stages.json"))
        )
        let worlds = try decoder.decode(
            [WorldPayload].self,
            from: try Data(contentsOf: bundleRootURL.appendingPathComponent("content/worlds.json"))
        )

        return NativeContractBundle(
            guestsEn: guestsEn,
            guestsZh: guestsZh,
            stages: stages,
            worlds: worlds
        )
    }
}
```

Create `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/StageEncounterCatalog.swift`:

```swift
public struct StageEncounterGuest: Equatable, Sendable {
    public let id: String
    public let displayName: String
}

public struct StageEncounterCatalog: Sendable {
    public let bundle: NativeContractBundle

    public init(bundle: NativeContractBundle) {
        self.bundle = bundle
    }

    public func guests(for stage: Int) -> [StageEncounterGuest] {
        guard let guestIDs = bundle.stages.first(where: { $0.stage == stage })?.guestIDs else {
            return []
        }

        return guestIDs.compactMap { guestID in
            guard let guest = bundle.guestsEn.first(where: { $0.id == guestID }) else {
                return nil
            }

            return StageEncounterGuest(id: guest.id, displayName: guest.displayName)
        }
    }
}
```

Create `ios/Packages/PokeLennyDomain/Sources/PokeLennyDomain/OverworldState.swift`:

```swift
public enum FacingDirection: String, Codable, Equatable, Sendable {
    case up
    case down
    case left
    case right
}

public struct TilePosition: Codable, Equatable, Hashable, Sendable {
    public var x: Int
    public var y: Int

    public init(x: Int, y: Int) {
        self.x = x
        self.y = y
    }
}

public struct ActiveEncounter: Codable, Equatable, Sendable {
    public var guestID: String

    public init(guestID: String) {
        self.guestID = guestID
    }
}

public struct OverworldState: Codable, Equatable, Sendable {
    public var worldIndex: Int
    public var segmentIndex: Int
    public var playerTile: TilePosition
    public var facing: FacingDirection
    public var unlockedStage: Int
    public var activeEncounter: ActiveEncounter?

    public init(
        worldIndex: Int,
        segmentIndex: Int,
        playerTile: TilePosition,
        facing: FacingDirection,
        unlockedStage: Int,
        activeEncounter: ActiveEncounter? = nil
    ) {
        self.worldIndex = worldIndex
        self.segmentIndex = segmentIndex
        self.playerTile = playerTile
        self.facing = facing
        self.unlockedStage = unlockedStage
        self.activeEncounter = activeEncounter
    }

    public static func stageOneStart() -> OverworldState {
        OverworldState(
            worldIndex: 0,
            segmentIndex: 0,
            playerTile: TilePosition(x: 6, y: 4),
            facing: .down,
            unlockedStage: 1
        )
    }
}
```

Update `ios/Packages/PokeLennyDomain/Sources/PokeLennyDomain/SessionSnapshot.swift`:

```swift
public struct SessionSnapshot: Codable, Equatable, Sendable {
    public var playerName: String
    public var currentStage: Int
    public var player: PlayerState
    public var collection: CollectionState
    public var overworld: OverworldState

    public init(
        playerName: String,
        currentStage: Int,
        player: PlayerState,
        collection: CollectionState,
        overworld: OverworldState
    ) {
        self.playerName = playerName
        self.currentStage = currentStage
        self.player = player
        self.collection = collection
        self.overworld = overworld
    }

    public static func newGame(playerName: String) -> SessionSnapshot {
        SessionSnapshot(
            playerName: playerName,
            currentStage: 1,
            player: PlayerState(level: 1, xp: 0, hp: 100, maxHP: 100),
            collection: CollectionState(),
            overworld: .stageOneStart()
        )
    }
}
```

- [ ] **Step 4: 重跑受影响包测试，确认新 contract 与 session 基线成立**

Run: `cd ios/Packages/PokeLennyContent && swift test`  
Expected: PASS with `2` content tests green.

Run: `cd ios/Packages/PokeLennyDomain && swift test`  
Expected: PASS with existing `defaultSessionSnapshotStartsAtStageOne()` plus new `newGameSeedsStageOneOverworldState()` green.

- [ ] **Step 5: 提交 Task 1**

```bash
git add ios/Packages/PokeLennyContent ios/Packages/PokeLennyDomain
git commit -m "feat: add overworld contract and session models"
```

---

## Task 2: Build a Deterministic Overworld Runtime in GameKit

**Files:**
- Modify: `ios/Packages/PokeLennyGameKit/Package.swift`
- Create: `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/OverworldMapDefinition.swift`
- Create: `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/OverworldRuntime.swift`
- Create: `ios/Packages/PokeLennyGameKit/Tests/PokeLennyGameKitTests/OverworldRuntimeTests.swift`
- Test: `cd ios/Packages/PokeLennyGameKit && swift test`

- [ ] **Step 1: 先写会失败的 GameKit runtime 测试**

Create `ios/Packages/PokeLennyGameKit/Tests/PokeLennyGameKitTests/OverworldRuntimeTests.swift`:

```swift
import Testing
import PokeLennyDomain
@testable import PokeLennyGameKit

@Test func runtimeBlocksMovementIntoCollisionTiles() {
    let map = OverworldMapDefinition.stageOnePrototype(
        encounterGuest: OverworldNPCDescriptor(
            id: "guest-elena-verna",
            displayName: "Elena Verna",
            tile: TilePosition(x: 10, y: 4)
        )
    )
    var runtime = OverworldRuntime(map: map, state: .stageOneStart())

    let event = runtime.move(.up)

    #expect(event == .blocked)
    #expect(runtime.state.playerTile == TilePosition(x: 6, y: 4))
}

@Test func runtimeRaisesEncounterWhenPlayerMovesWithinRange() {
    let map = OverworldMapDefinition.stageOnePrototype(
        encounterGuest: OverworldNPCDescriptor(
            id: "guest-elena-verna",
            displayName: "Elena Verna",
            tile: TilePosition(x: 10, y: 4)
        )
    )
    var runtime = OverworldRuntime(
        map: map,
        state: OverworldState(
            worldIndex: 0,
            segmentIndex: 0,
            playerTile: TilePosition(x: 7, y: 4),
            facing: .right,
            unlockedStage: 1
        )
    )

    let first = runtime.move(.right)
    let second = runtime.move(.right)
    let movedState = OverworldState(
        worldIndex: 0,
        segmentIndex: 0,
        playerTile: TilePosition(x: 8, y: 4),
        facing: .right,
        unlockedStage: 1
    )

    #expect(first == .moved(movedState))
    #expect(second == .encounter(guestID: "guest-elena-verna", state: runtime.state))
    #expect(runtime.state.playerTile == TilePosition(x: 9, y: 4))
}
```

- [ ] **Step 2: 跑 GameKit 测试并确认当前包因为没有依赖和测试 target 而失败**

Run: `cd ios/Packages/PokeLennyGameKit && swift test`  
Expected: FAIL with missing test target, missing `OverworldRuntime`, or missing `PokeLennyDomain` dependency.

- [ ] **Step 3: 实现可测试的地图定义和移动核心**

Update `ios/Packages/PokeLennyGameKit/Package.swift`:

```swift
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PokeLennyGameKit",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "PokeLennyGameKit", targets: ["PokeLennyGameKit"])
    ],
    dependencies: [
        .package(path: "../PokeLennyDomain")
    ],
    targets: [
        .target(
            name: "PokeLennyGameKit",
            dependencies: ["PokeLennyDomain"]
        ),
        .testTarget(
            name: "PokeLennyGameKitTests",
            dependencies: ["PokeLennyGameKit", "PokeLennyDomain"]
        )
    ]
)
```

Create `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/OverworldMapDefinition.swift`:

```swift
import PokeLennyDomain

public struct OverworldNPCDescriptor: Equatable, Sendable {
    public var id: String
    public var displayName: String
    public var tile: TilePosition

    public init(id: String, displayName: String, tile: TilePosition) {
        self.id = id
        self.displayName = displayName
        self.tile = tile
    }
}

public struct OverworldMapDefinition: Equatable, Sendable {
    public var id: String
    public var width: Int
    public var height: Int
    public var blockedTiles: Set<TilePosition>
    public var spawnTile: TilePosition
    public var encounterGuests: [OverworldNPCDescriptor]

    public init(
        id: String,
        width: Int,
        height: Int,
        blockedTiles: Set<TilePosition>,
        spawnTile: TilePosition,
        encounterGuests: [OverworldNPCDescriptor]
    ) {
        self.id = id
        self.width = width
        self.height = height
        self.blockedTiles = blockedTiles
        self.spawnTile = spawnTile
        self.encounterGuests = encounterGuests
    }

    public static func stageOnePrototype(encounterGuest: OverworldNPCDescriptor) -> OverworldMapDefinition {
        OverworldMapDefinition(
            id: "stage-one-prototype",
            width: 14,
            height: 10,
            blockedTiles: Set((0..<14).flatMap { x in [TilePosition(x: x, y: 0), TilePosition(x: x, y: 9)] })
                .union(Set((1..<9).map { TilePosition(x: 4, y: $0) }))
                .union([TilePosition(x: 6, y: 3)]),
            spawnTile: TilePosition(x: 6, y: 4),
            encounterGuests: [encounterGuest]
        )
    }
}
```

Create `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/OverworldRuntime.swift`:

```swift
import PokeLennyDomain

public enum OverworldMoveDirection: Sendable {
    case up
    case down
    case left
    case right
}

public enum OverworldRuntimeEvent: Equatable, Sendable {
    case blocked
    case moved(OverworldState)
    case encounter(guestID: String, state: OverworldState)
}

public struct OverworldRuntime: Sendable {
    public let map: OverworldMapDefinition
    public private(set) var state: OverworldState

    public init(map: OverworldMapDefinition, state: OverworldState) {
        self.map = map
        self.state = state
    }

    public mutating func move(_ direction: OverworldMoveDirection) -> OverworldRuntimeEvent {
        let candidate = nextTile(from: state.playerTile, direction: direction)
        guard isWalkable(candidate) else {
            return .blocked
        }

        state.playerTile = candidate
        state.facing = facing(for: direction)

        if let guest = map.encounterGuests.first(where: { manhattan($0.tile, candidate) <= 1 }) {
            return .encounter(guestID: guest.id, state: state)
        }

        return .moved(state)
    }

    private func nextTile(from tile: TilePosition, direction: OverworldMoveDirection) -> TilePosition {
        switch direction {
        case .up: return TilePosition(x: tile.x, y: tile.y - 1)
        case .down: return TilePosition(x: tile.x, y: tile.y + 1)
        case .left: return TilePosition(x: tile.x - 1, y: tile.y)
        case .right: return TilePosition(x: tile.x + 1, y: tile.y)
        }
    }

    private func facing(for direction: OverworldMoveDirection) -> FacingDirection {
        switch direction {
        case .up: return .up
        case .down: return .down
        case .left: return .left
        case .right: return .right
        }
    }

    private func isWalkable(_ tile: TilePosition) -> Bool {
        guard tile.x >= 0, tile.y >= 0, tile.x < map.width, tile.y < map.height else {
            return false
        }
        return !map.blockedTiles.contains(tile)
    }

    private func manhattan(_ lhs: TilePosition, _ rhs: TilePosition) -> Int {
        abs(lhs.x - rhs.x) + abs(lhs.y - rhs.y)
    }
}
```

- [ ] **Step 4: 重跑 GameKit 测试，确认移动与遭遇核心可独立验证**

Run: `cd ios/Packages/PokeLennyGameKit && swift test`  
Expected: PASS with `runtimeBlocksMovementIntoCollisionTiles()` and `runtimeRaisesEncounterWhenPlayerMovesWithinRange()` green.

- [ ] **Step 5: 提交 Task 2**

```bash
git add ios/Packages/PokeLennyGameKit
git commit -m "feat: add deterministic overworld runtime"
```

---

## Task 3: Wire AppStore, SpriteKit Scene, and Encounter Routing

**Files:**
- Create: `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/OverworldMapScene.swift`
- Create: `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/OverworldView.swift`
- Delete: `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/OverworldPlaceholderView.swift`
- Modify: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AppStore.swift`
- Create: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AppStoreBootstrap.swift`
- Modify: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Home/HomeView.swift`
- Modify: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/RootShellView.swift`
- Create: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Encounter/EncounterView.swift`
- Modify: `ios/Packages/PokeLennyUI/Tests/PokeLennyUITests/AppStoreTests.swift`
- Modify: `ios/Apps/PokeLennyMobile/Sources/PokeLennyMobileApp.swift`
- Modify: `ios/Apps/PokeLennyMac/Sources/PokeLennyMacApp.swift`
- Test: `cd ios/Packages/PokeLennyUI && swift test`
- Test: `npm run test:apple-shell`

- [ ] **Step 1: 先写会失败的 store / autosave / encounter 测试**

Update `ios/Packages/PokeLennyUI/Tests/PokeLennyUITests/AppStoreTests.swift`:

```swift
import Foundation
import Testing
import PokeLennyContent
import PokeLennyDomain
import PokeLennyPersistence
@testable import PokeLennyUI

@MainActor
@Test func appStoreBootstrapsFromAutosaveIntoHomePhase() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let sessionStore = FileSessionStore(rootDirectory: tempRoot)
    let snapshot = SessionSnapshot.newGame(playerName: "Player")
    try sessionStore.save(snapshot, to: .autosave)

    let bundle = NativeContractBundle(
        guestsEn: [GuestPayload(id: "guest-elena-verna", displayName: "Elena Verna", stage: 1)],
        guestsZh: [],
        stages: [StagePayload(stage: 1, guestIDs: ["guest-elena-verna"])],
        worlds: [WorldPayload(worldIndex: 0, key: "large-map", tilesetName: "tiles", tilesKey: "tiles", segmentWidth: 40, spawnableTileIDs: [], music: "overworld", layers: .init(below: nil, world: "World", above: nil, objects: "Objects"))]
    )

    let store = AppStore(contractBundle: bundle, sessionStore: sessionStore)
    try store.bootstrap()

    #expect(store.phase == .home)
    #expect(store.activeSession == snapshot)
}

@MainActor
@Test func continueGameSeedsAutosaveBackedSessionWhenNeeded() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let bundle = NativeContractBundle(
        guestsEn: [GuestPayload(id: "guest-elena-verna", displayName: "Elena Verna", stage: 1)],
        guestsZh: [],
        stages: [StagePayload(stage: 1, guestIDs: ["guest-elena-verna"])],
        worlds: [WorldPayload(worldIndex: 0, key: "large-map", tilesetName: "tiles", tilesKey: "tiles", segmentWidth: 40, spawnableTileIDs: [], music: "overworld", layers: .init(below: nil, world: "World", above: nil, objects: "Objects"))]
    )

    let store = AppStore(contractBundle: bundle, sessionStore: FileSessionStore(rootDirectory: tempRoot))
    try store.bootstrap()
    store.continueGame()

    #expect(store.phase == .overworld)
    #expect(store.activeSession?.overworld.playerTile == TilePosition(x: 6, y: 4))
}

@MainActor
@Test func presentEncounterAndDismissReturnsToOverworld() throws {
    let bundle = NativeContractBundle(
        guestsEn: [GuestPayload(id: "guest-elena-verna", displayName: "Elena Verna", stage: 1)],
        guestsZh: [],
        stages: [StagePayload(stage: 1, guestIDs: ["guest-elena-verna"])],
        worlds: [WorldPayload(worldIndex: 0, key: "large-map", tilesetName: "tiles", tilesKey: "tiles", segmentWidth: 40, spawnableTileIDs: [], music: "overworld", layers: .init(below: nil, world: "World", above: nil, objects: "Objects"))]
    )

    let store = AppStore(contractBundle: bundle)
    try store.bootstrap()
    store.continueGame()
    store.presentEncounter(guestID: "guest-elena-verna")

    #expect(store.phase == .encounter)
    #expect(store.activeSession?.overworld.activeEncounter?.guestID == "guest-elena-verna")

    store.dismissEncounter()

    #expect(store.phase == .overworld)
    #expect(store.activeSession?.overworld.activeEncounter == nil)
}
```

- [ ] **Step 2: 先跑 UI 测试和 app shell smoke，确认当前工程还不具备真实 overworld 路由**

Run: `cd ios/Packages/PokeLennyUI && swift test`  
Expected: FAIL with missing `activeSession`, missing `bootstrap()`, missing `.overworld` / `.encounter`.

Run: `npm run test:apple-shell`  
Expected: FAIL once the new tests and route expectations exist, because the shell still lacks real overworld / encounter wiring.

- [ ] **Step 3: 实现真实 store、SpriteKit scene、encounter 视图和 app bootstrap**

Update `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AppStore.swift`:

```swift
import Observation
import PokeLennyContent
import PokeLennyDomain
import PokeLennyGameKit
import PokeLennyPersistence

@MainActor
@Observable
public final class AppStore {
    public enum Phase: Equatable {
        case launching
        case home
        case collection
        case settings
        case aiConfiguration
        case overworld
        case encounter
    }

    public private(set) var phase: Phase
    public private(set) var contractBundle: NativeContractBundle
    public private(set) var activeSession: SessionSnapshot?
    public private(set) var encounterCatalog: StageEncounterCatalog
    private let sessionStore: FileSessionStore?

    public init(
        phase: Phase = .launching,
        contractBundle: NativeContractBundle,
        sessionStore: FileSessionStore? = nil
    ) {
        self.phase = phase
        self.contractBundle = contractBundle
        self.encounterCatalog = StageEncounterCatalog(bundle: contractBundle)
        self.sessionStore = sessionStore
    }

    public var collectionGuestCount: Int {
        contractBundle.guestsEn.count
    }

    public func bootstrap() throws {
        if let sessionStore, let snapshot = try? sessionStore.load(from: .autosave) {
            activeSession = snapshot
        }
        phase = .home
    }

    public var hasActiveSession: Bool { activeSession != nil }

    public var currentEncounterGuest: StageEncounterGuest? {
        guard
            let session = activeSession,
            let guestID = session.overworld.activeEncounter?.guestID
        else {
            return nil
        }

        return encounterCatalog.guests(for: session.currentStage).first(where: { $0.id == guestID })
    }

    public var currentPrototypeMap: OverworldMapDefinition? {
        guard let guest = encounterCatalog.guests(for: activeSession?.currentStage ?? 1).first(where: { $0.id == "guest-elena-verna" }) else {
            return nil
        }

        return .stageOnePrototype(
            encounterGuest: OverworldNPCDescriptor(
                id: guest.id,
                displayName: guest.displayName,
                tile: TilePosition(x: 10, y: 4)
            )
        )
    }

    public func continueGame() {
        if activeSession == nil {
            activeSession = .newGame(playerName: "Player")
        }
        persistAutosave()
        phase = .overworld
    }

    public func updateOverworld(_ overworld: OverworldState) {
        guard var activeSession else { return }
        activeSession.overworld = overworld
        self.activeSession = activeSession
        persistAutosave()
    }

    public func presentEncounter(guestID: String) {
        guard var activeSession else { return }
        activeSession.overworld.activeEncounter = ActiveEncounter(guestID: guestID)
        self.activeSession = activeSession
        phase = .encounter
        persistAutosave()
    }

    public func dismissEncounter() {
        guard var activeSession else { return }
        activeSession.overworld.activeEncounter = nil
        self.activeSession = activeSession
        phase = .overworld
        persistAutosave()
    }

    public static func preview(contractBundle: NativeContractBundle) -> AppStore {
        let store = AppStore(phase: .home, contractBundle: contractBundle)
        try? store.bootstrap()
        return store
    }

    public func openCollection() { phase = .collection }
    public func openSettings() { phase = .settings }
    public func openAIConfiguration() { phase = .aiConfiguration }
    public func returnHome() { phase = .home }

    private func persistAutosave() {
        guard let sessionStore, let activeSession else { return }
        try? sessionStore.save(activeSession, to: .autosave)
    }
}
```

Create `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/OverworldMapScene.swift`:

```swift
import SpriteKit
import PokeLennyDomain

public final class OverworldMapScene: SKScene {
    private var runtime: OverworldRuntime
    private let onStateChange: (OverworldState) -> Void
    private let onEncounter: (String) -> Void
    private var playerNode = SKShapeNode(rectOf: CGSize(width: 26, height: 26), cornerRadius: 6)
    private var npcNodes: [String: SKShapeNode] = [:]

    public init(
        map: OverworldMapDefinition,
        state: OverworldState,
        onStateChange: @escaping (OverworldState) -> Void,
        onEncounter: @escaping (String) -> Void
    ) {
        self.runtime = OverworldRuntime(map: map, state: state)
        self.onStateChange = onStateChange
        self.onEncounter = onEncounter
        super.init(size: CGSize(width: map.width * 32, height: map.height * 32))
        scaleMode = .resizeFill
        backgroundColor = .black
        buildScene()
        render(state)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    public func move(_ direction: OverworldMoveDirection) {
        switch runtime.move(direction) {
        case .blocked:
            playerNode.run(.sequence([.scale(to: 1.08, duration: 0.05), .scale(to: 1.0, duration: 0.05)]))
        case .moved(let state):
            render(state)
            onStateChange(state)
        case .encounter(let guestID, let state):
            render(state)
            onStateChange(state)
            onEncounter(guestID)
        }
    }

    private func buildScene() {
        for y in 0..<runtime.map.height {
            for x in 0..<runtime.map.width {
                let tile = SKShapeNode(rectOf: CGSize(width: 30, height: 30), cornerRadius: 4)
                tile.position = point(for: TilePosition(x: x, y: y))
                tile.fillColor = runtime.map.blockedTiles.contains(TilePosition(x: x, y: y)) ? .darkGray : .systemGreen
                tile.strokeColor = .clear
                addChild(tile)
            }
        }

        playerNode.fillColor = .systemBlue
        playerNode.strokeColor = .clear
        addChild(playerNode)

        for guest in runtime.map.encounterGuests {
            let node = SKShapeNode(circleOfRadius: 12)
            node.fillColor = .systemOrange
            node.strokeColor = .clear
            npcNodes[guest.id] = node
            addChild(node)
            node.position = point(for: guest.tile)
        }
    }

    private func render(_ state: OverworldState) {
        playerNode.position = point(for: state.playerTile)
    }

    private func point(for tile: TilePosition) -> CGPoint {
        CGPoint(x: CGFloat(tile.x * 32 + 16), y: CGFloat((runtime.map.height - tile.y - 1) * 32 + 16))
    }
}
```

Create `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/OverworldView.swift`:

```swift
import SwiftUI
import SpriteKit
import PokeLennyDomain

public struct OverworldView: View {
    @State private var scene: OverworldMapScene

    public init(
        map: OverworldMapDefinition,
        state: OverworldState,
        onStateChange: @escaping (OverworldState) -> Void,
        onEncounter: @escaping (String) -> Void
    ) {
        _scene = State(initialValue: OverworldMapScene(
            map: map,
            state: state,
            onStateChange: onStateChange,
            onEncounter: onEncounter
        ))
    }

    public var body: some View {
        VStack(spacing: 12) {
            SpriteView(scene: scene)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 20))

            HStack(spacing: 12) {
                Button("Left") { scene.move(.left) }
                Button("Up") { scene.move(.up) }
                Button("Down") { scene.move(.down) }
                Button("Right") { scene.move(.right) }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(20)
    }
}
```

Create `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Encounter/EncounterView.swift`:

```swift
import SwiftUI

public struct EncounterView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        VStack(spacing: 20) {
            Text(store.currentEncounterGuest?.displayName ?? "Encounter")
                .font(.largeTitle.bold())
            Text("Encounter confirmed. Battle slice lands next.")
                .foregroundStyle(.secondary)
            Button("Back To Map") {
                store.dismissEncounter()
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(32)
    }
}
```

Update `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/RootShellView.swift`:

```swift
import SwiftUI
import PokeLennyGameKit

public struct RootShellView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        Group {
            switch store.phase {
            case .launching, .home:
                HomeView(store: store)
            case .collection:
                CollectionView(store: store)
            case .settings:
                SettingsView(store: store)
            case .aiConfiguration:
                AIConfigurationView(store: store)
            case .overworld:
                if let session = store.activeSession, let map = store.currentPrototypeMap {
                    OverworldView(
                        map: map,
                        state: session.overworld,
                        onStateChange: store.updateOverworld,
                        onEncounter: store.presentEncounter
                    )
                } else {
                    HomeView(store: store)
                }
            case .encounter:
                EncounterView(store: store)
            }
        }
    }
}
```

Update `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Home/HomeView.swift`:

```swift
import SwiftUI

public struct HomeView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        VStack(spacing: 16) {
            Text("PokeLenny")
                .font(.largeTitle.bold())
            Text("Apple-native overworld slice")
                .foregroundStyle(.secondary)
            Button(store.hasActiveSession ? "Continue Game" : "New Game") {
                store.continueGame()
            }
            Button("Collection") {
                store.openCollection()
            }
            Button("Settings") {
                store.openSettings()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
    }
}
```

Create `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AppStoreBootstrap.swift`:

```swift
import Foundation
import PokeLennyContent
import PokeLennyPersistence

public enum AppStoreBootstrap {
    @MainActor
    public static func make(resourceRootURL: URL, savesDirectory: URL) -> AppStore {
        let bundle = (try? NativeContractLoader(bundleRootURL: resourceRootURL).load()) ?? .empty
        let store = AppStore(
            contractBundle: bundle,
            sessionStore: FileSessionStore(rootDirectory: savesDirectory)
        )
        try? store.bootstrap()
        return store
    }
}
```

Update `ios/Apps/PokeLennyMobile/Sources/PokeLennyMobileApp.swift`:

```swift
import Foundation
import SwiftUI
import PokeLennyUI

@main
struct PokeLennyMobileApp: App {
    @State private var store = AppStoreBootstrap.make(
        resourceRootURL: Bundle.main.resourceURL!.appendingPathComponent("ios-contract", isDirectory: true),
        savesDirectory: FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("PokeLenny/Saves", isDirectory: true)
    )

    var body: some Scene {
        WindowGroup {
            RootShellView(store: store)
        }
    }
}
```

Update `ios/Apps/PokeLennyMac/Sources/PokeLennyMacApp.swift` with the same `import Foundation` + bootstrap and existing `.defaultSize(width: 1280, height: 800)`.

- [ ] **Step 4: 重跑 UI 测试和 aggregate shell smoke**

Run: `cd ios/Packages/PokeLennyUI && swift test`  
Expected: PASS with autosave / continue / encounter routing tests green.

Run: `npm run test:apple-shell`  
Expected: PASS, including both app targets compiling with real `SpriteKit` overworld wiring.

- [ ] **Step 5: 提交 Task 3**

```bash
git add ios/Packages/PokeLennyGameKit ios/Packages/PokeLennyUI ios/Apps/PokeLennyMobile/Sources/PokeLennyMobileApp.swift ios/Apps/PokeLennyMac/Sources/PokeLennyMacApp.swift
git commit -m "feat: wire native overworld encounter flow"
```

---

## Task 4: Lock Overworld Slice Verification and Usage Docs

**Files:**
- Modify: `ios/Scripts/test-native-shell.sh`
- Modify: `ios/README.md`
- Test: `npm run test:apple-shell`
- Test: `xcodebuild -workspace ios/PokeLenny.xcworkspace -scheme PokeLennyMobile -destination 'platform=iOS Simulator,name=iPhone 17' build`

- [ ] **Step 1: 更新 repo 标准 smoke，把 GameKit 测试纳入覆盖**

Update `ios/Scripts/test-native-shell.sh`:

```bash
#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

echo "[apple-shell] generating Xcode project"
"$ROOT_DIR/ios/Scripts/generate-project.sh"

# Keep this list aligned with packages that currently declare test targets.
for package in PokeLennyDomain PokeLennyContent PokeLennyPersistence PokeLennyAI PokeLennyGameKit PokeLennyUI; do
  echo "[apple-shell] testing package: $package"
  (cd "$ROOT_DIR/ios/Packages/$package" && swift test)
done

echo "[apple-shell] building iOS target"
xcodebuild \
  -workspace "$ROOT_DIR/ios/PokeLenny.xcworkspace" \
  -scheme PokeLennyMobile \
  -destination "platform=iOS Simulator,name=iPhone 17" \
  build

echo "[apple-shell] building macOS target"
xcodebuild \
  -workspace "$ROOT_DIR/ios/PokeLenny.xcworkspace" \
  -scheme PokeLennyMac \
  -destination "platform=macOS" \
  build
```

- [ ] **Step 2: 更新 `ios/README.md`，说明 overworld slice 的控制和 autosave**

Update `ios/README.md`:

```md
# Apple 原生工程壳

这个目录承载 PokeLenny 的 Apple 平台原生工程壳。

## 环境要求

- Xcode 26.3 或更高版本
- `xcodegen`
- 本机存在 `iPhone 17` 模拟器运行时

## 常用命令

- 首次拉取仓库或修改 `ios/project.yml` 后，先执行 `npm run generate:apple-shell`
- `npm run build:apple-shell`
- `npm run test:apple-shell`
  - 依次执行 `PokeLennyDomain / PokeLennyContent / PokeLennyPersistence / PokeLennyAI / PokeLennyGameKit / PokeLennyUI` 单元测试
  - 构建 `PokeLennyMobile`
  - 构建 `PokeLennyMac`

## 当前 overworld slice

- `Home -> New Game / Continue Game -> Overworld -> Encounter -> Back To Map`
- 地图是本地 `SpriteKit` 占位切片，不直接消费 contract tilemap 几何
- 活动探索会话写入 `autosave`
- 重新启动 app 后会优先恢复 `autosave`

## 维护约定

- 修改共享包或 app 壳后，提交前执行 `npm run test:apple-shell`
- 更新 contract 内容后先执行 `npm run build:ios-contract`
```

- [ ] **Step 3: 运行完整验证并记录 slice smoke 结果**

Run: `npm run test:apple-shell`  
Expected: PASS with all six Swift packages green plus mobile/macOS builds green.

Run: `xcodebuild -workspace ios/PokeLenny.xcworkspace -scheme PokeLennyMobile -destination 'platform=iOS Simulator,name=iPhone 17' build`  
Expected: PASS as a standalone simulator build.

Manual smoke checklist on the iPhone 17 simulator:

```text
1. Launch app
2. Tap "New Game" or "Continue Game"
3. Use the on-screen direction buttons to walk from (6,4) toward Elena at (10,4)
4. Verify encounter card appears
5. Tap "Back To Map"
6. Background and foreground the app
7. Verify player returns to the same map session and tile state
```

- [ ] **Step 4: 提交 Task 4**

```bash
git add ios/Scripts/test-native-shell.sh ios/README.md
git commit -m "docs: lock native overworld slice verification"
```

---

## Self-Review

### Spec coverage

本计划覆盖总计划里 `Subproject 3: Overworld Vertical Slice` 的四个核心要求：

- 地图与运行时入口：`Task 2 + Task 3`
- 触控移动、碰撞、遭遇触发：`Task 2 + Task 3`
- `overworld -> encounter -> return` 路由：`Task 3`
- suspend / resume / autosave correctness：`Task 3 + Task 4`

本计划**明确不提前实现真正战斗循环**，只把遭遇卡片和返回地图做完整，为下一份 `battle vertical slice` companion plan 保留清晰边界。

### Placeholder scan

- 没有使用 `TBD` / `TODO` / “后续补齐” 作为任务缺口。
- “Battle slice lands next.” 只出现在 `EncounterView` 用户文案中，不是实施空洞；该任务范围本来就止于遭遇卡片与返回地图。

### Type consistency

- `SessionSnapshot` 统一持有 `overworld: OverworldState`
- `OverworldRuntime` 统一返回 `OverworldRuntimeEvent`
- `AppStore` 统一使用 `.overworld` / `.encounter` 两个 phase，而不是继续使用 `.overworldPlaceholder`
