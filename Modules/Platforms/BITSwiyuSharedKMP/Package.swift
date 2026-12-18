// swift-tools-version: 6.3

import PackageDescription

/// Read by .resources/scripts/build_upstream_frameworks.sh, which downloads and re-links this release.
let kmpVersion = "v0.4.3"
let kmpChecksum = "59f8fd1930c450d3a5c010f436f138eabf2478a9b36ce14ad82b08a426fc58e1"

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
