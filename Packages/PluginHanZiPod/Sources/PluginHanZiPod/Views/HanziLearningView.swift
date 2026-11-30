import SwiftUI

struct HanZiPodView: View {
    @ObservedObject var viewModel: HanZiPodViewModel
#if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @State private var showingSettings = false
#endif

    var body: some View {
        GeometryReader { proxy in
#if os(iOS)
            let isCompact = proxy.size.width < 860 || horizontalSizeClass == .compact || verticalSizeClass == .compact
#else
            let isCompact = proxy.size.width < 860
#endif

            ScrollView {
                VStack(spacing: 16) {
                    // macOS 无头部：游戏名由宿主工具栏居中展示，设置收进工具栏；
                    // 内容区只保留每日字表与学习舞台。
                    #if os(iOS)
                    header(isCompact: isCompact)
                    #endif
                    DailyCharacterStrip(viewModel: viewModel)
                    LearningStage(viewModel: viewModel, isCompact: isCompact)
                }
                .padding(isCompact ? 14 : 24)
                .frame(maxWidth: 1120)
                .frame(maxWidth: .infinity)
                .frame(minHeight: proxy.size.height, alignment: .top)
            }
            .scrollDismissesKeyboard(.interactively)
#if os(iOS)
            .scrollDisabled(viewModel.lessonStep == .writing)
            .popover(isPresented: $showingSettings, arrowEdge: .bottom) {
                HanziSettingsPanel(viewModel: viewModel)
                    .frame(
                        minWidth: 340,
                        idealWidth: 380,
                        maxWidth: 420,
                        minHeight: 440,
                        idealHeight: 620,
                        maxHeight: 720
                    )
                    .presentationCompactAdaptation(.sheet)
            }
#endif
        }
    }

#if os(iOS)
    /// iOS 头部：游戏名、进度状态与设置入口；macOS 全部收进工具栏。
    @ViewBuilder
    private func header(isCompact: Bool) -> some View {
        if isCompact {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center, spacing: 14) {
                    headerTitle(isCompact: isCompact)

                    Spacer()

                    settingsButton
                }

                statusPill
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        } else {
            HStack(alignment: .center, spacing: 14) {
                headerTitle(isCompact: isCompact)

                Spacer()

                statusPill

                settingsButton
            }
        }
    }

    private func headerTitle(isCompact: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("HanZiPod")
                .font(.caption.weight(.heavy))
                .foregroundStyle(Color.hanziAccent)
            Text("汉字乐园")
                .font(.system(size: isCompact ? 32 : 42, weight: .heavy))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
    }

    private var statusPill: some View {
        StatusPill(title: viewModel.progressText, subtitle: viewModel.message, systemImage: "sparkles")
    }

    private var settingsButton: some View {
        Button {
            showingSettings = true
        } label: {
            Image(systemName: "gearshape.fill")
                .font(.title3.weight(.heavy))
                .frame(width: 44, height: 44)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(.black.opacity(0.12))
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("设置")
        .accessibilityHint("打开今日识字、陪学提示和学习数据")
    }
#endif
}

#if os(iOS)
private struct StatusPill: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline.weight(.heavy))
                    .monospacedDigit()
                Text(subtitle)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        } icon: {
            Image(systemName: systemImage)
                .foregroundStyle(Color.hanziWarm)
        }
        .padding(.horizontal, 14)
        .frame(height: 54)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(.black.opacity(0.12))
        }
    }
}
#endif

private struct DailyCharacterStrip: View {
    @ObservedObject var viewModel: HanZiPodViewModel

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(viewModel.dailyCharacters) { item in
                    Button {
                        viewModel.select(item)
                    } label: {
                        VStack(spacing: 5) {
                            Text(item.character)
                                .font(.system(size: 28, weight: .black, design: .rounded))
                            Text(item.pinyinWithTone)
                                .font(.caption.weight(.heavy))
                        }
                        .foregroundStyle(viewModel.selectedCharacter.id == item.id ? .white : .primary)
                        .frame(width: 72, height: 70)
                        .background(viewModel.selectedCharacter.id == item.id ? Color(hex: item.themeColorHex) : Color.white.opacity(0.42), in: RoundedRectangle(cornerRadius: 8))
                        .overlay {
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(.black.opacity(0.10))
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 2)
        }
    }
}

private struct LearningStage: View {
    @ObservedObject var viewModel: HanZiPodViewModel
    let isCompact: Bool

