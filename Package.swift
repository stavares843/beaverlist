// swift-tools-version:5.9
import PackageDescription

let package = Package(
  name: "Beaverlist",
  platforms: [.iOS(.v16), .macOS(.v12)],
  products: [
    .library(name: "BeaverlistCases", targets: ["BeaverlistCases"])
  ],
  targets: [
    .target(
      name: "BeaverlistCases",
      path: ".",
      sources: ["Shared"],
      resources: [.copy("Cases")]
    ),
    .testTarget(
      name: "BeaverlistCasesTests",
      dependencies: ["BeaverlistCases"],
      path: "Tests/BeaverlistCasesTests"
    ),
  ]
)
