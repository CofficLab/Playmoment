import GameActivityKit
import KernelCore
import LumiFactory
import LumiUI
import ProviderActivityBar
import ProviderRootView
import ProviderSettingView
import ProviderToolbar
import ProviderUninstall
import SwiftUI
import WorkbenchRootView

// Plugin imports — 入口栏 / 设置壳 / 通用设置
import PluginActivityBar
import PluginSettingView
import PluginSettingGeneral
// Plugin imports — 主题 / 插件管理 / 关于
import PluginThemePack
import PluginPluginManager
import PluginAbout
// Plugin imports — 共享基础设施
import PluginToast
// Plugin imports — 游戏业务
import PluginChessPod
import PluginDotMine
import PluginEmotionMatch
import GomokuPlugin
import PluginGuessShapeColorPod
import PluginHanZiPod
import PluginHuluPlanetPod
import PluginJungleChessPod
import PluginKlotskiPod
import PluginLinkPod
import PluginPlantDefensePod
import PluginSnakeKidsPod
import PluginSokobanPod
import PluginSpotDifferencePod
import PluginSudokuPod
import PluginXiangqiPod

/// ToyboxManifest — 游戏合集的宿主清单与插件供给。
///
/// 装配流水线、窗口壳、设置壳、启动失败归因全部由共享包 `LumiFactory`
/// 解释执行。macOS 采用 Lumi 同款工作台：左侧 ActivityBar 竖栏，一个游戏
/// 一个入口；iOS 采用游戏库壳（`Shell/ToyboxMobileShell.swift`）：
/// 卡片网格 → 推入游戏。
///
/// 两端界面不由宿主镜像：插件安装时用 `GameSurface` 声明贡献到入口栏、
/// 移动游戏库还是两者，宿主只注册各平台拥有的能力（iOS 不注册入口栏），
/// 解析不到的能力自动跳过，因此插件可以只出现在一端。
///
/// 每个游戏插件以 `activityEntry` 模式装配：入口激活时把游戏视图注入
/// 对应平台的内容区（GameActivityKit 统一处理 nil → set + `.id` 强制替换）。
/// 游戏以 `.enabledByDefault` 策略装配，用户可在插件管理里启停，
/// 入口由 PluginActivityBar / MobileGameLibraryPlugin 随插件生命周期隐藏或恢复。
@MainActor
enum ToyboxManifest {
    static var appName: String {
        String(localized: "App Name")
    }

    // MARK: - Host Manifest

    static var manifest: HostManifest {
        var manifest = HostManifest(
            identity: HostIdentity(
                appName: appName,
                loggerSubsystem: "com.coffic.toybox.app",
                mainWindowID: "toybox.main",
                settingsWindowID: "toybox.settings",
                accessibilityPrefix: "toybox",
                mainWindowMinimumSize: CGSize(width: 900, height: 600),
                mainWindowDefaultSize: CGSize(width: 1280, height: 800),
                settingsWindowDefaultSize: CGSize(width: 960, height: 600)
            ),
            makePlugins: { makePlugins() },
            storage: HostStorageConfiguration(
                stateStorePluginID: PluginPluginManager.defaultPluginID
            ),
            // 与游戏家族各独立 App 一致的主题选择目录。
            theme: HostThemeConfiguration(storageDirectoryName: "ThemeManager"),
            makeRootViewProvider: {
                WorkbenchRootViewProviding(
                    layout: WorkbenchLayoutConfiguration(
                        showsToolbar: true,
                        usesThemeBackground: true
                    ),
                    loggerSubsystem: "com.coffic.toybox.provider-root-view"
                )
            },
            registerProviders: { kernel in
                #if !os(macOS)
                // iOS 没有入口栏：只注册移动游戏库能力。插件若未声明
                // `.mobileLibrary` 就解析不到它，自然只留在 macOS。
                try kernel.registerProvider(
                    (any MobileGameLibraryProviding).self,
                    DefaultMobileGameLibraryProviding()
                )
                #endif
            },
            wireKernel: { kernel in
                wireWorkbench(kernel: kernel)
            },
            features: HostFeatures(
                // 17 个游戏插件使场景构建变慢：启动期显式补开窗会与 SwiftUI
                // 自动首窗叠加，dedupe 关错窗后残留幽灵窗表面。前台启动只依赖
                // SwiftUI 自动首窗（单来源，无重复可关）。
                opensMainWindowOnLaunch: false,
                showsSettingsToolbarButton: true,
                quitsWhenLastWindowClosed: true,
                appliesWindowContentIdentifiers: false,
                usesReadyMarkerOverlays: true,
                skipsSharedRootViewWiring: true
            )
        )
        #if !os(macOS)
        // iOS 自带完整壳（游戏库 + 推入游戏 + 设置 sheet），不走标准 iOS
        // 设置壳：标准壳的外层 NavigationStack 会与游戏库的导航栈叠出双导航栏。
        manifest.makeMainView = { kernel in
            AnyView(ToyboxMobileShell(kernel: kernel))
        }
        #endif
        return manifest
    }

