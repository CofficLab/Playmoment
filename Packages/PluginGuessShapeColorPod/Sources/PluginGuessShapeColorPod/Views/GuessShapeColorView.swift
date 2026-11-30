import LumiUI
import SwiftUI

struct GuessShapeColorView: View {
    @ObservedObject var viewModel: GuessShapeColorViewModel
    @LumiTheme private var theme
    @Environment(\.scenePhase) private var scenePhase
    #if os(iOS)
    @State private var showingSettings = false
    #endif

    var body: some View {
        Group {
            #if os(iOS)
            // iOS 自管滚动（插件侧把 GameActivityEntry.scrollsContent 置 false，
            // 退出共享壳的全页 ScrollView）：主操作栏用 safeAreaInset 钉在屏幕
            // 底部拇指可达区，其余内容在上方自带的纵向 ScrollView 中滚动。
            GeometryReader { proxy in
                ScrollView(.vertical) {
                    content(width: proxy.size.width)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                pinnedActionBar
            }
            #else
            GeometryReader { proxy in
                content(width: proxy.size.width)
                    .frame(minHeight: proxy.size.height, alignment: .top)
            }
            #endif
        }
        .onChange(of: scenePhase) { _, newPhase in
            // 共享生命周期模式（同 SnakeKidsPodMainView）：离开前台即暂停。
            // 游戏自带“暂停/继续”按钮，回到前台保持暂停，由玩家手动恢复。
            guard newPhase != .active else { return }
            viewModel.pauseForInterruption()
        }
    }

    private func content(width: CGFloat) -> some View {
        let isWide = width >= 980
        let horizontalPadding: CGFloat = isWide ? 28 : 16
        let contentWidth = max(0, width - horizontalPadding * 2)
        let verticalPadding: CGFloat = isWide ? 26 : 14
        let spacing: CGFloat = isWide ? 18 : 14
        let maxCardWidth: CGFloat = isWide ? min(840, contentWidth) : min(760, contentWidth)

        return VStack(spacing: spacing) {
            #if os(iOS)
            header
            GuessCardView(viewModel: viewModel)
                .frame(width: maxCardWidth)
            #else
            // macOS 无页面头部：题卡占满剩余高度并居中，设置全部收进工具栏。
            GuessCardView(viewModel: viewModel)
                .frame(maxWidth: maxCardWidth, maxHeight: .infinity)
            commandBar
                .frame(maxWidth: 680)
            #endif
        }
        .frame(width: min(1200, contentWidth))
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
    }

    #if os(macOS)
    /// macOS 命令栏：本轮答对/不会/跳过/暂停/下一题等宽居中，配置收进工具栏设置。
    private var commandBar: some View {
        HStack(spacing: 8) {
            Button {
                viewModel.recordCorrect()
            } label: {
                Label("答对了", systemImage: "checkmark.circle.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityLabel("答对了")
            .accessibilityHint("记录本轮猜对并开始下一题")

            Button {
                viewModel.recordMissed()
            } label: {
                Label("不会", systemImage: "questionmark.circle")
                    .frame(maxWidth: .infinity)
            }
            .accessibilityLabel("不会")
            .accessibilityHint("记录本轮没有猜出并开始下一题")

            Button {
                viewModel.skipRound()
            } label: {
                Label("跳过", systemImage: "forward.fill")
                    .frame(maxWidth: .infinity)
            }
            .accessibilityLabel("跳过")
            .accessibilityHint("跳过本轮并开始下一题")

            Button {
                viewModel.pauseOrResume()
            } label: {
                Label(
                    viewModel.isRunning ? "暂停" : "继续",
                    systemImage: viewModel.isRunning ? "pause.fill" : "play.fill"
                )
                .frame(maxWidth: .infinity)
            }
            .accessibilityLabel(viewModel.isRunning ? "暂停" : "继续")
            .accessibilityHint("暂停或继续本轮计时")

            Button {
                viewModel.startRound()
            } label: {
                Label("下一题", systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
            }
            .accessibilityLabel("下一题")
            .accessibilityHint("直接换一道新题")
        }
        .controlSize(.large)
    }
    #endif

    #if os(iOS)
    /// 底部固定操作栏：答对了 / 不会 / 跳过 / 暂停 / 下一题 常驻拇指可达区。
    private var pinnedActionBar: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                Button {
                    viewModel.recordCorrect()
                } label: {
                    Label("答对了", systemImage: "checkmark.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)

                Button {
                    viewModel.recordMissed()
                } label: {
                    Label("不会", systemImage: "questionmark.circle")
                        .frame(maxWidth: .infinity)
                }
            }

            HStack(spacing: 8) {
                Button {
                    viewModel.skipRound()
                } label: {
                    Label("跳过", systemImage: "forward.fill")
                        .frame(maxWidth: .infinity)
                }

                Button {
                    viewModel.pauseOrResume()
                } label: {
                    Label(viewModel.isRunning ? "暂停" : "继续", systemImage: viewModel.isRunning ? "pause.fill" : "play.fill")
                        .frame(maxWidth: .infinity)
                }

                Button {
                    viewModel.startRound()
                } label: {
                    Label("下一题", systemImage: "arrow.clockwise")
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .controlSize(.large)
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background {
            Rectangle()
                .fill(.regularMaterial)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(theme.divider)
                        .frame(height: 1)
                }
                .ignoresSafeArea(edges: .bottom)
        }
    }
    #endif

    #if os(iOS)
    /// iOS 头部：游戏名、状态与设置入口；macOS 全部收进工具栏。
    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("GuessShapeColorPod")
                        .font(.caption.weight(.heavy))
                        .foregroundStyle(theme.primary)
                    Text("颜色形状猜猜猜")
                        .font(.title.weight(.heavy))
                }

                Spacer(minLength: 8)

                settingsButton
            }

            VStack(alignment: .leading, spacing: 6) {
                Label(viewModel.progressText, systemImage: viewModel.isRunning ? "timer" : "pause.circle")
                    .font(.headline.weight(.heavy))
                Text(viewModel.message)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
            .background(theme.surface, in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(theme.divider)
            }
        }
    }

    private var settingsButton: some View {
        Button {
            showingSettings.toggle()
        } label: {
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(theme.textPrimary)
                .frame(width: 38, height: 38)
                .background(theme.surface, in: RoundedRectangle(cornerRadius: 8))
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(theme.divider)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("设置")
        .accessibilityHint("打开玩法、答案、成绩和规则设置")
        .popover(isPresented: $showingSettings, arrowEdge: .bottom) {
            GuessShapeColorSettingsPanel(viewModel: viewModel)
                .frame(
                    minWidth: 340,
                    idealWidth: 380,
                    maxWidth: 420,
                    minHeight: 440,
                    idealHeight: 620,
                    maxHeight: 720
                )
                .presentationCompactAdaptation(.sheet)
        }
    }
    #endif
}

private struct GuessCardView: View {
    @ObservedObject var viewModel: GuessShapeColorViewModel
    @LumiTheme private var theme

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Label(viewModel.mode.title, systemImage: "person.2.fill")
                    .font(.headline.weight(.heavy))
                    .foregroundStyle(theme.textSecondary)
                Spacer()
                Text(timeText)
                    .font(.title3.weight(.heavy))
                    .monospacedDigit()
                    .foregroundStyle(theme.primary)
            }

            #if os(iOS)
            iosSubjectStage
            #else
            subjectStage
            #endif

            KeywordGrid(keywords: viewModel.currentItem.keywords)

            focusBar
        }
        #if os(iOS)
        .padding(14)
        #else
        .padding(18)
        #endif
        .background(theme.surface, in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(theme.divider, lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.10), radius: 24, y: 14)
    }

