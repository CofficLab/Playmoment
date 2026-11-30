import Foundation

/// 游戏插件贡献的界面载体。
///
/// 同一份游戏内容可以只出现在桌面入口栏、只出现在 iOS 游戏库，或两端都出现；
/// 由插件在安装时显式声明，宿主不再假设「macOS 有，iOS 就有」。
public struct GameSurface: OptionSet, Sendable {
    public let rawValue: Int

    public init(rawValue: Int) {
        self.rawValue = rawValue
    }

    /// macOS 工作台左侧竖栏入口。
    public static let activityBar = GameSurface(rawValue: 1 << 0)
    /// iOS 游戏库卡片与推入式游戏页。
    public static let mobileLibrary = GameSurface(rawValue: 1 << 1)

    public static let all: GameSurface = [.activityBar, .mobileLibrary]
}