    // MARK: - Game Catalog

    /// 游戏目录：入口 id / 标题 / 图标 / 排序的唯一声明处。
    /// macOS 竖栏与 iOS 游戏库卡片消费同一份元数据，是否出现由插件按
    /// `GameSurface` 分别声明，不再因平台自动镜像。
    enum GameCatalog {
        static let gomoku = GameActivityEntry(
            id: "\(GomokuPlugin.pluginID).entry",
            title: "五子棋", systemImage: "circle.grid.3x3", order: 10
        )
        static let xiangqi = GameActivityEntry(
            id: "\(XiangqiPodPlugin.pluginID).entry",
            title: "彩豆中国象棋", systemImage: "checkerboard.rectangle", order: 20,
            scrollsContent: false
        )
        static let chess = GameActivityEntry(
            id: "\(ChessPodPlugin.pluginID).entry",
            title: "国际象棋", systemImage: "crown", order: 30
        )
        static let jungleChess = GameActivityEntry(
            id: "\(JungleChessPodPlugin.pluginID).entry",
            title: "斗兽棋", systemImage: "pawprint", order: 35,
            scrollsContent: false
        )
        static let sudoku = GameActivityEntry(
            id: "\(SudokuPodPlugin.pluginID).entry",
            title: "数独", systemImage: "square.grid.3x3", order: 36,
            scrollsContent: false
        )
        static let klotski = GameActivityEntry(
            id: "\(KlotskiPodPlugin.pluginID).entry",
            title: "华容道", systemImage: "rectangle.split.2x2", order: 37,
            scrollsContent: false
        )
        static let sokoban = GameActivityEntry(
            id: "\(SokobanPodPlugin.pluginID).entry",
            title: "推箱子", systemImage: "shippingbox", order: 38,
            scrollsContent: false
        )
        static let link = GameActivityEntry(
            id: "\(LinkPodPlugin.pluginID).entry",
            title: "经典连连看", systemImage: "link", order: 40,
            scrollsContent: false
        )
        static let dotMine = GameActivityEntry(
            id: "\(DotMinePlugin.pluginID).entry",
            title: "泡泡矿场", systemImage: "sparkles", order: 50
        )
        static let snake = GameActivityEntry(
            id: "\(SnakeKidsPodPlugin.pluginID).entry",
            title: "贪吃蛇", systemImage: "gamecontroller.fill", order: 60
        )
        static let hanZi = GameActivityEntry(
            id: "\(HanZiPodPlugin.pluginID).entry",
            title: "汉字识字", systemImage: "character", order: 70
        )
        static let emotion = GameActivityEntry(
            id: "\(EmotionMatchPlugin.pluginID).entry",
            title: "情绪配对", systemImage: "face.smiling", order: 80
        )
        static let guessShapeColor = GameActivityEntry(
            id: "\(GuessShapeColorPodPlugin.pluginID).entry",
            title: "猜图形颜色", systemImage: "paintpalette", order: 90
        )
        static let spotDifference = GameActivityEntry(
            id: "\(SpotDifferencePodPlugin.pluginID).entry",
            title: "找不同", systemImage: "magnifyingglass", order: 100
        )
        static let plantDefense = GameActivityEntry(
            id: "\(PlantDefensePodPlugin.pluginID).entry",
            title: "植物保卫战", systemImage: "leaf", order: 110
        )
        static let huluPlanet = GameActivityEntry(
            id: "\(HuluPlanetPodPlugin.pluginID).entry",
            title: "葫芦星球", systemImage: "building.2", order: 120
        )
    }

