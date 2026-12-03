// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "coder",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [
        .library(name: "Coder", targets: ["Coder"]),
        .library(name: "Coder Foundation Integration", targets: ["Coder Foundation Integration"]),
        .library(name: "Coder Test Support", targets: ["Coder Test Support"]),
        .executable(name: "CoderUserRecords", targets: ["User Records Example"]),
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
            name: "IteratorLeaves",
            description: "Approved IteratorLeaves integration",
            enabledTraits: ["Either"]
        ),
    ],
    dependencies: [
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
        .package(url: "https://github.com/rule-codes/carrier", branch: "main"),
        .package(url: "https://github.com/rule-codes/operation", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/iterator",
            branch: "main",
            traits: [.trait(name: "Repetition", condition: .when(traits: ["Repetition"]))]
        ),
    ],
    targets: [
        .target(
            name: "Coder Core",
            dependencies: [
                .product(name: "Parser", package: "parser"),
                .product(name: "Serializer", package: "serializer"),
            ]
        ),
        .target(
            name: "Coder",
            dependencies: [
                .target(name: "Coder Core"),
                .product(name: "Always", package: "always"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Repetition", package: "repetition"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Predicate", package: "predicate"),
                .product(name: "Parser", package: "parser"),
                .product(name: "Serializer", package: "serializer"),
                .product(name: "Either", package: "either"),
                .product(name: "Pair", package: "pair"),
                .product(name: "Skip", package: "skip"),
                .product(name: "Map", package: "map"),
                .product(name: "Optic", package: "optic"),
                .product(name: "Checkpoint", package: "checkpoint"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Operation", package: "operation"),
                .product(name: "Iterator", package: "iterator"),
            ]
        ),
        .target(name: "Coder Foundation Integration", dependencies: [.target(name: "Coder")]),
        .target(
            name: "Coder Test Support",
            dependencies: [.target(name: "Coder")],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Coder Tests",
            dependencies: [
                .target(name: "Coder"), .target(name: "Coder Test Support"),
                .target(name: "User Records Model"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
            ]
        ),
        .target(
            name: "User Records Model",
            dependencies: [.target(name: "Coder")],
            path: "Examples/User Records/Model"
        ),
        .executableTarget(
            name: "User Records Example",
            dependencies: [.target(name: "User Records Model")],
            path: "Examples/User Records/Executable"
        ),
        .testTarget(
            name: "Absorbed swift-byte-coder Byte Coder Tests",
            dependencies: [
                .product(name: "Byte", package: "byte"), .target(name: "Coder"),
                .product(name: "Parser", package: "parser"),
                .product(name: "Serializer", package: "serializer"),
            ],
            path: "Tests/Absorbed/swift-byte-coder/Byte Coder Tests"
        ),
        .testTarget(
            name: "Absorbed swift-string-coder String Coder Tests",
            dependencies: [.product(name: "Byte", package: "byte"), .target(name: "Coder")],
            path: "Tests/Absorbed/swift-string-coder/String Coder Tests"
        ),
        .testTarget(
            name: "Absorbed swift-operation-coder Operation Coder Tests",
            dependencies: [
                .target(name: "Coder"), .product(name: "Operation", package: "operation"),
                .product(name: "Optic", package: "optic"),
                .product(name: "Parser", package: "parser"),
                .product(name: "Serializer", package: "serializer"),
            ],
            path: "Tests/Absorbed/swift-operation-coder/Operation Coder Tests"
        ),
        .testTarget(
            name: "Approved Iterator Coding Tests",
            dependencies: [
                .target(name: "Coder"), .product(name: "Parser", package: "parser"),
                .product(name: "Serializer", package: "serializer"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Either", package: "either"),
            ],
            path: "Tests/Approved Iterator Coding"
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
