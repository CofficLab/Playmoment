import XCTest

@testable import GameLogKit

final class GameLogKitTests: XCTestCase {
    private struct Sample: SuperLog {
        static var emoji: String { "🧪" }
    }

    func testGenerateContextEmojiMatchesKeyword() {
        XCTAssertEqual("error中心".generateContextEmoji(), "❌")
        XCTAssertEqual("saveGame".generateContextEmoji(), "💾")
        XCTAssertEqual("unknown-topic".generateContextEmoji(), "📝")
    }

    func testWithContextEmojiPrependsEmoji() {
        let text = "manager ready".withContextEmoji
        XCTAssertEqual(text, "👔 manager ready")
    }

    func testAuthorStripsGenericTypeArguments() {
        XCTAssertEqual(Sample.author, "Sample")
        XCTAssertEqual(Sample.emoji, "🧪")
    }

    func testMakeReasonAppendsArrow() {
        let sample = Sample()
        XCTAssertEqual(sample.makeReason("密码错误"), " ➡️ 密码错误")
    }

    func testPrefixContainsPaddedAuthor() {
        let prefix = Sample.t
        XCTAssertTrue(prefix.contains("Sample".padding(toLength: 27, withPad: " ", startingAt: 0)))
        XCTAssertTrue(prefix.hasSuffix(" | "))
    }
}
