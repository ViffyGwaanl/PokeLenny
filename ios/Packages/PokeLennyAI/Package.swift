// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PokeLennyAI",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "PokeLennyAI", targets: ["PokeLennyAI"])
    ],
    targets: [
        .target(name: "PokeLennyAI"),
        .testTarget(name: "PokeLennyAITests", dependencies: ["PokeLennyAI"])
    ]
)
