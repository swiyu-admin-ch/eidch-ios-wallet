// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "BITActivity",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "BITActivity",
      targets: ["BITActivity"]),
  ],
  dependencies: [
    .package(path: "../BITEntities"),
    .package(path: "../BITCredentialShared"),
    .package(path: "../../Platforms/BITClaimsPathPointer"),
    .package(path: "../../Platforms/BITCrypto"),
    .package(path: "../../Platforms/BITJWT"),
    .package(path: "../../Platforms/BITCore"),
    .package(path: "../../Platforms/BITL10n"),
    .package(path: "../../Platforms/BITTheming"),
    .package(path: "../BITOpenID"),
    .package(url: "https://github.com/hmlongco/Factory", exact: "3.4.0"),
    .package(url: "https://github.com/hmlongco/Navigator", exact: "2.0.2"),
    .package(url: "https://github.com/Matejkob/swift-spyable", exact: "0.9.0"),
  ],
  targets: [
    .target(
      name: "BITActivity",
      dependencies: [
        .product(name: "BITEntities", package: "BITEntities"),
        .product(name: "BITCredentialShared", package: "BITCredentialShared"),
        .product(name: "BITClaimsPathPointer", package: "BITClaimsPathPointer"),
        .product(name: "BITCrypto", package: "BITCrypto"),
        .product(name: "BITJWT", package: "BITJWT"),
        .product(name: "BITL10n", package: "BITL10n"),
        .product(name: "BITTheming", package: "BITTheming"),
        .product(name: "BITOpenID", package: "BITOpenID"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "NavigatorUI", package: "Navigator"),
        .product(name: "Spyable", package: "swift-spyable"),
      ],
      resources: [.process("Resources")]),
    .testTarget(
      name: "BITActivityTests",
      dependencies: [
        "BITActivity",
        .product(name: "BITClaimsPathPointer", package: "BITClaimsPathPointer"),
        .product(name: "BITCrypto", package: "BITCrypto"),
        .product(name: "BITTestingCore", package: "BITCore"),
        .product(name: "FactoryTesting", package: "Factory"),
      ]),
  ])