    #if os(iOS)
    private var iosSubjectStage: some View {
        VStack(spacing: 12) {
            GeometryReader { proxy in
                let shapeLength = min(128, max(88, proxy.size.width * 0.34))

                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: viewModel.currentItem.bodyHex).opacity(0.18),
                                    Color(hex: viewModel.currentItem.accentHex).opacity(0.12),
                                    theme.elevatedSurface.opacity(0.70)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    VStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(Color(hex: viewModel.currentItem.bodyHex))
                                .frame(width: shapeLength, height: shapeLength)
                                .shadow(color: Color(hex: viewModel.currentItem.bodyHex).opacity(0.32), radius: 20, y: 12)

                            Image(systemName: viewModel.currentItem.icon)
                                .font(.system(size: shapeLength * 0.44, weight: .heavy))
                                .symbolRenderingMode(.hierarchical)
                                .foregroundStyle(.white)
                        }

                        VStack(spacing: 6) {
                            Text(viewModel.showsAnswer ? viewModel.currentItem.name : "答案已隐藏")
                                .font(.title2.weight(.heavy))
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                                .contentTransition(.opacity)
                            Text("\(viewModel.currentItem.colorName) · \(viewModel.currentItem.shapeName) · \(viewModel.currentItem.category)")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(theme.textSecondary)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(12)
                }
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 240)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 8)], spacing: 8) {
                FactPill(title: "颜色", value: viewModel.currentItem.colorName, systemImage: "paintpalette.fill")
                FactPill(title: "形状", value: viewModel.currentItem.shapeName, systemImage: "triangle.circle.fill")
                FactPill(title: "用途", value: viewModel.currentItem.useHint, systemImage: "lightbulb.fill")
            }
        }
    }
    #endif

    private var subjectStage: some View {
        VStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: viewModel.currentItem.bodyHex).opacity(0.18),
                                Color(hex: viewModel.currentItem.accentHex).opacity(0.12),
                                theme.elevatedSurface.opacity(0.70)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                VStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(Color(hex: viewModel.currentItem.bodyHex))
                            .frame(width: 170, height: 170)
                            .shadow(color: Color(hex: viewModel.currentItem.bodyHex).opacity(0.32), radius: 26, y: 16)

                        Image(systemName: viewModel.currentItem.icon)
                            .font(.system(size: 78, weight: .heavy))
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.white)
                    }

                    VStack(spacing: 8) {
                        Text(viewModel.showsAnswer ? viewModel.currentItem.name : "答案已隐藏")
                            .font(.system(size: 32, weight: .heavy))
                            .contentTransition(.opacity)
                        Text("\(viewModel.currentItem.colorName) · \(viewModel.currentItem.shapeName) · \(viewModel.currentItem.category)")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(theme.textSecondary)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 300)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            HStack(spacing: 8) {
                FactPill(title: "颜色", value: viewModel.currentItem.colorName, systemImage: "paintpalette.fill")
                FactPill(title: "形状", value: viewModel.currentItem.shapeName, systemImage: "triangle.circle.fill")
                FactPill(title: "用途", value: viewModel.currentItem.useHint, systemImage: "lightbulb.fill")
            }
        }
    }

    private var focusBar: some View {
        #if os(iOS)
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 8)], alignment: .leading, spacing: 8) {
            ForEach(viewModel.currentItem.focus) { focus in
                Label(focus.title, systemImage: icon(for: focus))
                    .font(.caption.weight(.heavy))
                    .padding(.horizontal, 10)
                    .frame(maxWidth: .infinity, minHeight: 36, alignment: .leading)
                    .foregroundStyle(theme.primary)
                    .background(theme.primary.opacity(0.12), in: Capsule())
            }
        }
        #else
        HStack(spacing: 10) {
            ForEach(viewModel.currentItem.focus) { focus in
                Label(focus.title, systemImage: icon(for: focus))
                    .font(.caption.weight(.heavy))
                    .padding(.horizontal, 10)
                    .frame(height: 30)
                    .foregroundStyle(theme.primary)
                    .background(theme.primary.opacity(0.12), in: Capsule())
            }
            Spacer()
        }
        #endif
    }

    private var timeText: String {
        let seconds = Int(viewModel.elapsed)
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    private func icon(for focus: LearningFocus) -> String {
        switch focus {
        case .observation: "eye.fill"
        case .language: "text.bubble.fill"
        case .association: "sparkles"
        }
    }
}

