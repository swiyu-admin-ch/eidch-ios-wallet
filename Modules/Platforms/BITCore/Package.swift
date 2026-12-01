// swift-tools-version: 6.3
import PackageDescription

let package = Package(
  name: "BITCore",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "BITCore",
      targets: ["BITCore"]),
    .library(
      name: "BITTestingCore",
      targets: ["BITTestingCore"]),
  ],
  dependencies: [
    .package(path: "../../Platforms/BITAnalytics"),
    .package(url: "https://github.com/hmlongco/Factory", exact: "3.4.0"),
    .package(url: "https://github.com/Matejkob/swift-spyable", exact: "0.9.0"),
    .package(url: "https://github.com/Flight-School/AnyCodable", exact: "0.6.7"),
  ],
  targets: [
    .target(
      name: "BITCore",
      dependencies: [
        .product(name: "BITAnalytics", package: "BITAnalytics"),
        .product(name: "Spyable", package: "swift-spyable"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "AnyCodable", package: "AnyCodable"),
      ],
      resources: [
        .process("Resources"),
      ],
      swiftSettings: [
        .define("DEBUG", .when(configuration: .debug)),
      ]),
    .target(
      name: "BITTestingCore",
      dependencies: [
        "BITCore",
        .product(name: "FactoryTesting", package: "Factory"),
      ],
      swiftSettings: [
        .define("DEBUG", .when(configuration: .debug)),
      ]),
    .testTarget(
      name: "BITCoreTests",
      dependencies: ["BITCore", "BITTestingCore"]),
  ])
