// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "Nofy",
  platforms: [.macOS(.v14)],
  products: [
    .library(name: "NofyMediaBridge", type: .dynamic, targets: ["NofyMediaBridge"])
  ],
  targets: [
    .target(
      name: "NofyMediaBridge",
      linkerSettings: [.linkedFramework("CoreFoundation"), .linkedFramework("Foundation")]),
    .target(name: "NofyCore"),
    .executableTarget(name: "Nofy", dependencies: ["NofyCore"]),
    .testTarget(name: "NofyCoreTests", dependencies: ["NofyCore"]),
  ]
)
