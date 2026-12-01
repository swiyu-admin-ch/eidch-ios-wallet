// swift-tools-version: 6.3

import PackageDescription

/// Read by .resources/scripts/build_upstream_frameworks.sh, which downloads and re-links this release.
let kmpVersion = "v0.3.0"
let kmpChecksum = "6fdbffe09abaad86a34b5b0f7906851d584e5748a89750e110811a2efab6ff79"

let package = Package(
  name: "BITSwiyuSharedKMP",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "BITSwiyuSharedKMP",
      targets: ["BITSwiyuShared"]),
  ],
  dependencies: [],
  targets: [
    .target(
      name: "BITSwiyuShared",
      dependencies: ["BITSwiyuSharedKMP"],
      path: "Sources/BITSwiyuShared"),
    .binaryTarget(
      name: "BITSwiyuSharedKMP",
      path: "Upstream/BITSwiyuSharedKMP.xcframework"),
  ])
