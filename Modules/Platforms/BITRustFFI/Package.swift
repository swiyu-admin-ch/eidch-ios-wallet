// swift-tools-version: 6.3

import PackageDescription

// Read by .resources/scripts/build_upstream_frameworks.sh, which downloads and re-links these releases.
let didResolverVersion = "2.10.1"
let jsonSchemaValidatorVersion = "0.46.4"

let package = Package(
  name: "BITRustFFI",
  platforms: [
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "DidResolver",
      targets: ["DidResolver"]),
    .library(
      name: "JsonSchemaValidator",
      targets: ["JsonSchemaValidator"]),
  ],
  dependencies: [],
  targets: [
    .target(
      name: "DidResolver",
      dependencies: ["DidResolverFFI"],
      path: "Upstream/DidResolver"),
    .target(
      name: "JsonSchemaValidator",
      dependencies: ["jsonschemavalidatorFFI"],
      path: "Upstream/JsonSchemaValidator"),
    .binaryTarget(
      name: "DidResolverFFI",
      path: "Upstream/DidResolverFFI.xcframework"),
    .binaryTarget(
      name: "jsonschemavalidatorFFI",
      path: "Upstream/jsonschemavalidatorFFI.xcframework"),
  ],
  swiftLanguageModes: [.v5])
