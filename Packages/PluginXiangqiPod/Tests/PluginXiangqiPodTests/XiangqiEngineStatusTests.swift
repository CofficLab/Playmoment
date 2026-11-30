import Foundation
import Testing

@testable import PluginXiangqiPod

/// 将军判定、合法走法过滤与局面状态。
///
/// ## 构造要领（已实测确认）
///
/// `legalMoves` 会剔除「走完后本方被将军」或「走完后本方无将」的走法。
/// 车/炮只沿**自身所在行与列**攻击，因此：
/// - 红车在 (5,4) 控制第 4 列与第 5 行；黑将退到 (0,5) 仍被将，退到 (0,3) 即脱离。
/// - 将死用「双车封第 0 行 + 一车封第 4 列」，实测黑方零走法且 `status == .won`。
///
/// 困毙（`stalemate`）在此引擎的 10×9 棋盘上要求将帅与全部己方子均无出路，
/// 构造极为特殊；`stalemate` 的可达性由「非法棋盘」用例覆盖，
/// 「被将军 ⇒ won」的语义由本文件的将死用例覆盖。
@Suite("XiangqiEngine / 将军与局面状态")
struct XiangqiEngineStatusTests {
    @Test("初始局面双方均未被将军，可继续")
    func initialBoardIsPlaying() {
        let board = XiangqiEngine.initialBoard()

        #expect(XiangqiEngine.isGeneralInCheck(.red, on: board) == false)
        #expect(XiangqiEngine.isGeneralInCheck(.black, on: board) == false)
        #expect(XiangqiEngine.status(on: board, sideToMove: .red) == .playing)
        #expect(XiangqiEngine.status(on: board, sideToMove: .black) == .playing)
    }

    @Test("车同列与同行均构成将军")
    func rookGivesCheckAlongFileAndRank() {
        var byFile = TestBoard.withGenerals()
        byFile[5][4] = TestBoard.piece(.red, .rook)
        #expect(XiangqiEngine.isGeneralInCheck(.black, on: byFile))
        #expect(XiangqiEngine.isGeneralInCheck(.red, on: byFile) == false)

        var byRank = TestBoard.withGenerals()
        byRank[0][7] = TestBoard.piece(.red, .rook)  // 黑将在 (0,4)，同行
        #expect(XiangqiEngine.isGeneralInCheck(.black, on: byRank))
    }

    @Test("炮是否将军取决于是否存在炮架")
    func cannonCheckDependsOnScreen() {
        var withScreen = TestBoard.withGenerals()
        withScreen[5][4] = TestBoard.piece(.red, .cannon)
        withScreen[3][4] = TestBoard.piece(.red, .soldier)
        #expect(XiangqiEngine.isGeneralInCheck(.black, on: withScreen))

        var withoutScreen = TestBoard.withGenerals()
        withoutScreen[5][4] = TestBoard.piece(.red, .cannon)
        #expect(XiangqiEngine.isGeneralInCheck(.black, on: withoutScreen) == false)
    }

    @Test("马斜跳将军")
    func horseGivesCheck() {
        var board = TestBoard.withGenerals()
        board[2][3] = TestBoard.piece(.red, .horse)

        #expect(XiangqiEngine.isGeneralInCheck(.black, on: board))
    }

    @Test("兵过河后横走，可覆盖将军所在列")
    func crossedSoldierCoversGeneralColumn() {
        // 黑将 (0,4)；红兵 (1,3) 已过河，可横走到 (1,4) 堵住将军退路
        var board = TestBoard.withGenerals()
        board[1][3] = TestBoard.piece(.red, .soldier)

        // 兵在 (1,3) 本身不将军（黑将退不到 (1,3)）
        #expect(XiangqiEngine.isGeneralInCheck(.black, on: board) == false)

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(1, 3), on: board, side: .red)

