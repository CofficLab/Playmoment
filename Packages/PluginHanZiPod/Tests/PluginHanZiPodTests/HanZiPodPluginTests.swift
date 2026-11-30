import Foundation
import KernelCore
import ProviderContentView
import SwiftUI
import Testing

@testable import PluginHanZiPod

/// 汉字识字插件：插件元信息与生命周期
@Suite("PluginHanZiPod / 插件生命周期", .serialized)
@MainActor
struct HanZiPodPluginTests {
    @Test("插件元信息稳定")
    func pluginMetadataIsStable() {
        let plugin = HanZiPodPlugin()

        #expect(plugin.id == "com.coffic.appfactory.plugin.hanzipod")
        #expect(plugin.order == 880)
        #expect(plugin.name == "汉字识字")
        #expect(plugin.metadata.id == "com.coffic.appfactory.plugin.hanzipod")
        #expect(plugin.metadata.name == "汉字识字")
        #expect(plugin.metadata.description == "汉字乐园：拼音与释义配对认字，边玩边积累识字量。")
        #expect(plugin.metadata.category == .general)
        #expect(plugin.metadata.stage == .preview)
        #expect(plugin.metadata.policy == .disabledByDefault)
    }

    @Test("alwaysOn 策略启动后把识字视图注入宿主内容区")
    func bootInjectsContentView() throws {
        let kernel = KernelCoreContainer()
        let content = RecordingContentViewProvider()
        try kernel.registerProvider((any ContentViewProviding).self, content)

        try kernel.start(plugins: [HanZiPodPlugin(policy: .alwaysOn)])

        #expect(content.lastWrittenView != nil)
        #expect(kernel.isPluginRegistered(id: HanZiPodPlugin.pluginID))
    }

    @Test("停止时清空宿主内容视图")
    func shutdownClearsContentView() throws {
        let kernel = KernelCoreContainer()
        let content = RecordingContentViewProvider()
        try kernel.registerProvider((any ContentViewProviding).self, content)

        try kernel.start(plugins: [HanZiPodPlugin(policy: .alwaysOn)])
        try kernel.stop()

        #expect(content.lastWrittenView == nil)
    }

    @Test("默认策略下插件只注册不启动")
    func disabledByDefaultPluginDoesNotBoot() throws {
        let kernel = KernelCoreContainer()
        let content = RecordingContentViewProvider()
        try kernel.registerProvider((any ContentViewProviding).self, content)

        try kernel.start(plugins: [HanZiPodPlugin()])

        #expect(content.lastWrittenView == nil)
        #expect(kernel.isPluginRegistered(id: HanZiPodPlugin.pluginID))
    }
}

/// 记录每一次主内容区写入的替身。
@MainActor
private final class RecordingContentViewProvider: ContentViewProviding {
    private(set) var writtenViews: [AnyView?] = []

    var lastWrittenView: AnyView? {
        writtenViews.last ?? nil
    }

    func setContentView(_ view: AnyView?) {
        writtenViews.append(view)
    }

    func makeContentView() -> AnyView {
        AnyView(EmptyView())
    }
}
