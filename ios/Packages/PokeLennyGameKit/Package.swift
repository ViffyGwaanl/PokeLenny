// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PokeLennyGameKit",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "PokeLennyGameKit", targets: ["PokeLennyGameKit"])
    ],
    targets: [
        .target(name: "PokeLennyGameKit")
    ]
)
