import KernelCore
import ProviderActivityBar
import ProviderRootView
import SwiftUI
import XCTest

@testable import GameActivityKit

@MainActor
final class MobileGameLibraryTests: XCTestCase {

    private var kernel: KernelCoreContainer!
    private var library: DefaultMobileGameLibraryProviding!

    override func setUp() async throws {
        kernel = KernelCoreContainer()
        library = DefaultMobileGameLibraryProviding()
        try kernel.registerProvider((any MobileGameLibraryProviding).self, library)
    }

    override func tearDown() async throws {
        kernel = nil
        library = nil
    }

    private func makeItem(_ suffix: String, order: Int, owner: String = "plugin.game") -> MobileGameItem {
        MobileGameItem(
            id: "game.\(suffix)",
            title: suffix,
            systemImage: "gamecontroller",
            order: order,
            ownerPluginID: owner
        ) {
            AnyView(Text(suffix))
        }
    }

    func testItemsSortedByOrderAndPreserveExistingActiveItem() {
        library.addItems([makeItem("snake", order: 20)])
        library.addItems([makeItem("chess", order: 10)])

        XCTAssertEqual(library.items.map(\.id), ["game.chess", "game.snake"])
        // 追加入口不抢走已激活游戏，避免后启动的插件替换当前内容。
        XCTAssertEqual(library.activeItemID, "game.snake")
        XCTAssertNotNil(library.contentView)
    }

    func testActivatingItemReplacesContent() {
        library.addItems([makeItem("chess", order: 10), makeItem("snake", order: 20)])
        var contentChanges = 0
        let handle = library.addMobileLibraryObserver { event in
            if case .contentChanged = event { contentChanges += 1 }
        }
        defer { handle.cancel() }

        library.activateItem(id: "game.snake")

        XCTAssertEqual(library.activeItemID, "game.snake")
        XCTAssertNotNil(library.contentView)
        XCTAssertEqual(contentChanges, 1)
    }

    func testRemovingActiveItemFallsBackToRemainingItem() {
        library.addItems([makeItem("chess", order: 10), makeItem("snake", order: 20)])

        library.removeItems(ids: ["game.chess"])

        XCTAssertEqual(library.items.map(\.id), ["game.snake"])
        XCTAssertEqual(library.activeItemID, "game.snake")
        XCTAssertNotNil(library.contentView)
    }

    func testHideAndRestoreItemsByOwnerPlugin() {
        library.addItems([makeItem("chess", order: 10, owner: "plugin.chess")])

        library.hideItems(forPluginID: "plugin.chess")
        XCTAssertTrue(library.items.isEmpty)
        XCTAssertNil(library.activeItemID)
        XCTAssertNil(library.contentView)

        library.restoreItems(forPluginID: "plugin.chess")
        XCTAssertEqual(library.items.map(\.id), ["game.chess"])
        XCTAssertEqual(library.activeItemID, "game.chess")
    }

    func testInstallMobileSurfaceDoesNotTouchActivityBar() throws {
        let activityBar = DefaultActivityBarProviding()
        try kernel.registerProvider((any ActivityBarProviding).self, activityBar)

        let entry = GameActivityEntry(id: "game.chess", title: "chess", systemImage: "gamecontroller", order: 10)
        GameActivityInstaller.install(
            kernel: kernel,
            pluginID: "plugin.chess",
            entry: entry,
            surfaces: .mobileLibrary
        ) {
            AnyView(Text("chess"))
        }

        XCTAssertEqual(library.items.map(\.id), ["game.chess"])
        XCTAssertTrue(activityBar.items.isEmpty)
    }

    func testInstallActivityBarSurfaceDoesNotTouchMobileLibrary() throws {
        let activityBar = DefaultActivityBarProviding()
        try kernel.registerProvider((any ActivityBarProviding).self, activityBar)
        try kernel.registerProvider((any RootViewProviding).self, DefaultRootViewProviding())
        let entry = GameActivityEntry(id: "game.chess", title: "chess", systemImage: "gamecontroller", order: 10)

        GameActivityInstaller.install(
            kernel: kernel,
            pluginID: "plugin.chess",
            entry: entry,
            surfaces: .activityBar
        ) {
            AnyView(Text("chess"))
        }

        XCTAssertEqual(activityBar.items.map(\.id), ["game.chess"])
        XCTAssertTrue(library.items.isEmpty)
    }

    func testUninstallRemovesMobileItem() {
        let entry = GameActivityEntry(id: "game.chess", title: "chess", systemImage: "gamecontroller", order: 10)
        GameActivityInstaller.install(
            kernel: kernel,
            pluginID: "plugin.chess",
            entry: entry,
            surfaces: .all
        ) {
            AnyView(Text("chess"))
        }

        GameActivityInstaller.uninstall(kernel: kernel, entry: entry)

        XCTAssertTrue(library.items.isEmpty)
    }
}