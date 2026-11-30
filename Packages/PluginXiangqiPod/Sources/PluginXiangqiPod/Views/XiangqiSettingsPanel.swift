import LumiUI
import SwiftUI

/// 设置与课堂面板：从棋盘右上角的设置按钮以 popover 打开，
/// 主界面只保留棋盘和对局命令。
struct XiangqiSettingsPanel: View {
    @ObservedObject var viewModel: XiangqiViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @LumiTheme private var appTheme
    private var theme: XiangqiConfiguredTheme { XiangqiConfiguredTheme(appTheme: appTheme) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label("设置", systemImage: "gearshape.fill")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(theme.primaryText)
                    .accessibilityAddTraits(.isHeader)

                HStack(spacing: 0) {
                    ScoreTile(title: "小红队", active: viewModel.sideToMove == .red, count: viewModel.history.filter { $0.piece.side == .red }.count, side: .red)
                    Divider()
                    ScoreTile(title: "小黑队", active: viewModel.sideToMove == .black, count: viewModel.history.filter { $0.piece.side == .black }.count, side: .black)
                }
                .frame(height: 94)
                .xiangqiPanel()

                ControlSection(title: "玩法", systemImage: "gamecontroller.fill") {
                    Picker("", selection: $viewModel.mode) {
                        ForEach(XiangqiMode.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("玩法选择")
                    .accessibilityHint("切换双人、亲子或电脑演示玩法")
                }

                ControlSection(title: "电脑难度", systemImage: "face.smiling.fill") {
                    Picker("", selection: $viewModel.aiLevel) {
                        ForEach(XiangqiAILevel.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("电脑难度选择")
                    .accessibilityHint("选择电脑走棋的提示强度")
                }

                ControlSection(title: "小星星提示", systemImage: "sparkles") {
                    VStack(alignment: .leading, spacing: 8) {
                        Toggle("点亮可走位置", isOn: $viewModel.showLegalTargets)
                            .font(.subheadline.weight(.bold))
                            .toggleStyle(.switch)
                            .accessibilityLabel("星星提示")
                            .accessibilityHint("打开后会点亮当前棋子的可走位置")

                        Toggle("短句和图标", isOn: $viewModel.lowReadingMode)
                            .font(.subheadline.weight(.bold))
                            .toggleStyle(.switch)
                            .accessibilityLabel("低阅读模式")
                            .accessibilityHint("打开后主要提示会变成更短的儿童文案")
                    }
                }

                ControlSection(title: "声音", systemImage: "speaker.wave.2.fill") {
                    VStack(alignment: .leading, spacing: 10) {
                        Toggle(
                            "静音",
                            isOn: Binding(
                                get: { viewModel.audioSettings.isMuted },
                                set: { viewModel.setAudioMuted($0) }
                            )
                        )
                        .font(.subheadline.weight(.bold))
                        .toggleStyle(.switch)
                        .accessibilityLabel("静音开关")
                        .accessibilityHint("关闭或打开棋馆音效")

                        Toggle(
                            "跟随系统静音",
                            isOn: Binding(
                                get: { viewModel.audioSettings.respectsSystemSilence },
                                set: { viewModel.setRespectsSystemSilence($0) }
                            )
                        )
                        .font(.subheadline.weight(.bold))
                        .toggleStyle(.switch)
                        .accessibilityLabel("跟随系统静音")
                        .accessibilityHint("打开后，iPhone 和 iPad 的静音模式会让棋馆声音保持安静")

                        VStack(alignment: .leading, spacing: 6) {
                            Label("音量", systemImage: "slider.horizontal.3")
                                .font(.caption.weight(.heavy))
                                .foregroundStyle(theme.secondaryText)
                            Slider(
                                value: Binding(
                                    get: { viewModel.audioSettings.volume },
                                    set: { viewModel.setAudioVolume($0) }
                                ),
                                in: 0...1
                            )
                            .disabled(viewModel.audioSettings.isMuted)
                            .accessibilityLabel("音量控制")
                            .accessibilityValue("\(Int(viewModel.audioSettings.volume * 100))%")
                        }
                    }
                }

                ControlSection(title: "成长记录", systemImage: "star.square.on.square.fill") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 118), spacing: 8)], spacing: 8) {
                        ForEach(viewModel.progressSummaryItems) { item in
                            ProgressSummaryTile(item: item)
                        }
                    }
                }

