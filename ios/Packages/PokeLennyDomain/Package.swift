// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PokeLennyDomain",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "PokeLennyDomain", targets: ["PokeLennyDomain"])
    ],
    targets: [
        .target(name: "PokeLennyDomain"),
        .testTarget(name: "PokeLennyDomainTests", dependencies: ["PokeLennyDomain"])
    ]
)
