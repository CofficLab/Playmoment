import SwiftUI

/// 设置与学习信息面板：从设置入口以 popover 打开，
/// 主界面只保留每日字表与学习舞台。
struct HanziSettingsPanel: View {
    @ObservedObject var viewModel: HanZiPodViewModel
    @State private var showingResetConfirmation = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label("设置", systemImage: "gearshape.fill")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(Color.hanziAccentDark)
                    .accessibilityAddTraits(.isHeader)

                metricBand
                todayPanel
                guidancePanel
                progressPanel
            }
            .padding(16)
        }
        .accessibilityIdentifier("toybox.hanzi.settings.panel")
        .alert("重置学习数据？", isPresented: $showingResetConfirmation) {
            Button("取消", role: .cancel) {}
            Button("重置", role: .destructive) {
                viewModel.resetStats()
            }
        } message: {
            Text("星星、正确率和掌握度会被清空，今天的字表也会重新安排。")
        }
    }

    private var metricBand: some View {
        HStack(spacing: 0) {
            MetricTile(title: "星星", value: "\(viewModel.stats.stars)", systemImage: "star.fill", tint: Color.hanziWarm)
            Divider()
            MetricTile(title: "已学", value: "\(viewModel.stats.lessonsCompleted)", systemImage: "checkmark.seal.fill", tint: Color.hanziLeaf)
            Divider()
            MetricTile(title: "正确率", value: viewModel.stats.accuracyText, systemImage: "target", tint: Color.hanziAccent)
        }
        .frame(height: 98)
        .panelStyle()
    }

    private var todayPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("今日识字", systemImage: "calendar")
                .font(.headline.weight(.bold))
                .foregroundStyle(.secondary)

            ForEach(viewModel.dailyCharacters) { item in
                HStack(spacing: 10) {
                    Text(item.character)
                        .font(.title2.weight(.black))
                        .frame(width: 36, height: 36)
                        .background(Color(hex: item.themeColorHex).opacity(0.18), in: RoundedRectangle(cornerRadius: 8))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(item.pinyinWithTone)  \(item.meaning)")
                            .font(.callout.weight(.heavy))
                            .lineLimit(1)
                        Text("掌握度 \(viewModel.stats.progress[item.id]?.mastery ?? 0) / 4")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
            }
        }
        .padding(14)
        .panelStyle()
    }

    private var guidancePanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("陪学提示", systemImage: "lightbulb.fill")
                .font(.headline.weight(.bold))
                .foregroundStyle(.secondary)
            Text("先看字形，再听读音，找一找能组的词，然后做选择和描红。答对或完成练习后，系统会记录星星、正确率和掌握度。")
                .font(.callout.weight(.semibold))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .panelStyle()
    }

    private var progressPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("学习数据", systemImage: "chart.bar.fill")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    showingResetConfirmation = true
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .help("重置学习数据")
                .accessibilityLabel("重置学习数据")
                .accessibilityHint("弹出确认后清空星星、正确率和掌握度")
            }

            StatRow(title: "答题次数", value: "\(viewModel.stats.quizzesAnswered)")
            StatRow(title: "正确次数", value: "\(viewModel.stats.correctAnswers)")
            StatRow(title: "描红次数", value: "\(viewModel.stats.writingPractices)")
            StatRow(title: "熟练汉字", value: "\(viewModel.stats.masteredCount)")
        }
        .padding(14)
        .panelStyle()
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
                .lineLimit(1)
                .minimumScaleFactor(0.65)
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