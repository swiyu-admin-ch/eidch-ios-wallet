// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "BITDeeplink",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "BITDeeplink",
      targets: ["BITDeeplink"]),
  ],
  dependencies: [
    .package(path: "../BITCore"),
    .package(url: "https://github.com/hmlongco/Factory", exact: "3.4.0"),
  ],
  targets: [
    .target(
      name: "BITDeeplink",
      dependencies: [
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "FactoryKit", package: "Factory"),
      ]),
    .testTarget(
      name: "BITDeeplinkTests",
      dependencies: ["BITDeeplink"]),
  ])