    // MARK: - Brand Configuration

    static let generalConfiguration = SettingGeneralConfiguration(
        pluginID: "com.coffic.shared.plugin.setting-general",
        loggerSubsystem: "com.coffic.shared.plugin.setting-general",
        applicationName: appName,
        description: "Registers the General settings entry with app info and manuals.",
        openSettingsNotificationName: "lumi.openSettings",
        uninstallBranding: uninstallBranding,
        showsUpdateChannelSection: false,
        showsCLIInstallSection: false,
        alwaysShowManualsSection: false,
        showsDiagnosticsSection: false,
        showsUninstallSection: false
    )

    static let uninstallBranding = UninstallBranding(
        applicationName: appName,
        willUninstallNotificationName: UninstallBranding.notificationName(forBrandIdentifier: "toybox"),
        confirmationPhrase: "删除 \(appName) 数据",
        applicationDataDisplayName: "\(appName) 数据",
        applicationDisplayName: "\(appName) 应用",
        whitelistDescriptionName: appName,
        bundleIdentifierPrefix: "com.coffic.toybox",
        legacyBundleIdentifier: "com.coffic.toybox",
        appGroupIdentifiers: [],
        debugAppGroupIdentifiers: [],
        legacyApplicationSupportDirectories: [],
        keychainServices: [],
        debugKeychainServices: []
    )

    // MARK: - Plugin Assembly

