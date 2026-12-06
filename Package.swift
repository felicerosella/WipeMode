// swift-tools-version:5.9
// SPDX-License-Identifier: Apache-2.0
import PackageDescription

let package = Package(
    name: "WipeMode",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "WipeModeCore"),
        .executableTarget(name: "WipeMode", dependencies: ["WipeModeCore"]),
        .testTarget(name: "WipeModeCoreTests", dependencies: ["WipeModeCore"]),
    ]
)