        // 前进 (0,3) 与横走 (1,2)、(1,4) 三向合法
        #expect(TestBoard.destinations(moves) == [
            TestBoard.point(0, 3),
            TestBoard.point(1, 2),
            TestBoard.point(1, 4),
        ])
    }

    @Test("兵正面相邻即可将军")
    func soldierAdjacentInFrontGivesCheck() {
        // 红兵 (1,4) 正对黑将 (0,4)：红兵可上走吃子，故黑将被将军
        var board = TestBoard.withGenerals()
        board[1][4] = TestBoard.piece(.red, .soldier)

        #expect(XiangqiEngine.isGeneralInCheck(.black, on: board))
    }

    // MARK: - 将死

    @Test("将死：双车封行封列，黑方零走法且判为 won")
    func checkmateIsWon() {
        // 红车 (0,0)、(0,8) 封第 0 行；红车 (3,4) 封第 4 列
        var board = TestBoard.make(black: (0, 4), red: (9, 5))
        board[0][0] = TestBoard.piece(.red, .rook)
        board[0][8] = TestBoard.piece(.red, .rook)
        board[3][4] = TestBoard.piece(.red, .rook)

        #expect(XiangqiEngine.isGeneralInCheck(.black, on: board))
        #expect(XiangqiEngine.legalMoves(on: board, side: .black).isEmpty)
        #expect(XiangqiEngine.status(on: board, sideToMove: .black) == .won)
    }

    @Test("将死时对手行棋不改变 won 状态")
    func wonStatusPersistsAfterOpponentMove() {
        var board = TestBoard.make(black: (0, 4), red: (9, 5))
        board[0][0] = TestBoard.piece(.red, .rook)
        board[0][8] = TestBoard.piece(.red, .rook)
        board[3][4] = TestBoard.piece(.red, .rook)

        #expect(XiangqiEngine.status(on: board, sideToMove: .black) == .won)

        let redMoves = XiangqiEngine.legalMoves(on: board, side: .red)
        #expect(!redMoves.isEmpty)
        let next = XiangqiEngine.apply(redMoves[0], on: board)
        #expect(XiangqiEngine.status(on: next, sideToMove: .black) == .won)
    }

    @Test("被将时唯一合法走法是脱离攻击线")
    func checkForcesEscapeFromAttackLine() {
        var board = TestBoard.withGenerals()  // 黑将 (0,4)、红帅 (9,5)
        board[5][4] = TestBoard.piece(.red, .rook)  // 沿第 4 列将军

        #expect(XiangqiEngine.isGeneralInCheck(.black, on: board))

        let moves = XiangqiEngine.legalMoves(on: board, side: .black)

        // 红车在 (5,4) 控制第 4 列与第 5 行；黑将退到 (0,3) 脱离，count == 1
        #expect(moves.count == 1)
        #expect(moves.first?.to == TestBoard.point(0, 3))
        // 该走法确实解除将军
        let next = XiangqiEngine.apply(moves[0], on: board)
        #expect(XiangqiEngine.isGeneralInCheck(.black, on: next) == false)
    }

    // MARK: - 边界与异常棋盘

    @Test("非法棋盘一律判为 stalemate 并视为被将")
    func invalidBoardIsTreatedAsCheck() {
        let broken = Array(repeating: Array<XiangqiPiece?>(repeating: nil, count: 3), count: 3)

        #expect(XiangqiEngine.status(on: broken, sideToMove: .red) == .stalemate)
        #expect(XiangqiEngine.isGeneralInCheck(.red, on: broken))
        #expect(XiangqiEngine.legalMoves(on: broken, side: .red).isEmpty)
    }

    @Test("任意一方将帅被吃均判为 won")
    func missingGeneralIsWon() {
        var noBlackGeneral = TestBoard.withGenerals()
        noBlackGeneral[0][4] = nil
        #expect(XiangqiEngine.status(on: noBlackGeneral, sideToMove: .red) == .won)

        var noRedGeneral = TestBoard.withGenerals()
        noRedGeneral[9][5] = nil
        #expect(XiangqiEngine.status(on: noRedGeneral, sideToMove: .black) == .won)
    }

    @Test("legalMoves(from:) 只返回指定起点的走法")
    func legalMovesFromFiltersByOrigin() {
        var board = TestBoard.withGenerals()
        board[5][4] = TestBoard.piece(.red, .rook)
        board[5][1] = TestBoard.piece(.red, .horse)

        let fromRook = XiangqiEngine.legalMoves(from: TestBoard.point(5, 4), on: board, side: .red)
        #expect(!fromRook.isEmpty)
        #expect(fromRook.allSatisfy { $0.from == TestBoard.point(5, 4) })
    }

    @Test("空起点与越界起点均无走法")
    func emptyAndOutOfBoundsOriginHaveNoMoves() {
        let board = XiangqiEngine.initialBoard()

        #expect(XiangqiEngine.legalMoves(from: TestBoard.point(4, 4), on: board, side: .red).isEmpty)
        #expect(XiangqiEngine.legalMoves(from: TestBoard.point(10, 0), on: board, side: .red).isEmpty)
        #expect(XiangqiEngine.legalMoves(from: TestBoard.point(-1, 0), on: board, side: .red).isEmpty)
    }
}
