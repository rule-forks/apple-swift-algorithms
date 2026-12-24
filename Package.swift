// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "apple-swift-algorithms",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Algorithms", targets: ["Algorithms"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/collection", branch: "main"),
        .package(url: "https://github.com/rule-codes/exponential", branch: "main"),
        .package(url: "https://github.com/rule-codes/sequence", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Algorithms",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Collection", package: "collection"),
                .product(name: "Exponential", package: "exponential"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "SwiftAlgorithmsTests",
            dependencies: [
                .target(name: "Algorithms")
            ],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "Algorithms Fork Tests",
            dependencies: [
                .target(name: "Algorithms")
            ],
            path: "Fork Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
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
