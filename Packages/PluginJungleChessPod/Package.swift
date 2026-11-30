// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PluginJungleChessPod",
    defaultLocalization: "en",
    platforms: [
        .macOS(.v15),
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "PluginJungleChessPod",
            targets: ["PluginJungleChessPod"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/lumi-softworks/LumiKernel.git", from: "1.1.1"),
        .package(url: "https://github.com/lumi-softworks/LumiUI.git", from: "1.18.1"),
        .package(url: "https://github.com/lumi-softworks/LumiProviders.git", from: "1.26.0"),
        .package(path: "../GameActivityKit"),
    ],
    targets: [
        .target(
            name: "PluginJungleChessPod",
            dependencies: [
                .product(name: "KernelCore", package: "LumiKernel"),
                .product(name: "GameActivityKit", package: "GameActivityKit"),
                .product(name: "LumiUI", package: "LumiUI"),
                .product(name: "ProviderContentView", package: "LumiProviders"),
                .product(name: "ProviderToolbar", package: "LumiProviders"),
            ],
            resources: [
                .copy("Resources/Pieces"),
                .copy("Resources/Cells")
            ]
        ),
        .testTarget(
            name: "PluginJungleChessPodTests",
            dependencies: ["PluginJungleChessPod"],
            path: "Tests/PluginJungleChessPodTests"
        ),
    ]
)