                ControlSection(title: "棋馆课堂", systemImage: "graduationcap.fill") {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(viewModel.academyProgressText)
                                .font(.caption.weight(.heavy))
                                .foregroundStyle(theme.secondaryText)
                            Spacer()
                            if let encouragement = viewModel.academyProgress.lastEncouragement {
                                Text(encouragement)
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(theme.accent)
                                    .lineLimit(1)
                            }
                        }

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 8)], spacing: 8) {
                            ForEach(viewModel.chapterProgress) { chapter in
                                ChapterProgressPill(chapter: chapter)
                            }
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(viewModel.academyMapNodes) { node in
                                    AcademyMapNodePill(node: node)
                                }
                            }
                            .padding(.vertical, 2)
                        }
                        .accessibilityLabel("小将军棋馆关卡地图")

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(viewModel.academyLessons) { lesson in
                                    LessonButton(
                                        lesson: lesson,
                                        selected: viewModel.selectedLesson?.id == lesson.id,
                                        completed: viewModel.isLessonCompleted(lesson)
                                    ) {
                                        viewModel.requestStartLesson(lesson)
                                    }
                                }
                            }
                            .padding(.vertical, 2)
                        }

                        if let lesson = viewModel.selectedLesson {
                            VStack(alignment: .leading, spacing: 6) {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 8) {
                                        Text(lesson.ageBand.title)
                                        Text("\(lesson.targetMinutes.lowerBound)-\(lesson.targetMinutes.upperBound) 分钟")
                                    }
                                    Text(lesson.interactionStyle.title)
                                    Text(lesson.area.title)
                                }
                                .font(.caption.weight(.heavy))
                                .foregroundStyle(theme.tertiaryText)

                                Text("\(lesson.order). \(lesson.title)")
                                    .font(.subheadline.weight(.heavy))
                                Text(lesson.learningGoal)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(theme.secondaryText)
                                    .lineLimit(2)
                                if let chapter = viewModel.selectedChapterProgress {
                                    Label("\(chapter.title) \(chapter.summary)", systemImage: chapter.isComplete ? "checkmark.seal.fill" : "flag.checkered")
                                        .font(.caption.weight(.heavy))
                                        .foregroundStyle(chapter.isComplete ? theme.accent : theme.tertiaryText)
                                }
                            }

                            Button { viewModel.completeSelectedLesson() } label: {
                                Label(viewModel.isLessonCompleted(lesson) ? "再看一次奖励" : "完成这一关", systemImage: "star.circle.fill")
                                    .frame(minHeight: XiangqiInterfaceSpec.minimumCommandHeight)
                            }
                            .buttonStyle(.borderedProminent)
                            .accessibilityLabel("完成课堂关卡")
                            .accessibilityHint(viewModel.isLessonCompleted(lesson) ? "双击重新查看这一关奖励" : "双击记录这一关完成")
                        } else {
                            Text("选择一关，卡拉克会把目标放到棋盘提示里。")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(theme.tertiaryText)
                        }
                    }
                }

                ControlSection(title: "星河残局台", systemImage: "star.circle.fill") {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(viewModel.endgameProgressText)
                                .font(.caption.weight(.heavy))
                                .foregroundStyle(theme.secondaryText)
                            Spacer()
                            Text("离线题库")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(theme.tertiaryText)
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(viewModel.endgamePuzzles) { puzzle in
                                    EndgamePuzzleButton(
                                        puzzle: puzzle,
                                        selected: viewModel.selectedEndgamePuzzle?.id == puzzle.id,
                                        completed: viewModel.isEndgamePuzzleCompleted(puzzle)
                                    ) {
                                        viewModel.startEndgamePuzzle(puzzle)
                                    }
                                }
                            }
                            .padding(.vertical, 2)
                        }

                        if let puzzle = viewModel.selectedEndgamePuzzle {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("\(puzzle.order). \(puzzle.title)")
                                    .font(.subheadline.weight(.heavy))
                                Text(puzzle.learningGoal)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(theme.secondaryText)
                                    .lineLimit(2)
                                Label(
                                    viewModel.isEndgamePuzzleCompleted(puzzle) ? puzzle.successMessage : puzzle.prompt,
                                    systemImage: viewModel.isEndgamePuzzleCompleted(puzzle) ? "checkmark.seal.fill" : "scope"
                                )
                                .font(.caption.weight(.heavy))
                                .foregroundStyle(viewModel.isEndgamePuzzleCompleted(puzzle) ? theme.accent : theme.tertiaryText)
                            }
                        } else {
                            Text("选择一道残局，棋盘会切到星河挑战。")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(theme.tertiaryText)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label("小脚印", systemImage: "shoeprints.fill")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(theme.secondaryText)
                        Spacer()
                        Text("\(viewModel.history.count)").font(.caption.weight(.heavy)).foregroundStyle(theme.secondaryText)
                    }
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 8) {
                            if viewModel.history.isEmpty {
                                Label(
                                    viewModel.lowReadingMode ? "点棋子开始" : "还没有走棋，点一颗棋子开始。",
                                    systemImage: "hand.tap.fill"
                                )
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(theme.tertiaryText)
                                .padding(.vertical, 8)
                            }
                            ForEach(Array(viewModel.history.reversed().enumerated()), id: \.element.id) { index, move in
                                HStack {
                                    Text("\(viewModel.history.count - index).").monospacedDigit().foregroundStyle(theme.tertiaryText).frame(width: 30, alignment: .trailing)
                                    Text(move.notation).fontWeight(.semibold)
                                    Spacer()
                                }
                            }
                        }
                    }
                }
                .padding(XiangqiInterfaceSpec.panelPadding)
                .frame(minHeight: 280)
                .xiangqiPanel(cornerRadius: XiangqiInterfaceSpec.panelCornerRadius)
                .accessibilityLabel("小脚印记录")
                .accessibilityHint("显示最近走过的棋步")
            }
            .padding(16)
        }
        .accessibilityIdentifier("xiangqi.settings.panel")
        .animation(XiangqiMotionSpec.animation(for: .lessonEntry, reduceMotion: reduceMotion), value: viewModel.mode)
        .animation(XiangqiMotionSpec.animation(for: .lessonEntry, reduceMotion: reduceMotion), value: viewModel.aiLevel)
        .animation(XiangqiMotionSpec.animation(for: .badgeReward, reduceMotion: reduceMotion), value: viewModel.academyProgress.starCount)
        .transaction { transaction in
            if reduceMotion {
                transaction.animation = nil
            }
        }
    }
}

