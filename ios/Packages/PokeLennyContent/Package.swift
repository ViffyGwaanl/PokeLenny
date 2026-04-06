// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PokeLennyContent",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "PokeLennyContent", targets: ["PokeLennyContent"])
    ],
    targets: [
        .target(name: "PokeLennyContent"),
        .testTarget(name: "PokeLennyContentTests", dependencies: ["PokeLennyContent"])
    ]
)
