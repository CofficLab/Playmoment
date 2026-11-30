// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "GameLogKit",
    platforms: [.macOS(.v14), .iOS(.v17)],
    products: [.library(name: "GameLogKit", targets: ["GameLogKit"])],
    targets: [
        .target(name: "GameLogKit"),
        .testTarget(name: "GameLogKitTests", dependencies: ["GameLogKit"]),
    ],
    // 源码沿用 MagicKit 的 Swift 5 语言模式，保证日志协议逐字迁移后编译行为一致。
    swiftLanguageModes: [.v5]
)
