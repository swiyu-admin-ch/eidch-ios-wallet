// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "BITMedia",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "BITMedia",
      targets: ["BITMedia"]),
  ],
  dependencies: [
    .package(path: "../BITEntities"),
    .package(path: "../../Platforms/BITCore"),
    .package(path: "../../Platforms/BITDataStore"),
    .package(url: "https://github.com/hmlongco/Factory", exact: "3.4.0"),
    .package(url: "https://github.com/realm/realm-swift", exact: "20.0.5"),
    .package(url: "https://github.com/Matejkob/swift-spyable", exact: "0.9.0"),
  ],
  targets: [
    .target(
      name: "BITMedia",
      dependencies: [
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "BITDataStore", package: "BITDataStore"),
        .product(name: "BITEntities", package: "BITEntities"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "RealmSwift", package: "realm-swift"),
        .product(name: "Spyable", package: "swift-spyable"),
      ]),
    .testTarget(
      name: "BITMediaTests",
      dependencies: [
        "BITMedia",
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "BITDataStore", package: "BITDataStore"),
        .product(name: "BITEntities", package: "BITEntities"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "FactoryTesting", package: "Factory"),
        .product(name: "RealmSwift", package: "realm-swift"),
      ]),
  ])
