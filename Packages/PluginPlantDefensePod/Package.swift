// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PluginPlantDefensePod",
    defaultLocalization: "en",
    platforms: [
        .macOS(.v14),
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "PluginPlantDefensePod",
            targets: ["PluginPlantDefensePod"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/lumi-softworks/LumiKernel.git", from: "1.1.1"),
        .package(url: "https://github.com/lumi-softworks/LumiProviders.git", from: "1.26.0"),
        .package(path: "../GameActivityKit"),
    ],
    targets: [
        .target(
            name: "PluginPlantDefensePod",
            dependencies: [
                .product(name: "KernelCore", package: "LumiKernel"),
                .product(name: "GameActivityKit", package: "GameActivityKit"),
                .product(name: "ProviderContentView", package: "LumiProviders"),
                .product(name: "ProviderToolbar", package: "LumiProviders"),
            ]
        ),
        .testTarget(
            name: "PluginPlantDefensePodTests",
            dependencies: [
                "PluginPlantDefensePod",
                .product(name: "KernelCore", package: "LumiKernel"),
                .product(name: "ProviderContentView", package: "LumiProviders"),
            ],
            path: "Tests/PluginPlantDefensePodTests"
        ),
    ]
)
