// swift-tools-version: 6.4
import CompilerPluginSupport
import PackageDescription

let package = Package(
    name: "coder",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [
        .library(name: "Coder", targets: ["Coder"]),
        .library(name: "Coder Macros", targets: ["Coder Macros"]),
        .library(name: "Coder Format Macros", targets: ["Coder Format Macros"]),
        .library(name: "Coder Macro Support", targets: ["Coder Macro Support"]),
        .library(name: "Coder Test Support", targets: ["Coder Test Support"]),
    ],
    traits: [
        .trait(
            name: "Choice",
            description: "Classified parser choice coding",
            enabledTraits: ["Checkpoint"]
        ),
        .trait(name: "Always", description: "The infallible Void unit grammar"),
        .trait(name: "Either", description: "Conditional coder construction"),
        .trait(
            name: "Pair",
            description: "Safe structural product composition",
            enabledTraits: ["Either"]
        ),
        .trait(
            name: "Skip",
            description: "Canonical Void grammar composition",
            enabledTraits: ["Either"]
        ),
        .trait(name: "Map", description: "Bidirectional conversion and failure mapping"),
        .trait(
            name: "Optic",
            description: "Optic conversion and explicit case branches",
            enabledTraits: ["Map"]
        ),
        .trait(
            name: "Repetition",
            description: "Bounded, rejection-aware element and separator composition",
            enabledTraits: ["Checkpoint"]
        ),
        .trait(name: "Predicate", description: "Borrowed value validation in both directions"),
        .trait(name: "Checkpoint", description: "Rejection-aware alternatives and repetition"),
        .trait(name: "Byte", description: "swift-serializer's byte literals"),
        .trait(
            name: "Carrier",
            description: "Absorbed Carrier integration",
            enabledTraits: ["Map"]
        ),
        .trait(
            name: "Operation",
            description: "Absorbed Operation integration",
            enabledTraits: ["Optic"]
        ),
        .trait(
            name: "Macros",
            description: "Coder Macros, the Absent and Named markers, and Coder Format Macros, which take swift-syntax"
        ),
        .trait(name: "Syntax", description: "Coder Macro Support, which takes swift-syntax"),
        .trait(
            name: "IteratorLeaves",
            description: "Approved IteratorLeaves integration",
            enabledTraits: ["Either"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/compiler", branch: "main"),
        .package(url: "https://github.com/rule-codes/always", branch: "main"),
        .package(url: "https://github.com/rule-codes/binary", branch: "main"),
        .package(url: "https://github.com/rule-codes/repetition", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/predicate",
            branch: "main",
            traits: [.trait(name: "Always", condition: .when(traits: ["Repetition"]))]
        ),
        .package(
            url: "https://github.com/rule-codes/parser",
            branch: "main",
            traits: [
                .trait(name: "Choice", condition: .when(traits: ["Choice", "Checkpoint"])),
                .trait(name: "IteratorLeaves", condition: .when(traits: ["IteratorLeaves"])),
                .trait(name: "Always", condition: .when(traits: ["Always"])),
                .trait(name: "Predicate", condition: .when(traits: ["Predicate"])),
                .trait(name: "Repetition", condition: .when(traits: ["Repetition"])),
                .trait(
                    name: "Either",
                    condition: .when(traits: ["Either", "IteratorLeaves", "Pair", "Skip"])
                ),
                .trait(name: "Pair", condition: .when(traits: ["Pair"])),
                .trait(name: "Skip", condition: .when(traits: ["Skip"])),
                .trait(
                    name: "Map",
                    condition: .when(traits: ["Map", "Carrier", "Operation", "Optic"])
                ),
                .trait(name: "Optic", condition: .when(traits: ["Optic", "Operation"])),
                .trait(name: "Iterator", condition: .when(traits: ["IteratorLeaves"])),
            ]
        ),
        .package(
            url: "https://github.com/rule-codes/serializer",
            branch: "main",
            traits: [
                .trait(name: "Byte", condition: .when(traits: ["Byte"])),
                .trait(name: "Always", condition: .when(traits: ["Always"])),
                .trait(name: "Repetition", condition: .when(traits: ["Repetition"])),

                .trait(
                    name: "Either",
                    condition: .when(traits: ["Either", "IteratorLeaves", "Pair", "Skip"])
                ),
                .trait(name: "Pair", condition: .when(traits: ["Pair"])),
                .trait(
                    name: "Map",
                    condition: .when(traits: ["Map", "Carrier", "Operation", "Optic"])
                ),
                .trait(name: "Optic", condition: .when(traits: ["Optic", "Operation"])),
            ]
        ),
        .package(url: "https://github.com/rule-codes/either", branch: "main"),
        .package(url: "https://github.com/rule-codes/pair", branch: "main"),
        .package(url: "https://github.com/rule-codes/skip", branch: "main"),
        .package(url: "https://github.com/rule-codes/map", branch: "main"),
        .package(url: "https://github.com/rule-codes/optic", branch: "main"),
        .package(url: "https://github.com/rule-codes/checkpoint", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
        .package(url: "https://github.com/rule-codes/carrier", branch: "main"),
        .package(url: "https://github.com/rule-codes/operation", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/iterator",
            branch: "main",
            traits: [.trait(name: "Repetition", condition: .when(traits: ["Repetition"]))]
        ),
        .package(url: "https://github.com/swiftlang/swift-syntax.git", "604.0.0"..<"605.0.0"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Coder",
            dependencies: [
                .product(name: "Always", package: "always", condition: .when(traits: ["Always"])),
                .product(name: "Binary", package: "binary"),
                .product(
                    name: "Repetition",
                    package: "repetition",
                    condition: .when(traits: ["Repetition"])
                ),
                .product(name: "Cardinal", package: "cardinal"),
                .product(
                    name: "Predicate",
                    package: "predicate",
                    condition: .when(traits: ["Predicate"])
                ),
                .product(name: "Parser", package: "parser"),
                .product(name: "Serializer", package: "serializer"),
                .product(name: "Either", package: "either"),
                .product(name: "Pair", package: "pair", condition: .when(traits: ["Pair"])),
                .product(name: "Skip", package: "skip", condition: .when(traits: ["Skip"])),
                .product(name: "Map", package: "map"),
                .product(name: "Optic", package: "optic"),
                .product(name: "Checkpoint", package: "checkpoint"),
                .product(name: "Byte", package: "byte"),
                .product(
                    name: "Carrier",
                    package: "carrier",
                    condition: .when(traits: ["Carrier"])
                ),
                .product(
                    name: "Operation",
                    package: "operation",
                    condition: .when(traits: ["Operation"])
                ),
                .product(
                    name: "Iterator",
                    package: "iterator",
                    condition: .when(traits: ["IteratorLeaves"])
                ),
            ]
        ),
        .target(
            name: "Coder Macro Support",
            dependencies: [
                .product(name: "SwiftSyntax", package: "swift-syntax", condition: .when(traits: ["Syntax", "Macros"])),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax", condition: .when(traits: ["Syntax", "Macros"])),
                .product(name: "Product Macro", package: "product", condition: .when(traits: ["Syntax", "Macros"])),
            ]
        ),
        .macro(
            name: "Coder Macros Implementation",
            dependencies: [
                .target(name: "Coder Macro Support", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftDiagnostics", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntax", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax", condition: .when(traits: ["Macros"])),
            ]
        ),
        .target(
            name: "Coder Macros",
            dependencies: [
                .target(name: "Coder Macros Implementation")
            ]
        ),
        .target(
            name: "Coder Format Macros",
            dependencies: [
                .target(name: "Coder"),
                .target(name: "Coder Macros Implementation"),
            ]
        ),
        .target(
            name: "Coder Test Support",
            dependencies: [
                .target(name: "Coder"),
                .product(name: "Cardinal", package: "cardinal"),
            ]
        ),
        .testTarget(
            name: "Coder Format Macros Tests",
            dependencies: [
                .target(name: "Coder"),
                .target(name: "Coder Macros"),
                .target(name: "Coder Format Macros"),
                .target(name: "Coder Macros Implementation"),
                .target(name: "Coder Test Support"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "SwiftDiagnostics", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntax", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntaxMacroExpansion", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax", condition: .when(traits: ["Macros"])),
            ]
        ),
        .testTarget(
            name: "Coder Tests",
            dependencies: [
                .target(name: "Coder"),
                .target(name: "Coder Test Support"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(
                    name: "Compiler Test Support",
                    package: "compiler",
                    condition: .when(traits: ["Skip"])
                ),
                .product(name: "Parser", package: "parser"),
                .product(name: "Serializer", package: "serializer"),
                .product(
                    name: "Operation",
                    package: "operation",
                    condition: .when(traits: ["Operation"])
                ),
                .product(name: "Optic", package: "optic"),
                .product(
                    name: "Iterator",
                    package: "iterator",
                    condition: .when(traits: ["IteratorLeaves"])
                ),
                .product(name: "Either", package: "either"),
                .product(
                    name: "Carrier",
                    package: "carrier",
                    condition: .when(traits: ["Carrier"])
                ),
                .product(name: "Skip", package: "skip"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ],
            resources: [.copy("Fixtures")]
        ),
        .testTarget(
            name: "Coder Macro Support Tests",
            dependencies: [
                .target(name: "Coder Macro Support"),
                .product(name: "SwiftDiagnostics", package: "swift-syntax", condition: .when(traits: ["Syntax"])),
                .product(name: "SwiftParser", package: "swift-syntax", condition: .when(traits: ["Syntax"])),
                .product(name: "SwiftSyntax", package: "swift-syntax", condition: .when(traits: ["Syntax"])),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax", condition: .when(traits: ["Syntax"])),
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
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
