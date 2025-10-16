// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SwiftConcurrencyPlaybook",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "SharedNetworking", targets: ["SharedNetworking"]),
        .library(name: "AsyncAwaitDemo", targets: ["AsyncAwaitDemo"]),
        .library(name: "CombineDemo", targets: ["CombineDemo"])
    ],
    targets: [
        .target(name: "SharedNetworking", dependencies: [], path: "Sources/SharedNetworking"),
        .target(name: "AsyncAwaitDemo", dependencies: ["SharedNetworking"], path: "Sources/AsyncAwaitDemo"),
        .target(name: "CombineDemo", dependencies: ["SharedNetworking"], path: "Sources/CombineDemo"),
        .testTarget(name: "AsyncAwaitDemoTests", dependencies: ["AsyncAwaitDemo"], path: "Tests/AsyncAwaitDemoTests"),
        .testTarget(name: "CombineDemoTests", dependencies: ["CombineDemo"], path: "Tests/CombineDemoTests")
    ]
)

