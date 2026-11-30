import SwiftUI

/// 呼噜星球主界面：地图是绝对主角，对局命令收在下方命令栏，
/// 剧情、存档、建造、任务与声音设置全部收进设置面板（macOS 工具栏 / iOS 齿轮）。
struct HuluPlanetView: View {
    @ObservedObject var viewModel: HuluPlanetViewModel
    @State private var mapZoom: CGFloat = 1
    @State private var mapOffset: CGSize = .zero
    @State private var dragStartOffset: CGSize = .zero
    @State private var mapViewportSize: CGSize = .zero
    @State private var lastPinchMagnification: CGFloat = 1
    @State private var isShowingResetConfirmation = false
    #if os(iOS)
    @State private var showingSettings = false
    #endif

    private var columns: [GridItem] {
        #if os(iOS)
        Array(repeating: GridItem(.flexible(), spacing: 4), count: HuluPlanetEngine.mapSize)
        #else
        Array(repeating: GridItem(.flexible(), spacing: 8), count: HuluPlanetEngine.mapSize)
        #endif
    }
    // 缩放范围由工具栏按钮与捏合手势共用：1.0 时整图完整可见，
    // 2.5 便于儿童在触屏上精确点按单个地块。
    private let minMapZoom: CGFloat = 1.0
    private let maxMapZoom: CGFloat = 2.5

    private var mapGridSpacing: CGFloat {
        #if os(iOS)
        4
        #else
        8
        #endif
    }

    private var mapGridPadding: CGFloat {
        #if os(iOS)
        8
        #else
        16
        #endif
    }

    var body: some View {
        #if os(iOS)
        // 宿主内容壳已代管纵向滚动，这里只负责紧凑排版。
        compactBody
        #else
        // macOS 无页面头部：地图占满剩余高度，命令栏与提示贴底。
        GeometryReader { proxy in
            desktopBody(width: proxy.size.width)
                .frame(minHeight: proxy.size.height, alignment: .top)
        }
        #endif
    }

    // MARK: - Layouts

    #if os(iOS)
    private var compactBody: some View {
        VStack(alignment: .leading, spacing: 12) {
            compactHeader
            compactMapToolbar
            mapBoard

            messageLine

            commandBar
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
    }
    #else
    private func desktopBody(width: CGFloat) -> some View {
        let isWide = width >= 980
        let horizontalPadding: CGFloat = isWide ? 28 : 16
        let verticalPadding: CGFloat = isWide ? 24 : 14
        let contentWidth = max(0, width - horizontalPadding * 2)

        return VStack(alignment: .leading, spacing: isWide ? 14 : 12) {
            mapToolbar

            mapBoard
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            messageLine

            commandBar
                .frame(maxWidth: 640)
                .frame(maxWidth: .infinity)
        }
        .frame(width: contentWidth)
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
    }
    #endif

    private var messageLine: some View {
        Text(viewModel.message)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Color.huluPlanetAccentDark)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
            .accessibilityIdentifier("hulu.message")
    }

    #if os(iOS)
    private var compactHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("呼噜星球")
                        .font(.title2.weight(.heavy))
                        .accessibilityIdentifier("hulu.home.title")

