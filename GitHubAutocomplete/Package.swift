// swift-tools-version: 6.1

import PackageDescription

let package = Package(
  name: "GitHubAutocomplete",
  platforms: [
    .iOS(.v17),
    .macOS(.v14),
  ],
  products: [
    .library(
      name: "GitHubAutocomplete",
      targets: ["GitHubAutocomplete"]
    ),
  ],
  targets: [
    .target(name: "GitHubAutocomplete"),
    .testTarget(
      name: "GitHubAutocompleteTests",
      dependencies: ["GitHubAutocomplete"]
    ),
  ]
)
