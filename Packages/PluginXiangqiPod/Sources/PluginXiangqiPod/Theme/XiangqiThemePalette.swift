import LumiUI
import SwiftUI

/// 棋盘画风：只描述棋盘本身的木质/棋子配色，不参与应用外观切换。
///
/// 应用外壳（面板、文字、强调色）统一取自共享主题 `LumiUITheme`；
/// `id` 仅用于本地进度校验（历史解锁记录），不再作为可选主题暴露。
struct XiangqiBoardPalette: Identifiable, Equatable {
    let id: String
    let boardLineHex: String
    let boardLineOpacity: Double
    let boardRiverTextHex: String
    let boardRiverTextOpacity: Double
    let boardTopHex: String
    let boardBottomHex: String
    let legalTargetHex: String
    let legalTargetOpacity: Double
    let redPieceTextHex: String
    let blackPieceTextHex: String
    let pieceFillHex: String
    let pieceStrokeHex: String
    let pieceStrokeOpacity: Double
    let selectedPieceStrokeHex: String
    let redSideHex: String
    let blackSideHex: String
}

enum XiangqiThemePalettes {
    static let playroom = XiangqiBoardPalette(
        id: "xiangqi.playroom",
        boardLineHex: "8A5A2B",
        boardLineOpacity: 0.72,
        boardRiverTextHex: "1B9AAA",
        boardRiverTextOpacity: 0.62,
        boardTopHex: "FFE2A8",
        boardBottomHex: "F6B15C",
        legalTargetHex: "7AC943",
        legalTargetOpacity: 0.42,
        redPieceTextHex: "E33D4E",
        blackPieceTextHex: "31456A",
        pieceFillHex: "FFF8DC",
        pieceStrokeHex: "F29E4C",
        pieceStrokeOpacity: 0.72,
        selectedPieceStrokeHex: "256EFF",
        redSideHex: "E33D4E",
        blackSideHex: "31456A"
    )

    static let classic = XiangqiBoardPalette(
        id: "xiangqi.classic",
        boardLineHex: "000000",
        boardLineOpacity: 0.62,
        boardRiverTextHex: "000000",
        boardRiverTextOpacity: 0.35,
        boardTopHex: "E8B879",
        boardBottomHex: "C78245",
        legalTargetHex: "176B5A",
        legalTargetOpacity: 0.30,
        redPieceTextHex: "B51F1A",
        blackPieceTextHex: "1D1712",
        pieceFillHex: "F4DDAE",
        pieceStrokeHex: "000000",
        pieceStrokeOpacity: 0.45,
        selectedPieceStrokeHex: "F3C945",
        redSideHex: "C62E25",
        blackSideHex: "151515"
    )

    static let night = XiangqiBoardPalette(
        id: "xiangqi.night",
        boardLineHex: "17110C",
        boardLineOpacity: 0.78,
        boardRiverTextHex: "2C1A13",
        boardRiverTextOpacity: 0.55,
        boardTopHex: "B68045",
        boardBottomHex: "744827",
        legalTargetHex: "50B89C",
        legalTargetOpacity: 0.34,
        redPieceTextHex: "D84036",
        blackPieceTextHex: "1B1714",
        pieceFillHex: "DDBF82",
        pieceStrokeHex: "000000",
        pieceStrokeOpacity: 0.56,
        selectedPieceStrokeHex: "E8D66E",
        redSideHex: "DD4A40",
        blackSideHex: "0F0F0F"
    )

    static let all = [playroom, classic, night]
}

/// 渲染用主题：外壳语义色来自共享主题，棋盘画风固定为默认木板。
struct XiangqiConfiguredTheme {
    let appTheme: any LumiUITheme

    private var board: XiangqiBoardPalette { XiangqiThemePalettes.playroom }

    var accent: Color { appTheme.primary }
    var accentSecondary: Color { appTheme.warning }
    var panelBackground: Color { appTheme.surface.opacity(0.76) }
    var panelBorder: Color { appTheme.divider }
    var panelShadow: Color { Color.black.opacity(0.16) }
    var primaryText: Color { appTheme.textPrimary }
    var secondaryText: Color { appTheme.textSecondary }
    var tertiaryText: Color { appTheme.textTertiary }
    var boardLine: Color { Color(hex: board.boardLineHex).opacity(board.boardLineOpacity) }
    var boardRiverText: Color { Color(hex: board.boardRiverTextHex).opacity(board.boardRiverTextOpacity) }
    var boardTop: Color { Color(hex: board.boardTopHex) }
    var boardBottom: Color { Color(hex: board.boardBottomHex) }
    var legalTarget: Color { Color(hex: board.legalTargetHex).opacity(board.legalTargetOpacity) }
    var redPieceText: Color { Color(hex: board.redPieceTextHex) }
    var blackPieceText: Color { Color(hex: board.blackPieceTextHex) }
    var pieceFill: Color { Color(hex: board.pieceFillHex) }
    var pieceStroke: Color { Color(hex: board.pieceStrokeHex).opacity(board.pieceStrokeOpacity) }
    var selectedPieceStroke: Color { Color(hex: board.selectedPieceStrokeHex) }
    var redSide: Color { Color(hex: board.redSideHex) }
    var blackSide: Color { Color(hex: board.blackSideHex) }
}

extension XiangqiConfiguredTheme {
    var boardGradient: LinearGradient {
        LinearGradient(colors: [boardTop, boardBottom], startPoint: .top, endPoint: .bottom)
    }
}