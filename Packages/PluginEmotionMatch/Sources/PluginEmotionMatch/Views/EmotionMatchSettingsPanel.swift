import SwiftUI

/// 情绪配对设置面板：本局成绩、玩法说明与历史成绩。
///
/// 从 macOS 工具栏 / iOS 头部的设置入口以 popover 打开，
/// 主界面只保留配对板与「新一轮」命令。
struct EmotionMatchSettingsPanel: View {
    @ObservedObject var viewModel: EmotionMatchViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label("设置", systemImage: "slider.horizontal.3")
                    .font(.title3.weight(.heavy))
                    .accessibilityAddTraits(.isHeader)

                scoreBand
                guidePanel
                historyPanel
            }
            .padding(16)
        }
        .accessibilityIdentifier("toybox.emotionmatch.settings.panel")
    }

    private var scoreBand: some View {
        HStack(spacing: 0) {
            MetricTile(
                title: "已配对",
                value: "\(viewModel.matchedCount)/\(viewModel.totalPairs)",
                systemImage: "checkmark.circle.fill",
                tint: .green
            )
            Divider()
            MetricTile(
                title: "再想想",
                value: "\(viewModel.mistakes)",
                systemImage: "arrow.counterclockwise",
                tint: .orange
            )
        }
        .frame(height: 98)
        .panelStyle()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("本局已配对 \(viewModel.matchedCount) 组，共 \(viewModel.totalPairs) 组，再想想 \(viewModel.mistakes) 次")
    }

    private var guidePanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("玩法", systemImage: "lightbulb.fill")
                .font(.headline.weight(.bold))
                .foregroundStyle(.secondary)
            Text("让孩子先说出表情名字，再说说为什么这个场景会有这种心情。配错时只提示再想想。")
                .font(.callout.weight(.semibold))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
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
                .accessibilityHint("清除累计成绩与历史记录")
            }

            StatRow(title: "完成轮数", value: "\(viewModel.stats.roundsPlayed)")
            StatRow(title: "总配对", value: "\(viewModel.stats.totalCorrectPairs)")
            StatRow(title: "最好一轮", value: "\(viewModel.stats.bestRoundPairs)")
            StatRow(title: "总再想想", value: "\(viewModel.stats.totalMistakes)")

            if !viewModel.stats.records.isEmpty {
                Divider()

                LazyVStack(alignment: .leading, spacing: 8) {
                    ForEach(viewModel.stats.records.prefix(10)) { record in
                        HistoryRow(record: record)
                    }
                }
            }
        }
        .padding(14)
        .panelStyle()
        .accessibilityLabel("成绩记录")
        .accessibilityHint("显示累计成绩与最近十次配对记录")
    }
}

private struct HistoryRow: View {
    let record: EmotionMatchRecord

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "face.smiling.fill")
                .foregroundStyle(Color.emotionMatchAccent)
                .frame(width: 18)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(record.correctPairs) 组配对")
                    .font(.callout.weight(.heavy))
                Text("\(Int(record.duration)) 秒 · 再想想 \(record.mistakes)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(8)
        .background(Color.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 8))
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