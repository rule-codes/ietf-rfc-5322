// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-5322",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "IETF RFC 5322",
            targets: ["IETF RFC 5322"]
        ),
        .library(
            name: "IETF RFC 5322 Foundation Integration",
            targets: ["IETF RFC 5322 Foundation Integration"]
        ),
        .library(
            name: "IETF RFC 5322 ISO 8601",
            targets: ["IETF RFC 5322 ISO 8601"]
        ),
    ],
    traits: [
        .trait(name: "Coder", description: "Wire coders for RFC 5322 types"),
        .trait(name: "ISO_8601", description: "Conversions between RFC 5322 and ISO 8601 date-times"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8601-1", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/ietf-rfc-1123",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/standard-library-extensions",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/time",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/calendar",
            branch: "main",
            traits: ["Gregorian"]
        ),
        .package(
            url: "https://github.com/rule-codes/ascii",
            branch: "main",
            traits: [
                .trait(name: "Coder", condition: .when(traits: ["Coder"])),
                .trait(name: "Parser", condition: .when(traits: ["Coder"])),
                .trait(name: "Serializer", condition: .when(traits: ["Coder"])),
            ]
        ),
        .package(
            url: "https://github.com/rule-codes/incits-4",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/binary",
            branch: "main",
            traits: [.trait(name: "Serializer", condition: .when(traits: ["Coder"]))]
        ),
        .package(
            url: "https://github.com/rule-codes/coder",
            branch: "main",
            traits: [
                .trait(name: "Carrier", condition: .when(traits: ["Coder"])),
                .trait(name: "Checkpoint", condition: .when(traits: ["Coder"])),
                .trait(name: "Choice", condition: .when(traits: ["Coder"])),
                .trait(name: "Either", condition: .when(traits: ["Coder"])),
                .trait(name: "IteratorLeaves", condition: .when(traits: ["Coder"])),
                .trait(name: "Map", condition: .when(traits: ["Coder"])),
                .trait(name: "Pair", condition: .when(traits: ["Coder"])),
                .trait(name: "Predicate", condition: .when(traits: ["Coder"])),
                .trait(name: "Repetition", condition: .when(traits: ["Coder"])),
                .trait(name: "Skip", condition: .when(traits: ["Coder"])),
            ]
        ),
        .package(url: "https://github.com/rule-codes/cursor", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/parser",
            branch: "main",
            traits: [
                .trait(name: "Always", condition: .when(traits: ["Coder"])),
                .trait(name: "Append", condition: .when(traits: ["Coder"])),
                .trait(name: "Choice", condition: .when(traits: ["Coder"])),
                .trait(name: "Either", condition: .when(traits: ["Coder"])),
                .trait(name: "Iterator", condition: .when(traits: ["Coder"])),
                .trait(name: "IteratorLeaves", condition: .when(traits: ["Coder"])),
                .trait(name: "Map", condition: .when(traits: ["Coder"])),
                .trait(name: "Pair", condition: .when(traits: ["Coder"])),
                .trait(name: "Predicate", condition: .when(traits: ["Coder"])),
                .trait(name: "Product", condition: .when(traits: ["Coder"])),
                .trait(name: "Repetition", condition: .when(traits: ["Coder"])),
                .trait(name: "Skip", condition: .when(traits: ["Coder"])),
            ]
        ),
        .package(
            url: "https://github.com/rule-codes/serializer",
            branch: "main",
            traits: [
                .trait(name: "Either", condition: .when(traits: ["Coder"])),
                .trait(name: "Map", condition: .when(traits: ["Coder"])),
                .trait(name: "Pair", condition: .when(traits: ["Coder"])),
                .trait(name: "Repetition", condition: .when(traits: ["Coder"])),
            ]
        ),
    ],
    targets: [
        .target(
            name: "IETF RFC 5322",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
                .product(name: "Time", package: "time"),
                .product(name: "Calendar", package: "calendar"),
                .product(name: "Calendar Gregorian", package: "calendar"),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "ASCII Grammar", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "INCITS 4", package: "incits-4"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
                .product(name: "Cursor", package: "cursor"),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Coder"])),
                .product(name: "Serializer", package: "serializer", condition: .when(traits: ["Coder"])),
                .product(name: "Binary", package: "binary", condition: .when(traits: ["Coder"])),
            ]
        ),
        .target(
            name: "IETF RFC 5322 Foundation Integration",
            dependencies: [
                .target(name: "IETF RFC 5322"),
                .product(name: "Byte", package: "byte"),
            ]
        ),
        .target(
            name: "IETF RFC 5322 ISO 8601",
            dependencies: [
                .target(name: "IETF RFC 5322"),
                .product(name: "ISO 8601-1", package: "iso-8601-1", condition: .when(traits: ["ISO_8601"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["ISO_8601"])),
            ]
        ),
        .testTarget(
            name: "IETF RFC 5322 ISO 8601 Tests",
            dependencies: [
                .target(name: "IETF RFC 5322 ISO 8601"),
                .target(name: "IETF RFC 5322"),
                .product(name: "ISO 8601-1", package: "iso-8601-1", condition: .when(traits: ["ISO_8601"])),
                .product(name: "Time", package: "time"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 5322 Foundation Integration Tests",
            dependencies: [
                .target(name: "IETF RFC 5322"),
                .target(name: "IETF RFC 5322 Foundation Integration"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 5322 Tests",
            dependencies: [
                .target(name: "IETF RFC 5322"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Time", package: "time"),
                .product(name: "Calendar Gregorian", package: "calendar"),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
                .product(name: "Cursor", package: "cursor"),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Coder"])),
                .product(name: "Serializer", package: "serializer", condition: .when(traits: ["Coder"])),
                .product(name: "Binary", package: "binary", condition: .when(traits: ["Coder"])),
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
