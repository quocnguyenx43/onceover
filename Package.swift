// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Onceover",
    platforms: [.macOS("26.0")],
    targets: [
        // The Rust library is built by scripts/build-harper.sh into build/harper/libonceover_harper.a
        .target(name: "HarperBridge", publicHeadersPath: "include"),
        .target(name: "OnceoverCore", dependencies: ["HarperBridge"], linkerSettings: [.unsafeFlags(["-Lbuild/harper"]), .linkedLibrary("onceover_harper"), .linkedLibrary("sqlite3")]),
        .executableTarget(name: "Onceover", dependencies: ["OnceoverCore"]),
        .testTarget(name: "OnceoverCoreTests", dependencies: ["OnceoverCore"]),
    ],
    swiftLanguageModes: [.v5]
)
