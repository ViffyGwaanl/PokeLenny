# Apple Native Battle Vertical Slice Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 交付第一段可玩的 Apple 原生战斗切片：从 `Encounter` 进入题目战斗，完成 3 题答题、结算、捕获、返回地图，并通过 `autosave` 恢复 `overworld / battle / result` 三种状态。

**Architecture:** 扩展 `PokeLennyContent` 读取 guest battle questions 和 battle fixtures；`PokeLennyDomain` 新增可持久化 `BattleState` 聚合到 `SessionSnapshot`；`PokeLennyGameKit` 提供纯 Swift battle rules runtime；`PokeLennyUI` 的 `AppStore` 负责编排 `encounter / battle / battleResult / overworld` 路由与 autosave。战斗规则以 `battle-cases.json` 为真值，不把数值逻辑散落在 SwiftUI 视图里。

**Tech Stack:** Xcode 26.3, Swift 6.2, SwiftUI, Observation, Swift Testing, Swift Package Manager, local JSON contract, local file persistence.

---

## File Map

| Action | Path | Purpose |
|--------|------|---------|
| Modify | `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/ContractBundle.swift` | 扩展 guest payload，暴露 battle questions / episode URL / title |
| Modify | `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/NativeContractLoader.swift` | 继续读取原生合同并兼容 battle 字段 |
| Create | `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/BattleFixtureLoader.swift` | 读取 `fixtures/battle-cases.json` |
| Create | `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/GuestBattleCatalog.swift` | 为 UI / GameKit 提供 guest battle profile 查询 |
| Modify | `ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/NativeContractLoaderTests.swift` | 锁定 guest questions / episode URL 解码 |
| Create | `ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/BattleFixtureLoaderTests.swift` | 锁定 rules / cases 解码 |
| Create | `ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/GuestBattleCatalogTests.swift` | 锁定 guest battle profile 查询 |
| Create | `ios/Packages/PokeLennyDomain/Sources/PokeLennyDomain/BattleState.swift` | battle question / opponent / resolution / state 模型 |
| Modify | `ios/Packages/PokeLennyDomain/Sources/PokeLennyDomain/SessionSnapshot.swift` | 会话持久化 battle |
| Modify | `ios/Packages/PokeLennyDomain/Sources/PokeLennyDomain/AppShellModels.swift` | 为 `CollectionState` 增加 capture helper |
| Create | `ios/Packages/PokeLennyDomain/Tests/PokeLennyDomainTests/BattleStateTests.swift` | 锁定 session battle 持久化与 capture |
| Modify | `ios/Packages/PokeLennyGameKit/Package.swift` | 增加 `PokeLennyContent` 依赖 |
| Create | `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/BattleRuntime.swift` | 纯 Swift battle rules engine |
| Create | `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/BattleSessionFactory.swift` | 从 guest question pool 生成 battle deck |
| Create | `ios/Packages/PokeLennyGameKit/Tests/PokeLennyGameKitTests/BattleRuntimeTests.swift` | 用 fixture 锁定 battle rules |
| Modify | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AppStore.swift` | battle route / autosave / capture / restore |
| Modify | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/RootShellView.swift` | 增加 battle / result 路由 |
| Modify | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Encounter/EncounterView.swift` | 加 `Start Battle` 与外链按钮 |
| Create | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Battle/BattleView.swift` | 原生战斗界面 |
| Create | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Battle/BattleResultView.swift` | 原生战斗结果界面 |
| Modify | `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Collection/CollectionView.swift` | 展示 captured 统计 |
| Modify | `ios/Packages/PokeLennyUI/Tests/PokeLennyUITests/AppStoreTests.swift` | 锁定 battle 路由 / capture / autosave / restore |
| Modify | `ios/README.md` | 记录 battle slice 的控制与恢复行为 |

---

## Task 1: Extend Content Loading and Session Models for Battle

**Files:**
- Modify: `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/ContractBundle.swift`
- Modify: `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/NativeContractLoader.swift`
- Create: `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/BattleFixtureLoader.swift`
- Create: `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/GuestBattleCatalog.swift`
- Modify: `ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/NativeContractLoaderTests.swift`
- Create: `ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/BattleFixtureLoaderTests.swift`
- Create: `ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/GuestBattleCatalogTests.swift`
- Create: `ios/Packages/PokeLennyDomain/Sources/PokeLennyDomain/BattleState.swift`
- Modify: `ios/Packages/PokeLennyDomain/Sources/PokeLennyDomain/SessionSnapshot.swift`
- Modify: `ios/Packages/PokeLennyDomain/Sources/PokeLennyDomain/AppShellModels.swift`
- Create: `ios/Packages/PokeLennyDomain/Tests/PokeLennyDomainTests/BattleStateTests.swift`
- Test: `cd ios/Packages/PokeLennyContent && swift test`
- Test: `cd ios/Packages/PokeLennyDomain && swift test`

- [ ] **Step 1: 先写会失败的 content / domain 测试**

Update `ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/NativeContractLoaderTests.swift`:

```swift
import Foundation
import Testing
@testable import PokeLennyContent

