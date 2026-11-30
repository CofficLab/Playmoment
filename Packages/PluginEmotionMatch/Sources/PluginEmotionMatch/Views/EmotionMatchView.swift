import SwiftUI

/// 情绪配对主界面：配对板与命令栏；设置收进独立入口。
///
/// macOS 只保留配对板，新一轮与设置入口都在窗口工具栏；
/// iOS 头部保留游戏名、进度/提示与齿轮设置按钮。
struct EmotionMatchView: View {
    @ObservedObject var viewModel: EmotionMatchViewModel
    #if os(iOS)
    @State private var showingSettings = false
    #endif

    var body: some View {
        #if os(iOS)
        // 内容壳不代管滚动；矮屏 / 横屏时自行滚动，避免配对板被压缩。
        GeometryReader { proxy in
            ScrollView(.vertical) {
                content(width: proxy.size.width)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        #else
        GeometryReader { proxy in
            content(width: proxy.size.width)
                .frame(minHeight: proxy.size.height, alignment: .top)
        }
        #endif
    }

    private func content(width: CGFloat) -> some View {
        let isWide = width >= 980
        let horizontalPadding: CGFloat = isWide ? 28 : 16
        let contentWidth = max(0, width - horizontalPadding * 2)
        let verticalPadding: CGFloat = isWide ? 26 : 14
        let spacing: CGFloat = isWide ? 18 : 14
        let maxBoardWidth: CGFloat = isWide ? min(920, contentWidth) : min(880, contentWidth)
        let controlWidth: CGFloat = min(maxBoardWidth, isWide ? 460 : maxBoardWidth)

        return VStack(spacing: spacing) {
            #if os(iOS)
            header
            MatchBoardView(viewModel: viewModel)
                .frame(width: maxBoardWidth)
            #else
            // macOS 无头部与命令栏：配对板按剩余高度居中，新一轮在窗口工具栏。
            MatchBoardView(viewModel: viewModel)
                .frame(maxWidth: maxBoardWidth)
                .frame(maxHeight: .infinity)
            #endif

            #if os(iOS)
            commandBar
                .frame(maxWidth: controlWidth)
            #endif
        }
        .frame(width: min(1200, contentWidth))
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
    }

    #if os(iOS)
    /// iOS 的新一轮：留在配对板下方；macOS 已移入窗口工具栏。
    private var commandBar: some View {
        HStack(spacing: 8) {
            Button {
                viewModel.newRound()
            } label: {
                Label("新一轮", systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityLabel("新一轮")
            .accessibilityHint("重新抽取一轮表情与场景")
            .accessibilityIdentifier("toybox.emotionmatch.newRound")
        }
        .controlSize(.large)
    }
    #endif

    #if os(iOS)
    /// iOS 头部：游戏名、进度/提示与设置入口；macOS 全部收进工具栏。
    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("EmotionMatch")
                        .font(.caption.weight(.heavy))
                        .foregroundStyle(Color.emotionMatchAccent)
                    Text("情绪配对")
                        .font(.system(size: 34, weight: .heavy))
                }

                Spacer()

                Button {
                    showingSettings.toggle()
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(width: 36, height: 36)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                        .overlay { RoundedRectangle(cornerRadius: 8).stroke(.black.opacity(0.12)) }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("设置")
                .accessibilityHint("打开玩法说明和成绩设置")
                .popover(isPresented: $showingSettings, arrowEdge: .bottom) {
                    EmotionMatchSettingsPanel(viewModel: viewModel)
                        .frame(
                            minWidth: 320,
                            idealWidth: 360,
                            maxWidth: 400,
                            minHeight: 420,
                            idealHeight: 560,
                            maxHeight: 680
                        )
                        .presentationCompactAdaptation(.sheet)
                }
            }

            statusPill
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var statusPill: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(
                viewModel.progressText,
                systemImage: viewModel.status == .completed ? "checkmark.circle.fill" : "face.smiling"
            )
            .font(.headline.weight(.heavy))
            .fixedSize(horizontal: false, vertical: true)

            Text(viewModel.message)
                .font(.callout.weight(.semibold))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(.black.opacity(0.12))
        }
        .accessibilityIdentifier("toybox.emotionmatch.status")
    }
    #endif
}

private struct MatchBoardView: View {
    @ObservedObject var viewModel: EmotionMatchViewModel

