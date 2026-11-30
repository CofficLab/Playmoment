import LumiUI
import SwiftUI

struct XiangqiView: View {
    @ObservedObject var viewModel: XiangqiViewModel
    let releaseScreenshotScenario: XiangqiReleaseScreenshotScenario?
    @LumiTheme private var appTheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var theme: XiangqiConfiguredTheme { XiangqiConfiguredTheme(appTheme: appTheme) }
    @State private var didApplyReleaseScreenshotScenario = false
    #if os(iOS)
    @State private var showingSettings = false
    #endif

    init(
        viewModel: XiangqiViewModel,
        releaseScreenshotScenario: XiangqiReleaseScreenshotScenario? = nil
    ) {
        self.viewModel = viewModel
        self.releaseScreenshotScenario = releaseScreenshotScenario
    }

    var body: some View {
        Group {
            #if os(iOS)
            // 棋盘页内容高于手机视口：在内容壳（scrollsContent: false）里自管纵向
            // 滚动，避免用 GeometryReader 的视口高度把内容撑成“刚好一屏”。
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
        #if os(iOS)
        .popover(isPresented: $showingSettings, arrowEdge: .bottom) {
            XiangqiSettingsPanel(viewModel: viewModel)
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
        .alert(
            viewModel.pendingChildConfirmation?.title ?? "",
            isPresented: Binding(
                get: { viewModel.pendingChildConfirmation != nil },
                set: { if !$0 { viewModel.cancelChildConfirmation() } }
            )
        ) {
            if let confirmation = viewModel.pendingChildConfirmation {
                Button(confirmation.cancelLabel, role: .cancel) {
                    viewModel.cancelChildConfirmation()
                }
                Button(confirmation.confirmLabel, role: .destructive) {
                    viewModel.confirmChildConfirmation()
                }
            }
        } message: {
            if let confirmation = viewModel.pendingChildConfirmation {
                Text(confirmation.message)
            }
        }
        .alert(
            viewModel.endTitle,
            isPresented: Binding(
                get: { viewModel.shouldShowEndAlert },
                set: { if !$0 { viewModel.dismissEndAlert() } }
            )
        ) {
            Button("复盘看看") { viewModel.reviewLastMove() }
            Button("再来一局") { viewModel.newGame() }
            Button("稍后", role: .cancel) { viewModel.dismissEndAlert() }
        } message: {
            Text(viewModel.endMessage)
        }
        .transaction { transaction in
            if reduceMotion {
                transaction.animation = nil
            }
        }
        .onAppear {
            guard !didApplyReleaseScreenshotScenario,
                  let releaseScreenshotScenario else {
                return
            }
            didApplyReleaseScreenshotScenario = true
            viewModel.configureForReleaseScreenshot(releaseScreenshotScenario)
        }
    }

    private func content(width: CGFloat) -> some View {
        let isWide = width >= 980
        let horizontalPadding: CGFloat = isWide ? 28 : 16
        let contentWidth = max(0, width - horizontalPadding * 2)
        let verticalPadding: CGFloat = isWide ? 26 : 14
        let spacing: CGFloat = isWide ? 18 : 14
        let maxBoardWidth: CGFloat = isWide ? min(760, contentWidth) : min(620, contentWidth)

        return VStack(spacing: spacing) {
            #if os(iOS)
            header(compact: !isWide)
            XiangqiBoardView(viewModel: viewModel)
                .frame(width: maxBoardWidth, height: maxBoardWidth / 0.86)
            #else
            // macOS 无头部：棋盘按剩余高度自适应，占满可用空间。
            XiangqiBoardView(viewModel: viewModel)
                .frame(maxWidth: maxBoardWidth, maxHeight: .infinity)
            #endif
            ruleWarningBanner
            #if os(iOS)
            commandPanel
                .frame(maxWidth: isWide ? 620 : maxBoardWidth)
            #endif
        }
        .frame(width: min(1200, contentWidth))
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
    }

    /// 规则提醒只在触发时出现，避免把常驻状态/引导放回主界面。
    @ViewBuilder
    private var ruleWarningBanner: some View {
        if let warningText = viewModel.displayRuleWarningText {
            Label(warningText, systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline.weight(.heavy))
                .foregroundStyle(theme.accentSecondary)
                .lineLimit(XiangqiInterfaceSpec.warningMaxLines)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .xiangqiPanel(cornerRadius: XiangqiInterfaceSpec.panelCornerRadius)
                .overlay {
                    RoundedRectangle(cornerRadius: XiangqiInterfaceSpec.panelCornerRadius)
                        .stroke(theme.accentSecondary.opacity(0.55), lineWidth: 2)
                }
                .accessibilityLabel("规则提醒，\(warningText)")
                .transition(.opacity)
        }
    }

    #if os(iOS)
    /// iOS 的新局/提示/复盘/悔棋：留在棋盘下方；macOS 已移入窗口工具栏。
    private var commandPanel: some View {
        LazyVGrid(
            columns: [
                GridItem(.adaptive(minimum: XiangqiInterfaceSpec.dynamicTypeCommandGridMinimumWidth), spacing: 8)
            ],
            spacing: 8
        ) {
            newGameButton
            hintButton
            reviewButton
            undoButton
        }
        .controlSize(.large)
        .padding(XiangqiInterfaceSpec.groupedButtonPadding)
        .xiangqiPanel()
    }

    private var newGameButton: some View {
        Button { viewModel.requestNewGame() } label: { Label("新局", systemImage: "play") }
            .buttonStyle(.borderedProminent)
            .accessibilityLabel("新局")
            .accessibilityHint("开始一盘新的象棋")
    }

    private var hintButton: some View {
        Button { viewModel.showHint() } label: { Label("提示", systemImage: "lightbulb.fill") }
            .disabled(!viewModel.canShowHint)
            .accessibilityLabel("提示")
            .accessibilityHint("给当前走棋方一个温和提示")
    }

    private var reviewButton: some View {
        Button { viewModel.reviewLastMove() } label: { Label("复盘", systemImage: "arrow.counterclockwise.circle.fill") }
            .disabled(!viewModel.canReview)
            .accessibilityLabel("复盘")
            .accessibilityHint("高亮并讲解最后一步")
    }

    private var undoButton: some View {
        Button { viewModel.undo() } label: { Label("悔棋", systemImage: "arrow.uturn.backward") }
            .disabled(!viewModel.canUndo)
            .accessibilityLabel("悔棋")
            .accessibilityHint("退回上一手棋")
    }
    #endif

    #if os(iOS)
    /// iOS 头部：游戏名、状态、引导与设置入口；macOS 全部收进工具栏。
    private func header(compact: Bool) -> some View {
        let title = VStack(alignment: .leading, spacing: 4) {
            Text("棋盘乐园")
                .font(.caption.weight(.heavy))
                .foregroundStyle(theme.accent)
            Text("彩豆中国象棋")
                .font(compact ? .largeTitle.weight(.heavy) : .system(size: 52, weight: .heavy, design: .rounded))
                .minimumScaleFactor(0.82)
            Text("点亮能走的位置，和朋友或电脑下一局。")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(theme.secondaryText)
                .lineLimit(XiangqiInterfaceSpec.guidanceMaxLines)
                .fixedSize(horizontal: false, vertical: true)
        }

        let status = Label(viewModel.displayStatusText, systemImage: viewModel.status == .playing ? "sparkles" : "crown.fill")
            .font(.headline.weight(.heavy))
            .foregroundStyle(theme.primaryText)
            .lineLimit(XiangqiInterfaceSpec.compactStatusMaxLines)
            .minimumScaleFactor(0.82)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, compact ? 12 : 16)
            .frame(minHeight: XiangqiInterfaceSpec.minimumCommandHeight)
            .xiangqiPanel(cornerRadius: XiangqiInterfaceSpec.panelCornerRadius)
            .accessibilityLabel("当前棋局状态，\(viewModel.displayStatusText)")

        let guidance = Label(viewModel.displayGuidanceText, systemImage: "star.bubble.fill")
            .font(.subheadline.weight(.bold))
            .foregroundStyle(theme.secondaryText)
            .lineLimit(XiangqiInterfaceSpec.guidanceMaxLines)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, compact ? 12 : 14)
            .padding(.vertical, 10)
            .xiangqiPanel(cornerRadius: XiangqiInterfaceSpec.panelCornerRadius)

        let settingsButton = Button { showingSettings = true } label: {
            Image(systemName: "gearshape.fill")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(theme.primaryText)
                .frame(
                    width: XiangqiInterfaceSpec.minimumCommandHeight,
                    height: XiangqiInterfaceSpec.minimumCommandHeight
                )
                .background(theme.panelBackground, in: Circle())
                .overlay {
                    Circle().stroke(theme.panelBorder)
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("设置")
        .accessibilityHint("打开玩法、难度、声音、课堂和成长记录设置")

        return Group {
            if compact {
                VStack(alignment: .leading, spacing: 12) {
                    title
                    HStack(alignment: .top, spacing: 10) {
                        status
                            .frame(maxWidth: .infinity, alignment: .leading)
                        settingsButton
                    }
                    guidance
                }
            } else {
                HStack(alignment: .bottom) {
                    title
                    Spacer()
                    VStack(alignment: .trailing, spacing: 10) {
                        HStack(spacing: 10) {
                            status
                            settingsButton
                        }
                        guidance
                            .frame(width: 360, alignment: .trailing)
                    }
                }
            }
        }
    }
    #endif
}

private struct XiangqiBoardView: View {
    @ObservedObject var viewModel: XiangqiViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @LumiTheme private var appTheme
    private var theme: XiangqiConfiguredTheme { XiangqiConfiguredTheme(appTheme: appTheme) }

    var body: some View {
        GeometryReader { proxy in
            let width = min(proxy.size.width / 1.18, proxy.size.height / 1.30)
            let height = width / 8 * 9
            let cell = width / 8
            let highContrast = colorSchemeContrast == .increased
            let useShapeMarkers = XiangqiBoardVisualSpec.usesShapeAndSymbolMarkers(
                differentiateWithoutColor: differentiateWithoutColor,
                highContrast: highContrast
            )
            ZStack {
                RoundedRectangle(cornerRadius: XiangqiInterfaceSpec.panelCornerRadius)
                    .fill(theme.boardGradient)
                    .shadow(color: .black.opacity(0.16), radius: 28, y: 18)

                BoardLines()
                    .stroke(theme.boardLine, lineWidth: XiangqiBoardVisualSpec.boardLineWidth(highContrast: highContrast))
                    .frame(width: width, height: height)

                // 每个交叉点都由真实网格布局（cell × cell）承载。
                // 之前的 `.position` 会让命中区撑满整块棋盘，`.offset` 又不会同步更新
                // 无障碍框，结果 90 个交叉点全部落在同一处；这里的网格让布局框、
                // 命中区与 VoiceOver 焦点都对准各自交叉点。
                VStack(spacing: 0) {
                    ForEach(0..<10, id: \.self) { row in
                        HStack(spacing: 0) {
                            ForEach(0..<9, id: \.self) { col in
                                boardCellView(
                                    row: row,
                                    col: col,
                                    cell: cell,
                                    useShapeMarkers: useShapeMarkers,
                                    highContrast: highContrast
                                )
                            }
                        }
                    }
                }
                .frame(width: width + cell, height: height + cell, alignment: .topLeading)
                .background {
                    Text("楚河        汉界")
                        .font(.system(size: cell * 0.30, weight: .heavy, design: .serif))
                        .foregroundStyle(theme.boardRiverText)
                        .position(x: (width + cell) / 2, y: cell * 5)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .padding(cell * 0.65)
            .frame(width: width + cell * 1.3, height: height + cell * 1.3)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(0.86, contentMode: .fit)
        .animation(XiangqiMotionSpec.animation(for: .pieceSelection, reduceMotion: reduceMotion), value: viewModel.selected)
        .animation(XiangqiMotionSpec.animation(for: .piecePlacement, reduceMotion: reduceMotion), value: viewModel.history.count)
    }

    /// 单个交叉点：可走位置、上一步标记、复盘标记、棋子与命中区共用一个网格单元。
    private func boardCellView(
        row: Int,
        col: Int,
        cell: CGFloat,
        useShapeMarkers: Bool,
        highContrast: Bool
    ) -> some View {
        ZStack {
            if viewModel.isTarget(row: row, col: col) {
                Circle()
                    .fill(theme.legalTarget)
                    .frame(width: cell * 0.42, height: cell * 0.42)
                if useShapeMarkers {
                    Circle()
                        .stroke(theme.accent, lineWidth: XiangqiBoardVisualSpec.targetOutlineWidth(highContrast: highContrast))
                        .frame(width: cell * 0.50, height: cell * 0.50)
                    Image(systemName: XiangqiBoardVisualSpec.legalTargetSymbol)
                        .font(.system(size: max(9, cell * 0.16), weight: .heavy))
                        .foregroundStyle(theme.accent)
                }
            }

            if viewModel.isLastMoveEndpoint(row: row, col: col) {
                RoundedRectangle(cornerRadius: cell * 0.14)
                    .stroke(theme.accent, style: StrokeStyle(lineWidth: max(2, cell * 0.055), lineCap: .round, dash: [cell * 0.16, cell * 0.10]))
                    .frame(width: cell * 0.56, height: cell * 0.56)
            }

            if viewModel.isReviewTarget(row: row, col: col) {
                Circle()
                    .stroke(theme.selectedPieceStroke, lineWidth: max(XiangqiBoardVisualSpec.targetOutlineWidth(highContrast: highContrast), cell * 0.05))
                    .frame(width: cell * 0.62, height: cell * 0.62)
                if useShapeMarkers {
                    Image(systemName: XiangqiBoardVisualSpec.reviewTargetSymbol)
                        .font(.system(size: max(10, cell * 0.18), weight: .heavy))
                        .foregroundStyle(theme.selectedPieceStroke)
                }
            }

            if let piece = viewModel.piece(row: row, col: col) {
                PieceView(
                    piece: piece,
                    point: XiangqiPoint(row: row, col: col),
                    selected: viewModel.isSelected(row: row, col: col),
                    highContrast: highContrast
                )
                .frame(width: cell * 0.78, height: cell * 0.78)
            }
        }
        .frame(width: cell, height: cell)
        .contentShape(Rectangle())
        .onTapGesture { viewModel.tap(row: row, col: col) }
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("board.r\(row)c\(col)")
        .accessibilityLabel(viewModel.accessibilityLabel(row: row, col: col))
        .accessibilityHint("双击选择或落子")
        .accessibilityAddTraits(.isButton)
    }
}

private struct BoardLines: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let cell = rect.width / 8
        for col in 0..<9 {
            let x = rect.minX + CGFloat(col) * cell
            path.move(to: CGPoint(x: x, y: rect.minY))
            path.addLine(to: CGPoint(x: x, y: rect.minY + cell * 4))
            path.move(to: CGPoint(x: x, y: rect.minY + cell * 5))
            path.addLine(to: CGPoint(x: x, y: rect.maxY))
        }
        for row in 0..<10 {
            let y = rect.minY + CGFloat(row) * cell
            path.move(to: CGPoint(x: rect.minX, y: y))
            path.addLine(to: CGPoint(x: rect.maxX, y: y))
        }
        path.move(to: CGPoint(x: rect.minX + cell * 3, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + cell * 5, y: rect.minY + cell * 2))
        path.move(to: CGPoint(x: rect.minX + cell * 5, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + cell * 3, y: rect.minY + cell * 2))
        path.move(to: CGPoint(x: rect.minX + cell * 3, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + cell * 5, y: rect.maxY - cell * 2))
        path.move(to: CGPoint(x: rect.minX + cell * 5, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + cell * 3, y: rect.maxY - cell * 2))
        return path
    }
}

private struct PieceView: View {
    let piece: XiangqiPiece
    let point: XiangqiPoint
    let selected: Bool
    let highContrast: Bool
    @LumiTheme private var appTheme
    private var theme: XiangqiConfiguredTheme { XiangqiConfiguredTheme(appTheme: appTheme) }

    var body: some View {
        Circle()
            .fill(theme.pieceFill)
            .overlay {
                Circle().stroke(
                    selected ? theme.selectedPieceStroke : theme.pieceStroke,
                    lineWidth: XiangqiBoardVisualSpec.pieceStrokeWidth(selected: selected, highContrast: highContrast)
                )
            }
            .shadow(color: .black.opacity(0.22), radius: 5, y: 3)
            .overlay {
                GeometryReader { proxy in
                    Text(piece.symbol)
                        .font(.system(size: max(18, proxy.size.width * 0.48), weight: .heavy, design: .serif))
                        .foregroundStyle(piece.side == .red ? theme.redPieceText : theme.blackPieceText)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
    }
}