import LumiFactory
import SwiftUI

/// Toybox App 入口 —— 薄壳。
///
/// 游戏合集：macOS 工作台（ActivityBar 竖栏，一个游戏一个入口），
/// iOS 游戏库（卡片网格 → 推入游戏）。装配、窗口壳、设置壳、命令与
/// 启动失败归因全部由共享包 LumiFactory 提供。
@main
struct ToyboxApp: App {
    #if os(macOS)
    @NSApplicationDelegateAdaptor private var appDelegate: HostAppDelegate
    #endif

    init() {
        #if os(macOS)
        HostAppDelegate.prepareForLaunch()
        appDelegate.bootstrapper = ToyboxAssembly.bootstrapper
        #endif
    }

    var body: some Scene {
        #if os(macOS)
        HostMacWindowGroupScenes(bootstrapper: ToyboxAssembly.bootstrapper).body
        #else
        WindowGroup(ToyboxManifest.appName, id: "toybox.main") {
            HostRootWindowView(bootstrapper: ToyboxAssembly.bootstrapper)
        }
        #endif
    }
}

/// 主窗口与设置窗口共享的唯一内核引导器。
@MainActor
enum ToyboxAssembly {
    static let bootstrapper = KernelBootstrapper(manifest: ToyboxManifest.manifest)
}