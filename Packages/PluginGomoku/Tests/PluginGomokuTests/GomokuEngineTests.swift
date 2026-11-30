import XCTest
@testable import GomokuPlugin

final class GomokuEngineTests: XCTestCase {

    func testInitialBoardIsEmpty() {
        let board = GomokuEngine.initialBoard()
        XCTAssertEqual(board.count, 15)
        XCTAssertTrue(board.allSatisfy { $0.allSatisfy { $0 == nil } })
    }

    func testHorizontalFiveWins() {
        var board = GomokuEngine.initialBoard()
        // 黑棋在 (7,0)-(7,4) 连五
        for col in 0..<5 {
            board[7][col] = .black
        }
        let move = GomokuMove(row: 7, col: 4, stone: .black, index: 5)
        XCTAssertEqual(GomokuEngine.status(on: board, lastMove: move), .blackWin)
    }

    func testVerticalFiveWins() {
        var board = GomokuEngine.initialBoard()
        for row in 3..<8 {
            board[row][5] = .white
        }
        let move = GomokuMove(row: 7, col: 5, stone: .white, index: 5)
        XCTAssertEqual(GomokuEngine.status(on: board, lastMove: move), .whiteWin)
    }

    func testDiagonalFiveWins() {
        var board = GomokuEngine.initialBoard()
        for i in 0..<5 {
            board[3 + i][4 + i] = .black
        }
        let move = GomokuMove(row: 7, col: 8, stone: .black, index: 5)
        XCTAssertEqual(GomokuEngine.status(on: board, lastMove: move), .blackWin)
    }

    func testFourDoesNotWin() {
        var board = GomokuEngine.initialBoard()
        for col in 0..<4 {
            board[7][col] = .black
        }
        let move = GomokuMove(row: 7, col: 3, stone: .black, index: 4)
        XCTAssertEqual(GomokuEngine.status(on: board, lastMove: move), .playing)
    }

    func testDrawWhenBoardFull() {
        var board = GomokuEngine.initialBoard()
        var stone: GomokuStone = .black
        for row in 0..<15 {
            for col in 0..<15 {
                board[row][col] = stone
                stone = stone.opponent
            }
        }
        // 用交错图案保证最后一步不构成五连 → draw
        board[14][14] = .white
        let move = GomokuMove(row: 14, col: 14, stone: .white, index: 225)
        XCTAssertEqual(GomokuEngine.status(on: board, lastMove: move), .draw)
    }

    func testAIChoosesInsideBoard() {
        var board = GomokuEngine.initialBoard()
        board[7][7] = .black
        for _ in 0..<20 {
            guard let move = GomokuEngine.chooseMove(on: board, stone: .white, level: .expert) else {
                return XCTFail("AI should find a move")
            }
            XCTAssertTrue(GomokuEngine.isInside(move.row, move.col))
            XCTAssertNil(board[move.row][move.col])
            board[move.row][move.col] = .white
        }
    }

    func testAIFirstMoveIsCenter() {
        let board = GomokuEngine.initialBoard()
        let move = GomokuEngine.chooseMove(on: board, stone: .black, level: .balanced)
        XCTAssertEqual(move?.row, 7)
        XCTAssertEqual(move?.col, 7)
    }

    func testExpertPreferWinningMove() {
        var board = GomokuEngine.initialBoard()
        // 黑棋已有 (7,0)-(7,3) 四连，AI 黑应落在 (7,4) 取胜
        for col in 0..<4 {
            board[7][col] = .black
        }
        let move = GomokuEngine.chooseMove(on: board, stone: .black, level: .expert)
        XCTAssertEqual(move?.row, 7)
        XCTAssertEqual(move?.col, 4)
    }
}