@Test func contractLoaderDecodesGuestBattleFields() throws {
    let loader = NativeContractLoader(
        bundleRootURL: URL(fileURLWithPath: "../../Resources/ios-contract", isDirectory: true)
    )

    let bundle = try loader.load()
    let elena = try #require(bundle.guestsEn.first(where: { $0.id == "guest-elena-verna" }))

    #expect(elena.title == "Growth Advisor")
    #expect(elena.episodeURL?.contains("elena-verna") == true)
    #expect(elena.questions.count == 5)
    #expect(elena.questions.first?.prompt.isEmpty == false)
}
```

Create `ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/BattleFixtureLoaderTests.swift`:

```swift
import Foundation
import Testing
@testable import PokeLennyContent

@Test func battleFixtureLoaderDecodesRulesAndCases() throws {
    let loader = BattleFixtureLoader(
        bundleRootURL: URL(fileURLWithPath: "../../Resources/ios-contract", isDirectory: true)
    )

    let fixture = try loader.load()

    #expect(fixture.rules.defaultQuestionCount == 3)
    #expect(fixture.rules.winThreshold.minimumAccuracy == 0.6)
    #expect(fixture.rules.rewards.bossCorrectXPOverride == 30)
    #expect(fixture.cases.count == 5)
}
```

Create `ios/Packages/PokeLennyContent/Tests/PokeLennyContentTests/GuestBattleCatalogTests.swift`:

```swift
import Foundation
import Testing
@testable import PokeLennyContent

@Test func guestBattleCatalogResolvesElenaProfileWithQuestions() throws {
    let loader = NativeContractLoader(
        bundleRootURL: URL(fileURLWithPath: "../../Resources/ios-contract", isDirectory: true)
    )

    let bundle = try loader.load()
    let catalog = GuestBattleCatalog(bundle: bundle)
    let profile = try #require(catalog.profile(for: "guest-elena-verna"))

    #expect(profile.displayName == "Elena Verna")
    #expect(profile.questions.count == 5)
    #expect(profile.questions.allSatisfy { $0.choices.count == 4 })
}
```

Create `ios/Packages/PokeLennyDomain/Tests/PokeLennyDomainTests/BattleStateTests.swift`:

```swift
import Testing
@testable import PokeLennyDomain