private struct ChapterProgressPill: View {
    let chapter: XiangqiChapterProgress
    @LumiTheme private var appTheme
    private var theme: XiangqiConfiguredTheme { XiangqiConfiguredTheme(appTheme: appTheme) }

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: chapter.isComplete ? "checkmark.seal.fill" : "circle.grid.2x2.fill")
                .font(.caption.weight(.heavy))
            VStack(alignment: .leading, spacing: 1) {
                Text(chapter.title)
                    .font(.caption2.weight(.heavy))
                    .lineLimit(1)
                Text(chapter.summary)
                    .font(.caption2.monospacedDigit().weight(.bold))
            }
        }
        .foregroundStyle(chapter.isComplete ? theme.accent : theme.secondaryText)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
        .padding(.vertical, 7)
        .background(theme.panelBackground, in: RoundedRectangle(cornerRadius: XiangqiInterfaceSpec.compactPillCornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: XiangqiInterfaceSpec.compactPillCornerRadius)
                .stroke(chapter.isComplete ? theme.accent.opacity(0.5) : theme.panelBorder, lineWidth: 1)
        }
        .accessibilityLabel("\(chapter.title)，完成 \(chapter.completedCount) 关，共 \(chapter.totalCount) 关")
    }
}

private struct AcademyMapNodePill: View {
    let node: XiangqiAcademyMapNode
    @LumiTheme private var appTheme
    private var theme: XiangqiConfiguredTheme { XiangqiConfiguredTheme(appTheme: appTheme) }

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: node.isComplete ? "checkmark.seal.fill" : node.visual.systemImage)
                .font(.caption.weight(.heavy))
                .frame(width: 18)
            VStack(alignment: .leading, spacing: 1) {
                Text(node.title)
                    .font(.caption2.weight(.heavy))
                    .lineLimit(1)
                Text(node.progressText)
                    .font(.caption2.monospacedDigit().weight(.bold))
            }
        }
        .foregroundStyle(node.isSelected ? .white : (node.isComplete ? theme.accent : theme.secondaryText))
        .frame(width: 116, alignment: .leading)
        .padding(.horizontal, 9)
        .padding(.vertical, 8)
        .background(node.isSelected ? theme.accent : theme.panelBackground, in: RoundedRectangle(cornerRadius: XiangqiInterfaceSpec.compactPillCornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: XiangqiInterfaceSpec.compactPillCornerRadius)
                .stroke(node.isComplete ? theme.accent.opacity(0.55) : theme.panelBorder, lineWidth: node.isSelected ? 0 : 1)
        }
        .accessibilityLabel("\(node.title)，完成 \(node.completedCount) 关，共 \(node.totalCount) 关")
    }
}