                    Text("\(viewModel.currentSaveSlotTitle) · 建造道路、房子、商店和花园，让一颗空星球变成热闹城市。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 8)

                settingsButton
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 72, maximum: 100), spacing: 8)], spacing: 8) {
                ResourceBadge(title: "星星币", value: viewModel.wallet.coins, color: .huluPlanetWarm, expands: true)
                ResourceBadge(title: "能量", value: viewModel.wallet.energy, color: .huluPlanetCrystal, expands: true)
                ResourceBadge(title: "爱心", value: viewModel.wallet.hearts, color: .pink, expands: true)
                ResourceBadge(title: "材料", value: viewModel.wallet.materials, color: .huluPlanetAccent, expands: true)
            }
        }
    }

    private var settingsButton: some View {
        Button {
            showingSettings = true
        } label: {
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: 17, weight: .bold))
                .frame(width: 40, height: 40)
                .background(Color.white.opacity(0.82), in: Circle())
                .overlay { Circle().stroke(Color.black.opacity(0.08)) }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("设置")
        .accessibilityHint("打开存档、建造、任务和声音设置")
        .popover(isPresented: $showingSettings, arrowEdge: .bottom) {
            HuluPlanetSettingsPanel(viewModel: viewModel)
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
    #endif

    // MARK: - Map Toolbar

    #if os(iOS)
    private var compactMapToolbar: some View {
        HStack(spacing: 4) {
            Spacer(minLength: 0)
            zoomControls(buttonSize: 40)
        }
    }
    #else
    /// 地图工具栏：资源徽章 + 缩放控件，一行高度，不再单独占页面头部。
    private var mapToolbar: some View {
        HStack(spacing: 8) {
            ResourcePill(title: "星星币", value: viewModel.wallet.coins, color: .huluPlanetWarm)
            ResourcePill(title: "能量", value: viewModel.wallet.energy, color: .huluPlanetCrystal)
            ResourcePill(title: "爱心", value: viewModel.wallet.hearts, color: .pink)
            ResourcePill(title: "材料", value: viewModel.wallet.materials, color: .huluPlanetAccent)

            Spacer(minLength: 16)

            zoomControls(buttonSize: 32)
        }
    }
    #endif

    private func zoomControls(buttonSize: CGFloat) -> some View {
        HStack(spacing: 8) {
            Button {
                adjustZoom(by: -0.15)
            } label: {
                Image(systemName: "minus.magnifyingglass")
                    .frame(width: buttonSize, height: buttonSize)
            }
            .disabled(mapZoom <= minMapZoom)
            .help("缩小地图")
            .accessibilityLabel("缩小地图")

            Text("\(Int((mapZoom * 100).rounded()))%")
                .font(.subheadline.monospacedDigit().weight(.semibold))
                .frame(width: 52)
                .accessibilityLabel("地图缩放")
                .accessibilityValue("\(Int((mapZoom * 100).rounded()))%")

            Button {
                adjustZoom(by: 0.15)
            } label: {
                Image(systemName: "plus.magnifyingglass")
                    .frame(width: buttonSize, height: buttonSize)
            }
            .disabled(mapZoom >= maxMapZoom)
            .help("放大地图")
            .accessibilityLabel("放大地图")

            Button {
                resetMapView()
            } label: {
                Image(systemName: "scope")
                    .frame(width: buttonSize, height: buttonSize)
            }
            .help("重置地图视角")
            .accessibilityLabel("重置地图视角")
        }
    }

    // MARK: - Map

    private var mapBoard: some View {
        #if os(iOS)
        portableMapBoard
        #else
        desktopMapBoard
        #endif
    }

    private var mapTileGrid: some View {
        LazyVGrid(columns: columns, spacing: mapGridSpacing) {
            ForEach(viewModel.sortedTiles) { tile in
                PlanetTileView(
                    tile: tile,
                    isSelected: viewModel.selectedCoordinate == tile.coordinate,
                    isTutorialTarget: viewModel.tutorialTargetCoordinate == tile.coordinate,
                    isConnected: viewModel.summary.connectedBuildings > 0 && tile.building != nil,
                    placementState: viewModel.placementState(for: tile)
                )
                .onTapGesture {
                    viewModel.tapTile(tile)
                }
            }
        }
    }

    #if os(iOS)
    /// iOS 地图画布：地图按缩放后的实际尺寸展开，放进横向-only 的 ScrollView——
    /// 横向平移是原生滚动手势，纵向拖动穿透给宿主页面滚动，不再互相抢手势；
    /// 画布随缩放长高，页面纵向滚动可触达整张地图，地块点按命中不受影响。
    private var portableMapBoard: some View {
        GeometryReader { proxy in
            let baseSize = min(proxy.size.width, proxy.size.height) * 0.96

            ScrollView(.horizontal) {
                mapTileGrid
                    .padding(mapGridPadding)
                    .frame(width: baseSize * mapZoom, height: baseSize * mapZoom)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .animation(viewModel.reduceMotionEnabled ? nil : .snappy(duration: 0.18), value: mapZoom)
            }
            .scrollIndicators(.hidden)
            .background(Color.white.opacity(0.58))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.black.opacity(0.06), lineWidth: 1)
            )
            .simultaneousGesture(pinchZoomGesture)
        }
        .aspectRatio(1 / mapZoom, contentMode: .fit)
        .frame(maxWidth: 520)
        .frame(maxWidth: .infinity)
        .accessibilityIdentifier("hulu.mapBoard")
    }

    /// 双指捏合缩放：用相邻事件的增量驱动同一份 mapZoom 状态，
    /// 与工具栏按钮共用 minMapZoom/maxMapZoom 夹紧，互不冲突。
    private var pinchZoomGesture: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                let previous = lastPinchMagnification
                guard previous > 0.001, value.magnification > 0.001 else { return }
                let delta = value.magnification / previous
                lastPinchMagnification = value.magnification
                mapZoom = min(max(mapZoom * delta, minMapZoom), maxMapZoom)
            }
            .onEnded { _ in
                lastPinchMagnification = 1
            }
    }
    #endif

    #if os(macOS)
    private var desktopMapBoard: some View {
        GeometryReader { proxy in
            ZStack {
                Color.white.opacity(0.58)

                mapTileGrid
                    .padding(mapGridPadding)
                    .frame(width: min(proxy.size.width, proxy.size.height) * 0.96)
                    .scaleEffect(mapZoom)
                    .offset(mapOffset)
                    .animation(viewModel.reduceMotionEnabled ? nil : .snappy(duration: 0.18), value: mapZoom)
                    .animation(viewModel.reduceMotionEnabled ? nil : .snappy(duration: 0.18), value: mapOffset)
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.black.opacity(0.06), lineWidth: 1)
            )
            .gesture(
                DragGesture(minimumDistance: 8)
                    .onChanged { value in
                        mapOffset = clampedOffset(
                            CGSize(
                                width: dragStartOffset.width + value.translation.width,
                                height: dragStartOffset.height + value.translation.height
                            ),
                            in: proxy.size
                        )
                    }
                    .onEnded { _ in
                        mapOffset = clampedOffset(mapOffset, in: proxy.size)
                        dragStartOffset = mapOffset
                    }
            )
            .onAppear {
                updateMapViewport(proxy.size)
            }
            .onChange(of: proxy.size) { _, newSize in
                updateMapViewport(newSize)
            }
        }
        .frame(minHeight: 360)
        .accessibilityIdentifier("hulu.mapBoard")
    }
    #endif

    // MARK: - Command Bar

    /// 每回合动作（补给/撤销/回收/重新开始）居中放在地图下方；
    /// 设置项全部收进设置面板。
    private var commandBar: some View {
        Group {
            #if os(iOS)
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 150), spacing: 8)],
                spacing: 8
            ) {
                commandButtons
            }
            #else
            HStack(spacing: 8) {
                commandButtons
            }
            #endif
        }
        .controlSize(.large)
    }

    @ViewBuilder
    private var commandButtons: some View {
        supplyButton
        undoButton
        if let pendingEraseBuilding = viewModel.pendingEraseBuilding {
            eraseConfirmationButton(pendingEraseBuilding)
            eraseCancelButton
        }
        restartButton
    }

    private var supplyButton: some View {
        Button {
            viewModel.collectDailyGift()
        } label: {
            Label("飞船补给", systemImage: "shippingbox.fill")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .tint(.huluPlanetWarm)
        .accessibilityIdentifier("hulu.action.supply")
        .accessibilityHint("领取帮助继续建造的基础资源")
    }

    private var undoButton: some View {
        Button {
            viewModel.undoLastAction()
        } label: {
            Label("撤销上一步", systemImage: "arrow.uturn.backward")
                .frame(maxWidth: .infinity)
        }
        .disabled(!viewModel.canUndo)
        .accessibilityIdentifier("hulu.action.undo")
        .accessibilityHint("撤销最近一次建造、回收、升级或奖励领取")
    }

    private func eraseConfirmationButton(_ building: BuildingKind) -> some View {
        Button(role: .destructive) {
            viewModel.confirmEraseBuilding()
        } label: {
            Label("确认回收 \(building.title)", systemImage: "trash.fill")
                .frame(maxWidth: .infinity)
        }
        .accessibilityIdentifier("hulu.action.eraseConfirm")
        .accessibilityHint("回收会移除建筑并返还一部分星星币")
    }

    private var eraseCancelButton: some View {
        Button {
            viewModel.cancelEraseBuilding()
        } label: {
            Label("取消回收", systemImage: "xmark.circle")
                .frame(maxWidth: .infinity)
        }
        .accessibilityIdentifier("hulu.action.eraseCancel")
    }

    private var restartButton: some View {
        Button {
            isShowingResetConfirmation = true
        } label: {
            Label("重新开始", systemImage: "arrow.clockwise")
                .frame(maxWidth: .infinity)
        }
        .accessibilityIdentifier("hulu.action.restart")
        .accessibilityHint("清空当前存档槽的城市进度")
        .confirmationDialog("重新开始会清空当前星球进度", isPresented: $isShowingResetConfirmation) {
            Button("确认重新开始", role: .destructive) {
                viewModel.startNewCity()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("这个操作会保留应用本身，但当前城市、资源和任务进度会回到初始状态。")
        }
    }

    // MARK: - Map Viewport

    private func adjustZoom(by delta: CGFloat) {
        mapZoom = min(max(mapZoom + delta, minMapZoom), maxMapZoom)
        guard mapViewportSize.width > 0, mapViewportSize.height > 0 else {
            mapOffset = .zero
            dragStartOffset = .zero
            return
        }
        mapOffset = clampedOffset(mapOffset, in: mapViewportSize)
        dragStartOffset = mapOffset
    }

    private func updateMapViewport(_ size: CGSize) {
        mapViewportSize = size
        mapOffset = clampedOffset(mapOffset, in: size)
        dragStartOffset = mapOffset
    }

    private func resetMapView() {
        mapZoom = 1
        mapOffset = .zero
        dragStartOffset = .zero
    }

    private func clampedOffset(_ offset: CGSize, in size: CGSize) -> CGSize {
        let widthLimit = max(0, size.width * (mapZoom - 1) * 0.5 + 96)
        let heightLimit = max(0, size.height * (mapZoom - 1) * 0.5 + 96)
        return CGSize(
            width: min(max(offset.width, -widthLimit), widthLimit),
            height: min(max(offset.height, -heightLimit), heightLimit)
        )
    }
}

private struct PlanetTileView: View {
    let tile: PlanetTile
    let isSelected: Bool
    let isTutorialTarget: Bool
    let isConnected: Bool
    let placementState: TilePlacementState

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7)
                .fill(background)
                .overlay(
                    RoundedRectangle(cornerRadius: 7)
                        .stroke(borderColor, lineWidth: borderWidth)
                )

            if let building = tile.building {
                Image(systemName: building.symbol)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(tile.isUnlocked ? Color.huluPlanetAccentDark : Color.secondary)
            } else if !tile.isUnlocked {
                Image(systemName: "sparkles")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.secondary)
            }

            if let stateSymbol {
                Image(systemName: stateSymbol)
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(borderColor)
                    .padding(4)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .opacity(tile.isUnlocked ? 1 : 0.48)
        .accessibilityLabel(accessibilityTitle)
        .accessibilityHint("点按选择这个地图地块")
        .accessibilityAddTraits(.isButton)
    }

    private var borderColor: Color {
        if isSelected { return Color.huluPlanetWarm }
        if isTutorialTarget { return Color.huluPlanetAccent }
        switch placementState {
        case .neutral: return Color.black.opacity(0.08)
        case .valid: return Color.green.opacity(0.65)
        case .invalid: return Color.red.opacity(0.42)
        case .source: return Color.huluPlanetWarm
        }
    }

    private var borderWidth: CGFloat {
        if isSelected { return 3 }
        if isTutorialTarget { return 3 }
        switch placementState {
        case .neutral: return 1
        case .valid, .invalid, .source: return 2
        }
    }

    private var stateSymbol: String? {
        if isSelected { return "checkmark.circle.fill" }
        if isTutorialTarget { return "scope" }
        switch placementState {
        case .neutral: return nil
        case .valid: return "checkmark.circle"
        case .invalid: return "xmark.circle"
        case .source: return "arrow.up.and.down.and.arrow.left.and.right"
        }
    }

    private var background: Color {
        guard tile.isUnlocked else { return Color.huluPlanetDust }
        switch tile.terrain {
        case .meadow: return Color.huluPlanetBoard
        case .crystal: return Color.huluPlanetCrystal.opacity(0.65)
        case .lake: return Color.blue.opacity(0.35)
        case .forest: return Color.green.opacity(0.42)
        case .sand: return Color.yellow.opacity(0.36)
        case .dust: return Color.huluPlanetDust
        case .mountain: return Color.gray.opacity(0.38)
        case .ruins: return Color.purple.opacity(0.28)
        }
    }

    private var accessibilityTitle: String {
        if let building = tile.building {
            return "\(tile.terrain.title)，\(building.title)，\(placementState.accessibilityTitle)"
        }
        return "\(tile.terrain.title)，\(placementState.accessibilityTitle)"
    }
}

#if os(iOS)
private struct ResourceBadge: View {
    let title: String
    let value: Int
    let color: Color
    var expands = false

    var body: some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(.title2.weight(.heavy))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(minWidth: 72, maxWidth: expands ? .infinity : nil, minHeight: 58)
        .background(color.opacity(0.22), in: RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title) \(value)")
    }
}
#else
/// macOS 工具栏里的紧凑资源徽章：一行高度，数字加粗、名称弱化。
private struct ResourcePill: View {
    let title: String
    let value: Int
    let color: Color

    var body: some View {
        HStack(spacing: 4) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text("\(value)")
                .font(.subheadline.monospacedDigit().weight(.heavy))
        }
        .padding(.horizontal, 9)
        .frame(height: 28)
        .background(color.opacity(0.22), in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title) \(value)")
    }
}
#endif