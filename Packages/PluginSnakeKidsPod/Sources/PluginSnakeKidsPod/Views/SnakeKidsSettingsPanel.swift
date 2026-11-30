import SwiftUI

/// 设置面板：玩法、速度、星光关卡、贴纸图鉴、声音与成绩。
///
/// 从 iOS 头部按钮或 macOS 工具栏按钮以 popover 打开，主界面只保留
/// 棋盘、方向键和对局命令条。
struct SnakeKidsSettingsPanel: View {
    @ObservedObject var viewModel: SnakeKidsViewModel
    @State private var isConfirmingStatsReset = false
    @State private var isConfirmingProgressReset = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label("设置", systemImage: "gearshape.fill")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(Color.snakeKidsAccentDark)
                    .accessibilityAddTraits(.isHeader)

                scoreBand
                modeControl
                difficultyControl
                if viewModel.gameMode == .starlightRoute {
                    areaMapPanel
                    routePanel
                }
                stickerPanel
                settingsPanel
                historyPanel
                resetPanel
            }
            .padding(16)
        }
        .accessibilityIdentifier("toybox.snake.settings.panel")
        .confirmationDialog("清空成绩？", isPresented: $isConfirmingStatsReset, titleVisibility: .visible) {
            Button("清空成绩", role: .destructive) {
                viewModel.resetStats()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("只会清空本机成绩，不会影响贴纸图鉴。")
        }
        .confirmationDialog("清空贴纸图鉴？", isPresented: $isConfirmingProgressReset, titleVisibility: .visible) {
            Button("清空图鉴", role: .destructive) {
                viewModel.resetProgress()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("已收集贴纸和关卡完成记录会在本机清空。")
        }
    }

    private var scoreBand: some View {
        HStack(spacing: 0) {
            MetricTile(title: "分数", value: "\(viewModel.score)", systemImage: "star.fill", tint: .snakeKidsWarm)
            Divider()
            MetricTile(title: viewModel.gameMode == .classic ? "长度" : "路线", value: viewModel.gameMode == .classic ? "\(viewModel.length)" : viewModel.routeProgressText, systemImage: viewModel.gameMode == .classic ? "ruler.fill" : "point.topleft.down.curvedto.point.bottomright.up", tint: .snakeKidsAccent)
            Divider()
            MetricTile(title: "点心", value: "\(viewModel.snacksEaten)", systemImage: "heart.fill", tint: .pink)
        }
        .frame(height: 98)
        .panelStyle()
    }

    private var modeControl: some View {
        ControlSection(title: "玩法", systemImage: "gamecontroller.fill") {
            HStack(spacing: 8) {
                ForEach(SnakeGameMode.allCases) { mode in
                    Button {
                        viewModel.setMode(mode)
                    } label: {
                        Text(mode.title)
                            .font(.callout.weight(.heavy))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(viewModel.gameMode == mode ? .snakeKidsAccent : .secondary.opacity(0.45))
                    .frame(minHeight: 44)
                    .accessibilityLabel("玩法，\(mode.title)")
                    .accessibilityValue(viewModel.gameMode == mode ? "已选择" : "未选择")
                }
            }

            Text(viewModel.settings.lowReadingMode ? "慢慢玩。" : (viewModel.gameMode == .classic ? "自由吃点心，适合热身。" : "沿着星光小路走，收集伙伴贴纸。"))
                .font(.callout.weight(.semibold))
                .foregroundStyle(.secondary)
        }
    }

    private var difficultyControl: some View {
        ControlSection(title: "速度", systemImage: "slider.horizontal.3") {
            Picker("", selection: $viewModel.difficulty) {
                ForEach(SnakeDifficulty.allCases) { difficulty in
                    Text(difficulty.title).tag(difficulty)
                }
            }
            .pickerStyle(.segmented)
            .accessibilityLabel("速度")
            .accessibilityValue(viewModel.difficulty.title)

            Text(viewModel.settings.lowReadingMode ? "轻松玩。" : (viewModel.difficulty.wrapsAroundWalls ? "轻松模式不会撞墙，适合初次玩。" : "碰到边边会停一下，不会惩罚。"))
                .font(.callout.weight(.semibold))
                .foregroundStyle(.secondary)
        }
    }

    private var routePanel: some View {
        ControlSection(title: "星光关卡", systemImage: "map.fill") {
            LazyVStack(spacing: 8) {
                ForEach(viewModel.levels) { level in
                    let isUnlocked = viewModel.isLevelUnlocked(level)
                    let isCompleted = viewModel.progress.completedLevelIDs.contains(level.id)
                    Button {
                        viewModel.selectLevel(level)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: levelIcon(isUnlocked: isUnlocked, isCompleted: isCompleted))
                                .foregroundStyle(levelTint(isUnlocked: isUnlocked, isCompleted: isCompleted))
                                .frame(width: 22)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(level.title)
                                    .font(.callout.weight(.heavy))
                                    .foregroundStyle(isUnlocked ? .primary : .secondary)
                                if !viewModel.settings.lowReadingMode {
                                    Text(level.lesson)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.75)
                                }
                            }
                            Spacer()
                        }
                        .padding(8)
                        .background(level.id == viewModel.currentLevel.id ? Color.snakeKidsWarm.opacity(0.18) : Color.white.opacity(0.20), in: RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                    .disabled(!isUnlocked)
                    .opacity(isUnlocked ? 1 : 0.58)
                    .frame(minHeight: 48)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(level.title)，\(level.area)")
                    .accessibilityValue(level.id == viewModel.currentLevel.id ? "当前关卡" : (isCompleted ? "已完成" : (isUnlocked ? "可游玩" : "未解锁")))
                    .accessibilityHint(isUnlocked ? level.lesson : "完成前一区域后解锁")
                }
            }
        }
    }

    private var areaMapPanel: some View {
        ControlSection(title: "星光果园地图", systemImage: "map.circle.fill") {
            LazyVStack(spacing: 8) {
                ForEach(viewModel.orchardAreas) { area in
                    let isUnlocked = viewModel.isAreaUnlocked(area)
                    let isComplete = viewModel.isAreaComplete(area)
                    HStack(spacing: 10) {
                        Image(systemName: areaIcon(isUnlocked: isUnlocked, isComplete: isComplete, area: area))
                            .font(.headline.weight(.heavy))
                            .foregroundStyle(areaTint(isUnlocked: isUnlocked, isComplete: isComplete))
                            .frame(width: 28, height: 28)
                            .background(Color.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 8))

                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(area.title)
                                    .font(.callout.weight(.heavy))
                                Text(area.routeSkill)
                                    .font(.caption2.weight(.heavy))
                                    .foregroundStyle(.secondary)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.white.opacity(0.22), in: Capsule())
                            }

                            if !viewModel.settings.lowReadingMode {
                                Text(isUnlocked ? area.subtitle : "完成前一区域后开放")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Spacer()

                        Text(viewModel.areaProgressText(for: area))
                            .font(.caption.weight(.heavy))
                            .monospacedDigit()
                            .foregroundStyle(isUnlocked ? Color.snakeKidsAccentDark : .secondary)
                    }
                    .padding(8)
                    .frame(minHeight: 48)
                    .background(areaBackground(isUnlocked: isUnlocked, isComplete: isComplete), in: RoundedRectangle(cornerRadius: 8))
                    .opacity(isUnlocked ? 1 : 0.58)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(area.title)，\(area.routeSkill)")
                    .accessibilityValue(isComplete ? "已完成，\(viewModel.areaProgressText(for: area))" : (isUnlocked ? "已解锁，\(viewModel.areaProgressText(for: area))" : "未解锁"))
                    .accessibilityHint(isUnlocked ? area.subtitle : "完成前一区域后解锁")
                }
            }
        }
    }

    private func levelIcon(isUnlocked: Bool, isCompleted: Bool) -> String {
        if isCompleted { return "checkmark.seal.fill" }
        return isUnlocked ? "sparkle" : "lock.fill"
    }

    private func levelTint(isUnlocked: Bool, isCompleted: Bool) -> Color {
        if isCompleted { return .snakeKidsAccent }
        return isUnlocked ? .snakeKidsWarm : .secondary
    }

    private func areaIcon(isUnlocked: Bool, isComplete: Bool, area: SnakeOrchardArea) -> String {
        if isComplete { return "checkmark.seal.fill" }
        return isUnlocked ? area.systemImage : "lock.fill"
    }

    private func areaTint(isUnlocked: Bool, isComplete: Bool) -> Color {
        if isComplete { return .snakeKidsAccent }
        return isUnlocked ? .snakeKidsWarm : .secondary
    }

    private func areaBackground(isUnlocked: Bool, isComplete: Bool) -> Color {
        if isComplete { return Color.snakeKidsAccent.opacity(0.16) }
        return isUnlocked ? Color.snakeKidsWarm.opacity(0.16) : Color.white.opacity(0.14)
    }

    private var stickerPanel: some View {
        ControlSection(title: "贴纸图鉴", systemImage: "square.grid.2x2.fill") {
            HStack(spacing: 8) {
                Label("星光碎片", systemImage: "sparkles")
                    .font(.callout.weight(.heavy))
                    .foregroundStyle(Color.snakeKidsAccentDark)
                Spacer()
                Text("\(viewModel.progress.starlightShards)")
                    .font(.callout.weight(.heavy))
                    .monospacedDigit()
            }
            .padding(8)
            .background(Color.snakeKidsWarm.opacity(0.16), in: RoundedRectangle(cornerRadius: 8))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("星光碎片")
            .accessibilityValue("\(viewModel.progress.starlightShards) 个")

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                ForEach(viewModel.stickers) { sticker in
                    StickerTile(
                        sticker: sticker,
                        isCollected: viewModel.progress.collectedStickerIDs.contains(sticker.id),
                        reduceMotion: viewModel.settings.reduceMotion
                    )
                }
            }

            LazyVStack(spacing: 8) {
                ForEach(viewModel.stickerSets) { stickerSet in
                    StickerSetRow(
                        stickerSet: stickerSet,
                        progressText: viewModel.stickerSetProgressText(for: stickerSet),
                        isComplete: viewModel.isStickerSetComplete(stickerSet),
                        isRewardUnlocked: viewModel.progress.unlockedRewardIDs.contains(stickerSet.id),
                        reduceMotion: viewModel.settings.reduceMotion
                    )
                }
            }
        }
    }

    private var settingsPanel: some View {
        ControlSection(title: "设置", systemImage: "switch.2") {
            Toggle("音效", isOn: Binding(
                get: { viewModel.settings.soundEnabled },
                set: { viewModel.setSoundEnabled($0) }
            ))
            .accessibilityHint("关闭后不会播放游戏音效")
            Toggle("跟随系统静音", isOn: Binding(
                get: { viewModel.settings.followsSystemMute },
                set: { viewModel.setFollowsSystemMute($0) }
            ))
            .disabled(!viewModel.settings.soundEnabled)
            .accessibilityHint("打开后，iPhone 和 iPad 静音时游戏音效也会静音")
            Toggle("减少动态效果", isOn: Binding(
                get: { viewModel.settings.reduceMotion },
                set: { viewModel.setReduceMotion($0) }
            ))
            .accessibilityHint("打开后会降低小蛇移动和弹回动画强度")
            Toggle("短文案模式", isOn: Binding(
                get: { viewModel.settings.lowReadingMode },
                set: { viewModel.setLowReadingMode($0) }
            ))
            .accessibilityHint("打开后会减少面板里的说明文字")
        }
    }

    private var historyPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("成绩", systemImage: "list.bullet.clipboard.fill")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.secondary)
                Spacer()
            }

            StatRow(title: "玩过局数", value: "\(viewModel.stats.gamesPlayed)")
            StatRow(title: "最高分", value: "\(viewModel.stats.bestScore)")
            StatRow(title: "最长身体", value: "\(viewModel.stats.bestLength)")
            StatRow(title: "总点心", value: "\(viewModel.stats.totalSnacks)")

            Divider()

            if viewModel.stats.records.isEmpty {
                Text("还没有成绩，开始第一局吧。")
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                LazyVStack(alignment: .leading, spacing: 8) {
                    ForEach(viewModel.stats.records.prefix(12)) { record in
                        HistoryRow(record: record)
                    }
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .top)
        .panelStyle()
    }

    /// 清空入口直接放在设置里：点按后先弹普通确认，再清空本机数据。
    private var resetPanel: some View {
        ControlSection(title: "重置", systemImage: "arrow.counterclockwise.circle.fill") {
            VStack(spacing: 8) {
                Button {
                    isConfirmingProgressReset = true
                } label: {
                    Label("清空贴纸图鉴", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .frame(minHeight: 44)
                .accessibilityLabel("清空贴纸图鉴")
                .accessibilityHint("会先询问确认，再清空本机贴纸和关卡完成记录")

                Button {
                    isConfirmingStatsReset = true
                } label: {
                    Label("清空成绩", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .frame(minHeight: 44)
                .accessibilityLabel("清空成绩")
                .accessibilityHint("会先询问确认，再清空本机成绩")
            }
        }
    }
}

private struct HistoryRow: View {
    let record: SnakeRoundRecord

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "leaf.fill")
                .foregroundStyle(Color.snakeKidsAccent)
                .frame(width: 18)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(record.score) 分")
                    .font(.callout.weight(.heavy))
                Text("\(record.difficulty.title) · 长度 \(record.length) · \(Int(record.duration)) 秒")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(8)
        .background(Color.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("历史成绩")
        .accessibilityValue("\(record.score) 分，\(record.difficulty.title)，长度 \(record.length)，用时 \(Int(record.duration)) 秒")
    }
}

private struct StickerTile: View {
    let sticker: SnakeSticker
    let isCollected: Bool
    let reduceMotion: Bool

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: isCollected ? sticker.systemImage : "questionmark")
                .font(.title3.weight(.heavy))
                .foregroundStyle(isCollected ? Color.snakeKidsWarm : Color.secondary)
                .frame(width: 34, height: 34)
                .background(Color.white.opacity(isCollected ? 0.36 : 0.18), in: RoundedRectangle(cornerRadius: 8))
            Text(isCollected ? sticker.title : "待收集")
                .font(.caption2.weight(.heavy))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(isCollected ? 0.28 : 0.14), in: RoundedRectangle(cornerRadius: 8))
        .scaleEffect(isCollected ? 1 : 0.96)
        .animation(reduceMotion ? nil : .snappy(duration: 0.22), value: isCollected)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isCollected ? "\(sticker.title)，\(sticker.subtitle)" : "未收集贴纸")
        .accessibilityValue(isCollected ? "已收集" : "待收集")
    }
}

