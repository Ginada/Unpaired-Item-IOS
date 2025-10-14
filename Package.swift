// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Unpaired-Item-IOS",
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "Unpaired-Item-IOS",
            targets: ["Unpaired-Item-IOS"]
        ),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "Unpaired-Item-IOS"
        ),
        .testTarget(
            name: "Unpaired-Item-IOSTests",
            dependencies: ["Unpaired-Item-IOS"]
        ),
    ]
)
