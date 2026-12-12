// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "Nofy",
  platforms: [.macOS(.v14)],
  targets: [
    .target(name: "NofyCore"),
    .executableTarget(name: "Nofy", dependencies: ["NofyCore"]),
    .testTarget(name: "NofyCoreTests", dependencies: ["NofyCore"]),
  ]
)
