#if !os(macOS)
import GameActivityKit
import KernelCore
import LumiFactory
import LumiUI
import PluginToast
import ProviderSettingView
import ProviderTheme
import ProviderToast
import ProviderToolbar
import SwiftUI

/// iOS 主界面壳：游戏库（卡片网格）→ 推入游戏 → 返回库。
///
/// 13 个游戏远超底部标签栏的承载上限（iOS 惯例 ≤5），因此不渲染工作台
/// 底栏，而是采用街机式游戏库。卡片不来自 macOS 入口栏，而是插件对
/// `MobileGameLibraryProviding` 的显式贡献：点卡片 = 激活该卡片 +
/// 推入全屏游戏页；返回键回库，游戏状态由插件级 ViewModel 延续。
///
/// 设置以 sheet 呈现（`SettingViewNavigation.openSettingsNotification`
/// 触发，与 macOS 同一契约）；齿轮来自装配流水线贡献的导航栏项。
///
/// 纯读取：只解析 Provider 与渲染视图，不写 Provider 状态。
@MainActor
struct ToyboxMobileShell: View {
    let kernel: KernelCoreContainer

    @StateObject private var model: GameLibraryModel
    @State private var path: [String] = []
    @State private var isSettingsPresented = false
    @AppStorage("toybox.library.lastPlayedGameID") private var lastPlayedGameID = ""
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(kernel: KernelCoreContainer) {
        self.kernel = kernel
        _model = StateObject(wrappedValue: GameLibraryModel(kernel: kernel))
    }

