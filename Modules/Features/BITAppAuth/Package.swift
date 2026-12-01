// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "BITAppAuth",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "BITAppAuth",
      targets: ["BITAppAuth"]),
  ],
  dependencies: [
    .package(url: "https://github.com/hmlongco/Factory", exact: "3.4.0"),
    .package(url: "https://github.com/Matejkob/swift-spyable", exact: "0.9.0"),
    .package(path: "../../Platforms/BITL10n"),
    .package(path: "../../Platforms/BITCore"),
    .package(path: "../../Platforms/BITCrypto"),
    .package(path: "../../Platforms/BITTheming"),
    .package(path: "../../Platforms/BITVault"),
    .package(path: "../../Platforms/BITLocalAuthentication"),
    .package(path: "../../Platforms/BITNavigation"),
    .package(path: "../../Platforms/BITDataStore"),
    .package(path: "../BITAppInfo"),
    .package(path: "../../Platforms/BITSwiyuSharedKMP"),
  ],
  targets: [
    .target(
      name: "BITAppAuth",
      dependencies: [
        .product(name: "BITL10n", package: "BITL10n"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "BITCrypto", package: "BITCrypto"),
        .product(name: "BITTheming", package: "BITTheming"),
        .product(name: "Spyable", package: "swift-spyable"),
        .product(name: "BITVault", package: "BITVault"),
        .product(name: "BITLocalAuthentication", package: "BITLocalAuthentication"),
        .product(name: "BITNavigation", package: "BITNavigation"),
        .product(name: "BITDataStore", package: "BITDataStore"),
        .product(name: "BITAppInfo", package: "BITAppInfo"),
        .product(name: "BITSwiyuSharedKMP", package: "BITSwiyuSharedKMP"),
      ],
      resources: [.process("Resources")],
      swiftSettings: [
        .define("DEBUG", .when(configuration: .debug)),
      ]),
    .testTarget(
      name: "BITAppAuthTests",
      dependencies: [
        "BITAppAuth",
        .product(name: "BITDataStore", package: "BITDataStore"),
        .product(name: "BITTestingCore", package: "BITCore"),
        .product(name: "FactoryTesting", package: "Factory"),
        .product(name: "BITNavigation", package: "BITNavigation"),
        .product(name: "BITAppInfo", package: "BITAppInfo"),
        .product(name: "BITNavigation", package: "BITNavigation"),
      ],
      swiftSettings: [
        .define("DEBUG", .when(configuration: .debug)),
      ]),
  ])
