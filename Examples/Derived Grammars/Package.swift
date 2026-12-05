// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "derived-grammars",
    platforms: [.macOS(.v27)],
    products: [
        .library(name: "Derived Grammars", targets: ["Derived Grammars"]),
        .executable(name: "DerivedGrammarsExample", targets: ["Derived Grammars Example"]),
    ],
    dependencies: [
        .package(
            path: "../..",
            traits: ["Pair", "Skip", "Map", "Optic", "Checkpoint"]
        ),
        .package(url: "https://github.com/rule-codes/optic", branch: "main"),
    ],
    targets: [
        .target(
            name: "Derived Grammars",
            dependencies: [
                .product(name: "Coder", package: "coder"),
                .product(name: "Optic Isomorphism Macro", package: "optic"),
                .product(name: "Optic Prism Macro", package: "optic"),
            ]
        ),
        .executableTarget(
            name: "Derived Grammars Example",
            dependencies: [.target(name: "Derived Grammars")]
        ),
        .testTarget(
            name: "Derived Grammars Tests",
            dependencies: [
                .target(name: "Derived Grammars"),
                .product(name: "Optic Prism Macro", package: "optic"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableExperimentalFeature("Lifetimes"),
            .enableUpcomingFeature("InferIsolatedConformances"),
        ]
}