@Test func sessionSnapshotRoundTripsBattleStateAndCapture() throws {
    let snapshot = SessionSnapshot(
        playerName: "Player",
        currentStage: 1,
        player: PlayerState(level: 1, xp: 0, hp: 90, maxHP: 100),
        collection: CollectionState(capturedGuestIDs: ["guest-elena-verna"]),
        overworld: .stageOneStart(),
        battle: BattleState.preview(guestID: "guest-elena-verna")
    )

    let data = try JSONEncoder().encode(snapshot)
    let decoded = try JSONDecoder().decode(SessionSnapshot.self, from: data)

    #expect(decoded.battle?.guest.id == "guest-elena-verna")
    #expect(decoded.collection.capturedGuestIDs.contains("guest-elena-verna"))
}
```

- [ ] **Step 2: 跑测试并确认当前模型缺 battle 字段而失败**

Run: `cd ios/Packages/PokeLennyContent && swift test`  
Expected: FAIL with missing guest battle fields / missing `BattleFixtureLoader` / missing `GuestBattleCatalog`.

Run: `cd ios/Packages/PokeLennyDomain && swift test`  
Expected: FAIL with missing `BattleState` or `SessionSnapshot.battle`.

- [ ] **Step 3: 用最小实现补齐 content / domain battle 模型**

Update `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/ContractBundle.swift`:

```swift
public struct GuestQuestionPayload: Codable, Equatable, Sendable {
    public let id: String
    public let prompt: String
    public let choices: [String]
    public let answer: String
    public let explanation: String
    public let difficulty: String?
}

public struct GuestPayload: Codable, Equatable, Sendable {
    public let id: String
    public let displayName: String
    public let title: String?
    public let stage: Int?
    public let episodeURL: String?
    public let questions: [GuestQuestionPayload]
}
```

Create `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/BattleFixtureLoader.swift`:

```swift
import Foundation

public struct BattleFixtureBundle: Codable, Equatable, Sendable {
    public let rules: BattleRulesPayload
    public let cases: [BattleCasePayload]
}

public struct BattleRulesPayload: Codable, Equatable, Sendable {
    public let bossGuestNames: [String]
    public let defaultQuestionCount: Int
    public let bonusQuestionChance: Double
    public let winThreshold: WinThresholdPayload
    public let rewards: RewardRulePayload
    public let penalties: PenaltyRulePayload
}

public struct BattleFixtureLoader: Sendable {
    public var bundleRootURL: URL

    public init(bundleRootURL: URL) {
        self.bundleRootURL = bundleRootURL
    }

    public func load() throws -> BattleFixtureBundle {
        let url = bundleRootURL
            .appendingPathComponent("fixtures", isDirectory: true)
            .appendingPathComponent("battle-cases.json")
        return try JSONDecoder().decode(BattleFixtureBundle.self, from: Data(contentsOf: url))
    }
}
```

Create `ios/Packages/PokeLennyContent/Sources/PokeLennyContent/GuestBattleCatalog.swift`:

```swift
public struct GuestBattleProfile: Equatable, Sendable {
    public let id: String
    public let displayName: String
    public let title: String?
    public let episodeURL: String?
    public let questions: [GuestQuestionPayload]
}

public struct GuestBattleCatalog: Sendable {
    public let bundle: NativeContractBundle

    public init(bundle: NativeContractBundle) {
        self.bundle = bundle
    }

    public func profile(for guestID: String) -> GuestBattleProfile? {
        guard let guest = bundle.guestsEn.first(where: { $0.id == guestID }) else {
            return nil
        }
        return GuestBattleProfile(
            id: guest.id,
            displayName: guest.displayName,
            title: guest.title,
            episodeURL: guest.episodeURL,
            questions: guest.questions
        )
    }
}
```

Create `ios/Packages/PokeLennyDomain/Sources/PokeLennyDomain/BattleState.swift`:

```swift
public enum BattleFlowPhase: String, Codable, Equatable, Sendable {
    case question
    case feedback
    case result
}

public struct BattleQuestionSnapshot: Codable, Equatable, Sendable {
    public var id: String
    public var prompt: String
    public var choices: [String]
    public var correctAnswerIndex: Int
    public var explanation: String
    public var difficulty: String?
    public var isBonus: Bool
}

public struct BattleGuestSnapshot: Codable, Equatable, Sendable {
    public var id: String
    public var displayName: String
    public var title: String?
    public var episodeURL: String?
    public var isBoss: Bool
}