private struct StickerSetRow: View {
    let stickerSet: SnakeStickerSet
    let progressText: String
    let isComplete: Bool
    let isRewardUnlocked: Bool
    let reduceMotion: Bool

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: isRewardUnlocked ? stickerSet.rewardSystemImage : "square.grid.2x2")
                .font(.headline.weight(.heavy))
                .foregroundStyle(isRewardUnlocked ? Color.snakeKidsWarm : .secondary)
                .frame(width: 28, height: 28)
                .background(Color.white.opacity(isRewardUnlocked ? 0.34 : 0.18), in: RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 2) {
                Text(stickerSet.title)
                    .font(.callout.weight(.heavy))
                Text(isRewardUnlocked ? "奖励：\(stickerSet.rewardTitle)" : "收齐后解锁\(stickerSet.rewardTitle)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }

            Spacer()

            Text(progressText)
                .font(.caption.weight(.heavy))
                .monospacedDigit()
                .foregroundStyle(isComplete ? Color.snakeKidsAccentDark : .secondary)
        }
        .padding(8)
        .frame(minHeight: 48)
        .background(Color.white.opacity(isRewardUnlocked ? 0.30 : 0.16), in: RoundedRectangle(cornerRadius: 8))
        .animation(reduceMotion ? nil : .snappy(duration: 0.22), value: isRewardUnlocked)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(stickerSet.title)，\(stickerSet.area)")
        .accessibilityValue(isRewardUnlocked ? "已解锁\(stickerSet.rewardTitle)，\(progressText)" : "未完成，\(progressText)")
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
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(value)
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
