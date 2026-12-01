// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "BITAppAttestation",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "BITAppAttestation",
      targets: ["BITAppAttestation"]),
  ],
  dependencies: [
    .package(path: "../BITEntities"),
    .package(path: "../BITAppInfo"),
    .package(path: "../../Platforms/BITJWT"),
    .package(path: "../../Platforms/BITJsonCanonicalizer"),
    .package(path: "../../Platforms/BITCore"),
    .package(path: "../../Platforms/BITCrypto"),
    .package(path: "../../Platforms/BITDataStore"),
    .package(path: "../../Platforms/BITNetworking"),
    .package(url: "https://github.com/hmlongco/Factory", exact: "3.4.0"),
  ],
  targets: [
    .target(
      name: "BITAppAttestation",
      dependencies: [
        .product(name: "BITJWT", package: "BITJWT"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "BITCrypto", package: "BITCrypto"),
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "BITEntities", package: "BITEntities"),
        .product(name: "BITDataStore", package: "BITDataStore"),
        .product(name: "BITNetworking", package: "BITNetworking"),
        .product(name: "BITAppInfo", package: "BITAppInfo"),
        .product(name: "BITJsonCanonicalizer", package: "BITJsonCanonicalizer"),
      ],
      resources: [.process("Resources")]),
    .testTarget(
      name: "BITAppAttestationTests",
      dependencies: [
        "BITAppAttestation",
        .product(name: "BITTestingCore", package: "BITCore"),
        .product(name: "FactoryTesting", package: "Factory"),
      ]),
  ])
