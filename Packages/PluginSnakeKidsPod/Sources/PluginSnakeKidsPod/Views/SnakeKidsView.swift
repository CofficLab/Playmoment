import SwiftUI

/// 贪吃蛇主界面：棋盘区 + 对局命令条；玩法与设置收进设置面板。
///
/// macOS 没有页头：棋盘占满剩余空间，开始/暂停与重来挂在窗口工具栏，
/// 方向键留在棋盘下方；设置入口同样在工具栏（SnakeKidsToolbarSettingsButton）。
/// iOS 保留标题、状态与设置按钮，设置以 popover/sheet 打开。
struct SnakeKidsView: View {
    @ObservedObject var viewModel: SnakeKidsViewModel
    #if os(iOS)
    @State private var showingSettings = false
    #endif

    var body: some View {
        Group {
            #if os(iOS)
            // 内容壳不代管滚动，这里自管纵向滚动，矮屏 / 横屏时仍可看到命令条。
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
            SnakeKidsSettingsPanel(viewModel: viewModel)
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
        #if os(macOS)
        .focusable()
        .onKeyPress { keyPress in
            switch keyPress.key {
            case .upArrow:
                viewModel.turn(.up)
            case .downArrow:
                viewModel.turn(.down)
            case .leftArrow:
                viewModel.turn(.left)
            case .rightArrow:
                viewModel.turn(.right)
            case .space:
                viewModel.pauseOrResume()
            default:
                return .ignored
            }
            return .handled
        }
        #endif
    }

    private func content(width: CGFloat) -> some View {
        let isWide = width >= 980
        let horizontalPadding: CGFloat = isWide ? 28 : 16
        let contentWidth = max(0, width - horizontalPadding * 2)
        let verticalPadding: CGFloat = isWide ? 26 : 14
        let spacing: CGFloat = isWide ? 18 : 14
        let maxPlayWidth: CGFloat = isWide ? min(760, contentWidth) : min(620, contentWidth)
        let controlWidth: CGFloat = min(maxPlayWidth, isWide ? 520 : maxPlayWidth)

        return VStack(spacing: spacing) {
            #if os(iOS)
            header(isCompact: !isWide)
            SnakePlayArea(viewModel: viewModel, isCompact: !isWide)
                .frame(maxWidth: maxPlayWidth)
            #else
            // macOS 无页头与命令栏：棋盘按剩余高度自适应，开始/暂停与重来在窗口工具栏。
            SnakePlayArea(viewModel: viewModel, isCompact: !isWide, showsCaption: false)
                .frame(maxWidth: maxPlayWidth, maxHeight: .infinity)
            #endif

            DirectionPad(viewModel: viewModel)
                .frame(maxWidth: controlWidth)

            #if os(iOS)
            commandBar
                .frame(maxWidth: controlWidth)
            #endif
        }
        .frame(width: min(1220, contentWidth))
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
    }

    #if os(iOS)
    /// iOS 的开始/暂停与重来：留在棋盘下方；macOS 已移入窗口工具栏。
    private var commandBar: some View {
        HStack(spacing: 8) {
            Button {
                viewModel.pauseOrResume()
            } label: {
                Label(viewModel.isRunning ? "暂停" : "开始", systemImage: viewModel.isRunning ? "pause.fill" : "play.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("toybox.snake.startPause")
            .accessibilityLabel(viewModel.isRunning ? "暂停游戏" : "开始游戏")
            .accessibilityHint("控制彩虹小蛇是否移动")

            Button {
                viewModel.newGame()
            } label: {
                Label("重来", systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
            }
            .accessibilityIdentifier("toybox.snake.newGame")
            .accessibilityHint("重新开始当前玩法")
        }
        .controlSize(.large)
    }
    #endif

    #if os(iOS)
    /// iOS 头部：游戏名、状态与设置入口；macOS 全部收进工具栏。
    private func header(isCompact: Bool) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 12) {
                titleBlock(isCompact: isCompact)
                Spacer(minLength: 12)
                statusCard
                settingsButton
            }

            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center, spacing: 12) {
                    titleBlock(isCompact: isCompact)
                    Spacer(minLength: 8)
                    settingsButton
                }
                statusCard
            }
        }
    }

    private func titleBlock(isCompact: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label("SnakeKidsPod", systemImage: "leaf.fill")
                .font(.caption.weight(.heavy))
                .foregroundStyle(Color.snakeKidsAccent)
            Text("彩虹小蛇")
                .font(.system(size: isCompact ? 32 : 42, weight: .heavy))
                .lineLimit(1)
                .minimumScaleFactor(0.76)
        }
        .accessibilityElement(children: .combine)
    }

    private var statusCard: some View {
        HStack(spacing: 10) {
            Image(systemName: viewModel.isRunning ? "figure.walk.motion" : "pause.circle.fill")
                .font(.title3.weight(.heavy))
                .foregroundStyle(Color.snakeKidsWarm)

            VStack(alignment: .leading, spacing: 3) {
                Text(viewModel.progressText)
                    .font(.headline.weight(.heavy))
                Text(viewModel.message)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(maxWidth: 380, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(.black.opacity(0.12))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("当前状态")
        .accessibilityValue("\(viewModel.progressText)，\(viewModel.message)")
    }

    private var settingsButton: some View {
        Button {
            showingSettings.toggle()
        } label: {
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: 16, weight: .semibold))
                .frame(width: 44, height: 44)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                .overlay {
                    RoundedRectangle(cornerRadius: 8).stroke(.black.opacity(0.12))
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("设置")
        .accessibilityHint("打开玩法、速度、贴纸图鉴和声音设置")
    }
    #endif
}

private struct SnakePlayArea: View {
    @ObservedObject var viewModel: SnakeKidsViewModel
    let isCompact: Bool
    var showsCaption: Bool = true

    var body: some View {
        VStack(spacing: isCompact ? 12 : 14) {
            if showsCaption {
                captionRow
            }

            SnakeBoardView(viewModel: viewModel)
        }
        .padding(isCompact ? 12 : 18)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.black.opacity(0.10), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.10), radius: 24, y: 14)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(viewModel.gameMode == .classic ? "星光果园练习区" : "\(viewModel.currentLevel.area)，\(viewModel.currentLevel.title)")
    }

    private var captionRow: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.gameMode == .classic ? "星光果园" : viewModel.currentLevel.area)
                    .font(.title2.weight(.heavy))
                Text(viewModel.gameMode == .classic ? "自由练习：吃点心，慢慢长大" : viewModel.currentLevel.lesson)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            Text(timeText)
                .font(.title3.weight(.heavy))
                .monospacedDigit()
                .foregroundStyle(Color.snakeKidsAccentDark)
                .accessibilityLabel("用时 \(Int(viewModel.elapsed)) 秒")
        }
    }

    private var timeText: String {
        let seconds = Int(viewModel.elapsed)
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

private struct SnakeBoardView: View {
    @ObservedObject var viewModel: SnakeKidsViewModel

    var body: some View {
        GeometryReader { proxy in
            let cellSize = min(proxy.size.width / CGFloat(SnakeKidsEngine.columns), proxy.size.height / CGFloat(SnakeKidsEngine.rows))
            let boardWidth = cellSize * CGFloat(SnakeKidsEngine.columns)
            let boardHeight = cellSize * CGFloat(SnakeKidsEngine.rows)

            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.snakeKidsBoard)
                    .shadow(color: .black.opacity(0.12), radius: 16, y: 10)

                ForEach(0..<SnakeKidsEngine.rows, id: \.self) { row in
                    ForEach(0..<SnakeKidsEngine.columns, id: \.self) { col in
                        RoundedRectangle(cornerRadius: 5)
                            .fill((row + col).isMultiple(of: 2) ? Color.white.opacity(0.24) : Color.snakeKidsGrass.opacity(0.24))
                            .frame(width: max(cellSize - 2, 1), height: max(cellSize - 2, 1))
                            .position(x: CGFloat(col) * cellSize + cellSize / 2, y: CGFloat(row) * cellSize + cellSize / 2)
                    }
                }

                ForEach(viewModel.currentRoute, id: \.self) { point in
                    Circle()
                        .fill(Color.snakeKidsWarm.opacity(0.36))
                        .frame(width: cellSize * 0.32, height: cellSize * 0.32)
                        .position(pointPosition(point, cellSize: cellSize))
                }

                ForEach(viewModel.currentObstacles) { obstacle in
                    ObstacleView(obstacle: obstacle)
                        .frame(width: cellSize * 0.72, height: cellSize * 0.72)
                        .position(pointPosition(obstacle.point, cellSize: cellSize))
                        .accessibilityLabel("\(obstacle.kind.title)，第 \(obstacle.point.row + 1) 行，第 \(obstacle.point.col + 1) 列")
                }

                if let snack = viewModel.snack {
                    SnackView(snack: snack)
                        .frame(width: cellSize * 0.74, height: cellSize * 0.74)
                        .position(pointPosition(snack.point, cellSize: cellSize))
                        .accessibilityLabel("\(snack.kind.title)，第 \(snack.point.row + 1) 行，第 \(snack.point.col + 1) 列")
                }

                ForEach(Array(viewModel.snake.enumerated()), id: \.element) { index, point in
                    SnakeSegmentView(isHead: index == 0, direction: viewModel.direction)
                        .frame(width: cellSize * 0.82, height: cellSize * 0.82)
                        .position(pointPosition(point, cellSize: cellSize))
                }
                .animation(viewModel.settings.reduceMotion ? nil : .snappy(duration: 0.16), value: viewModel.snake)

                if viewModel.status == .ready || viewModel.status == .paused || viewModel.status == .gameOver {
                    statusOverlay
                        .frame(width: boardWidth, height: boardHeight)
                }
            }
            .frame(width: boardWidth, height: boardHeight)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("游戏棋盘")
        .accessibilityValue("分数 \(viewModel.score)，长度 \(viewModel.length)，点心 \(viewModel.snacksEaten)")
    }

    /// 棋盘遮罩只交代状态，开始/重来统一走下方命令条。
    private var statusOverlay: some View {
        ZStack {
            Color.black.opacity(0.14)

            VStack(spacing: 8) {
                Text(overlayTitle)
                    .font(.title2.weight(.heavy))
                Text(viewModel.message)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(16)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
            .padding(14)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(overlayTitle)
        .accessibilityValue(viewModel.message)
    }

    private var overlayTitle: String {
        switch viewModel.status {
        case .ready: "准备出发"
        case .playing: ""
        case .paused: "暂停中"
        case .gameOver: viewModel.gameMode == .starlightRoute || viewModel.isBoardComplete ? "太棒了" : "再来一局"
        }
    }

    private func pointPosition(_ point: GridPoint, cellSize: CGFloat) -> CGPoint {
        CGPoint(x: CGFloat(point.col) * cellSize + cellSize / 2, y: CGFloat(point.row) * cellSize + cellSize / 2)
    }
}

private struct SnakeSegmentView: View {
    let isHead: Bool
    let direction: SnakeDirection

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: isHead ? 10 : 8)
                .fill(isHead ? Color.snakeKidsAccentDark : Color.snakeKidsAccent)
                .shadow(color: .black.opacity(0.18), radius: isHead ? 6 : 3, y: 3)

            if isHead {
                HStack(spacing: 8) {
                    Circle().fill(.white).frame(width: 7, height: 7)
                    Circle().fill(.white).frame(width: 7, height: 7)
                }
                .rotationEffect(rotation)
            }
        }
    }

    private var rotation: Angle {
        switch direction {
        case .up: .degrees(0)
        case .down: .degrees(180)
        case .left: .degrees(-90)
        case .right: .degrees(90)
        }
    }
}

