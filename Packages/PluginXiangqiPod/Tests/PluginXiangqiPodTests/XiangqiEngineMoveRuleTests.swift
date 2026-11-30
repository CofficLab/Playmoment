import Foundation
import Testing

@testable import PluginXiangqiPod

/// 各兵种的走法规则。
///
/// 断言使用 `TestBoard.destinations` 返回的完整集合——
/// 走法集合「多一个」和「少一个」都属于规则被破坏，必须整体比较，
/// 只断言「包含某点」会让新增的非法走法蒙混过关。
@Suite("XiangqiEngine / 兵种走法")
struct XiangqiEngineMoveRuleTests {
    // MARK: - 车（rook）

    @Test("车横竖直走，遇敌子停在前方")
    func rookSlidesUntilBlocked() {
        var board = TestBoard.withGenerals()
        board[5][0] = TestBoard.piece(.red, .rook)
        board[4][0] = TestBoard.piece(.black, .soldier)  // 同列上方阻挡

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(5, 0), on: board, side: .red)

        // 上方：只能走到紧邻的敌子，不可越过
        #expect(moves.contains { $0.to == TestBoard.point(4, 0) && $0.captured?.kind == .soldier })
        #expect(!TestBoard.destinations(moves).contains(TestBoard.point(3, 0)))
        // 下方与左右空旷
        #expect(TestBoard.destinations(moves).contains(TestBoard.point(9, 0)))
        #expect(TestBoard.destinations(moves).contains(TestBoard.point(5, 1)))
    }

    @Test("车不可落到己方棋子所在的格子")
    func rookCannotCaptureOwnPiece() {
        var board = TestBoard.withGenerals()
        board[5][0] = TestBoard.piece(.red, .rook)
        board[5][3] = TestBoard.piece(.red, .horse)

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(5, 0), on: board, side: .red)

        #expect(!TestBoard.destinations(moves).contains(TestBoard.point(5, 3)))
        #expect(TestBoard.destinations(moves).contains(TestBoard.point(5, 2)))
    }

    // MARK: - 马（horse）

    @Test("马走日字八方")
    func horseMovesInEightDirections() {
        var board = TestBoard.withGenerals()
        board[5][4] = TestBoard.piece(.red, .horse)

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(5, 4), on: board, side: .red)
        let expected: Set<XiangqiPoint> = [
            TestBoard.point(3, 3), TestBoard.point(3, 5),
            TestBoard.point(7, 3), TestBoard.point(7, 5),
            TestBoard.point(4, 2), TestBoard.point(6, 2),
            TestBoard.point(4, 6), TestBoard.point(6, 6),
        ]

        #expect(TestBoard.destinations(moves) == expected)
    }

    @Test("蹩马腿：马腿被挡则对应方向不可走")
    func horseIsBlockedByLeg() {
        var board = TestBoard.withGenerals()
        board[5][4] = TestBoard.piece(.red, .horse)
        board[4][4] = TestBoard.piece(.red, .soldier)  // 马腿，封锁向上的两个「日」

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(5, 4), on: board, side: .red)

        #expect(!TestBoard.destinations(moves).contains(TestBoard.point(3, 3)))
        #expect(!TestBoard.destinations(moves).contains(TestBoard.point(3, 5)))
        // 侧向四个「日」字不受影响
        #expect(TestBoard.destinations(moves).contains(TestBoard.point(4, 2)))
        #expect(TestBoard.destinations(moves).contains(TestBoard.point(6, 2)))
    }

    @Test("马到边界时越界方向被裁剪")
    func horseRespectsBoardEdge() {
        var board = TestBoard.withGenerals()
        board[0][0] = TestBoard.piece(.red, .horse)

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(0, 0), on: board, side: .red)

        #expect(TestBoard.destinations(moves) == [TestBoard.point(1, 2), TestBoard.point(2, 1)])
    }

    // MARK: - 炮（cannon）

    @Test("炮无炮架时可移动但不可吃子")
    func cannonMovesWithoutScreenButCannotCapture() {
        var board = TestBoard.withGenerals()
        board[5][0] = TestBoard.piece(.red, .cannon)
        board[2][0] = TestBoard.piece(.black, .horse)

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(5, 0), on: board, side: .red)
        let destinations = TestBoard.destinations(moves)

        #expect(destinations.contains(TestBoard.point(4, 0)))
        #expect(destinations.contains(TestBoard.point(3, 0)))
        #expect(!destinations.contains(TestBoard.point(2, 0)))
    }

    @Test("炮隔子吃：恰好一个炮架时可吃到第二个子")
    func cannonCapturesOverExactlyOneScreen() {
        var board = TestBoard.withGenerals()
        board[5][0] = TestBoard.piece(.red, .cannon)
        board[3][0] = TestBoard.piece(.red, .soldier)   // 炮架
        board[1][0] = TestBoard.piece(.black, .horse)  // 目标

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(5, 0), on: board, side: .red)

        #expect(moves.contains { $0.to == TestBoard.point(1, 0) && $0.captured?.kind == .horse })
        #expect(!TestBoard.destinations(moves).contains(TestBoard.point(3, 0)))
    }

    @Test("炮遇两个子则无法吃子")
    func cannonCannotCaptureWithTwoScreens() {
        var board = TestBoard.withGenerals()
        board[5][0] = TestBoard.piece(.red, .cannon)
        board[4][0] = TestBoard.piece(.red, .soldier)   // 炮架 1
        board[3][0] = TestBoard.piece(.red, .soldier)   // 炮架 2
        board[2][0] = TestBoard.piece(.black, .horse)

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(5, 0), on: board, side: .red)

        #expect(!TestBoard.destinations(moves).contains(TestBoard.point(2, 0)))
    }

    // MARK: - 兵（soldier）

    @Test("兵未过河只能直行一步")
    func soldierMovesForwardOnlyBeforeCrossingRiver() {
        var board = TestBoard.withGenerals()
        board[6][4] = TestBoard.piece(.red, .soldier)

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(6, 4), on: board, side: .red)

        #expect(TestBoard.destinations(moves) == [TestBoard.point(5, 4)])
    }

    @Test("红兵过河后可横走")
    func redSoldierMovesSidewaysAfterCrossingRiver() {
        var board = TestBoard.withGenerals()
        board[4][4] = TestBoard.piece(.red, .soldier)  // row 4 已过河

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(4, 4), on: board, side: .red)

        #expect(TestBoard.destinations(moves) == [
            TestBoard.point(3, 4),
            TestBoard.point(4, 3),
            TestBoard.point(4, 5),
        ])
    }

    @Test("黑兵过河后可横走，且不能后退")
    func blackSoldierMovesSidewaysButNeverBackwards() {
        var board = TestBoard.withGenerals()
        board[5][4] = TestBoard.piece(.black, .soldier)  // row 5 已过河

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(5, 4), on: board, side: .black)

        #expect(TestBoard.destinations(moves) == [
            TestBoard.point(6, 4),
            TestBoard.point(5, 3),
            TestBoard.point(5, 5),
        ])
    }

    @Test("兵可吃正前方相邻敌子")
    func soldierCanCaptureForward() {
        var board = TestBoard.withGenerals()
        board[6][4] = TestBoard.piece(.red, .soldier)
        board[5][4] = TestBoard.piece(.black, .soldier)

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(6, 4), on: board, side: .red)

        #expect(moves.contains { $0.to == TestBoard.point(5, 4) && $0.captured != nil })
    }

    // MARK: - 相象（elephant）

    @Test("相走田且不可过河")
    func elephantMovesDiagonallyTwoAndStaysHomeSide() {
        var board = TestBoard.withGenerals()
        board[9][2] = TestBoard.piece(.red, .elephant)

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(9, 2), on: board, side: .red)

        // (9,2) 的田字位：(7,0)、(7,4)；row 11 越界
        #expect(TestBoard.destinations(moves) == [TestBoard.point(7, 0), TestBoard.point(7, 4)])
        // (5,0) 属敌方半场，不可过河
        #expect(!TestBoard.destinations(moves).contains(TestBoard.point(5, 0)))
    }

    @Test("塞象眼时相不可走")
    func elephantIsBlockedByEye() {
        var board = TestBoard.withGenerals()
        board[9][2] = TestBoard.piece(.red, .elephant)
        board[8][1] = TestBoard.piece(.red, .soldier)

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(9, 2), on: board, side: .red)

        #expect(!TestBoard.destinations(moves).contains(TestBoard.point(7, 0)))
        #expect(TestBoard.destinations(moves).contains(TestBoard.point(7, 4)))
    }

    // MARK: - 士（advisor）

    @Test("士斜走且不可出九宫")
    func advisorMovesDiagonallyInsidePalace() {
        var board = TestBoard.withGenerals()  // 红帅 (9,5)、黑将 (0,4)
        board[9][3] = TestBoard.piece(.red, .advisor)

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(9, 3), on: board, side: .red)

        // 九宫为 row 7...9 / col 3...5：(8,2) 越出 col 3...5，(10,*) 越界
        #expect(TestBoard.destinations(moves) == [TestBoard.point(8, 4)])
    }

    @Test("士在九宫另一侧时斜步受限")
    func advisorAtPalaceEdge() {
        // 帅移到 (9,3) 腾出 (9,5)，士置于 (9,5)
        var board = TestBoard.make(black: (0, 4), red: (9, 3))
        board[9][5] = TestBoard.piece(.red, .advisor)

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(9, 5), on: board, side: .red)

        // (8,4) 在宫内，(8,6) 越出 col 3...5
        #expect(TestBoard.destinations(moves) == [TestBoard.point(8, 4)])
    }

    // MARK: - 帅将（general）

    @Test("帅在九宫内可直走；照面时飞将吃子，横向移动脱困")
    func generalMovesInsidePalaceOnly() {
        // 红帅 (9,4)、黑将 (0,4) 同列 → 照面（互相将军）
        var board = TestBoard.make(black: (0, 4), red: (9, 4))
        board[9][4] = TestBoard.piece(.red, .general)

        #expect(XiangqiEngine.isGeneralInCheck(.red, on: board))

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(9, 4), on: board, side: .red)

        // (8,4) 沿同列仍照面 → 被过滤；横向 (9,3)/(9,5) 脱离照面；向上可飞将吃黑将
        #expect(TestBoard.destinations(moves) == [
            TestBoard.point(0, 4),
            TestBoard.point(9, 3),
            TestBoard.point(9, 5),
        ])
        #expect(moves.contains { $0.to == TestBoard.point(0, 4) && $0.captured?.kind == .general })
        // 不可出宫到 col 2 / col 6
        #expect(!TestBoard.destinations(moves).contains(TestBoard.point(9, 2)))
        #expect(!TestBoard.destinations(moves).contains(TestBoard.point(9, 6)))
    }

    @Test("照面被任一子阻断时帅无法飞将")
    func generalFacingIsBlockedByAnyPiece() {
        // 红帅 (7,4)、黑将 (0,4)，中间 (3,4) 黑马阻断照面
        var board = TestBoard.make(black: (0, 4), red: (7, 4))
        board[7][4] = TestBoard.piece(.red, .general)
        board[3][4] = TestBoard.piece(.black, .horse)

        #expect(XiangqiEngine.isGeneralInCheck(.red, on: board) == false)

        let moves = XiangqiEngine.legalMoves(from: TestBoard.point(7, 4), on: board, side: .red)

        #expect(!moves.contains { $0.captured?.kind == .general })
        // (6,4) 越出九宫 → 不可走；其余三向在宫内且不受照面约束
        #expect(TestBoard.destinations(moves) == [
            TestBoard.point(7, 3),
            TestBoard.point(7, 5),
            TestBoard.point(8, 4),
        ])
    }
}
