// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "BITOpenID",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "BITOpenID",
      targets: ["BITOpenID"]),
  ],
  dependencies: [
    .package(path: "../BITAppAttestation"),
    .package(path: "../BITAppAuth"),
    .package(path: "../../Platforms/BITCore"),
    .package(path: "../../Platforms/BITCrypto"),
    .package(path: "../../Platforms/BITSdJWT"),
    .package(path: "../../Platforms/BITJWT"),
    .package(path: "../../Platforms/BITJsonCanonicalizer"),
    .package(path: "../../Platforms/BITLocalAuthentication"),
    .package(path: "../../Platforms/BITVault"),
    .package(path: "../../Platforms/BITNetworking"),
    .package(path: "../../Platforms/BITAnyCredentialFormat"),
    .package(path: "../../Platforms/BITClaimsPathPointer"),
    .package(path: "../../Platforms/BITAnalytics"),
    .package(path: "../../Platforms/BITSwiyuSharedKMP"),
    .package(path: "../BITOca"),
    .package(url: "https://github.com/hmlongco/Factory", exact: "3.4.0"),
    .package(url: "https://github.com/Matejkob/swift-spyable", exact: "0.9.0"),
    .package(path: "../../Platforms/BITRustFFI"),
  ],
  targets: [
    .target(
      name: "BITOpenID",
      dependencies: [
        .product(name: "BITAppAuth", package: "BITAppAuth"),
        .product(name: "BITAppAttestation", package: "BITAppAttestation"),
        .product(name: "BITJWT", package: "BITJWT"),
        .product(name: "BITJsonCanonicalizer", package: "BITJsonCanonicalizer"),
        .product(name: "BITVault", package: "BITVault"),
        .product(name: "BITSdJWT", package: "BITSdJWT"),
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "BITAnalytics", package: "BITAnalytics"),
        .product(name: "BITCrypto", package: "BITCrypto"),
        .product(name: "BITNetworking", package: "BITNetworking"),
        .product(name: "BITAnyCredentialFormat", package: "BITAnyCredentialFormat"),
        .product(name: "BITClaimsPathPointer", package: "BITClaimsPathPointer"),
        .product(name: "BITSwiyuSharedKMP", package: "BITSwiyuSharedKMP"),
        .product(name: "Spyable", package: "swift-spyable"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "BITOca", package: "BITOca"),
        .product(name: "JsonSchemaValidator", package: "BITRustFFI"),
      ],
      resources: [.process("Resources")],
      swiftSettings: [.define("DEBUG", .when(configuration: .debug))]),
    .testTarget(
      name: "BITOpenIDTests",
      dependencies: [
        "BITOpenID",
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "BITAppAttestation", package: "BITAppAttestation"),
        .product(name: "BITAppAuth", package: "BITAppAuth"),
        .product(name: "BITLocalAuthentication", package: "BITLocalAuthentication"),
        .product(name: "BITTestingCore", package: "BITCore"),
        .product(name: "BITAnyCredentialFormat", package: "BITAnyCredentialFormat"),
        .product(name: "BITClaimsPathPointer", package: "BITClaimsPathPointer"),
        .product(name: "BITSdJWT", package: "BITSdJWT"),
        .product(name: "BITJWT", package: "BITJWT"),
        .product(name: "BITSwiyuSharedKMP", package: "BITSwiyuSharedKMP"),
        .product(name: "JsonSchemaValidator", package: "BITRustFFI"),
        .product(name: "FactoryTesting", package: "Factory"),
      ],
      swiftSettings: [.define("DEBUG", .when(configuration: .debug))]),
  ])
