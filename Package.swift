// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "PixelPet",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "PixelPet", targets: ["PixelPet"]),
    ],
    targets: [
        .target(
            name: "PixelPet",
            path: "PixelPet",
            exclude: ["PixelPetApp.swift"],
            resources: [.process("Assets.xcassets")]
        ),
        .testTarget(
            name: "PixelPetTests",
            dependencies: ["PixelPet"],
            path: "PixelPetTests"
        ),
    ]
)