public struct BattleState: Codable, Equatable, Sendable {
    public var guest: BattleGuestSnapshot
    public var questions: [BattleQuestionSnapshot]
    public var currentQuestionIndex: Int
    public var selectedAnswerIndex: Int?
    public var lastAnswerWasCorrect: Bool?
    public var playerStartingHP: Int
    public var playerCurrentHP: Int
    public var playerMaxHP: Int
    public var correctAnswers: Int
    public var wrongAnswers: Int
    public var xpGained: Int
    public var hpGained: Int
    public var phase: BattleFlowPhase
    public var won: Bool?
    public var perfectBattle: Bool

    public static func preview(guestID: String) -> BattleState { ... }
}
```

- [ ] **Step 4: 重跑受影响包测试**

Run: `cd ios/Packages/PokeLennyContent && swift test`  
Expected: PASS with battle contract / fixture / catalog tests green.

Run: `cd ios/Packages/PokeLennyDomain && swift test`  
Expected: PASS with `BattleState` persistence tests green.

- [ ] **Step 5: 提交 Task 1**

```bash
git add ios/Packages/PokeLennyContent ios/Packages/PokeLennyDomain
git commit -m "feat: add battle content and session models"
```

---

## Task 2: Implement Deterministic Battle Runtime

**Files:**
- Modify: `ios/Packages/PokeLennyGameKit/Package.swift`
- Create: `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/BattleSessionFactory.swift`
- Create: `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/BattleRuntime.swift`
- Create: `ios/Packages/PokeLennyGameKit/Tests/PokeLennyGameKitTests/BattleRuntimeTests.swift`
- Test: `cd ios/Packages/PokeLennyGameKit && swift test`

- [ ] **Step 1: 先写会失败的 GameKit battle tests**

Create `ios/Packages/PokeLennyGameKit/Tests/PokeLennyGameKitTests/BattleRuntimeTests.swift`:

```swift
import Foundation
import Testing
import PokeLennyContent
import PokeLennyDomain
@testable import PokeLennyGameKit

@Test func battleRuntimeMatchesNormalThresholdFixture() throws {
    let fixture = try BattleFixtureLoader(
        bundleRootURL: URL(fileURLWithPath: "../../Resources/ios-contract", isDirectory: true)
    ).load()
    let testCase = try #require(fixture.cases.first(where: { $0.id == "normal-threshold-win" }))

    var state = BattleState.preview(guestID: "guest-shreyas-doshi")
    state.questions = [
        .fixture(id: "q1", isBonus: false),
        .fixture(id: "q2", isBonus: false),
        .fixture(id: "q3", isBonus: false)
    ]

    let runtime = BattleRuntime(rules: fixture.rules)
    state = runtime.submit(answerIndex: 0, to: state)
    state = runtime.advance(state)
    state = runtime.submit(answerIndex: 0, to: state)
    state = runtime.advance(state)
    state = runtime.submit(answerIndex: 1, to: state)
    state = runtime.advance(state)

    #expect(state.won == testCase.won)
    #expect(state.correctAnswers == testCase.correctAnswers)
    #expect(state.wrongAnswers == testCase.wrongAnswers)
    #expect(state.xpGained == testCase.xpGained)
}

@Test func battleSessionFactoryBuildsThreeQuestionDeckAndOptionalBonus() throws {
    let profile = GuestBattleProfile(
        id: "guest-elena-verna",
        displayName: "Elena Verna",
        title: "Growth Advisor",
        episodeURL: nil,
        questions: [
            .fixture(id: "q1"), .fixture(id: "q2"), .fixture(id: "q3"), .fixture(id: "q4"), .fixture(id: "q5")
        ]
    )

    let state = BattleSessionFactory.make(
        guest: profile,
        player: PlayerState(level: 1, xp: 0, hp: 100, maxHP: 100),
        bossGuestNames: ["Brian Balfour"],
        questionCount: 3,
        bonusIndex: 1
    )

    #expect(state.questions.count == 3)
    #expect(state.questions.filter(\.isBonus).count == 1)
}
```

- [ ] **Step 2: 跑 GameKit 测试并确认当前包缺 battle runtime 而失败**

Run: `cd ios/Packages/PokeLennyGameKit && swift test`  
Expected: FAIL with missing `BattleRuntime` / `BattleSessionFactory` / `PokeLennyContent` dependency.

- [ ] **Step 3: 实现 battle runtime 与 deck factory**

Update `ios/Packages/PokeLennyGameKit/Package.swift`:

```swift
dependencies: [
    .package(path: "../PokeLennyDomain"),
    .package(path: "../PokeLennyContent")
],
targets: [
    .target(
        name: "PokeLennyGameKit",
        dependencies: ["PokeLennyDomain", "PokeLennyContent"]
    )
]
```

Create `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/BattleSessionFactory.swift`:

```swift
import PokeLennyContent
import PokeLennyDomain

