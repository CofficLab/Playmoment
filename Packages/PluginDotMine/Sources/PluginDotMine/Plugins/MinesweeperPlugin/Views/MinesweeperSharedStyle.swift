import SwiftUI

enum MinesweeperStyle {
    static let boardSpacing: CGFloat = 4
    #if os(iOS)
    static let minimumTouchTarget: CGFloat = 44
    #else
    static let minimumTouchTarget: CGFloat = 32
    #endif

    static var background: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.62, green: 0.88, blue: 0.98),
                Color(red: 0.98, green: 0.94, blue: 0.67),
                Color(red: 0.78, green: 0.93, blue: 0.68)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static let panel = Color.white.opacity(0.78)
    static let panelStroke = Color.white.opacity(0.92)
    static let hiddenCell = Color(red: 0.39, green: 0.76, blue: 0.54)
    static let hiddenCellShadow = Color(red: 0.18, green: 0.48, blue: 0.31)
    static let revealedCell = Color(red: 1.0, green: 0.95, blue: 0.74)
    static let explodedCell = Color(red: 1.0, green: 0.45, blue: 0.43)
    static let flag = Color(red: 0.95, green: 0.32, blue: 0.28)
    static let ink = Color(red: 0.15, green: 0.20, blue: 0.26)

    static func numberColor(_ value: Int) -> Color {
        switch value {
        case 1: return Color(red: 0.16, green: 0.42, blue: 0.95)
        case 2: return Color(red: 0.13, green: 0.55, blue: 0.27)
        case 3: return Color(red: 0.90, green: 0.26, blue: 0.20)
        case 4: return Color(red: 0.44, green: 0.24, blue: 0.88)
        case 5: return Color(red: 0.92, green: 0.45, blue: 0.10)
        case 6: return Color(red: 0.00, green: 0.55, blue: 0.62)
        case 7: return Color(red: 0.20, green: 0.20, blue: 0.24)
        case 8: return Color(red: 0.48, green: 0.48, blue: 0.54)
        default: return .primary
        }
    }

    static func cellSize(availableWidth: CGFloat, availableHeight: CGFloat, rows: Int, cols: Int) -> CGFloat {
        let horizontal = (availableWidth - boardSpacing * CGFloat(max(cols - 1, 0))) / CGFloat(cols)
        let vertical = (availableHeight - boardSpacing * CGFloat(max(rows - 1, 0))) / CGFloat(rows)
        #if os(iOS)
        return max(minimumTouchTarget, min(48, min(horizontal, vertical)))
        #else
        return max(minimumTouchTarget, min(42, min(horizontal, vertical)))
        #endif
    }

    /// 仅按宽度适配的格子尺寸：纵向不再设内层滚动（页面级滚动负责垂直方向），
    /// 棋盘按内容自身高度撑开。
    static func cellSize(availableWidth: CGFloat, rows: Int, cols: Int) -> CGFloat {
        let horizontal = (availableWidth - boardSpacing * CGFloat(max(cols - 1, 0))) / CGFloat(cols)
        #if os(iOS)
        return max(minimumTouchTarget, min(48, horizontal))
        #else
        return max(minimumTouchTarget, min(42, horizontal))
        #endif
    }

    static func cellStateAnimation(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .easeOut(duration: 0.16)
    }

    static func boardShadowRadius(reduceMotion: Bool) -> CGFloat {
        reduceMotion ? 2 : 10
    }

    static func boardShadowYOffset(reduceMotion: Bool) -> CGFloat {
        reduceMotion ? 1 : 6
    }

    static func cellShadowYOffset(reduceMotion: Bool) -> CGFloat {
        reduceMotion ? 1 : 3
    }
}

extension GameState {
    var childMessage: String {
        switch self {
        case .notStarted: return "点开第一块草地，开始寻宝"
        case .playing: return "观察数字，给惊喜点插上小旗"
        case .won: return "太棒了，宝藏全部找到"
        case .lost: return "没关系，再来一次会更熟练"
        }
    }

    var shortChildMessage: String {
        switch self {
        case .notStarted: return "点草地"
        case .playing: return "看数字"
        case .won: return "找到宝藏"
        case .lost: return "再观察"
        }
    }

    var mascotSymbol: String {
        switch self {
        case .notStarted: return "sparkles"
        case .playing: return "face.smiling"
        case .won: return "party.popper.fill"
        case .lost: return "heart.fill"
        }
    }
}