    var body: some View {
        VStack(spacing: 12) {
            #if os(iOS)
            // 标题与引导只在 iOS 显示；macOS 主界面只留配对板本身。
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("把心情和场景连起来")
                        .font(.title3.weight(.heavy))
                    Text("先点左边的表情，再点右边合适的场景。")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Text(timeText)
                    .font(.headline.weight(.heavy))
                    .monospacedDigit()
                    .foregroundStyle(Color.emotionMatchAccentDark)
                    .fixedSize()
            }
            #endif

            HStack(alignment: .top, spacing: 8) {
                cardColumn(title: "表情", systemImage: "face.smiling") {
                    ForEach(viewModel.round.emotions) { card in
                        EmotionCardView(card: card, isSelected: viewModel.selectedEmotionID == card.id) {
                            viewModel.selectEmotion(card)
                        }
                    }
                }

                cardColumn(title: "场景", systemImage: "text.bubble.fill") {
                    ForEach(viewModel.round.scenarios) { card in
                        ScenarioCardView(
                            card: card,
                            isSelected: viewModel.selectedScenarioID == card.id,
                            isMatched: viewModel.isMatched(card.id)
                        ) {
                            viewModel.selectScenario(card)
                        }
                    }
                }
            }
        }
        .padding(cardPadding)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.black.opacity(0.10), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.10), radius: 24, y: 14)
    }

    private var cardPadding: CGFloat {
        #if os(iOS)
        12
        #else
        18
        #endif
    }

    private var timeText: String {
        let seconds = Int(viewModel.elapsed)
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    private func cardColumn<Content: View>(title: String, systemImage: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: systemImage)
                .font(.headline.weight(.heavy))
                .foregroundStyle(.secondary)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }
}

private struct EmotionCardView: View {
    let card: EmotionCard
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            #if os(iOS)
            HStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(Color(hex: card.emotion.colorHex))
                    Image(systemName: card.emotion.symbol)
                        .font(.title2.weight(.heavy))
                        .foregroundStyle(.white)
                }
                .frame(width: 54, height: 54)

                Text(card.emotion.title)
                    .font(.headline.weight(.heavy))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Spacer(minLength: 2)
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.footnote)
                    .foregroundStyle(isSelected ? Color.emotionMatchAccent : Color.secondary)
            }
            .padding(8)
            .frame(maxWidth: .infinity, minHeight: 68, alignment: .leading)
            .background(isSelected ? Color.emotionMatchAccent.opacity(0.14) : Color.white.opacity(0.32), in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.emotionMatchAccent : Color.black.opacity(0.08), lineWidth: isSelected ? 2 : 1)
            }
            #else
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(hex: card.emotion.colorHex))
                    Image(systemName: card.emotion.symbol)
                        .font(.title2.weight(.heavy))
                        .foregroundStyle(.white)
                }
                .frame(width: 54, height: 54)

                Text(card.emotion.title)
                    .font(.title3.weight(.heavy))

                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? Color.emotionMatchAccent : Color.secondary)
            }
            .padding(12)
            .frame(height: 76)
            .background(isSelected ? Color.emotionMatchAccent.opacity(0.14) : Color.white.opacity(0.32), in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.emotionMatchAccent : Color.black.opacity(0.08), lineWidth: isSelected ? 2 : 1)
            }
            #endif
        }
        .buttonStyle(.plain)
    }
}

private struct ScenarioCardView: View {
    let card: ScenarioCard
    let isSelected: Bool
    let isMatched: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            #if os(iOS)
            VStack(alignment: .leading, spacing: 6) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isMatched ? Color.green.opacity(0.85) : Color(hex: card.emotion.colorHex).opacity(0.88))
                    Image(systemName: isMatched ? "checkmark" : card.icon)
                        .font(.title3.weight(.heavy))
                        .foregroundStyle(.white)
                }
                .frame(width: 54, height: 54)

                VStack(alignment: .leading, spacing: 2) {
                    Text(card.title)
                        .font(.subheadline.weight(.heavy))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(card.detail)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(8)
            // 卡片按单行说明定高时，第二行会溢出到下一张卡片上；预留两行说明的高度。
            .frame(maxWidth: .infinity, minHeight: 128, alignment: .topLeading)
            .background(background, in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.emotionMatchAccent : Color.black.opacity(0.08), lineWidth: isSelected ? 2 : 1)
            }
            #else
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isMatched ? Color.green.opacity(0.85) : Color(hex: card.emotion.colorHex).opacity(0.88))
                    Image(systemName: isMatched ? "checkmark" : card.icon)
                        .font(.title3.weight(.heavy))
                        .foregroundStyle(.white)
                }
                .frame(width: 54, height: 54)

                VStack(alignment: .leading, spacing: 4) {
                    Text(card.title)
                        .font(.headline.weight(.heavy))
                    Text(card.detail)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                Spacer()
            }
            .padding(12)
            .frame(height: 92)
            .background(background, in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.emotionMatchAccent : Color.black.opacity(0.08), lineWidth: isSelected ? 2 : 1)
            }
            #endif
        }
        .buttonStyle(.plain)
        .disabled(isMatched)
        .opacity(isMatched ? 0.72 : 1)
    }

    private var background: Color {
        if isMatched { return Color.green.opacity(0.12) }
        if isSelected { return Color.emotionMatchAccent.opacity(0.14) }
        return Color.white.opacity(0.32)
    }
}

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var value: UInt64 = 0
        scanner.scanHexInt64(&value)
        self.init(
            red: Double((value >> 16) & 0xff) / 255,
            green: Double((value >> 8) & 0xff) / 255,
            blue: Double(value & 0xff) / 255
        )
    }
}
