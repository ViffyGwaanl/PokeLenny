// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PokeLennyPersistence",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "PokeLennyPersistence", targets: ["PokeLennyPersistence"])
    ],
    dependencies: [
        .package(path: "../PokeLennyDomain")
    ],
    targets: [
        .target(name: "PokeLennyPersistence", dependencies: ["PokeLennyDomain"]),
        .testTarget(name: "PokeLennyPersistenceTests", dependencies: ["PokeLennyPersistence", "PokeLennyDomain"])
    ]
)
