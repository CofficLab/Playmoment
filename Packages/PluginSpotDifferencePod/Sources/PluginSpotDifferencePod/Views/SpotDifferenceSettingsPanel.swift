import SwiftUI

/// 找不同设置面板：难度、成绩与规则，从设置按钮以 popover 打开，
/// 主界面只保留画面、差异清单与对局命令。
struct SpotDifferenceSettingsPanel: View {
    @ObservedObject var viewModel: SpotDifferenceViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label("设置", systemImage: "gearshape.fill")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(.primary)
                    .accessibilityAddTraits(.isHeader)

                difficultyControl
                scoreBand
                historyPanel
                rulesPanel
            }
            .padding(16)
        }
        .accessibilityIdentifier("toybox.spotdifference.settings.panel")
    }

    private var difficultyControl: some View {
        ControlSection(title: "难度", systemImage: "slider.horizontal.3") {
            VStack(alignment: .leading, spacing: 8) {
                Picker("", selection: $viewModel.difficulty) {
                    ForEach(SpotDifficulty.allCases) { difficulty in
                        Text(difficulty.title).tag(difficulty)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .accessibilityIdentifier("toybox.spotdifference.difficulty")
                .accessibilityLabel("难度选择")
                .accessibilityHint("切换难度会开始新的一关")

                Text("切换难度会开始新的一关。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var scoreBand: some View {
        HStack(spacing: 0) {
            MetricTile(title: "已找到", value: "\(viewModel.foundCount)/\(viewModel.totalDifferences)", systemImage: "scope", tint: .spotDifferenceAccent)
            Divider()
            MetricTile(title: "误点", value: "\(viewModel.mistakes)", systemImage: "xmark.circle.fill", tint: .orange)
            Divider()
            MetricTile(title: "提示", value: "\(viewModel.hintsUsed)", systemImage: "lightbulb.fill", tint: .spotDifferenceWarm)
        }
        .frame(height: 98)
        .panelStyle()
    }

    private var historyPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("成绩", systemImage: "list.bullet.clipboard.fill")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    viewModel.resetStats()
                } label: {
                    // 44x44pt 触控热区 + 淡色底衬，避免 22pt 裸图标难点到。
                    Image(systemName: "trash")
                        .foregroundStyle(.secondary)
                        .frame(minWidth: 44, minHeight: 44)
                        .background(Color.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 8))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .help("清空成绩")
                .accessibilityLabel("清空成绩")
            }

            StatRow(title: "完成关卡", value: "\(viewModel.stats.completedRounds)")
            StatRow(title: "最佳用时", value: durationText(viewModel.stats.bestDuration ?? 0))
            StatRow(title: "平均用时", value: durationText(viewModel.stats.averageDuration))
            StatRow(title: "总误点", value: "\(viewModel.stats.totalMistakes)")
            StatRow(title: "总提示", value: "\(viewModel.stats.totalHints)")

            Divider()

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 8) {
                    ForEach(viewModel.stats.records.prefix(12)) { record in
                        HistoryRow(record: record)
                    }
                }
            }
        }
        .padding(14)
        .frame(minHeight: 240, alignment: .top)
        .panelStyle()
        .accessibilityLabel("成绩记录")
        .accessibilityHint("显示最近完成的关卡")
    }

    private var rulesPanel: some View {
        ControlSection(title: "规则", systemImage: "book") {
            VStack(alignment: .leading, spacing: 8) {
                ruleLine("对照左右两幅图，找出所有不一样的地方。")
                ruleLine("点中不同处会画出圆圈；点错会记一次误点。")
                ruleLine("提示一下会圈出下一处还没找到的差异。")
                ruleLine("找齐全部差异即完成本关，用时与误点会记入成绩。")
            }
        }
    }

    private func ruleLine(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Text("•")
            Text(text)
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func durationText(_ duration: TimeInterval) -> String {
        guard duration > 0 else { return "--" }
        let seconds = Int(duration.rounded())
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

private struct HistoryRow: View {
    let record: SpotRoundRecord

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Color.green)
                .frame(width: 18)
            VStack(alignment: .leading, spacing: 2) {
                Text(record.levelTitle)
                    .font(.callout.weight(.heavy))
                Text("\(record.difficulty.title) · \(durationText(record.duration)) · 误点 \(record.mistakes)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(8)
        .background(Color.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 8))
    }

    private func durationText(_ duration: TimeInterval) -> String {
        let seconds = Int(duration.rounded())
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

private struct MetricTile: View {
    let title: String
    let value: String
    let systemImage: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: systemImage)
                .font(.title3.weight(.heavy))
                .foregroundStyle(tint)
            Text(title)
                .font(.caption.weight(.heavy))
                .foregroundStyle(.secondary)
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

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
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
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: systemImage)
                .font(.headline.weight(.bold))
                .foregroundStyle(.secondary)
            content
        }
        .padding(14)
        .panelStyle()
    }
}

private struct PanelModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(.black.opacity(0.10))
            }
            .shadow(color: .black.opacity(0.07), radius: 20, y: 10)
    }
}

private extension View {
    func panelStyle() -> some View {
        modifier(PanelModifier())
    }
}