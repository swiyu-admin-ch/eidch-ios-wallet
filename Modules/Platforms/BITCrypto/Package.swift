// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "BITCrypto",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "BITCrypto",
      targets: ["BITCrypto"]),
  ],
  dependencies: [
    .package(path: "../../Platforms/BITCore"),
    .package(url: "https://github.com/Matejkob/swift-spyable", exact: "0.9.0"),
    .package(url: "https://github.com/krzyzanowskim/CryptoSwift", exact: "1.8.4"),
    .package(url: "https://github.com/amosavian/JWSETKit", exact: "2.2.0"),
    .package(url: "https://github.com/hmlongco/Factory", exact: "3.4.0"),
  ],
  targets: [
    .target(
      name: "BITCrypto",
      dependencies: [
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "Spyable", package: "swift-spyable"),
        .product(name: "CryptoSwift", package: "CryptoSwift"),
        .product(name: "JWSETKit", package: "JWSETKit"),
        .product(name: "FactoryKit", package: "Factory"),
      ],
      resources: [.process("Resources")],
      swiftSettings: [
        .define("DEBUG", .when(configuration: .debug)),
      ]),
    .testTarget(
      name: "BITCryptoTests",
      dependencies: [
        "BITCrypto",
        .product(name: "BITTestingCore", package: "BITCore"),
        .product(name: "JWSETKit", package: "JWSETKit"),
        .product(name: "FactoryTesting", package: "Factory"),
      ],
      swiftSettings: [
        .define("DEBUG", .when(configuration: .debug)),
      ]),
  ])
