// swift-tools-version: 6.3

import PackageDescription

let package = Package(
  name: "BITQRCode",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "BITQRCode",
      targets: ["BITQRCode"]),
  ],
  dependencies: [
    .package(path: "../BITTheming"),
    .package(url: "https://github.com/hmlongco/Factory", exact: "3.4.0"),
    .package(url: "https://github.com/Matejkob/swift-spyable", exact: "0.9.0"),
  ],
  targets: [
    .target(
      name: "BITQRCode",
      dependencies: [
        .product(name: "BITTheming", package: "BITTheming"),
        .product(name: "FactoryKit", package: "Factory"),
        .product(name: "Spyable", package: "swift-spyable"),
      ]),
  ])
