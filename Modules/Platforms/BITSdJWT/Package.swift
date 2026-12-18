// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "BITSdJWT",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "BITSdJWT",
      targets: ["BITSdJWT"]),
  ],
  dependencies: [
    .package(path: "../../Platforms/BITCore"),
    .package(path: "../../Platforms/BITJWT"),
    .package(path: "../../Platforms/BITCrypto"),
    .package(path: "../../Platforms/BITAnalytics"),
    .package(path: "../../Platforms/BITClaimsPathPointer"),
    .package(url: "https://github.com/hmlongco/Factory", exact: "3.4.0"),
    .package(url: "https://github.com/Matejkob/swift-spyable", exact: "0.9.0"),
  ],
  targets: [
    .target(
      name: "BITSdJWT",
      dependencies: [
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "BITJWT", package: "BITJWT"),
        .product(name: "BITCrypto", package: "BITCrypto"),
        .product(name: "BITAnalytics", package: "BITAnalytics"),
        .product(name: "BITClaimsPathPointer", package: "BITClaimsPathPointer"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "Spyable", package: "swift-spyable"),
      ],
      resources: [.process("Resources")]),
    .testTarget(
      name: "BITSdJWTTests",
      dependencies: [
        "BITSdJWT",
        "BITAnalytics",
        .product(name: "BITCrypto", package: "BITCrypto"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "FactoryTesting", package: "Factory"),
        .product(name: "BITTestingCore", package: "BITCore"),
        .product(name: "BITClaimsPathPointer", package: "BITClaimsPathPointer"),
      ]),
  ])
