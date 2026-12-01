// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "BITAppInfo",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "BITAppInfo",
      targets: ["BITAppInfo"]),
  ],
  dependencies: [
    .package(path: "../BITEntities"),
    .package(path: "../../Platforms/BITCore"),
    .package(path: "../../Platforms/BITAnalytics"),
    .package(path: "../../Platforms/BITDataStore"),
    .package(path: "../../Platforms/BITL10n"),
    .package(path: "../../Platforms/BITTheming"),
    .package(path: "../../Platforms/BITNavigation"),
    .package(path: "../../Platforms/BITNetworking"),
    .package(path: "../../Platforms/BITJWT"),
    .package(url: "https://github.com/hmlongco/Factory", exact: "3.4.0"),
    .package(url: "https://github.com/Matejkob/swift-spyable", exact: "0.9.0"),
    .package(url: "https://github.com/devicekit/DeviceKit.git", exact: "5.7.0"),
  ],
  targets: [
    .target(
      name: "BITAppInfo",
      dependencies: [
        .product(name: "BITEntities", package: "BITEntities"),
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "BITDataStore", package: "BITDataStore"),
        .product(name: "BITL10n", package: "BITL10n"),
        .product(name: "BITNetworking", package: "BITNetworking"),
        .product(name: "BITJWT", package: "BITJWT"),
        .product(name: "BITNavigation", package: "BITNavigation"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "Spyable", package: "swift-spyable"),
        .product(name: "BITTheming", package: "BITTheming"),
        .product(name: "BITAnalytics", package: "BITAnalytics"),
        .product(name: "DeviceKit", package: "DeviceKit"),
      ],
      resources: [.process("Resources")],
      swiftSettings: [
        .define("DEBUG", .when(configuration: .debug)),
      ]),
    .testTarget(
      name: "BITAppInfoTests",
      dependencies: [
        "BITAppInfo",
        .product(name: "BITJWT", package: "BITJWT"),
        .product(name: "BITTestingCore", package: "BITCore"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "FactoryTesting", package: "Factory"),
        .product(name: "Spyable", package: "swift-spyable"),
        .product(name: "DeviceKit", package: "DeviceKit"),
      ],
      swiftSettings: [
        .define("DEBUG", .when(configuration: .debug)),
      ]),
  ])
