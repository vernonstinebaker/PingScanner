// swift-tools-version:5.8
import PackageDescription

let package = Package(
    name: "ping-cli",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "ping-cli", targets: ["PingCLI"]),
    ],
    dependencies: [
        .package(url: "http://orangepi:3000/vds/SimplePingKit.git", exact: "1.0.0"),
    ],
    targets: [
        .executableTarget(
            name: "PingCLI",
            dependencies: ["SimplePingKit"]
        ),
    ]
)