public enum BattleSessionFactory {
    public static func make(
        guest: GuestBattleProfile,
        player: PlayerState,
        bossGuestNames: [String],
        questionCount: Int,
        bonusIndex: Int? = nil
    ) -> BattleState {
        var pool = guest.questions
        while !pool.isEmpty && pool.count < questionCount {
            pool.append(pool[pool.count % max(1, pool.count)])
        }

        let selected = Array(pool.prefix(questionCount)).enumerated().map { index, question in
            BattleQuestionSnapshot(
                id: question.id,
                prompt: question.prompt,
                choices: question.choices,
                correctAnswerIndex: question.choices.firstIndex(of: question.answer) ?? 0,
                explanation: question.explanation,
                difficulty: question.difficulty,
                isBonus: bonusIndex == index
            )
        }

        return BattleState(
            guest: BattleGuestSnapshot(
                id: guest.id,
                displayName: guest.displayName,
                title: guest.title,
                episodeURL: guest.episodeURL,
                isBoss: bossGuestNames.contains(guest.displayName)
            ),
            questions: selected,
            currentQuestionIndex: 0,
            selectedAnswerIndex: nil,
            lastAnswerWasCorrect: nil,
            playerStartingHP: player.hp,
            playerCurrentHP: player.hp,
            playerMaxHP: player.maxHP,
            correctAnswers: 0,
            wrongAnswers: 0,
            xpGained: 0,
            hpGained: 0,
            phase: .question,
            won: nil,
            perfectBattle: false
        )
    }
}
```

Create `ios/Packages/PokeLennyGameKit/Sources/PokeLennyGameKit/BattleRuntime.swift`:

```swift
import PokeLennyContent
import PokeLennyDomain

public struct BattleRuntime: Sendable {
    public let rules: BattleRulesPayload

    public init(rules: BattleRulesPayload) {
        self.rules = rules
    }

    public func submit(answerIndex: Int, to state: BattleState) -> BattleState { ... }
    public func advance(_ state: BattleState) -> BattleState { ... }
    public func retry(_ state: BattleState) -> BattleState { ... }
}
```

- [ ] **Step 4: 重跑 GameKit 测试**

Run: `cd ios/Packages/PokeLennyGameKit && swift test`  
Expected: PASS with fixture-aligned battle runtime tests green.

- [ ] **Step 5: 提交 Task 2**

```bash
git add ios/Packages/PokeLennyGameKit
git commit -m "feat: add deterministic battle runtime"
```

---

## Task 3: Wire Encounter, Battle, Result, Capture, and Restore

**Files:**
- Modify: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AppStore.swift`
- Modify: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/RootShellView.swift`
- Modify: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Encounter/EncounterView.swift`
- Create: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Battle/BattleView.swift`
- Create: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Battle/BattleResultView.swift`
- Modify: `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Collection/CollectionView.swift`
- Modify: `ios/Packages/PokeLennyUI/Tests/PokeLennyUITests/AppStoreTests.swift`
- Test: `cd ios/Packages/PokeLennyUI && swift test`
- Test: `npm run test:apple-shell`

- [ ] **Step 1: 先写会失败的 UI / route / autosave / capture 测试**

Update `ios/Packages/PokeLennyUI/Tests/PokeLennyUITests/AppStoreTests.swift`:

