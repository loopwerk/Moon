// swift-tools-version:5.10

import PackageDescription

let package = Package(
  name: "Moon",
  platforms: [
    .macOS(.v14),
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "Moon",
      targets: ["Moon"]
    ),
  ],
  dependencies: [
    .package(url: "https://github.com/jectivex/JXKit", from: "3.6.0"),
  ],
  targets: [
    .target(
      name: "Moon",
      dependencies: [
        .product(name: "JXKit", package: "JXKit"),
      ],
      resources: [
        .copy("Resources/prism.js"),
      ]
    ),
    .testTarget(
      name: "MoonTests",
      dependencies: ["Moon"]
    ),
  ]
)
