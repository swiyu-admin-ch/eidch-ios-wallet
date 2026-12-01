// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "BITBackup",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "BITBackup",
      targets: ["BITBackup"]),
  ],
  dependencies: [
    .package(path: "../BITAppAuth"),
    .package(path: "../BITEntities"),
    .package(path: "../../Platforms/BITAnalytics"),
    .package(path: "../../Platforms/BITCore"),
    .package(path: "../../Platforms/BITDataStore"),
    .package(path: "../../Platforms/BITL10n"),
    .package(path: "../../Platforms/BITTheming"),
    .package(url: "https://github.com/hmlongco/Factory", exact: "3.4.0"),
    .package(url: "https://github.com/hmlongco/Navigator", exact: "2.0.2"),
    .package(url: "https://github.com/realm/realm-swift", exact: "20.0.5"),
    .package(url: "https://github.com/Matejkob/swift-spyable", exact: "0.9.0"),
  ],
  targets: [
    .target(
      name: "BITBackup",
      dependencies: [
        .product(name: "BITAnalytics", package: "BITAnalytics"),
        .product(name: "BITAppAuth", package: "BITAppAuth"),
        .product(name: "BITEntities", package: "BITEntities"),
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "BITDataStore", package: "BITDataStore"),
        .product(name: "BITL10n", package: "BITL10n"),
        .product(name: "BITTheming", package: "BITTheming"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "NavigatorUI", package: "Navigator"),
        .product(name: "Spyable", package: "swift-spyable"),
      ],
      resources: [.process("Resources")]),
    .testTarget(
      name: "BITBackupTests",
      dependencies: [
        "BITBackup",
        .product(name: "BITAnalytics", package: "BITAnalytics"),
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "BITDataStore", package: "BITDataStore"),
        .product(name: "BITEntities", package: "BITEntities"),
        .product(name: "BITL10n", package: "BITL10n"),
        .product(name: "BITTestingCore", package: "BITCore"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "FactoryTesting", package: "Factory"),
        .product(name: "RealmSwift", package: "realm-swift"),
      ]),
  ])
