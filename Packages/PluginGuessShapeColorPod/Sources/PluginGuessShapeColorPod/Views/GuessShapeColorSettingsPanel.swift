import LumiUI
import SwiftUI

/// 设置面板：玩法、答案开关、成绩与规则。
///
/// macOS 由窗口工具栏的滑块按钮打开，iOS 由页面头部的同类按钮打开，
/// 两处都以 popover 呈现；主界面只保留题卡与本轮操作。
struct GuessShapeColorSettingsPanel: View {
    @ObservedObject var viewModel: GuessShapeColorViewModel
    @LumiTheme private var theme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label("设置", systemImage: "slider.horizontal.3")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(theme.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                scoreBand
                modeControl
                answerControl
                historyPanel
                rulesPanel
            }
            .padding(16)
        }
        .accessibilityIdentifier("toybox.guessshapecolor.settings.panel")
    }

    private var scoreBand: some View {
        HStack(spacing: 0) {
            MetricTile(title: "答对", value: "\(viewModel.stats.correctRounds)", systemImage: "checkmark.circle.fill", tint: theme.success)
            Divider()
            MetricTile(title: "正确率", value: percentText, systemImage: "chart.pie.fill", tint: theme.primary)
            Divider()
            MetricTile(title: "连对", value: "\(viewModel.stats.currentStreak)", systemImage: "flame.fill", tint: theme.warning)
        }
        .frame(height: 98)
        .panelStyle()
    }

    private var modeControl: some View {
        ControlSection(title: "玩法", systemImage: "arrow.left.arrow.right.circle.fill") {
            Picker("", selection: $viewModel.mode) {
                ForEach(GuessMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .accessibilityLabel("玩法选择")
            .accessibilityHint("切换家长描述或孩子描述玩法")

            Text(viewModel.mode.prompt)
                .font(.callout.weight(.semibold))
                .foregroundStyle(theme.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var answerControl: some View {
        ControlSection(title: "答案", systemImage: "eye.fill") {
            Toggle("显示答案", isOn: $viewModel.showsAnswer)
                .font(.headline.weight(.bold))
                .toggleStyle(.switch)
                .accessibilityLabel("显示答案")
                .accessibilityHint("打开后题卡直接显示答案，适合家长示范")
        }
    }

    private var historyPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("成绩", systemImage: "list.bullet.clipboard.fill")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(theme.textSecondary)
                Spacer()
                Button {
                    viewModel.resetStats()
                } label: {
                    // 44x44pt 触控热区 + 淡色底衬，避免 22pt 裸图标难点到。
                    Image(systemName: "trash")
                        .foregroundStyle(theme.textSecondary)
                        .frame(minWidth: 44, minHeight: 44)
                        .background(theme.elevatedSurface.opacity(0.42), in: RoundedRectangle(cornerRadius: 8))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .help("清空成绩")
                .accessibilityLabel("清空成绩")
            }

            StatRow(title: "总题数", value: "\(viewModel.stats.totalRounds)")
            StatRow(title: "不会", value: "\(viewModel.stats.missedRounds)")
            StatRow(title: "跳过", value: "\(viewModel.stats.skippedRounds)")
            StatRow(title: "最佳连对", value: "\(viewModel.stats.bestStreak)")
            StatRow(title: "平均答对用时", value: durationText(viewModel.stats.averageCorrectDuration))

            if !viewModel.stats.records.isEmpty {
                Divider()

                LazyVStack(alignment: .leading, spacing: 8) {
                    ForEach(viewModel.stats.records.prefix(12)) { record in
                        HistoryRow(record: record)
                    }
                }
            }
        }
        .padding(14)
        .panelStyle()
    }

    private var rulesPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("规则", systemImage: "book")
                .font(.headline.weight(.bold))
                .foregroundStyle(theme.textSecondary)
            ruleLine("一人描述卡片的颜色和形状，另一人猜出物品。")
            ruleLine("猜对点“答对了”，猜不出点“不会”，也可以“跳过”。")
            ruleLine("每轮自动计时，暂停后可以继续或直接进入下一题。")
            ruleLine("成绩保存在本机，可以随时清空。")
        }
        .padding(14)
        .panelStyle()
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

    private var percentText: String {
        "\(Int((viewModel.stats.accuracy * 100).rounded()))%"
    }

    private func durationText(_ duration: TimeInterval) -> String {
        guard duration > 0 else { return "--" }
        return "\(Int(duration.rounded())) 秒"
    }
}

private struct HistoryRow: View {
    let record: GuessRoundRecord
    @LumiTheme private var theme

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(tint)
                .frame(width: 18)
            VStack(alignment: .leading, spacing: 2) {
                Text(record.itemName)
                    .font(.callout.weight(.heavy))
                Text("\(record.mode.title) · \(Int(record.duration.rounded())) 秒")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.textSecondary)
            }
            Spacer()
        }
        .padding(8)
        .background(theme.elevatedSurface.opacity(0.42), in: RoundedRectangle(cornerRadius: 8))
    }

    private var icon: String {
        switch record.outcome {
        case .correct: "checkmark.circle.fill"
        case .missed: "questionmark.circle.fill"
        case .skipped: "forward.circle.fill"
        }
    }

    private var tint: Color {
        switch record.outcome {
        case .correct: theme.success
        case .missed: theme.warning
        case .skipped: theme.textSecondary
        }
    }
}

private struct MetricTile: View {
    let title: String
    let value: String
    let systemImage: String
    let tint: Color
    @LumiTheme private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: systemImage)
                .font(.title3.weight(.heavy))
                .foregroundStyle(tint)
            Text(title)
                .font(.caption.weight(.heavy))
                .foregroundStyle(theme.textSecondary)
            Text(value)
                .font(.title3.weight(.heavy))
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(14)
    }
}

private struct StatRow: View {
    let title: String
    let value: String
    @LumiTheme private var theme

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(theme.textSecondary)
            Spacer()
            Text(value)
                .fontWeight(.heavy)
                .monospacedDigit()
        }
        .font(.callout)
    }
}

private struct ControlSection<Content: View>: View {
    let title: String
    let systemImage: String
    @ViewBuilder let content: Content

    var body: some View {
        themedBody
    }

    @LumiTheme private var theme

    private var themedBody: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: systemImage)
                .font(.headline.weight(.bold))
                .foregroundStyle(theme.textSecondary)
            content
        }
        .padding(14)
        .panelStyle()
    }
}

private struct PanelModifier: ViewModifier {
    @LumiTheme private var theme

    func body(content: Content) -> some View {
        content
            .background(theme.surface, in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(theme.divider)
            }
            .shadow(color: .black.opacity(0.07), radius: 20, y: 10)
    }
}

private extension View {
    func panelStyle() -> some View {
        modifier(PanelModifier())
    }
}