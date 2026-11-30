import Foundation
import KernelCore
import ProviderContentView
import SwiftUI
import Testing

@testable import PluginGuessShapeColorPod

/// 记录每一次主内容区写入的替身，用于断言插件生命周期行为。
@MainActor
final class RecordingContentViewProvider: ContentViewProviding {
    private(set) var writtenViews: [AnyView?] = []

    var lastWrittenView: AnyView? {
        writtenViews.last ?? nil
    }

    var writeCount: Int { writtenViews.count }

    func setContentView(_ view: AnyView?) {
        writtenViews.append(view)
    }

    func makeContentView() -> AnyView {
        AnyView(EmptyView())
    }
}

/// 插件生命周期：注册 Provider、注入主视图与卸载清理
@Suite("GuessShapeColorPodPlugin / 插件生命周期", .serialized)
@MainActor
struct GuessShapeColorPodPluginTests {
    private func makeKernel() throws -> (KernelCoreContainer, RecordingContentViewProvider) {
        let kernel = KernelCoreContainer()
        let content = RecordingContentViewProvider()
        try kernel.registerProvider((any ContentViewProviding).self, content)
        return (kernel, content)
    }

    @Test("插件元信息稳定，便于宿主识别")
    func pluginMetadataIsStable() {
        let plugin = GuessShapeColorPodPlugin()

        #expect(plugin.id == GuessShapeColorPodPlugin.pluginID)
        #expect(plugin.id == "com.coffic.appfactory.plugin.guessshapecolor")
        #expect(plugin.metadata.id == plugin.id)
        #expect(plugin.order == 880)
        #expect(!plugin.name.isEmpty)
    }

    @Test("onBoot 把 ViewModel 注册进内核")
    func bootRegistersProviders() throws {
        let (kernel, _) = try makeKernel()
        let plugin = GuessShapeColorPodPlugin()

        try plugin.onBoot(kernel: kernel)

        #expect(kernel.resolveProvider(GuessShapeColorViewModel.self) != nil)
    }

    @Test("onBoot 把游戏主视图注入宿主内容区")
    func bootInjectsContentView() throws {
        let (kernel, content) = try makeKernel()
        let plugin = GuessShapeColorPodPlugin()

        try plugin.onBoot(kernel: kernel)

        #expect(content.writeCount == 1)
        #expect(content.lastWrittenView != nil, "onBoot 应写入主视图")
    }

    @Test("onShutdown 清空宿主内容区")
    func shutdownClearsContentView() throws {
        let (kernel, content) = try makeKernel()
        let plugin = GuessShapeColorPodPlugin()

        try plugin.onBoot(kernel: kernel)
        try plugin.onShutdown(kernel: kernel)

        #expect(content.writeCount == 2)
        #expect(content.lastWrittenView == nil, "onShutdown 应清空主视图")
    }

    @Test("重复注册同一 Provider 会被内核拒绝")
    func duplicateProviderRegistrationFails() throws {
        let kernel = KernelCoreContainer()
        let content = RecordingContentViewProvider()
        try kernel.registerProvider((any ContentViewProviding).self, content)

        let error = #expect(throws: KernelCoreError.self) {
            try kernel.registerProvider((any ContentViewProviding).self, RecordingContentViewProvider())
        }

        guard case .providerAlreadyRegistered = error else {
            Issue.record("期望 providerAlreadyRegistered，实际：\(String(describing: error))")
            return
        }
    }
}
