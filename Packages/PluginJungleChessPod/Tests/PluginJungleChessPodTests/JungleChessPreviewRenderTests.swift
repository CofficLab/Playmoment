import AppKit
import SwiftUI
import XCTest

@testable import PluginJungleChessPod

@MainActor
final class JungleChessPreviewRenderTests: XCTestCase {
    func testRenderBoardPreview() throws {
        try XCTSkipUnless(
            ProcessInfo.processInfo.environment["JUNGLE_PREVIEW_RENDER"] == "1",
            "Set JUNGLE_PREVIEW_RENDER=1 to write /tmp/jungle-board-preview.png"
        )
        let viewModel = JungleChessViewModel()
        let content = JungleChessBoardView(viewModel: viewModel)
            .frame(width: 620, height: 620 * 9 / 7)
            .padding(24)
            .background(Color(red: 0.12, green: 0.12, blue: 0.13))

        let renderer = ImageRenderer(content: content)
        renderer.scale = 2
        let cgImage = try XCTUnwrap(renderer.cgImage)
        let representation = NSBitmapImageRep(cgImage: cgImage)
        let data = try XCTUnwrap(representation.representation(using: .png, properties: [:]))
        try data.write(to: URL(fileURLWithPath: "/tmp/jungle-board-preview.png"))
    }
}