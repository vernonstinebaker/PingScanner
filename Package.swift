// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PingScannerKit",
    defaultLocalization: "en",
    platforms: [
        .macOS(.v14),
        .iOS(.v17),
        .visionOS(.v1),
    ],
    products: [
        .library(
            name: "PingScannerKit",
            targets: ["PingScannerKit"]
        ),
    ],
    targets: [
        .target(
            name: "PingScannerKit",
            path: "Sources/PingScannerKit"
        ),
        .testTarget(
            name: "PingScannerKitTests",
            dependencies: ["PingScannerKit"],
            path: "Tests/PingScannerKitTests"
        ),
    ]
)
