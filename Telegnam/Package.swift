// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Telegnam",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "Telegnam",
            targets: ["Telegnam"]),
    ],
    dependencies: [
        // TDLib - Telegram Database Library
        // Note: TDLib requires manual integration as it's a C++ library
        // For now, we'll use a wrapper or manual implementation
    ],
    targets: [
        .target(
            name: "Telegnam",
            dependencies: [],
            path: "Telegnam"
        )
    ]
)