    var body: some View {
        VStack(spacing: 16) {
            if isCompact {
                VStack(spacing: 14) {
                    characterCard
                    lessonPanel
                }
            } else {
                HStack(alignment: .top, spacing: 16) {
                    characterCard
                        .frame(maxWidth: 400)
                    lessonPanel
                }
            }

            stepControls
        }
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.black.opacity(0.10), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.10), radius: 24, y: 14)
    }

    private var characterCard: some View {
        let character = viewModel.selectedCharacter

        return VStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(hex: character.themeColorHex).opacity(0.16))
                Image(systemName: character.imageSymbol)
                    .font(.system(size: 118, weight: .bold))
                    .foregroundStyle(Color(hex: character.themeColorHex).opacity(0.24))
                Text(character.character)
                    .font(.system(size: 156, weight: .black, design: .rounded))
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(Color.hanziAccentDark)
            }
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(hex: character.themeColorHex).opacity(0.45), lineWidth: 2)
            }

            HStack(spacing: 10) {
                InfoBadge(title: character.pinyinWithTone, systemImage: "speaker.wave.2.fill")
                InfoBadge(title: "\(character.strokeCount) 画", systemImage: "pencil.line")
                InfoBadge(title: viewModel.masteryText, systemImage: "star.fill")
            }
        }
    }

    private var lessonPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            stepTabs

            Group {
                switch viewModel.lessonStep {
                case .shape:
                    ShapeLessonCard(character: viewModel.selectedCharacter)
                case .sound:
                    SoundLessonCard(character: viewModel.selectedCharacter, speakAction: viewModel.speakCurrent)
                case .words:
                    WordLessonCard(character: viewModel.selectedCharacter)
                case .sentence:
                    SentenceLessonCard(character: viewModel.selectedCharacter)
                case .game:
                    QuizLessonCard(viewModel: viewModel)
                case .writing:
                    WritingLessonCard(viewModel: viewModel)
                }
            }
            .frame(maxWidth: .infinity, minHeight: isCompact ? 260 : 430, alignment: .topLeading)
        }
        .padding(16)
        .background(Color.white.opacity(0.34), in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(.black.opacity(0.08))
        }
    }

    private var stepTabs: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: 8)], spacing: 8) {
            ForEach(LessonStep.allCases) { step in
                HStack(spacing: 5) {
                    Image(systemName: step.symbol)
                    Text(step.title)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .font(.caption.weight(.heavy))
                .foregroundStyle(step == viewModel.lessonStep ? .white : .secondary)
                .frame(height: 34)
                .frame(maxWidth: .infinity)
                .background(step == viewModel.lessonStep ? Color.hanziAccent : Color.white.opacity(0.42), in: RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    @ViewBuilder
    private var stepControls: some View {
        Group {
#if os(iOS)
            if isCompact {
                compactStepControls
            } else {
                regularStepControls
            }
#else
            regularStepControls
#endif
        }
        .font(.headline.weight(.heavy))
        .buttonStyle(.bordered)
    }

    private var regularStepControls: some View {
        HStack(spacing: 12) {
            previousStepButton

            speakButton

            Spacer()

            nextStepButton
        }
    }

#if os(iOS)
    private var compactStepControls: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                previousStepButton
                    .frame(maxWidth: .infinity, minHeight: 44)

                speakButton
                    .frame(maxWidth: .infinity, minHeight: 44)
            }

            nextStepButton
                .frame(maxWidth: .infinity, minHeight: 44)
        }
    }
#endif

    private var previousStepButton: some View {
        Button {
            viewModel.previousStep()
        } label: {
            Label("上一步", systemImage: "chevron.left")
        }
        .disabled(viewModel.lessonStep == .shape)
    }

    private var speakButton: some View {
        Button {
            viewModel.speakCurrent()
        } label: {
            Label("朗读", systemImage: "speaker.wave.2.fill")
        }
    }

    @ViewBuilder
    private var nextStepButton: some View {
        if viewModel.mode == .completed {
            Button {
                viewModel.nextCharacter()
            } label: {
                Label("下一个字", systemImage: "arrow.right.circle.fill")
            }
            .buttonStyle(PrimaryActionButtonStyle())
        } else {
            Button {
                viewModel.nextStep()
            } label: {
                Label(viewModel.lessonStep == .writing ? "完成" : "下一步", systemImage: "chevron.right")
            }
            .buttonStyle(PrimaryActionButtonStyle())
        }
    }
}

private struct InfoBadge: View {
    let title: String
    let systemImage: String

    var body: some View {
        Label(title, systemImage: systemImage)
            .font(.caption.weight(.heavy))
            .lineLimit(1)
            .minimumScaleFactor(0.72)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .background(Color.white.opacity(0.48), in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct ShapeLessonCard: View {
    let character: HanziCharacter

    var body: some View {
        LessonTextBlock(
            title: "看一看",
            symbol: character.imageSymbol,
            color: Color(hex: character.themeColorHex),
            lines: [character.meaning, character.visualHint]
        )
    }
}

private struct SoundLessonCard: View {
    let character: HanziCharacter
    let speakAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            LessonTextBlock(
                title: "读一读",
                symbol: "speaker.wave.2.fill",
                color: Color.hanziAccent,
                lines: ["读音：\(character.pinyinWithTone)", "慢慢读三遍，再找一找生活里的这个字。"]
            )

            Button {
                speakAction()
            } label: {
                Label("播放读音", systemImage: "play.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryActionButtonStyle())
        }
    }
}

private struct WordLessonCard: View {
    let character: HanziCharacter

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CardTitle(title: "组词", systemImage: "textformat")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 10)], spacing: 10) {
                ForEach(character.words) { word in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(word.text)
                            .font(.title2.weight(.black))
                        Text(word.hint)
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, minHeight: 96, alignment: .leading)
                    .background(Color.hanziBoard, in: RoundedRectangle(cornerRadius: 8))
                }
            }
        }
    }
}

