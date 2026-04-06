// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PokeLennyUI",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "PokeLennyUI", targets: ["PokeLennyUI"])
    ],
    dependencies: [
        .package(path: "../PokeLennyDomain"),
        .package(path: "../PokeLennyContent"),
        .package(path: "../PokeLennyPersistence"),
        .package(path: "../PokeLennyAI"),
        .package(path: "../PokeLennyGameKit")
    ],
    targets: [
        .target(
            name: "PokeLennyUI",
            dependencies: [
                "PokeLennyDomain",
                "PokeLennyContent",
                "PokeLennyPersistence",
                "PokeLennyAI",
                "PokeLennyGameKit"
            ]
        ),
        .testTarget(name: "PokeLennyUITests", dependencies: ["PokeLennyUI", "PokeLennyContent", "PokeLennyDomain"])
    ]
)