private struct SnackView: View {
    let snack: Snack

    var body: some View {
        ZStack {
            Circle()
                .fill(fill)
                .shadow(color: fill.opacity(0.35), radius: 8, y: 4)
            Image(systemName: snack.kind.icon)
                .font(.system(size: 22, weight: .heavy))
                .foregroundStyle(.white)
        }
    }

    private var fill: Color {
        switch snack.kind {
        case .apple: Color.red
        case .berry: Color.pink
        case .banana: Color.orange
        case .star: Color.yellow
        }
    }
}

private struct ObstacleView: View {
    let obstacle: SnakeObstacle

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(fill)
                .shadow(color: .black.opacity(0.16), radius: 5, y: 3)
            Image(systemName: obstacle.kind.icon)
                .font(.system(size: 18, weight: .heavy))
                .foregroundStyle(.white)
        }
    }

    private var fill: Color {
        switch obstacle.kind {
        case .pebble: Color.gray
        case .stump: Color.brown
        case .puddle: Color.blue
        }
    }
}

private struct DirectionPad: View {
    @ObservedObject var viewModel: SnakeKidsViewModel

    var body: some View {
        VStack(spacing: 8) {
            DirectionButton(systemImage: "arrow.up", label: "向上", isActive: viewModel.pendingDirection == .up) {
                viewModel.turn(.up)
            }
            HStack(spacing: 8) {
                DirectionButton(systemImage: "arrow.left", label: "向左", isActive: viewModel.pendingDirection == .left) {
                    viewModel.turn(.left)
                }
                DirectionButton(systemImage: "arrow.right", label: "向右", isActive: viewModel.pendingDirection == .right) {
                    viewModel.turn(.right)
                }
            }
            DirectionButton(systemImage: "arrow.down", label: "向下", isActive: viewModel.pendingDirection == .down) {
                viewModel.turn(.down)
            }
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
    }
}

private struct DirectionButton: View {
    let systemImage: String
    let label: String
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.headline.weight(.heavy))
                .frame(width: 58, height: 48)
        }
        .buttonStyle(.borderedProminent)
        .tint(isActive ? .snakeKidsAccent : .secondary.opacity(0.55))
        .accessibilityLabel(label)
        .accessibilityHint("改变彩虹小蛇的方向")
    }
}