private struct KeywordGrid: View {
    let keywords: [String]
    @LumiTheme private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("描述关键词", systemImage: "quote.bubble.fill")
                .font(.headline.weight(.heavy))
                .foregroundStyle(theme.textSecondary)

            #if os(iOS)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 88), spacing: 10)], spacing: 10) {
                ForEach(keywords, id: \.self) { keyword in
                    Text(keyword)
                        .font(.headline.weight(.heavy))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(theme.elevatedSurface.opacity(0.72), in: RoundedRectangle(cornerRadius: 8))
                        .overlay {
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(theme.divider, lineWidth: 1)
                        }
                }
            }
            #else
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                ForEach(keywords, id: \.self) { keyword in
                    Text(keyword)
                        .font(.headline.weight(.heavy))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(theme.elevatedSurface.opacity(0.72), in: RoundedRectangle(cornerRadius: 8))
                        .overlay {
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(theme.divider, lineWidth: 1)
                        }
                }
            }
            #endif
        }
    }
}

private struct FactPill: View {
    let title: String
    let value: String
    let systemImage: String
    @LumiTheme private var theme

    var body: some View {
        #if os(iOS)
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: systemImage)
                .foregroundStyle(theme.warning)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(theme.textSecondary)
                Text(value)
                    .font(.callout.weight(.heavy))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .background(theme.elevatedSurface.opacity(0.60), in: RoundedRectangle(cornerRadius: 8))
        #else
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .foregroundStyle(theme.warning)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(theme.textSecondary)
                Text(value)
                    .font(.callout.weight(.heavy))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
        }
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .background(theme.elevatedSurface.opacity(0.60), in: RoundedRectangle(cornerRadius: 8))
        #endif
    }
}