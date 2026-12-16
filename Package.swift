// swift-tools-version: 6.0
// Copyright (c) Meta Platforms, Inc. and affiliates.

// Repository entry point for remote SwiftPM consumers.
// Keep targets and resources aligned with packages/native/apple/Package.swift,
// which the catalog and template projects use for local development.

import PackageDescription

let package = Package(
  name: "AstryxNative",
  defaultLocalization: "en",
  platforms: [.iOS(.v17), .macOS(.v14)],
  products: [
    .library(name: "Astryx", targets: ["Astryx"]),
    .library(name: "AstryxNative", targets: ["AstryxNative"]),
  ],
  targets: [
    .target(name: "AstryxNative", path: "packages/native/apple/Sources/AstryxNative"),
    // Resources holds core's catalog messages per locale, generated.
    .target(
      name: "Astryx",
      dependencies: ["AstryxNative"],
      path: "packages/native/apple/Sources/Astryx",
      resources: [.process("Resources")]
    ),
    .testTarget(name: "AstryxNativeTests", dependencies: ["AstryxNative"], path: "packages/native/apple/Tests/AstryxNativeTests"),
    .testTarget(
      name: "AstryxTests", dependencies: ["Astryx"], path: "packages/native/apple/Tests/AstryxTests",
      // A tiny image that stands in for an app-shipped icon asset.
      resources: [.process("Resources")]
    ),
    .testTarget(
      name: "AstryxScreenshotTests",
      dependencies: ["Astryx"],
      path: "packages/native/apple/Tests/AstryxScreenshotTests"
    ),
  ]
)
