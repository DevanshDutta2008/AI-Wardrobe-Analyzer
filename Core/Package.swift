// swift-tools-version: 5.9
import PackageDescription

// The "brain" of the app. It has no iPhone screens in it, so it runs on Windows too.
let package = Package(
    name: "AlmirahCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "AlmirahCore", targets: ["AlmirahCore"]),
    ],
    targets: [
        .target(name: "AlmirahCore"),
        .executableTarget(name: "TryIt", dependencies: ["AlmirahCore"]),
        .testTarget(name: "AlmirahCoreTests", dependencies: ["AlmirahCore"]),
    ]
)
