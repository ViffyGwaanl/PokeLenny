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

@Test func contractLoaderSupportsFlattenedBundleResourceLayout() throws {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: tempRoot, withIntermediateDirectories: true)
    try Data(
        #"""
        [
            {"id":"guest-elena-verna","displayName":"Elena Verna","stage":1}
        ]
        """#.utf8
    ).write(to: tempRoot.appendingPathComponent("guests.en.json"))
    try Data("[]".utf8).write(to: tempRoot.appendingPathComponent("guests.zh.json"))
    try Data(
        #"""
        [
            {"stage":1,"guestIDs":["guest-elena-verna"]}
        ]
        """#.utf8
    ).write(to: tempRoot.appendingPathComponent("stages.json"))
    try Data(
        #"""
        [
            {
                "worldIndex":0,
                "key":"large-map",
                "tilesetName":"tiles",
                "tilesKey":"tiles",
                "segmentWidth":40,
                "spawnableTileIDs":[],
                "music":"overworld",
                "layers":{"below":null,"world":"World","above":null,"objects":"Objects"}
            }
        ]
        """#.utf8
    ).write(to: tempRoot.appendingPathComponent("worlds.json"))

    let bundle = try NativeContractLoader(bundleRootURL: tempRoot).load()

    #expect(bundle.guestsEn.count == 1)
    #expect(bundle.stages.count == 1)
    #expect(bundle.worlds.count == 1)
}

@Test func contractLoaderDecodesGuestBattleFields() throws {
    let loader = NativeContractLoader(
        bundleRootURL: URL(fileURLWithPath: "../../Resources/ios-contract", isDirectory: true)
    )

    let bundle = try loader.load()
    let elena = try #require(bundle.guestsEn.first(where: { $0.id == "guest-elena-verna" }))

    #expect(elena.title == "Growth Advisor")
    #expect(elena.avatarPath == "assets/elena-front.webp")
    #expect(elena.episodeURL?.contains("elena-verna") == true)
    #expect(elena.episodeTitle == "Elena Verna")
    #expect(elena.locale == "en")
    #expect(elena.questions.count == 5)
    #expect(elena.questions.first?.prompt.isEmpty == false)
}
