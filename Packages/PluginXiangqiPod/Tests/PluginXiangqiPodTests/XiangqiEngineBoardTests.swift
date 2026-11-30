import Foundation
import Testing

@testable import PluginXiangqiPod

/// 棋盘结构与初始摆位
@Suite("XiangqiEngine / 棋盘与初始摆位")
struct XiangqiEngineBoardTests {
    @Test("初始棋盘为 10 行 9 列且双方各 16 子")
    func initialBoardLayout() {
        let board = XiangqiEngine.initialBoard()

        #expect(XiangqiEngine.isValidBoard(board))
        #expect(board.count == 10)
        #expect(board.allSatisfy { $0.count == 9 })

        let pieces = board.flatMap { $0 }.compactMap { $0 }
        #expect(pieces.count == 32)
        #expect(pieces.filter { $0.side == .red }.count == 16)
        #expect(pieces.filter { $0.side == .black }.count == 16)
    }

    @Test("初始摆位：车马象士将士象马车 + 双炮 + 五兵")
    func initialBoardBackRankAndArtillery() {
        let board = XiangqiEngine.initialBoard()

        // 黑方底线 row 0、红方底线 row 9 均为「车马象士将士象马车」
        let expectedBackRank: [XiangqiPieceKind] = [.rook, .horse, .elephant, .advisor, .general, .advisor, .elephant, .horse, .rook]
        #expect(board[0].map(\.?.kind) == expectedBackRank.map(Optional.some))
        #expect(board[9].map(\.?.kind) == expectedBackRank.map(Optional.some))
        #expect(board[0][0]?.side == .black)
        #expect(board[9][0]?.side == .red)

        // 双炮：黑 row 2 / 红 row 7 的 1、7 路
        #expect(board[2][1] == XiangqiPiece(side: .black, kind: .cannon))
        #expect(board[2][7] == XiangqiPiece(side: .black, kind: .cannon))
        #expect(board[7][1] == XiangqiPiece(side: .red, kind: .cannon))
        #expect(board[7][7] == XiangqiPiece(side: .red, kind: .cannon))

        // 五兵：黑 row 3 / 红 row 6 的 0/2/4/6/8 路
        for col in stride(from: 0, through: 8, by: 2) {
            #expect(board[3][col] == XiangqiPiece(side: .black, kind: .soldier))
            #expect(board[6][col] == XiangqiPiece(side: .red, kind: .soldier))
        }
    }

    @Test("非法棋盘尺寸被判为无效")
    func invalidBoardSizes() {
        // 唯一的合法形状就是 10 行 9 列
        #expect(!XiangqiEngine.isValidBoard([]))
        #expect(!XiangqiEngine.isValidBoard(Array(repeating: Array<XiangqiPiece?>(repeating: nil, count: 9), count: 9)))
        #expect(!XiangqiEngine.isValidBoard(Array(repeating: Array<XiangqiPiece?>(repeating: nil, count: 8), count: 10)))
        #expect(!XiangqiEngine.isValidBoard([[]]))
    }

    @Test("apply 落子后起点清空、终点写入，不改动其他格")
    func applyMoveUpdatesOnlyEndpoints() {
        var board = XiangqiEngine.initialBoard()
        let snapshot = board[0][0]
        let rook = XiangqiPiece(side: .black, kind: .rook)
        let move = XiangqiMove(
            from: XiangqiPoint(row: 0, col: 0),
            to: XiangqiPoint(row: 4, col: 0),
            piece: rook,
            captured: nil
        )

        let next = XiangqiEngine.apply(move, on: board)

        #expect(next[0][0] == nil)
        #expect(next[4][0] == rook)
        #expect(next[0][8] == board[0][8])
        #expect(next[9][0] == board[9][0])
        #expect(board[0][0] == snapshot, "apply 不应修改传入的棋盘")
    }

    @Test("apply 对越界坐标原样返回棋盘")
    func applyRejectsOutOfBounds() {
        let board = XiangqiEngine.initialBoard()
        let rook = XiangqiPiece(side: .black, kind: .rook)

        let outOfRange = XiangqiMove(from: XiangqiPoint(row: 0, col: 0), to: XiangqiPoint(row: 12, col: 0), piece: rook, captured: nil)
        #expect(XiangqiEngine.apply(outOfRange, on: board) == board)

        let negative = XiangqiMove(from: XiangqiPoint(row: -1, col: 0), to: XiangqiPoint(row: 4, col: 0), piece: rook, captured: nil)
        #expect(XiangqiEngine.apply(negative, on: board) == board)
    }
}
