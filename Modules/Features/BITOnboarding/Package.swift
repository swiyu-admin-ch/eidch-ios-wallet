// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "BITOnboarding",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "BITOnboarding",
      targets: ["BITOnboarding"]),
  ],
  dependencies: [
    .package(url: "https://github.com/hmlongco/Factory", exact: "3.4.0"),
    .package(path: "../../Platforms/BITL10n"),
    .package(path: "../../Platforms/BITCore"),
    .package(path: "../../Platforms/BITTheming"),
    .package(path: "../../Platforms/BITAnalytics"),
    .package(path: "../BITSettings"),
    .package(path: "../BITAppAuth"),
    .package(path: "../../Platforms/BITDataStore"),
    .package(path: "../BITActivity"),
    .package(url: "https://github.com/hmlongco/Navigator", exact: "2.0.2"),
    .package(url: "https://github.com/Matejkob/swift-spyable", exact: "0.9.0"),
  ],
  targets: [
    .target(
      name: "BITOnboarding",
      dependencies: [
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "BITL10n", package: "BITL10n"),
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "BITAnalytics", package: "BITAnalytics"),
        .product(name: "BITAppAuth", package: "BITAppAuth"),
        .product(name: "BITDataStore", package: "BITDataStore"),
        .product(name: "BITActivity", package: "BITActivity"),
        .product(name: "BITSettings", package: "BITSettings"),
        .product(name: "BITTheming", package: "BITTheming"),
        .product(name: "NavigatorUI", package: "Navigator"),
        .product(name: "Spyable", package: "swift-spyable"),
      ],
      resources: [.process("Resources")]),
    .testTarget(
      name: "BITOnboardingTests",
      dependencies: [
        "BITOnboarding",
        .product(name: "BITCore", package: "BITCore"),
        .product(name: "BITDataStore", package: "BITDataStore"),
        .product(name: "BITTestingCore", package: "BITCore"),
        .product(name: "FactoryTesting", package: "Factory"),
      ]),
  ])
