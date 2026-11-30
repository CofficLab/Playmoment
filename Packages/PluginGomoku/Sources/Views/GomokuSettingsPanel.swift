import LumiUI
import SwiftUI

/// 五子棋设置面板：模式、电脑强度、棋谱与规则，从主界面的设置按钮、
/// 或 macOS 工具栏设置入口以 popover 打开；主界面只保留棋盘与对局命令。
struct GomokuSettingsPanel: View {
    @ObservedObject var viewModel: GomokuViewModel
    @LumiTheme private var theme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label("设置", systemImage: "gearshape.fill")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(theme.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                controlSection(title: "模式", systemImage: "person.2") {
                    Picker("", selection: $viewModel.mode) {
                        ForEach(GomokuMode.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("toybox.gomoku.mode")
                    .accessibilityLabel("玩法选择")
                    .accessibilityHint("切换人机、双人或电脑对战模式")
                }

                controlSection(title: "电脑强度", systemImage: "brain") {
                    Picker("", selection: $viewModel.aiLevel) {
                        ForEach(GomokuAILevel.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("toybox.gomoku.aiLevel")
                    .accessibilityLabel("电脑强度选择")
                    .accessibilityHint("选择电脑走棋的强度")
                }

                moveHistory
                rules
            }
            .padding(16)
        }
        .accessibilityIdentifier("toybox.gomoku.settings.panel")
    }

    // MARK: - 控制分组

    private func controlSection<Content: View>(
        title: String,
        systemImage: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
            Label(title, systemImage: systemImage)
                .font(.headline.weight(.bold))
                .foregroundStyle(theme.textSecondary)
            content()
        }
        .padding(DesignTokens.Spacing.md)
        .panelStyle(theme: theme)
    }

    // MARK: - 棋谱

    private var moveHistory: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
            HStack {
                Label("棋谱", systemImage: "list.number")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(theme.textSecondary)
                Spacer()
                Text("\(viewModel.history.count)")
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(theme.textSecondary)
            }
            ScrollView {
                LazyVStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                    if viewModel.history.isEmpty {
                        Label("还没有落子，点棋盘开始。", systemImage: "hand.tap.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(theme.textTertiary)
                            .padding(.vertical, 8)
                    }
                    ForEach(Array(viewModel.history.reversed().enumerated()), id: \.element.id) { _, move in
                        HStack {
                            Text("\(move.index).")
                                .monospacedDigit()
                                .foregroundStyle(theme.textSecondary)
                                .frame(width: 34, alignment: .trailing)
                            Circle()
                                .fill(move.stone == .black ? Color.black : Color.white)
                                .overlay(Circle().stroke(Color.black.opacity(0.4), lineWidth: 1))
                                .frame(width: 10, height: 10)
                            Text(move.notation).fontWeight(.semibold).foregroundStyle(theme.textPrimary)
                            Spacer()
                        }
                    }
                }
            }
        }
        .padding(DesignTokens.Spacing.md)
        .frame(minHeight: 200)
        .panelStyle(theme: theme)
        .accessibilityLabel("棋谱记录")
        .accessibilityHint("显示最近落下的棋子")
    }

    // MARK: - 规则

    private var rules: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
            Label("规则", systemImage: "book")
                .font(.headline.weight(.bold))
                .foregroundStyle(theme.textSecondary)
            ruleLine("黑方先行，双方轮流在交叉点落子。")
            ruleLine("横、竖或斜线先连成五子的一方获胜。")
            ruleLine("人机模式中，白方由电脑落子。")
            ruleLine("棋谱记录每一步，可随时悔棋重来。")
        }
        .padding(DesignTokens.Spacing.md)
        .panelStyle(theme: theme)
    }

    private func ruleLine(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Text("•")
            Text(text)
        }
        .font(.footnote)
        .foregroundStyle(theme.textSecondary)
        .fixedSize(horizontal: false, vertical: true)
    }
}

private extension View {
    /// 统一的 LumiUI 面板样式：柔和表面 + 主题分隔线边框。
    func panelStyle(theme: any LumiUITheme) -> some View {
        appSurface(
            style: .subtle,
            cornerRadius: DesignTokens.Radius.md,
            borderColor: theme.divider
        )
    }
}