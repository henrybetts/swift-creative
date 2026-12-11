// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "swift-creative",
    platforms: [.macOS(.v14)],
    products: [
        .library(
            name: "Creative",
            targets: ["Creative"]),
    ],
    dependencies: [
        .package(url: "https://github.com/henrybetts/swift-webgpu.git", branch: "generate-webgpu-official"),
        .package(url: "https://github.com/apple/swift-numerics", from: "1.0.0"),
    ],
    targets: [
        .systemLibrary(
            name: "CGLFW",
            pkgConfig: "glfw3",
            providers: [
                .brew(["glfw"])]),
        .target(
            name: "Clibtess2",
            path: "Sources/Clibtess2",
            sources: ["Source"],
            publicHeadersPath: "Include",
            cSettings: [.define("NDEBUG")]),
        .target(
            name: "Cwuffs",
            sources: ["wuffs.c"]),
        .target(
            name: "Creative",
            dependencies: [
                "CGLFW",
                "Clibtess2",
                "Cwuffs",
                .product(name: "WebGPU", package: "swift-webgpu"),
                .product(name: "RealModule", package: "swift-numerics")
            ],
            exclude: ["Math/Vector.swift.gyb", "Math/Point.swift.gyb", "Math/Size.swift.gyb", "Math/Matrix.swift.gyb"]),
        .executableTarget(
            name: "WindowDemo",
            dependencies: ["Creative"],
            path: "Examples/WindowDemo"),
        .executableTarget(
            name: "ShapesDemo",
            dependencies: ["Creative"],
            path: "Examples/ShapesDemo"),
        .testTarget(
            name: "CreativeTests",
            dependencies: [
                "Creative",
                .product(name: "WebGPU", package: "swift-webgpu"),
                .product(name: "RealModule", package: "swift-numerics"),
            ],
            exclude: ["Math/VectorTests.swift.gyb", "Math/PointTests.swift.gyb", "Math/SizeTests.swift.gyb", "Math/MatrixTests.swift.gyb"],
            resources: [.copy("Image/Fixtures")]
        ),
    ]
)
