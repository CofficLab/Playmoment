import Foundation
import LumiUI
import SwiftUI

/// 连连看设置面板：难度、对局进度与规则。
///
/// macOS 从窗口工具栏的设置按钮打开，iOS 从头部齿轮打开；
/// 主界面正文只保留棋盘与命令条，不再内联配置控件。
struct LinkGameSettingsPanel: View {
    @ObservedObject var viewModel: LinkGameViewModel
    @LumiTheme private var theme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label("设置", systemImage: "gearshape.fill")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(theme.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                difficultyCard
                progressCard
                rulesCard
            }
            .padding(16)
        }
        .accessibilityIdentifier("com.coffic.linkgame.settings.panel")
    }

    // MARK: - Difficulty

    private var difficultyCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("难度", systemImage: "dial.high")
                .font(.headline.weight(.bold))
                .foregroundStyle(theme.textSecondary)

            Picker("难度", selection: $viewModel.difficulty) {
                ForEach(LinkGameDifficulty.allCases, id: \.self) { difficulty in
                    Text(difficulty.rawValue).tag(difficulty)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .disabled(viewModel.gameState == .playing)
            .accessibilityLabel("难度选择")
            .accessibilityHint("选择棋盘大小和倒计时时长")
            .accessibilityIdentifier("com.coffic.linkgame.difficulty")

            Text("\(viewModel.difficulty.rows) × \(viewModel.difficulty.columns) 棋盘 · \(Int(viewModel.difficulty.timeLimit)) 秒倒计时")
                .font(.caption)
                .foregroundStyle(theme.textSecondary)

            Text("对局进行中不能切换难度；空闲或结束后切换会立刻开始新的一局。")
                .font(.caption)
                .foregroundStyle(theme.textTertiary)
        }
        .padding(14)
        .linkPanel(theme)
    }

    // MARK: - Progress

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("对局进度", systemImage: "chart.bar.fill")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(theme.textSecondary)
                Spacer()
                Text(viewModel.statusText)
                    .font(.callout.weight(.heavy))
                    .foregroundStyle(viewModel.gameState == .won ? theme.success : theme.textSecondary)
            }

            if viewModel.totalTileCount > 0 {
                ProgressView(
                    value: Double(viewModel.totalTileCount - viewModel.remainingTileCount),
                    total: Double(viewModel.totalTileCount)
                )
                .tint(viewModel.gameState == .won ? theme.success : theme.primary)
            }

            HStack(spacing: 16) {
                statItem(title: "得分", value: "\(viewModel.score)")
                statItem(title: "剩余时间", value: timeText)
                statItem(title: "剩余方块", value: "\(viewModel.remainingTileCount) / \(viewModel.totalTileCount)")
            }
        }
        .padding(14)
        .linkPanel(theme)
    }

    private func statItem(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption)
                .foregroundStyle(theme.textSecondary)
            Text(value)
                .font(.callout.monospacedDigit().weight(.heavy))
                .foregroundStyle(theme.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var timeText: String {
        let total = max(0, Int(viewModel.timeRemaining))
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    // MARK: - Rules

    private var rulesCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("规则", systemImage: "book")
                .font(.headline.weight(.bold))
                .foregroundStyle(theme.textSecondary)
            ruleLine("点选两张相同图案，若能用不超过两次转弯的路径连通，即可消除。")
            ruleLine("连线不能穿过尚未消除的方块。")
            ruleLine("没有可消方块时会自动洗牌；点「提示」会高亮一对可消图案。")
            ruleLine("在倒计时结束前清空全部方块即过关。")
        }
        .padding(14)
        .linkPanel(theme)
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
    func linkPanel(_ theme: any LumiUITheme) -> some View {
        background(theme.surface, in: RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(theme.divider)
            }
    }
}