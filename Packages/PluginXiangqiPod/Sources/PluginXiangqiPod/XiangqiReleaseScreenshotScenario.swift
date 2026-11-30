import Foundation

struct XiangqiReleaseScreenshotScenario: Equatable {
    enum Platform: String {
        case macOS = "macos"
        case iPad = "ipad"
        case iPhone = "iphone"
    }

    enum Scene: String {
        case mainBoard
        case endgame
        case lessonReward
        case parentChild
        case lessonFlow
        case growthRecord
    }

    let platform: Platform
    let index: Int
    let scene: Scene

    static func parse(arguments: [String]) -> XiangqiReleaseScreenshotScenario? {
        guard let platformValue = value(after: "--screenshot-platform", in: arguments),
              let indexValue = value(after: "--screenshot-index", in: arguments),
              let platform = Platform(rawValue: platformValue.lowercased()),
              let index = Int(indexValue),
              let scene = scene(platform: platform, index: index) else {
            return nil
        }

        return XiangqiReleaseScreenshotScenario(platform: platform, index: index, scene: scene)
    }

    static func current() -> XiangqiReleaseScreenshotScenario? {
        parse(arguments: ProcessInfo.processInfo.arguments)
    }

    private static func value(after flag: String, in arguments: [String]) -> String? {
        guard let index = arguments.firstIndex(of: flag),
              arguments.indices.contains(index + 1) else {
            return nil
        }
        return arguments[index + 1]
    }

    private static func scene(platform: Platform, index: Int) -> Scene? {
        switch (platform, index) {
        case (.macOS, 1), (.iPad, 1), (.iPhone, 1):
            return .mainBoard
        case (.macOS, 2):
            return .endgame
        case (.macOS, 3):
            return .growthRecord
        case (.iPad, 2):
            return .lessonReward
        case (.iPad, 3):
            return .parentChild
        case (.iPhone, 2):
            return .lessonFlow
        case (.iPhone, 3):
            return .growthRecord
        default:
            return nil
        }
    }
}
