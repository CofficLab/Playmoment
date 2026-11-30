import KernelCore
import ProviderActivityBar
import ProviderRootView
import ProviderToolbar
import SwiftUI
import XCTest

@testable import GameActivityKit

/// 记录 setContentView 调用序列的根视图 Provider。
@MainActor
private final class RecordingRootViewProvider: DefaultRootViewProviding {
    private(set) var contentCalls: [Bool] = []

    override func setContentView(_ view: AnyView?) {
        contentCalls.append(view != nil)
        super.setContentView(view)
    }
}

@MainActor
final class GameActivityInstallerTests: XCTestCase {

    private var kernel: KernelCoreContainer!
    private var activityBar: DefaultActivityBarProviding!
    private var toolbar: DefaultToolbarProviding!
    private var root: RecordingRootViewProvider!

    override func setUp() async throws {
        kernel = KernelCoreContainer()
        activityBar = DefaultActivityBarProviding()
        toolbar = DefaultToolbarProviding()
        root = RecordingRootViewProvider()
        try kernel.registerProvider((any ActivityBarProviding).self, activityBar)
        try kernel.registerProvider((any ToolbarProviding).self, toolbar)
        try kernel.registerProvider((any RootViewProviding).self, root)
    }

    override func tearDown() async throws {
        kernel = nil
        activityBar = nil
        toolbar = nil
        root = nil
    }

    private func makeEntry(_ suffix: String, order: Int) -> GameActivityEntry {
        GameActivityEntry(
            id: "game.\(suffix)",
            title: suffix,
            systemImage: "gamecontroller",
            order: order
        )
    }

    func testInstallRegistersOwnedItemAndActivatesFirstGame() {
        let entry = makeEntry("chess", order: 10)
        GameActivityInstaller.install(kernel: kernel, pluginID: "plugin.chess", entry: entry, surfaces: .activityBar) {
            AnyView(Text("chess"))
        }

        XCTAssertEqual(activityBar.items.map(\.id), ["game.chess"])
        XCTAssertEqual(activityBar.items.first?.ownerPluginID, "plugin.chess")
        XCTAssertEqual(activityBar.activeItemID, "game.chess")
        // 首个入口注册即激活：内容按 nil → set 两步注入。
        XCTAssertEqual(root.contentCalls, [false, true])
        XCTAssertNotNil(root.contentView)
    }

    func testSwitchingGamesReplacesContentWithFreshInjection() {
        let chess = makeEntry("chess", order: 10)
        let snake = makeEntry("snake", order: 20)
        GameActivityInstaller.install(kernel: kernel, pluginID: "plugin.chess", entry: chess, surfaces: .activityBar) {
            AnyView(Text("chess"))
        }
        GameActivityInstaller.install(kernel: kernel, pluginID: "plugin.snake", entry: snake, surfaces: .activityBar) {
            AnyView(Text("snake"))
        }

        // 追加入口不改变激活态。
        XCTAssertEqual(activityBar.activeItemID, "game.chess")
        let callsBeforeSwitch = root.contentCalls.count

        activityBar.activateItem(id: "game.snake")
        XCTAssertEqual(activityBar.activeItemID, "game.snake")
        XCTAssertEqual(Array(root.contentCalls.dropFirst(callsBeforeSwitch)), [false, true])
    }

    func testUninstallActiveGameClearsContentAndFallsBack() {
        let chess = makeEntry("chess", order: 10)
        let snake = makeEntry("snake", order: 20)
        GameActivityInstaller.install(kernel: kernel, pluginID: "plugin.chess", entry: chess, surfaces: .activityBar) {
            AnyView(Text("chess"))
        }
        GameActivityInstaller.install(kernel: kernel, pluginID: "plugin.snake", entry: snake, surfaces: .activityBar) {
            AnyView(Text("snake"))
        }

        GameActivityInstaller.uninstall(kernel: kernel, entry: chess)

        XCTAssertEqual(activityBar.items.map(\.id), ["game.snake"])
        // 激活入口被移除后回退到剩余首项，内容随之切换。
        XCTAssertEqual(activityBar.activeItemID, "game.snake")
        XCTAssertNotNil(root.contentView)
    }

