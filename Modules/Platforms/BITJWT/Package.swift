// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "BITJWT",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "BITJWT",
      targets: ["BITJWT"]),
  ],
  dependencies: [
    .package(path: "../../Platforms/BITCore"),
    .package(path: "../../Platforms/BITAnalytics"),
    .package(path: "../../Platforms/BITCrypto"),
    .package(path: "../../Platforms/BITVault"),
    .package(path: "../../Platforms/BITNetworking"),
    .package(path: "../../Platforms/BITRustFFI"),
    .package(url: "https://github.com/hmlongco/Factory", exact: "3.4.0"),
    .package(url: "https://github.com/amosavian/JWSETKit", exact: "2.2.0"),
    .package(url: "https://github.com/Matejkob/swift-spyable", exact: "0.9.0"),
  ],
  targets: [
    .target(
      name: "BITJWT",
      dependencies: [
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "BITAnalytics", package: "BITAnalytics"),
        .product(name: "BITCrypto", package: "BITCrypto"),
        .product(name: "BITVault", package: "BITVault"),
        .product(name: "BITNetworking", package: "BITNetworking"),
        .product(name: "DidResolver", package: "BITRustFFI"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "JWSETKit", package: "JWSETKit"),
        .product(name: "Spyable", package: "swift-spyable"),
      ],
      resources: [.process("Resources")],
      swiftSettings: [.define("DEBUG", .when(configuration: .debug))]),
    .testTarget(
      name: "BITJWTTests",
      dependencies: [
        "BITJWT",
        .product(name: "BITCrypto", package: "BITCrypto"),
        .product(name: "BITNetworking", package: "BITNetworking"),
        .product(name: "BITVault", package: "BITVault"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "FactoryTesting", package: "Factory"),
        .product(name: "JWSETKit", package: "JWSETKit"),
        .product(name: "BITTestingCore", package: "BITCore"),
      ]),
  ])
