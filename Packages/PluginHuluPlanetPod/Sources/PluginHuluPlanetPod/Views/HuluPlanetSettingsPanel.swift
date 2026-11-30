import SwiftUI

/// 设置面板：剧情、新手引导、存档、声音与辅助、建造、任务、主题与居民概况。
/// 从工具栏（macOS）或头部齿轮按钮（iOS）以 popover 打开；对局内的
/// 补给、撤销、回收、重新开始留在主界面地图下方的命令栏。
struct HuluPlanetSettingsPanel: View {
    @ObservedObject var viewModel: HuluPlanetViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Label("设置", systemImage: "gearshape.fill")
                    .font(.title3.weight(.heavy))
                    .accessibilityAddTraits(.isHeader)

                storySection
                tutorialSection
                saveSlotSection
                accessibilitySection
                toolSection
                summarySection
                questSection
                dailyTaskSection
                weeklyTaskSection
                themeCollectionSection
                residentSection

                if let lastSaveError = viewModel.lastSaveError {
                    Text(lastSaveError)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .controlSize(.large)
            .padding(20)
        }
        .accessibilityIdentifier("hulu.settings.panel")
    }

    private var storySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(viewModel.storyTitle, systemImage: viewModel.isCurrentStoryCompleted ? "book.closed.fill" : "book.pages.fill")
                .font(.headline)

            Text(viewModel.storyNarrative)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Label(viewModel.storyObjective, systemImage: "flag.checkered")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.huluPlanetAccentDark)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                viewModel.focusStoryStep()
            } label: {
                Label(viewModel.isCurrentStoryCompleted ? "查看城市" : "继续剧情", systemImage: "arrow.right.circle.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(viewModel.isCurrentStoryCompleted ? .gray.opacity(0.45) : .huluPlanetAccent)
            .frame(minHeight: 44)
            .accessibilityLabel(viewModel.isCurrentStoryCompleted ? "查看城市" : "继续剧情")
            .accessibilityHint(viewModel.storyObjective)
        }
        .accessibilityElement(children: .contain)
    }

    private var tutorialSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(viewModel.tutorialTitle, systemImage: viewModel.isTutorialCompleted ? "checkmark.seal.fill" : "sparkles")
                .font(.headline)
            Text(viewModel.tutorialInstruction)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            if !viewModel.isTutorialCompleted {
                Button {
                    viewModel.focusTutorialStep()
                } label: {
                    Label("定位当前目标", systemImage: "scope")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.huluPlanetAccent)
                .frame(minHeight: 44)
                .accessibilityLabel("定位当前新手目标")
                .accessibilityHint(viewModel.tutorialInstruction)
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var toolSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("建造工具", systemImage: "hammer.fill")
                .font(.headline)

            if let movingBuilding = viewModel.movingBuilding {
                Label("正在移动：\(movingBuilding.title)", systemImage: "arrow.up.and.down.and.arrow.left.and.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.huluPlanetAccentDark)
            }

            HStack(spacing: 8) {
                LegendSwatch(color: .green.opacity(0.65), title: "可用")
                LegendSwatch(color: .red.opacity(0.42), title: "不可用")
                LegendSwatch(color: .huluPlanetWarm, title: "选中")
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(BuildTool.allCases) { tool in
                    Button {
                        viewModel.selectTool(tool)
                    } label: {
                        toolLabel(for: tool)
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(viewModel.selectedTool == tool ? .huluPlanetAccent : .gray.opacity(0.35))
                    .accessibilityLabel("\(tool.title)工具")
                    .accessibilityHint(tool.accessibilityHint)
                    .accessibilityIdentifier("hulu.tool.\(tool.rawValue)")
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var saveSlotSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("存档槽", systemImage: "tray.full.fill")
                .font(.headline)

            ForEach(viewModel.saveSlotSummaries) { summary in
                Button {
                    viewModel.switchSaveSlot(summary.slot)
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: viewModel.activeSaveSlot == summary.slot ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(viewModel.activeSaveSlot == summary.slot ? Color.huluPlanetAccentDark : .secondary)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(summary.slot.title)
                                .font(.subheadline.weight(.semibold))
                            Text(slotSubtitle(summary))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }

                        Spacer()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.bordered)
                .disabled(viewModel.activeSaveSlot == summary.slot)
                .frame(minHeight: 44)
                .accessibilityLabel("\(summary.slot.title)，\(slotSubtitle(summary))")
            }
        }
    }

    private var accessibilitySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("声音与辅助", systemImage: "speaker.wave.2.fill")
                .font(.headline)

            Toggle(
                "静音",
                isOn: Binding(
                    get: { viewModel.isAudioMuted },
                    set: { viewModel.setAudioMuted($0) }
                )
            )
            .font(.caption.weight(.semibold))
            .accessibilityLabel("静音")

            HStack {
                Image(systemName: "speaker.fill")
                    .foregroundStyle(.secondary)
                Slider(
                    value: Binding(
                        get: { viewModel.audioVolume },
                        set: { viewModel.setAudioVolume($0) }
                    ),
                    in: 0...1
                )
                .disabled(viewModel.isAudioMuted)
                .accessibilityLabel("音量")
                .accessibilityValue("\(Int((viewModel.audioVolume * 100).rounded()))%")
            }

            Toggle(
                "减少动态效果",
                isOn: Binding(
                    get: { viewModel.reduceMotionEnabled },
                    set: { viewModel.setReduceMotionEnabled($0) }
                )
            )
            .font(.caption.weight(.semibold))
            .accessibilityLabel("减少动态效果")

            Toggle(
                "低阅读能力模式",
                isOn: Binding(
                    get: { viewModel.lowReadingModeEnabled },
                    set: { viewModel.setLowReadingModeEnabled($0) }
                )
            )
            .font(.caption.weight(.semibold))
            .accessibilityLabel("低阅读能力模式")
        }
        .accessibilityElement(children: .contain)
    }

    private var summarySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("城市概况", systemImage: "chart.bar.fill")
                .font(.headline)
            stat("星路", viewModel.summary.roads)
            stat("房子", viewModel.summary.houses)
            stat("商店", viewModel.summary.shops)
            stat("花园", viewModel.summary.gardens)
            stat("已连接建筑", viewModel.summary.connectedBuildings)
        }
    }

    private var questSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("任务", systemImage: "checklist")
                .font(.headline)
            ForEach(viewModel.quests) { quest in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: quest.isCompleted ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(quest.isCompleted ? .green : .secondary)
                    Text(quest.title)
                        .font(.caption)
                        .strikethrough(quest.isCompleted)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(quest.title)，\(quest.isCompleted ? "已完成" : "未完成")")
            }
        }
    }

    private var dailyTaskSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("今日任务", systemImage: "sun.max.fill")
                    .font(.headline)
                Spacer()
                Text("\(viewModel.completedDailyTaskCount)/\(viewModel.dailyTasks.count)")
                    .font(.caption.monospacedDigit().weight(.bold))
                    .foregroundStyle(.secondary)
            }

            ForEach(viewModel.dailyTasks) { task in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(task.isCompleted ? .green : .secondary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(task.title)
                            .font(.caption)
                            .strikethrough(task.isCompleted)
                        Text("奖励：\(rewardText(task.reward))")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(task.title)，\(task.isCompleted ? "已完成" : "未完成")，奖励 \(rewardText(task.reward))")
            }

            Button {
                viewModel.refreshDailyTasks()
            } label: {
                Label("刷新今日任务", systemImage: "arrow.triangle.2.circlepath")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .frame(minHeight: 44)
            .accessibilityHint("重新生成今天的本地任务")
        }
    }

    private var weeklyTaskSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(viewModel.weeklyTasks.first?.themeTitle ?? "本周主题", systemImage: "calendar.badge.checkmark")
                    .font(.headline)
                Spacer()
                Text("\(viewModel.completedWeeklyTaskCount)/\(viewModel.weeklyTasks.count)")
                    .font(.caption.monospacedDigit().weight(.bold))
                    .foregroundStyle(.secondary)
            }

            ForEach(viewModel.weeklyTasks) { task in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: task.isCompleted ? "checkmark.seal.fill" : "seal")
                        .foregroundStyle(task.isCompleted ? .green : .secondary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(task.title)
                            .font(.caption)
                            .strikethrough(task.isCompleted)
                        Text("奖励：\(rewardText(task.reward))")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(task.title)，\(task.isCompleted ? "已完成" : "未完成")，奖励 \(rewardText(task.reward))")
            }

            Button {
                viewModel.refreshWeeklyTasks()
            } label: {
                Label("刷新本周主题", systemImage: "calendar.badge.clock")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .frame(minHeight: 44)
            .accessibilityHint("重新生成本周的本地主题任务")
        }
    }

    private var themeCollectionSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("主题收集", systemImage: "square.grid.2x2.fill")
                    .font(.headline)
                Spacer()
                Text("\(viewModel.claimedThemeCollectionCount)/\(viewModel.themeCollectionProgress.count)")
                    .font(.caption.monospacedDigit().weight(.bold))
                    .foregroundStyle(.secondary)
            }

            ForEach(viewModel.themeCollectionProgress) { progress in
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: themeCollectionIcon(for: progress))
                            .foregroundStyle(themeCollectionColor(for: progress))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(progress.collection.title)
                                .font(.caption.weight(.semibold))
                            Text("\(progress.builtCount)/\(progress.requiredCount) 个建筑 · 奖励：\(rewardText(progress.collection.reward))")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Button {
                        viewModel.claimThemeCollectionReward(progress.collection)
                    } label: {
                        Label(themeCollectionActionTitle(for: progress), systemImage: "gift.fill")
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.bordered)
                    .disabled(!progress.canClaimReward)
                    .accessibilityLabel("\(progress.collection.title)，\(themeCollectionActionTitle(for: progress))")
                }
                .accessibilityElement(children: .contain)
            }
        }
    }

    private var residentSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("呼噜居民", systemImage: "person.3.fill")
                .font(.headline)
            ForEach(viewModel.residents) { resident in
                HStack {
                    Text(resident.name)
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                    Text("\(resident.happiness)")
                        .font(.caption.monospacedDigit().weight(.bold))
                        .foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(resident.name)，幸福度 \(resident.happiness)")
            }
        }
    }

    private func stat(_ title: String, _ value: Int) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text("\(value)")
                .monospacedDigit()
                .fontWeight(.heavy)
        }
        .font(.subheadline)
    }

    private func slotSubtitle(_ summary: SaveSlotSummary) -> String {
        guard summary.hasSave else { return "空星球" }
        return "\(summary.buildingCount) 个建筑，\(summary.completedQuestCount) 个任务完成"
    }

    @ViewBuilder
    private func toolLabel(for tool: BuildTool) -> some View {
        if viewModel.lowReadingModeEnabled {
            Label(tool.title, systemImage: tool.symbol)
                .font(.subheadline.weight(.semibold))
        } else {
            Text(tool.title)
                .font(.subheadline.weight(.semibold))
        }
    }

    private func rewardText(_ wallet: ResourceWallet) -> String {
        var parts: [String] = []
        if wallet.coins > 0 { parts.append("\(wallet.coins) 星星币") }
        if wallet.energy > 0 { parts.append("\(wallet.energy) 能量") }
        if wallet.hearts > 0 { parts.append("\(wallet.hearts) 爱心") }
        if wallet.materials > 0 { parts.append("\(wallet.materials) 材料") }
        return parts.isEmpty ? "无" : parts.joined(separator: "、")
    }

    private func themeCollectionIcon(for progress: ThemeCollectionProgress) -> String {
        if progress.isRewardClaimed { return "checkmark.seal.fill" }
        return progress.isComplete ? "gift.fill" : "square.grid.2x2"
    }

    private func themeCollectionColor(for progress: ThemeCollectionProgress) -> Color {
        if progress.isRewardClaimed { return .green }
        return progress.isComplete ? .huluPlanetAccentDark : .secondary
    }

    private func themeCollectionActionTitle(for progress: ThemeCollectionProgress) -> String {
        if progress.isRewardClaimed { return "已领取" }
        return progress.isComplete ? "领取奖励" : "继续收集"
    }
}

private struct LegendSwatch: View {
    let color: Color
    let title: String

    var body: some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 3)
                .fill(color)
                .frame(width: 14, height: 14)
            Text(title)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
        }
    }
}