    func testUninstallInactiveGameKeepsContent() {
        let chess = makeEntry("chess", order: 10)
        let snake = makeEntry("snake", order: 20)
        GameActivityInstaller.install(kernel: kernel, pluginID: "plugin.chess", entry: chess, surfaces: .activityBar) {
            AnyView(Text("chess"))
        }
        GameActivityInstaller.install(kernel: kernel, pluginID: "plugin.snake", entry: snake, surfaces: .activityBar) {
            AnyView(Text("snake"))
        }
        let callsBefore = root.contentCalls.count

        GameActivityInstaller.uninstall(kernel: kernel, entry: snake)

        XCTAssertEqual(activityBar.activeItemID, "game.chess")
        XCTAssertEqual(root.contentCalls.count, callsBefore)
        XCTAssertNotNil(root.contentView)
    }

    func testInstallIsIdempotentForSameEntryID() {
        let entry = makeEntry("chess", order: 10)
        GameActivityInstaller.install(kernel: kernel, pluginID: "plugin.chess", entry: entry, surfaces: .activityBar) {
            AnyView(Text("first"))
        }
        GameActivityInstaller.install(kernel: kernel, pluginID: "plugin.chess", entry: entry, surfaces: .activityBar) {
            AnyView(Text("second"))
        }
        XCTAssertEqual(activityBar.items.count, 1)
    }

    func testInstallWithoutActivityBarProviderIsNoop() throws {
        let bare = KernelCoreContainer()
        let entry = makeEntry("chess", order: 10)
        GameActivityInstaller.install(kernel: bare, pluginID: "plugin.chess", entry: entry, surfaces: .activityBar) {
            AnyView(Text("chess"))
        }
        GameActivityInstaller.uninstall(kernel: bare, entry: entry)
    }

    #if os(macOS)
    func testActivationContributesCenteredToolbarTitle() throws {
        let entry = makeEntry("chess", order: 10)
        GameActivityInstaller.install(kernel: kernel, pluginID: "plugin.chess", entry: entry, surfaces: .activityBar) {
            AnyView(Text("chess"))
        }

        XCTAssertEqual(toolbar.visibleToolbarItems.map(\.id), ["game.chess.toolbar-title"])
        let item = try XCTUnwrap(toolbar.visibleToolbarItems.first)
        XCTAssertEqual(item.title, "chess")
        XCTAssertEqual(item.ownerPluginID, "plugin.chess")
        guard case .center = item.placement else {
            return XCTFail("游戏名应贡献到工具栏中间，实际为 \(item.placement)")
        }
    }

    func testSwitchingGamesMovesToolbarTitle() {
        let chess = makeEntry("chess", order: 10)
        let snake = makeEntry("snake", order: 20)
        GameActivityInstaller.install(kernel: kernel, pluginID: "plugin.chess", entry: chess, surfaces: .activityBar) {
            AnyView(Text("chess"))
        }
        GameActivityInstaller.install(kernel: kernel, pluginID: "plugin.snake", entry: snake, surfaces: .activityBar) {
            AnyView(Text("snake"))
        }
        XCTAssertEqual(toolbar.visibleToolbarItems.map(\.id), ["game.chess.toolbar-title"])

        activityBar.activateItem(id: "game.snake")

        XCTAssertEqual(toolbar.visibleToolbarItems.map(\.id), ["game.snake.toolbar-title"])
        XCTAssertEqual(toolbar.visibleToolbarItems.first?.title, "snake")
    }

    func testUninstallActiveGameHandsToolbarTitleToFallback() {
        let chess = makeEntry("chess", order: 10)
        let snake = makeEntry("snake", order: 20)
        GameActivityInstaller.install(kernel: kernel, pluginID: "plugin.chess", entry: chess, surfaces: .activityBar) {
            AnyView(Text("chess"))
        }
        GameActivityInstaller.install(kernel: kernel, pluginID: "plugin.snake", entry: snake, surfaces: .activityBar) {
            AnyView(Text("snake"))
        }

        GameActivityInstaller.uninstall(kernel: kernel, entry: chess)

        XCTAssertEqual(toolbar.visibleToolbarItems.map(\.id), ["game.snake.toolbar-title"])
    }

    func testClearingActivationRemovesToolbarTitle() {
        let entry = makeEntry("chess", order: 10)
        GameActivityInstaller.install(kernel: kernel, pluginID: "plugin.chess", entry: entry, surfaces: .activityBar) {
            AnyView(Text("chess"))
        }

        activityBar.activateItem(id: nil)

        XCTAssertTrue(toolbar.visibleToolbarItems.isEmpty)
    }
    #endif
}