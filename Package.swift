// swift-tools-version:5.6

import PackageDescription

let package = Package(
  name: "Moon",
  platforms: [
    .macOS(.v12),
    .iOS(.v15),
  ],
  products: [
    .library(
      name: "Moon",
      targets: ["Moon"]
    ),
  ],
  dependencies: [
    .package(url: "https://github.com/jectivex/JXKit", revision: "733bc1f"),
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
