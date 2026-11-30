import SwiftUI

/// 挖雷设置面板：难度、声音、提示与本地战绩，从设置按钮以 popover 打开；
/// 主界面只保留棋盘、地图条和对局命令。
struct MinesweeperSettingsPanel: View {
    @ObservedObject var viewModel: MinesweeperViewModel
    @AppStorage("dotmine.lowReadingMode") private var lowReadingMode = false
    @AppStorage("dotmine.showsHintCards") private var showsHintCards = true
    @AppStorage(MinesweeperAudioSettings.Keys.isMuted) private var audioMuted = false
    @AppStorage(MinesweeperAudioSettings.Keys.effectsVolume) private var effectsVolume = 0.75
    @AppStorage(MinesweeperAudioSettings.Keys.followsSystemSilentMode) private var followsSystemSilentMode = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label("设置", systemImage: "gearshape.fill")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(MinesweeperStyle.ink)
                    .accessibilityAddTraits(.isHeader)

                difficultyCard
                assistanceCard
                audioCard
                statsCard
                instructionsCard
            }
            .padding(16)
        }
        .accessibilityIdentifier("com.coffic.dotmine.settings.panel")
        #if os(iOS)
        .onChange(of: followsSystemSilentMode) { _, _ in
            // 开关切换后立即重配 AVAudioSession（.ambient / .playback）。
            MinesweeperAudioSessionConfigurator.configure()
        }
        .onChange(of: audioMuted) { _, _ in
            MinesweeperAudioSessionConfigurator.configure()
        }
        #endif
    }

    // MARK: - Difficulty

    private var difficultyCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("难度", systemImage: "dial.high")
                .font(.headline.weight(.bold))
                .foregroundStyle(MinesweeperStyle.ink.opacity(0.72))

            Menu {
                ForEach(Difficulty.allCases, id: \.self) { diff in
                    Button {
                        viewModel.difficulty = diff
                    } label: {
                        if viewModel.difficulty == diff {
                            Label("\(diff.title) - \(diff.subtitle)", systemImage: "checkmark")
                        } else {
                            Text("\(diff.title) - \(diff.subtitle)")
                        }
                    }
                }
            } label: {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(viewModel.difficulty.title)
                            .font(.headline.weight(.bold))
                        Text(viewModel.difficulty.subtitle)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 0)

                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                }
                .foregroundStyle(MinesweeperStyle.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .contentShape(Rectangle())
            }
            .accessibilityLabel("选择难度")
            .accessibilityValue("\(viewModel.difficulty.title)，\(viewModel.difficulty.subtitle)")
            .accessibilityHint("打开后可以切换更简单或更有挑战的棋盘")
            .accessibilityIdentifier("com.coffic.dotmine.difficulty")

            Text("切换难度会重新铺开一片草地。")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .minesweeperPanel()
    }

    // MARK: - Assistance

    private var assistanceCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("提示", systemImage: "sparkles")
                .font(.headline.weight(.bold))
                .foregroundStyle(MinesweeperStyle.ink.opacity(0.72))

            Toggle("显示提示卡片", isOn: $showsHintCards)
                .font(.callout.weight(.semibold))
                .toggleStyle(.switch)
                .accessibilityLabel("显示提示卡片")
                .accessibilityHint("关闭后，点“提示一下”只给出结果声音，不再展开文字卡片")

            Toggle("低阅读模式", isOn: $lowReadingMode)
                .font(.callout.weight(.semibold))
                .toggleStyle(.switch)
                .accessibilityLabel("低阅读模式")
                .accessibilityHint("打开后主要提示会变成更短的儿童文案")
        }
        .padding(14)
        .minesweeperPanel()
    }

    // MARK: - Audio

    private var audioCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("声音", systemImage: "speaker.wave.2.fill")
                .font(.headline.weight(.bold))
                .foregroundStyle(MinesweeperStyle.ink.opacity(0.72))

            Toggle("静音", isOn: $audioMuted)
                .font(.callout.weight(.semibold))
                .toggleStyle(.switch)
                .accessibilityLabel("静音开关")
                .accessibilityHint("关闭或打开矿场音效与背景音乐")

            Toggle("跟随系统静音", isOn: $followsSystemSilentMode)
                .font(.callout.weight(.semibold))
                .toggleStyle(.switch)
                .accessibilityLabel("跟随系统静音")
                .accessibilityHint("打开后，手机或平板的静音模式会让矿场保持安静")

            VStack(alignment: .leading, spacing: 6) {
                Label("音量", systemImage: "slider.horizontal.3")
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(.secondary)

                Slider(value: $effectsVolume, in: 0...1, step: 0.05) {
                    Text("音量")
                }
                .disabled(audioMuted)
                .accessibilityLabel("音量控制")
                .accessibilityValue(audioVolumePercent)
            }
        }
        .padding(14)
        .minesweeperPanel()
    }

    // MARK: - Stats

    private var statsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("成长记录", systemImage: "star.square.on.square.fill")
                .font(.headline.weight(.bold))
                .foregroundStyle(MinesweeperStyle.ink.opacity(0.72))

            VStack(alignment: .leading, spacing: 6) {
                Label(viewModel.stats.childSummary, systemImage: "star.circle.fill")
                Label(viewModel.stats.badgeSummary, systemImage: "rosette")
                Label(viewModel.stats.themeSummary, systemImage: "paintpalette.fill")
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(MinesweeperStyle.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel("本地战绩：\(viewModel.stats.childSummary)。\(viewModel.stats.badgeSummary)。\(viewModel.stats.themeSummary)")

            HStack(spacing: 8) {
                rewardPill(icon: "star.fill", text: "\(viewModel.stats.challengeStars)")
                rewardPill(icon: "rosette", text: "\(viewModel.stats.badgeIDs.count)")
                Text(viewModel.stats.rewardSummary)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(MinesweeperStyle.ink)
                    .lineLimit(2)
                Spacer(minLength: 0)
            }
            .accessibilityLabel("奖励：\(viewModel.stats.rewardSummary)")
        }
        .padding(14)
        .minesweeperPanel()
    }

    private func rewardPill(icon: String, text: String) -> some View {
        Label(text, systemImage: icon)
            .font(.caption.weight(.heavy))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color(red: 0.98, green: 0.62, blue: 0.20), in: Capsule())
    }

    // MARK: - Instructions

    private var instructionsCard: some View {
        InstructionsView()
    }

    // MARK: - Helpers

    private var audioVolumePercent: String {
        "\(Int((effectsVolume * 100).rounded()))%"
    }
}

private extension View {
    func minesweeperPanel(cornerRadius: CGFloat = 16) -> some View {
        background(MinesweeperStyle.panel, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(MinesweeperStyle.panelStroke, lineWidth: 1.5)
            }
    }
}

// MARK: - Preview

#Preview("Settings Panel") {
    MinesweeperSettingsPanel(viewModel: MinesweeperViewModel())
        .frame(width: 380, height: 620)
}