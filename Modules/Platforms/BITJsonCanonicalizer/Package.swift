// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "BITJsonCanonicalizer",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "BITJsonCanonicalizer",
      targets: ["BITJsonCanonicalizer"]),
  ],
  dependencies: [
    .package(path: "../BITCore"),
    .package(url: "https://github.com/Matejkob/swift-spyable", exact: "0.9.0"),
    .package(url: "https://github.com/hmlongco/Factory", exact: "3.4.0"),
  ],
  targets: [
    .target(
      name: "BITJsonCanonicalizer",
      dependencies: [
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "Spyable", package: "swift-spyable"),
        .product(name: "FactoryKit", package: "Factory"),
      ]),
    .testTarget(
      name: "BITJsonCanonicalizerTests",
      dependencies: ["BITJsonCanonicalizer"],
      resources: [.process("Resources")]),
  ])