private struct SentenceLessonCard: View {
    let character: HanziCharacter

    var body: some View {
        LessonTextBlock(
            title: "放进句子",
            symbol: "text.quote",
            color: Color.hanziLeaf,
            lines: [character.sentence, "请孩子指出句子里的「\(character.character)」。"]
        )
    }
}

private struct QuizLessonCard: View {
    @ObservedObject var viewModel: HanZiPodViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CardTitle(title: "选一选", systemImage: "hand.tap.fill")
            Text(viewModel.quiz.prompt)
                .font(.title3.weight(.heavy))
                .foregroundStyle(Color.hanziAccentDark)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: 12)], spacing: 12) {
                ForEach(viewModel.quiz.options) { option in
                    Button {
                        viewModel.answer(option)
                    } label: {
                        Text(option.character)
                            .font(.system(size: 50, weight: .black, design: .rounded))
                            .frame(maxWidth: .infinity, minHeight: 92)
                            .background(Color.white.opacity(0.58), in: RoundedRectangle(cornerRadius: 8))
                            .overlay {
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.hanziAccent.opacity(0.22), lineWidth: 2)
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct WritingLessonCard: View {
    @ObservedObject var viewModel: HanZiPodViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                CardTitle(title: "描一描", systemImage: "pencil.tip.crop.circle.fill")
                Spacer()
                Button {
                    viewModel.clearDrawing()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .help("清空")
            }

            WritingCanvas(lines: $viewModel.drawingLines, character: viewModel.selectedCharacter.character)
                .frame(height: 260)

            Button {
                viewModel.completeWritingPractice()
            } label: {
                Label("我描好了", systemImage: "checkmark.circle.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryActionButtonStyle())
        }
    }
}

private struct WritingCanvas: View {
    @Binding var lines: [[CGPointValue]]
    let character: String

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.white.opacity(0.66))

                Text(character)
                    .font(.system(size: min(proxy.size.width, proxy.size.height) * 0.72, weight: .black, design: .rounded))
                    .foregroundStyle(Color.black.opacity(0.08))

                Path { path in
                    path.move(to: CGPoint(x: proxy.size.width / 2, y: 0))
                    path.addLine(to: CGPoint(x: proxy.size.width / 2, y: proxy.size.height))
                    path.move(to: CGPoint(x: 0, y: proxy.size.height / 2))
                    path.addLine(to: CGPoint(x: proxy.size.width, y: proxy.size.height / 2))
                }
                .stroke(Color.black.opacity(0.08), style: StrokeStyle(lineWidth: 1, dash: [6, 6]))

                Canvas { context, _ in
                    for line in lines {
                        var path = Path()
                        guard let first = line.first?.point else { continue }
                        path.move(to: first)
                        for point in line.dropFirst() {
                            path.addLine(to: point.point)
                        }
                        context.stroke(path, with: .color(Color.hanziWarm), style: StrokeStyle(lineWidth: 8, lineCap: .round, lineJoin: .round))
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.hanziAccent.opacity(0.22), lineWidth: 2)
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let point = CGPoint(
                            x: min(max(0, value.location.x), proxy.size.width),
                            y: min(max(0, value.location.y), proxy.size.height)
                        )
                        if lines.isEmpty {
                            lines.append([CGPointValue(point)])
                        } else {
                            lines[lines.count - 1].append(CGPointValue(point))
                        }
                    }
                    .onEnded { _ in
                        lines.append([])
                    }
            )
        }
    }
}

private struct LessonTextBlock: View {
    let title: String
    let symbol: String
    let color: Color
    let lines: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            CardTitle(title: title, systemImage: symbol)
            ForEach(lines, id: \.self) { line in
                Text(line)
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(Color.hanziAccentDark)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct CardTitle: View {
    let title: String
    let systemImage: String

    var body: some View {
        Label(title, systemImage: systemImage)
            .font(.headline.weight(.black))
            .foregroundStyle(Color.hanziAccent)
    }
}

private struct PrimaryActionButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.heavy))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .frame(minHeight: 44)
            .background(Color.hanziAccent, in: RoundedRectangle(cornerRadius: 8))
            .opacity(configuration.isPressed ? 0.78 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}
