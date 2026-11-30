import SwiftUI

/// 植物防线设置面板：难度、战场信息与规则。
///
/// 从设置入口（macOS 工具栏 / iOS 头部齿轮）以 popover 打开，
/// 主界面只保留草坪、植物栏和对局命令。
struct PlantDefenseSettingsPanel: View {
    @ObservedObject var viewModel: PlantDefenseViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label("设置", systemImage: "gearshape.fill")
                    .font(.title3.weight(.heavy))
                    .accessibilityAddTraits(.isHeader)

                difficultyControl
                fieldStatus
                rules
            }
            .padding(16)
        }
        .accessibilityIdentifier("toybox.plantdefense.settings.panel")
    }

    private var difficultyControl: some View {
        ControlSection(title: "难度", systemImage: "slider.horizontal.3") {
            VStack(alignment: .leading, spacing: 8) {
                Picker("", selection: $viewModel.difficulty) {
                    ForEach(DefenseDifficulty.allCases) { difficulty in
                        Text(difficulty.title).tag(difficulty)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("toybox.plantdefense.difficulty")
                .accessibilityLabel("难度选择")
                .accessibilityHint("切换难度会开始新的一局")

                Text("切换难度会开始新的一局。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var fieldStatus: some View {
        ControlSection(title: "战场", systemImage: "waveform.path.ecg") {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("阳光 \(viewModel.sun)")
                    Spacer()
                    Text("分数 \(viewModel.score)")
                    Spacer()
                    Text("时间 \(timeText)")
                }
                .font(.callout.weight(.heavy))
                .monospacedDigit()

                Divider()

                StatusRow(title: "波次", value: viewModel.progressText)
                StatusRow(title: "植物", value: "\(viewModel.plants.count)")
                StatusRow(title: "僵尸", value: "\(viewModel.zombies.count)")
                StatusRow(title: "子弹", value: "\(viewModel.projectiles.count)")
                StatusRow(title: "掉落阳光", value: "\(viewModel.floatingSuns.count)")

                Text(viewModel.message)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineLimit(2)
            }
        }
    }

    private var rules: some View {
        ControlSection(title: "规则", systemImage: "book") {
            VStack(alignment: .leading, spacing: 6) {
                ruleLine("先点「开始」，再在草坪格子里种下植物。")
                ruleLine("收集向日葵和天空掉落的阳光，用阳光种植物。")
                ruleLine("豌豆射手攻击同一行的僵尸，坚果墙替队友挡咬。")
                ruleLine("樱桃炸弹种下即引爆，清掉周围一片僵尸。")
                ruleLine("挡住所有波次就守住防线，被突破则失守。")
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

    private var timeText: String {
        let seconds = Int(viewModel.elapsed)
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

private struct StatusRow: View {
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