// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "typesetting",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [
        .library(name: "Typesetting", targets: ["Typesetting"]),
        .library(name: "Typesetting File", targets: ["Typesetting File"]),
    ],
    traits: [
        .trait(name: "File", description: "Typesetting File: a font read from a file through swift-file-system")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/angle", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/direction", branch: "main"),
        .package(url: "https://github.com/rule-codes/geometry", branch: "main", traits: ["Affine"]),
        .package(url: "https://github.com/rule-codes/matrix", branch: "main"),
        .package(url: "https://github.com/rule-codes/numeric", branch: "main"),
        .package(url: "https://github.com/rule-codes/vector", branch: "main"),
        .package(url: "https://github.com/rule-codes/path", branch: "main"),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-14496-22", branch: "main"),
        .package(url: "https://github.com/rule-codes/layout", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Typesetting",
            dependencies: [
                .product(name: "Angle", package: "angle"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Direction", package: "direction"),
                .product(name: "Geometry", package: "geometry"),
                .product(name: "ISO 14496-22", package: "iso-14496-22"),
                .product(name: "Layout", package: "layout"),
                .product(name: "Matrix", package: "matrix"),
                .product(name: "Numeric", package: "numeric"),
                .product(name: "Vector", package: "vector"),
            ]
        ),
        .target(
            name: "Typesetting File",
            dependencies: [
                .target(name: "Typesetting"),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["File"])),
                .product(name: "ISO 14496-22", package: "iso-14496-22", condition: .when(traits: ["File"])),
                .product(name: "Path", package: "path", condition: .when(traits: ["File"])),
            ]
        ),
        .testTarget(
            name: "Typesetting Tests",
            dependencies: [
                .target(name: "Typesetting"),
                .target(name: "Typesetting File"),
                .product(name: "File System Test Support", package: "file-system", condition: .when(traits: ["File"])),
                .product(name: "ISO 14496-22 Test Support", package: "iso-14496-22"),
                .product(name: "Numeric", package: "numeric"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions", condition: .when(traits: ["File"])),
                .product(name: "Vector", package: "vector"),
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
