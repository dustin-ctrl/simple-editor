// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "HeiseiEdit",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "HeiseiEdit", targets: ["HeiseiEdit"])
    ],
    targets: [
        .executableTarget(
            name: "HeiseiEdit",
            path: "Sources/HeiseiEdit"
        ),
        .testTarget(
            name: "HeiseiEditTests",
            dependencies: ["HeiseiEdit"],
            path: "Tests/HeiseiEditTests"
        )
    ]
)
