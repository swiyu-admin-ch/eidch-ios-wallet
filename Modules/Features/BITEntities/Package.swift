// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "BITEntities",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "BITEntities",
      targets: ["BITEntities"]),
  ],
  dependencies: [
    .package(path: "../../Platforms/BITCore"),
    .package(path: "../../Platforms/BITCrypto"),
    .package(url: "https://github.com/hmlongco/Factory", exact: "3.4.0"),
    .package(url: "https://github.com/realm/realm-swift", exact: "20.0.5"),
    .package(url: "https://github.com/Matejkob/swift-spyable", exact: "0.9.0"),
  ],
  targets: [
    .target(
      name: "BITEntities",
      dependencies: [
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "BITCrypto", package: "BITCrypto"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "RealmSwift", package: "realm-swift"),
        .product(name: "Spyable", package: "swift-spyable"),
      ],
      swiftSettings: [
        .define("DEBUG", .when(configuration: .debug)),
      ]),
    .testTarget(
      name: "BITEntitiesTests",
      dependencies: [
        "BITEntities",
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "FactoryTesting", package: "Factory"),
        .product(name: "RealmSwift", package: "realm-swift"),
      ],
      resources: [.process("Resources")],
      swiftSettings: [
        .define("DEBUG", .when(configuration: .debug)),
      ]),
  ])
