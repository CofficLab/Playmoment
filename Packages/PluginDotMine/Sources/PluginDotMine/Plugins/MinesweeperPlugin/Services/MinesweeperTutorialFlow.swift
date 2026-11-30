import Foundation

struct MinesweeperTutorialStep: Equatable {
    let id: String
    let title: String
    let shortInstruction: String
    let levelID: String
    let allowsSkip: Bool
}

enum MinesweeperTutorialFlow {
    static let steps: [MinesweeperTutorialStep] = [
        step("welcome-grass", "认识草地", "先打开第一块安全草地", "grass-001-open-safe-tile"),
        step("number-friend", "认识数字", "数字告诉你周围有几个惊喜点", "grass-002-number-friend"),
        step("place-flag", "插上小旗", "确定的位置再插旗，不猜", "grass-003-place-flag"),
        step("open-zero", "打开一片", "从 0 附近观察安全草地", "grass-004-open-zero-field"),
    ]

    static func firstIncompleteStep(completedLevelIDs: Set<String>) -> MinesweeperTutorialStep? {
        steps.first { !completedLevelIDs.contains($0.levelID) }
    }

    static func nextStep(after completedLevelID: String) -> MinesweeperTutorialStep? {
        guard let index = steps.firstIndex(where: { $0.levelID == completedLevelID }) else {
            return steps.first
        }
        let nextIndex = steps.index(after: index)
        guard nextIndex < steps.endIndex else { return nil }
        return steps[nextIndex]
    }

    static var isSkippable: Bool {
        steps.allSatisfy(\.allowsSkip)
    }

    private static func step(
        _ id: String,
        _ title: String,
        _ shortInstruction: String,
        _ levelID: String
    ) -> MinesweeperTutorialStep {
        MinesweeperTutorialStep(
            id: id,
            title: title,
            shortInstruction: shortInstruction,
            levelID: levelID,
            allowsSkip: true
        )
    }
}