    /// 显式插件数组（稳定 order，禁止 ObjC 运行时扫描）。
    static func makePlugins() -> [any SuperPlugin] {
        var plugins: [any SuperPlugin] = []

        // 入口栏实现必须先于贡献入口的游戏插件启动（order = 10）。
        // iOS 不装配入口栏：两端界面由插件通过 surfaces 分别声明，互不镜像。
        #if os(macOS)
        plugins.append(PluginActivityBar())
        #else
        // 移动游戏库随插件启停隐藏 / 恢复卡片。
        plugins.append(MobileGameLibraryPlugin())
        #endif

        // 设置壳必须先于贡献设置入口的插件启动。
        plugins.append(PluginSettingView(id: "com.coffic.lumi.plugin.setting-view"))

        // Toast 浮层：macOS 挂在根视图 overlay 上（工作台渲染 overlay 注册表）；
        // iOS 由游戏库壳直接包装 ToastOverlay。
        #if os(macOS)
        plugins.append(
            ToastSuperPlugin(
                overlayInstaller: { kernel, center in
                    kernel.resolveProvider((any RootViewProviding).self)?.addOverlays([
                        RootOverlayItem(id: ToastSuperPlugin.overlayID) { content in
                            ToastOverlay(content: content, center: center)
                        },
                    ])
                },
                overlayUninstaller: { kernel in
                    kernel.resolveProvider((any RootViewProviding).self)?
                        .removeOverlays(ids: [ToastSuperPlugin.overlayID])
                }
            )
        )
        #else
        plugins.append(ToastSuperPlugin())
        #endif

        plugins.append(ThemePackPlugin())
        plugins.append(PluginPluginManager())
        plugins.append(SettingGeneralPlugin(configuration: generalConfiguration))
        plugins.append(
            AboutPlugin(
                id: "com.coffic.toybox.plugin.about",
                configuration: AboutConfiguration(
                    officialWebsiteURLString: "https://coffic.cn/toybox",
                    privacyPolicyURLString: "https://coffic.cn/privacy",
                    termsOfServiceURLString: "https://coffic.cn/terms"
                )
            )
        )

        // 游戏：合集内可被用户启停（入口随插件生命周期自动隐藏 / 恢复）。
        plugins.append(GomokuPlugin(policy: .enabledByDefault, activityEntry: GameCatalog.gomoku))
        plugins.append(XiangqiPodPlugin(policy: .enabledByDefault, activityEntry: GameCatalog.xiangqi))
        plugins.append(ChessPodPlugin(policy: .enabledByDefault, activityEntry: GameCatalog.chess))
        plugins.append(JungleChessPodPlugin(policy: .enabledByDefault, activityEntry: GameCatalog.jungleChess))
        plugins.append(SudokuPodPlugin(policy: .enabledByDefault, activityEntry: GameCatalog.sudoku))
        plugins.append(KlotskiPodPlugin(policy: .enabledByDefault, activityEntry: GameCatalog.klotski))
        plugins.append(SokobanPodPlugin(policy: .enabledByDefault, activityEntry: GameCatalog.sokoban))
        plugins.append(LinkPodPlugin(policy: .enabledByDefault, activityEntry: GameCatalog.link))
        plugins.append(DotMinePlugin(policy: .enabledByDefault, activityEntry: GameCatalog.dotMine))
        plugins.append(SnakeKidsPodPlugin(policy: .enabledByDefault, activityEntry: GameCatalog.snake))
        plugins.append(HanZiPodPlugin(policy: .enabledByDefault, activityEntry: GameCatalog.hanZi))
        plugins.append(EmotionMatchPlugin(policy: .enabledByDefault, activityEntry: GameCatalog.emotion))
        plugins.append(GuessShapeColorPodPlugin(policy: .enabledByDefault, activityEntry: GameCatalog.guessShapeColor))
        plugins.append(SpotDifferencePodPlugin(policy: .enabledByDefault, activityEntry: GameCatalog.spotDifference))
        plugins.append(PlantDefensePodPlugin(policy: .enabledByDefault, activityEntry: GameCatalog.plantDefense))
        plugins.append(HuluPlanetPodPlugin(policy: .enabledByDefault, activityEntry: GameCatalog.huluPlanet))

        return plugins
    }

    // MARK: - Workbench Wiring

    /// Workbench 区域接线（装配期调用一次）。
    ///
    /// 共享接线被 `skipsSharedRootViewWiring` 关闭：Workbench 的内容区由
    /// 游戏入口激活时直接注入，共享接线注入的默认内容视图会被去重守卫锁死。
    /// 贡献字段是 `@Published`，必须在装配期写入而非 SwiftUI body 求值期。
    private static func wireWorkbench(kernel: KernelCoreContainer) {
        guard let rootView = kernel.resolveProvider((any RootViewProviding).self) else {
            return
        }

        if let workbench = rootView as? WorkbenchRootViewProviding,
           let activityBar = kernel.resolveProvider((any ActivityBarProviding).self) {
            workbench.setActivityBarProvider(activityBar)
        }

        #if os(macOS)
        if let toolbar = kernel.resolveProvider((any ToolbarProviding).self) {
            toolbar.addToolbarItems([
                ToolbarItem(
                    id: "toybox.title",
                    title: appName,
                    placement: .leading,
                    order: 100
                ) {
                    HStack(spacing: 7) {
                        Image(systemName: "gamecontroller.fill")
                            .font(.system(size: 14, weight: .semibold))
                        Text(appName)
                            .font(.system(size: 13, weight: .semibold))
                    }
                },
                ToolbarItem(
                    id: "settings",
                    title: String(localized: "Settings"),
                    placement: .trailing,
                    order: 300
                ) {
                    AppIconButton(systemImage: "gearshape") {
                        NotificationCenter.default.post(
                            name: SettingViewNavigation.openSettingsNotification,
                            object: nil
                        )
                    }
                    .accessibilityIdentifier("toybox.toolbar.settings")
                },
            ])
            rootView.setToolbarView(toolbar.makeToolbarView())
        }
        #endif
    }
}