private struct LessonButton: View {
    let lesson: XiangqiAcademyLesson
    let selected: Bool
    let completed: Bool
    let action: () -> Void
    @LumiTheme private var appTheme
    private var theme: XiangqiConfiguredTheme { XiangqiConfiguredTheme(appTheme: appTheme) }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: completed ? "checkmark.seal.fill" : "sparkle")
                    .font(.caption.weight(.heavy))
                Text("\(lesson.order)")
                    .font(.caption.monospacedDigit().weight(.heavy))
            }
            .foregroundStyle(selected ? .white : theme.primaryText)
            .frame(width: XiangqiInterfaceSpec.lessonTileSide, height: XiangqiInterfaceSpec.lessonTileSide)
            .background(selected ? theme.accent : theme.panelBackground, in: RoundedRectangle(cornerRadius: XiangqiInterfaceSpec.compactPillCornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: XiangqiInterfaceSpec.compactPillCornerRadius)
                    .stroke(completed ? theme.accent : theme.panelBorder, lineWidth: completed ? 2 : 1)
            }
        }
        .buttonStyle(.plain)
        .frame(minWidth: XiangqiInterfaceSpec.minimumCommandHeight, minHeight: XiangqiInterfaceSpec.minimumCommandHeight)
        .accessibilityLabel("第 \(lesson.order) 关，\(lesson.title)")
        .accessibilityHint(completed ? "已完成，双击重新查看目标" : "双击查看课堂目标")
    }
}

private struct EndgamePuzzleButton: View {
    let puzzle: XiangqiEndgamePuzzle
    let selected: Bool
    let completed: Bool
    let action: () -> Void
    @LumiTheme private var appTheme
    private var theme: XiangqiConfiguredTheme { XiangqiConfiguredTheme(appTheme: appTheme) }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: completed ? "checkmark.seal.fill" : "scope")
                    .font(.caption.weight(.heavy))
                Text("\(puzzle.order)")
                    .font(.caption.monospacedDigit().weight(.heavy))
            }
            .foregroundStyle(selected ? .white : theme.primaryText)
            .frame(width: XiangqiInterfaceSpec.lessonTileSide, height: XiangqiInterfaceSpec.lessonTileSide)
            .background(selected ? theme.accent : theme.panelBackground, in: RoundedRectangle(cornerRadius: XiangqiInterfaceSpec.compactPillCornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: XiangqiInterfaceSpec.compactPillCornerRadius)
                    .stroke(completed ? theme.accent : theme.panelBorder, lineWidth: completed ? 2 : 1)
            }
        }
        .buttonStyle(.plain)
        .frame(minWidth: XiangqiInterfaceSpec.minimumCommandHeight, minHeight: XiangqiInterfaceSpec.minimumCommandHeight)
        .accessibilityLabel("残局第 \(puzzle.order) 题，\(puzzle.title)")
        .accessibilityHint(completed ? "已完成，双击重新挑战" : "双击加载残局挑战")
    }
}

private struct ProgressSummaryTile: View {
    let item: XiangqiProgressSummaryItem
    @LumiTheme private var appTheme
    private var theme: XiangqiConfiguredTheme { XiangqiConfiguredTheme(appTheme: appTheme) }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Label(item.title, systemImage: item.systemImage)
                .font(.caption.weight(.heavy))
                .foregroundStyle(theme.secondaryText)
                .lineLimit(1)
            Text(item.value)
                .font(.title3.monospacedDigit().weight(.heavy))
                .foregroundStyle(theme.primaryText)
            Text(item.detail)
                .font(.caption2.weight(.bold))
                .foregroundStyle(theme.tertiaryText)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(theme.panelBackground, in: RoundedRectangle(cornerRadius: XiangqiInterfaceSpec.compactPillCornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: XiangqiInterfaceSpec.compactPillCornerRadius)
                .stroke(theme.panelBorder, lineWidth: 1)
        }
        .accessibilityLabel("\(item.title)，\(item.value)，\(item.detail)")
    }
}

private struct ScoreTile: View {
    let title: String
    let active: Bool
    let count: Int
    let side: XiangqiSide
    @LumiTheme private var appTheme
    private var theme: XiangqiConfiguredTheme { XiangqiConfiguredTheme(appTheme: appTheme) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Circle().fill(side == .red ? theme.redSide : theme.blackSide).frame(width: 20, height: 20)
            Text(title).font(.headline.weight(.heavy))
            Text("\(count)").font(.caption.weight(.heavy)).foregroundStyle(theme.secondaryText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(16)
        .background(active ? theme.accent.opacity(0.12) : Color.clear)
    }
}

private struct ControlSection<Content: View>: View {
    let title: String
    let systemImage: String
    @ViewBuilder let content: Content
    @LumiTheme private var appTheme
    private var theme: XiangqiConfiguredTheme { XiangqiConfiguredTheme(appTheme: appTheme) }

    var body: some View {
        VStack(alignment: .leading, spacing: XiangqiInterfaceSpec.sectionSpacing) {
            Label(title, systemImage: systemImage)
                .font(.headline.weight(.bold))
                .foregroundStyle(theme.secondaryText)
            content
        }
        .padding(XiangqiInterfaceSpec.panelPadding)
        .xiangqiPanel(cornerRadius: XiangqiInterfaceSpec.panelCornerRadius)
    }
}