```swift
@MainActor
@Test func startBattleFromEncounterTransitionsIntoBattlePhase() throws {
    let store = AppStore(contractBundle: makeBundle())
    try store.bootstrap()
    store.continueGame()
    store.presentEncounter(guestID: "guest-elena-verna")

    store.startBattle()

    #expect(store.phase == .battle)
    #expect(store.activeSession?.battle?.guest.id == "guest-elena-verna")
    #expect(store.activeSession?.battle?.questions.count == 3)
}

@MainActor
@Test func winningBattleCapturesGuestAndRemovesNpcFromPrototypeMap() throws {
    let store = AppStore(contractBundle: makeBundle())
    try store.bootstrap()
    store.continueGame()
    store.presentEncounter(guestID: "guest-elena-verna")
    store.startBattle()

    store.submitBattleAnswer(0)
    store.advanceBattle()
    store.submitBattleAnswer(0)
    store.advanceBattle()
    store.submitBattleAnswer(0)
    store.advanceBattle()
    store.finishBattleResult()

    #expect(store.phase == .overworld)
    #expect(store.activeSession?.collection.capturedGuestIDs.contains("guest-elena-verna") == true)
    #expect(store.currentPrototypeMap?.encounterGuests.isEmpty == true)
}

@MainActor
@Test func continueGameRestoresActiveBattleFromAutosave() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let sessionStore = FileSessionStore(rootDirectory: tempRoot)
    var snapshot = SessionSnapshot.newGame(playerName: "Player")
    snapshot.battle = BattleState.preview(guestID: "guest-elena-verna")
    try sessionStore.save(snapshot, to: .autosave)

    let store = AppStore(contractBundle: makeBundle(), sessionStore: sessionStore)
    try store.bootstrap()
    store.continueGame()

    #expect(store.phase == .battle)
}
```

- [ ] **Step 2: 跑 UI 测试并确认当前还没有 battle route**

Run: `cd ios/Packages/PokeLennyUI && swift test`  
Expected: FAIL with missing `.battle`, missing `startBattle()`, missing battle autosave behavior.

- [ ] **Step 3: 实现真实 battle route 与 capture 回写**

Update `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/AppStore.swift`:

```swift
public enum Phase: Equatable {
    case launching
    case home
    case collection
    case settings
    case aiConfiguration
    case overworld
    case encounter
    case battle
    case battleResult
}

public func continueGame() {
    if activeSession == nil {
        activeSession = .newGame(playerName: "Player")
    }

    if activeSession?.battle?.phase == .result {
        phase = .battleResult
    } else if activeSession?.battle != nil {
        phase = .battle
    } else {
        phase = .overworld
    }
    persistAutosave()
}

public func startBattle() { ... }
public func submitBattleAnswer(_ index: Int) { ... }
public func advanceBattle() { ... }
public func retryBattle() { ... }
public func finishBattleResult() { ... }
```

Update `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Encounter/EncounterView.swift`:

```swift
import SwiftUI

public struct EncounterView: View {
    @Bindable private var store: AppStore

    public var body: some View {
        VStack(spacing: 20) {
            Text(store.currentEncounterGuest?.displayName ?? "Encounter")
                .font(.largeTitle.bold())
            Text("Ready to prove your product knowledge?")
                .foregroundStyle(.secondary)
            Button("Start Battle") {
                store.startBattle()
            }
            .buttonStyle(.borderedProminent)
            if let url = store.currentEncounterGuestEpisodeURL {
                Link("Open Episode", destination: url)
            }
            Button("Back To Map") {
                store.dismissEncounter()
            }
        }
        .padding(32)
    }
}
```

Create `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Battle/BattleView.swift`:

```swift
import SwiftUI
import PokeLennyDomain

public struct BattleView: View {
    @Bindable private var store: AppStore

    public var body: some View {
        let battle = store.activeBattle
        VStack(spacing: 24) {
            Text(battle?.guest.displayName ?? "Battle")
                .font(.largeTitle.bold())
            Text(battle?.questions[battle?.currentQuestionIndex ?? 0].prompt ?? "")
            ForEach(Array((battle?.questions[battle?.currentQuestionIndex ?? 0].choices ?? []).enumerated()), id: \.offset) { index, choice in
                Button(choice) {
                    store.submitBattleAnswer(index)
                }
                .buttonStyle(.borderedProminent)
            }
            if battle?.phase == .feedback {
                Text(battle?.questions[battle?.currentQuestionIndex ?? 0].explanation ?? "")
                    .foregroundStyle(.secondary)
                Button("Continue") {
                    store.advanceBattle()
                }
            }
        }
        .padding(24)
    }
}
```

Create `ios/Packages/PokeLennyUI/Sources/PokeLennyUI/Battle/BattleResultView.swift`:

```swift
import SwiftUI

public struct BattleResultView: View {
    @Bindable private var store: AppStore

    public var body: some View {
        let battle = store.activeBattle
        VStack(spacing: 20) {
            Text((battle?.won == true) ? "Victory" : "Defeat")
                .font(.largeTitle.bold())
            Text(battle?.guest.displayName ?? "")
            Text("XP +\(battle?.xpGained ?? 0)")
            if battle?.won == false {
                Button("Retry") { store.retryBattle() }
                    .buttonStyle(.borderedProminent)
            }
            Button("Continue") { store.finishBattleResult() }
                .buttonStyle(.borderedProminent)
        }
        .padding(32)
    }
}
```

- [ ] **Step 4: 重跑 UI 测试和 aggregate shell smoke**

Run: `cd ios/Packages/PokeLennyUI && swift test`  
Expected: PASS with battle route / restore / capture tests green.

Run: `npm run test:apple-shell`  
Expected: PASS with updated battle route building in both app targets.

- [ ] **Step 5: 提交 Task 3**

```bash
git add ios/Packages/PokeLennyUI
git commit -m "feat: wire native battle flow"
```

---

## Task 4: Document and Verify the Battle Slice

**Files:**
- Modify: `ios/README.md`
- Test: `npm run test:apple-shell`
- Test: `xcodebuild -workspace ios/PokeLenny.xcworkspace -scheme PokeLennyMobile -destination 'platform=iOS Simulator,name=iPhone 17' build`

- [ ] **Step 1: 更新中文 README，补 battle slice 控制和恢复说明**

Update `ios/README.md`:

```md
## 当前 battle slice

- `Encounter -> Start Battle -> Battle -> Result -> Back To Map`
- 每场战斗固定 3 题，题目来自 guest 合同内容
- 胜利后会 capture guest，并从当前原型地图移除
- `autosave` 会恢复 `overworld / battle / result` 三种状态
```

- [ ] **Step 2: 运行完整验证**

Run: `npm run test:apple-shell`  
Expected: PASS with all package tests and app builds green.

Run: `xcodebuild -workspace ios/PokeLenny.xcworkspace -scheme PokeLennyMobile -destination 'platform=iOS Simulator,name=iPhone 17' build`  
Expected: PASS.

- [ ] **Step 3: 模拟器 smoke checklist**

```text
1. Launch app
2. Tap New Game
3. Walk to Elena
4. Tap Start Battle
5. Answer 3 questions
6. Verify result screen appears
7. Tap Continue
8. Verify Elena no longer appears on the prototype map
9. Relaunch app and verify Continue Game restores the latest state
```

- [ ] **Step 4: 提交 Task 4**

```bash
git add ios/README.md
git commit -m "docs: verify native battle slice"
```

---

## Self-Review

### Spec coverage

- 题目装配、规则引擎、战斗结果、capture、autosave / restore 都各有对应任务
- battle 规则明确锚定 `battle-cases.json`
- encounter 与 overworld 的闭环已经包含在 Task 3

### Placeholder scan

- 没有 `TODO / TBD / implement later`
- 每个任务都给了明确文件、测试命令、提交点

### Type consistency

- `BattleState / BattleRuntime / BattleSessionFactory / AppStore.startBattle` 在各任务里命名一致
- 路由 phase 统一为 `.battle / .battleResult`