    var body: some View {
        ToastWrapped(kernel: kernel) {
            NavigationStack(path: $path) {
                library
                    .navigationDestination(for: String.self) { id in
                        GameScreenView(model: model, gameID: id, path: $path)
                    }
            }
            .onChange(of: model.itemsRevision) { _, _ in
                // 插件被禁用时其入口消失：若正停留在该游戏页，退回游戏库。
                if let current = path.last,
                   !model.items.contains(where: { $0.id == current }) {
                    path = []
                }
            }
        }
        .onReceive(
            NotificationCenter.default.publisher(
                for: SettingViewNavigation.openSettingsNotification
            )
        ) { _ in
            isSettingsPresented = true
        }
        .sheet(isPresented: $isSettingsPresented) {
            settingsContent
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Library

    private var library: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                if model.items.isEmpty {
                    VStack(spacing: 20) {
                        AppEmptyState(
                            icon: "gamecontroller",
                            title: String(localized: "No games enabled")
                        )
                        Button(String(localized: "Open Settings")) {
                            isSettingsPresented = true
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 60)
                } else {
                    LazyVGrid(columns: gridColumns, spacing: 16) {
                        ForEach(Array(model.items.enumerated()), id: \.element.id) { index, item in
                            GameCardButton(
                                item: item,
                                hue: Self.hue(forIndex: index),
                                isLastPlayed: item.id == lastPlayedGameID
                            ) {
                                lastPlayedGameID = item.id
                                model.activate(item.id)
                                path.append(item.id)
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: 1120)
            .padding(.horizontal, horizontalSizeClass == .regular ? 32 : 16)
            .padding(.top, 8)
            .padding(.bottom, 28)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .background(Color.clear)
        .modifier(IOSNavigationBarToolbarModifier(items: navigationBarItems))
        .accessibilityIdentifier("toybox.library")
    }

    private var gridColumns: [GridItem] {
        if dynamicTypeSize.isAccessibilitySize {
            return [GridItem(.flexible(), spacing: 16)]
        }
        return [GridItem(
            .adaptive(minimum: horizontalSizeClass == .regular ? 190 : 150),
            spacing: 16
        )]
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(ToyboxManifest.appName.uppercased())
                .font(.caption2.weight(.semibold))
                .tracking(2.5)
                .foregroundStyle(.secondary)
            Text(String(localized: "Game Library"))
                .font(.largeTitle.bold())
            Text(
                String.localizedStringWithFormat(
                    String(localized: "%lld games, one tap to play"),
                    model.items.count
                )
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 4)
    }

    private var navigationBarItems: [AnyView] {
        guard let provider = kernel.resolveProvider((any IOSNavigationBarProviding).self) else {
            return []
        }
        return IOSNavigationBarItemsBridge(provider: provider).items
    }

    /// 卡片色相：黄金角散布，保证相邻游戏颜色差异最大化且确定性可复现。
    static func hue(forIndex index: Int) -> Double {
        (0.58 + Double(index) * 0.6180339887).truncatingRemainder(dividingBy: 1.0)
    }

    // MARK: - Settings

    @ViewBuilder
    private var settingsContent: some View {
        if let settings = kernel.resolveProvider((any SettingViewProviding).self) {
            let view = withToastOverlay(settings.makeSettingView())
            if let theme = kernel.resolveProvider((any ThemeProviding).self) {
                HostThemeView(theme: theme, content: view)
            } else {
                view
            }
        } else {
            Color.clear
        }
    }

    private func withToastOverlay(_ view: AnyView) -> AnyView {
        guard let center = kernel.resolveProvider((any ToastProviding).self) as? ToastCenter else {
            return view
        }
        return AnyView(ToastOverlay(content: view, center: center))
    }
}

// MARK: - Model

/// 游戏库数据源：把插件的移动游戏库贡献桥接成可观察状态。
///
/// 观察者回调只捕获弱引用；句柄由本对象持有，对象释放后投递自动失效
/// （与 LumiFactory HostRootRevisionObserver 同一模式）。
@MainActor
final class GameLibraryModel: ObservableObject {
    @Published private(set) var items: [MobileGameItem] = []
    @Published private(set) var contentView: AnyView?
    @Published private(set) var itemsRevision = 0

    private let library: (any MobileGameLibraryProviding)?
    private var libraryHandle: (any MobileGameLibraryObserverHandle)?

    init(kernel: KernelCoreContainer) {
        library = kernel.resolveProvider((any MobileGameLibraryProviding).self)
        refresh()
        libraryHandle = library?.addMobileLibraryObserver { [weak self] event in
            guard let self else { return }
            switch event {
            case .itemsChanged:
                self.refresh()
                self.itemsRevision += 1
            case .activeItemChanged, .contentChanged:
                self.refresh()
            }
        }
    }

    func activate(_ id: String) {
        library?.activateItem(id: id)
    }

    private func refresh() {
        items = library?.items ?? []
        contentView = library?.contentView
    }
}

// MARK: - Game Card

@MainActor
private struct GameCardButton: View {
    let item: MobileGameItem
    let hue: Double
    let isLastPlayed: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Image(systemName: item.systemImage)
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 52, height: 52)
                        .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 15))
                    Spacer()
                    if isLastPlayed {
                        Text(String(localized: "Last played"))
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.white.opacity(0.22), in: Capsule())
                    }
                }
                Spacer(minLength: 18)
                Text(item.title)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 4) {
                    Text(String(localized: "Play"))
                        .font(.caption.weight(.medium))
                    Image(systemName: "chevron.right")
                        .font(.caption2.weight(.bold))
                }
                .foregroundStyle(.white.opacity(0.8))
                .padding(.top, 3)
            }
            .padding(16)
            .frame(minHeight: 164)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [
                        Color(hue: hue, saturation: 0.62, brightness: 0.78),
                        Color(hue: (hue + 0.055).truncatingRemainder(dividingBy: 1),
                              saturation: 0.82, brightness: 0.52),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 20)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(.white.opacity(0.16), lineWidth: 1)
            )
            .shadow(color: Color(hue: hue, saturation: 0.7, brightness: 0.4).opacity(0.35),
                    radius: 8, x: 0, y: 4)
        }
        .buttonStyle(GameCardPressStyle())
        .accessibilityIdentifier("toybox.card.\(item.id)")
        .accessibilityLabel(item.title)
    }
}

private struct GameCardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .brightness(configuration.isPressed ? -0.06 : 0)
            .animation(.spring(response: 0.28, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Game Screen

/// 全屏游戏页：渲染当前激活入口注入的内容视图。
@MainActor
private struct GameScreenView: View {
    @ObservedObject var model: GameLibraryModel
    let gameID: String
    @Binding var path: [String]

    var body: some View {
        Group {
            if let content = model.contentView {
                content
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // 标题留空：每个游戏自带内容区标题，避免导航栏与页内双标题。
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    path = []
                } label: {
                    Image(systemName: "square.grid.2x2")
                }
                .accessibilityLabel(String(localized: "Game Library"))
                .accessibilityIdentifier("toybox.game.library-button")
            }
        }
        .accessibilityIdentifier("toybox.game.\(gameID)")
    }
}

// MARK: - Toast

/// 主界面 Toast 包装：iOS 壳不渲染工作台 overlay 注册表，浮层直接挂在壳上。
@MainActor
private struct ToastWrapped<Content: View>: View {
    let kernel: KernelCoreContainer
    @ViewBuilder let content: Content

    var body: some View {
        if let center = kernel.resolveProvider((any ToastProviding).self) as? ToastCenter {
            ToastOverlay(content: content, center: center)
        } else {
            content
        }
    }
}
#endif