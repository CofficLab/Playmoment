import Foundation
import Testing

@testable import PluginGuessShapeColorPod

/// 展示层契约：玩法枚举文案
@Suite("GuessShapeColorPresentation / 展示层契约", .serialized)
@MainActor
struct GuessShapeColorPresentationTests {
    // MARK: - 枚举文案

    @Test("玩法枚举有稳定 id 与文案")
    func guessModeHasStablePresentation() {
        for mode in GuessMode.allCases {
            #expect(mode.id == mode.rawValue)
            #expect(!mode.title.isEmpty)
            #expect(!mode.prompt.isEmpty)
        }
        #expect(GuessMode.allCases.count == 2)
        #expect(GuessMode.parentDescribes.title != GuessMode.childDescribes.title)
    }

    @Test("结果枚举覆盖答对/不会/跳过")
    func guessOutcomeHasStablePresentation() {
        #expect(GuessOutcome.allCases == [.correct, .missed, .skipped])
        for outcome in GuessOutcome.allCases {
            #expect(outcome.id == outcome.rawValue)
            #expect(!outcome.title.isEmpty)
        }
        #expect(Set(GuessOutcome.allCases.map(\.title)).count == GuessOutcome.allCases.count)
    }

    @Test("学习目标枚举覆盖观察/表达/联想")
    func learningFocusHasStablePresentation() {
        #expect(LearningFocus.allCases == [.observation, .language, .association])
        for focus in LearningFocus.allCases {
            #expect(focus.id == focus.rawValue)
            #expect(!focus.title.isEmpty)
        }
        #expect(Set(LearningFocus.allCases.map(\.title)).count == LearningFocus.allCases.count)
    }
}
