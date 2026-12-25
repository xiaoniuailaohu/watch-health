// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WatchHealth",
    platforms: [
        .iOS(.v17),
        .watchOS(.v10),
        .macOS(.v14)
    ],
    products: [
        .library(name: "HealthEngine", targets: ["HealthEngine"])
    ],
    targets: [
        .target(
            name: "HealthEngine",
            path: "Sources/HealthEngine"
        ),
        .testTarget(
            name: "HealthEngineTests",
            dependencies: ["HealthEngine"],
            path: "Tests/HealthEngineTests"
        )
    ]
)
