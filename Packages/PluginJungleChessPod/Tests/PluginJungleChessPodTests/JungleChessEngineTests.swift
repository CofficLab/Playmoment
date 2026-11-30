import Foundation
import Testing

@testable import PluginJungleChessPod

@Suite("PluginJungleChessPod / 斗兽棋规则")
struct JungleChessEngineTests {
    // MARK: - 棋盘

    @Test("初始棋盘双方各八子，等级配置符合传统棋谱")
    func initialBoardLayout() {
        let board = JungleChessEngine.initialBoard()

        #expect(JungleChessEngine.pieceCount(of: .red, on: board) == 8)
        #expect(JungleChessEngine.pieceCount(of: .blue, on: board) == 8)

        #expect(board[2][0] == JunglePiece(side: .blue, kind: .rat))
        #expect(board[2][6] == JunglePiece(side: .blue, kind: .elephant))
        #expect(board[0][0] == JunglePiece(side: .blue, kind: .lion))
        #expect(board[8][3] == nil)
        #expect(board[8][6] == JunglePiece(side: .red, kind: .lion))
        #expect(board[6][0] == JunglePiece(side: .red, kind: .elephant))
        #expect(board[6][6] == JunglePiece(side: .red, kind: .rat))
    }

    @Test("地形：兽穴、陷阱、河界与陆地")
    func terrainMap() {
        #expect(JungleChessEngine.terrain(at: JungleSquare(row: 0, col: 3)) == .den(owner: .blue))
        #expect(JungleChessEngine.terrain(at: JungleSquare(row: 8, col: 3)) == .den(owner: .red))
        #expect(JungleChessEngine.terrain(at: JungleSquare(row: 0, col: 2)) == .trap(owner: .blue))
        #expect(JungleChessEngine.terrain(at: JungleSquare(row: 7, col: 3)) == .trap(owner: .red))
        #expect(JungleChessEngine.terrain(at: JungleSquare(row: 4, col: 1)) == .water)
        #expect(JungleChessEngine.terrain(at: JungleSquare(row: 4, col: 0)) == .land)
        #expect(JungleChessEngine.terrain(at: JungleSquare(row: 2, col: 1)) == .land)
        #expect(JungleChessEngine.isWater(JungleSquare(row: 3, col: 5)))
        #expect(!JungleChessEngine.isWater(JungleSquare(row: 3, col: 0)))
    }

    @Test("等级顺序：象 8 到鼠 1")
    func pieceRanks() {
        #expect(JunglePieceKind.elephant.rank == 8)
        #expect(JunglePieceKind.lion.rank == 7)
        #expect(JunglePieceKind.tiger.rank == 6)
        #expect(JunglePieceKind.leopard.rank == 5)
        #expect(JunglePieceKind.wolf.rank == 4)
        #expect(JunglePieceKind.dog.rank == 3)
        #expect(JunglePieceKind.cat.rank == 2)
        #expect(JunglePieceKind.rat.rank == 1)
    }

    // MARK: - 吃子

    @Test("鼠可吃象，象不能吃鼠")
    func ratAndElephant() {
        let squares = board(with: [
            (6, 3, .red, .rat),
            (6, 4, .blue, .elephant),
        ])
        let ratMoves = JungleChessEngine.legalMoves(from: JungleSquare(row: 6, col: 3), on: squares, side: .red)
        #expect(ratMoves.contains { $0.to == JungleSquare(row: 6, col: 4) })

        let elephantMoves = JungleChessEngine.legalMoves(from: JungleSquare(row: 6, col: 4), on: squares, side: .blue)
        #expect(!elephantMoves.contains { $0.to == JungleSquare(row: 6, col: 3) })
    }

    @Test("大吃小，同级不能互吃")
    func rankCapture() {
        let squares = board(with: [
            (6, 3, .red, .wolf),
            (6, 4, .blue, .dog),
            (6, 5, .blue, .wolf),
        ])
        let moves = JungleChessEngine.legalMoves(from: JungleSquare(row: 6, col: 3), on: squares, side: .red)
        #expect(moves.contains { $0.to == JungleSquare(row: 6, col: 4) })
        #expect(!moves.contains { $0.to == JungleSquare(row: 6, col: 5) })
    }

    @Test("敌方棋子站在我方陷阱里，低等级也能吃")
    func trapWeakensIntruder() {
        let squares = board(with: [
            (7, 2, .red, .cat),
            (7, 3, .blue, .elephant),
        ])
        let moves = JungleChessEngine.legalMoves(from: JungleSquare(row: 7, col: 2), on: squares, side: .red)
        #expect(moves.contains { $0.to == JungleSquare(row: 7, col: 3) })
    }

    // MARK: - 河界与跳水

    @Test("只有鼠能下水")
    func onlyRatEntersWater() {
        let squares = board(with: [
            (2, 1, .blue, .rat),
            (2, 2, .red, .elephant),
        ])
        let ratMoves = JungleChessEngine.legalMoves(from: JungleSquare(row: 2, col: 1), on: squares, side: .blue)
        #expect(ratMoves.contains { $0.to == JungleSquare(row: 3, col: 1) })

        let elephantMoves = JungleChessEngine.legalMoves(from: JungleSquare(row: 2, col: 2), on: squares, side: .red)
        #expect(!elephantMoves.contains { $0.to == JungleSquare(row: 3, col: 2) })
    }

    @Test("水陆之间不能互吃")
    func waterAndLandDoNotInteract() {
        let squares = board(with: [
            (4, 1, .red, .rat),
            (4, 0, .blue, .dog),
        ])
        let ratMoves = JungleChessEngine.legalMoves(from: JungleSquare(row: 4, col: 1), on: squares, side: .red)
        #expect(!ratMoves.contains { $0.to == JungleSquare(row: 4, col: 0) })

        let dogMoves = JungleChessEngine.legalMoves(from: JungleSquare(row: 4, col: 0), on: squares, side: .blue)
        #expect(!dogMoves.contains { $0.to == JungleSquare(row: 4, col: 1) })
    }

    @Test("狮、虎可跳河，落点须为陆地，且能吃掉落点敌子")
    func lionTigerJumpAcrossRiver() {
        let squares = board(with: [
            (2, 1, .red, .lion),
            (6, 1, .blue, .dog),
            (2, 4, .blue, .tiger),
        ])
        let lionMoves = JungleChessEngine.legalMoves(from: JungleSquare(row: 2, col: 1), on: squares, side: .red)
        let jump = lionMoves.first { $0.to == JungleSquare(row: 6, col: 1) }
        #expect(jump?.isJump == true)
        #expect(jump?.captured == JunglePiece(side: .blue, kind: .dog))

        let tigerMoves = JungleChessEngine.legalMoves(from: JungleSquare(row: 2, col: 4), on: squares, side: .blue)
        #expect(tigerMoves.contains { $0.to == JungleSquare(row: 6, col: 4) && $0.isJump })

        let horizontal = board(with: [
            (4, 0, .red, .lion),
        ])
        let horizontalMoves = JungleChessEngine.legalMoves(from: JungleSquare(row: 4, col: 0), on: horizontal, side: .red)
        #expect(horizontalMoves.contains { $0.to == JungleSquare(row: 4, col: 3) && $0.isJump })
    }

    @Test("水路中有鼠时跳河被拦截")
    func jumpBlockedByRatInWater() {
        let squares = board(with: [
            (2, 1, .red, .lion),
            (4, 1, .blue, .rat),
        ])
        let moves = JungleChessEngine.legalMoves(from: JungleSquare(row: 2, col: 1), on: squares, side: .red)
        #expect(!moves.contains { $0.to == JungleSquare(row: 6, col: 1) })
    }

    @Test("跳河不能落在我方棋子上，也不能吃比自己大的棋子")
    func jumpLandingRules() {
        let ownPiece = board(with: [
            (2, 1, .red, .lion),
            (6, 1, .red, .dog),
        ])
        let ownMoves = JungleChessEngine.legalMoves(from: JungleSquare(row: 2, col: 1), on: ownPiece, side: .red)
        #expect(!ownMoves.contains { $0.to == JungleSquare(row: 6, col: 1) })

        let biggerEnemy = board(with: [
            (2, 1, .red, .lion),
            (6, 1, .blue, .elephant),
        ])
        let biggerMoves = JungleChessEngine.legalMoves(from: JungleSquare(row: 2, col: 1), on: biggerEnemy, side: .red)
        #expect(!biggerMoves.contains { $0.to == JungleSquare(row: 6, col: 1) })
    }

    // MARK: - 兽穴与胜负

    @Test("不能进入自己的兽穴")
    func cannotEnterOwnDen() {
        let squares = board(with: [
            (7, 3, .red, .lion),
        ])
        let moves = JungleChessEngine.legalMoves(from: JungleSquare(row: 7, col: 3), on: squares, side: .red)
        #expect(!moves.contains { $0.to == JungleSquare(row: 8, col: 3) })
    }

    @Test("进入对方兽穴立即获胜")
    func enteringEnemyDenWins() {
        let squares = board(with: [
            (1, 3, .red, .lion),
            (6, 0, .blue, .elephant),
        ])
        let moves = JungleChessEngine.legalMoves(from: JungleSquare(row: 1, col: 3), on: squares, side: .red)
        guard let enterDen = moves.first(where: { $0.to == JungleSquare(row: 0, col: 3) }) else {
            Issue.record("红狮应能进入蓝方兽穴")
            return
        }
        let next = JungleChessEngine.apply(enterDen, on: squares)
        #expect(JungleChessEngine.status(on: next, sideToMove: .blue) == .win(.red))
    }

    @Test("对方无子或无棋可走时判负")
    func opponentWithoutPiecesOrMovesLoses() {
        let onlyRed = board(with: [
            (6, 0, .red, .rat),
        ])
        #expect(JungleChessEngine.status(on: onlyRed, sideToMove: .blue) == .win(.red))

        let trapped = board(with: [
            (0, 0, .blue, .rat),
            (0, 1, .red, .cat),
            (1, 0, .red, .cat),
        ])
        #expect(JungleChessEngine.status(on: trapped, sideToMove: .blue) == .win(.red))
    }

    @Test("对局中状态为进行中")
    func initialStatusIsPlaying() {
        #expect(
            JungleChessEngine.status(on: JungleChessEngine.initialBoard(), sideToMove: .red)
                == JungleChessStatus.playing
        )
    }

    // MARK: - 测试辅助

    private func board(
        with pieces: [(row: Int, col: Int, side: JungleSide, kind: JunglePieceKind)]
    ) -> JungleChessBoard {
        var board = JungleChessEngine.emptyBoard()
        for piece in pieces {
            board[piece.row][piece.col] = JunglePiece(side: piece.side, kind: piece.kind)
        }
        return board
    }
}

@Suite("PluginJungleChessPod / 对局状态机")
@MainActor
struct JungleChessViewModelTests {
    @Test("红方先行，初始无棋谱")
    func initialState() {
        let viewModel = JungleChessViewModel()
        #expect(viewModel.sideToMove == .red)
        #expect(viewModel.history.isEmpty)
        #expect(!viewModel.canUndo)
        #expect(viewModel.statusText == "红方行棋")
        #expect(viewModel.pieceCount(for: .red) == 8)
        #expect(viewModel.pieceCount(for: .blue) == 8)
    }

    @Test("点选己方棋子显示可走点，走动后换手")
    func selectAndMove() {
        let viewModel = JungleChessViewModel()
        viewModel.tap(row: 6, col: 6)

        #expect(viewModel.isSelected(row: 6, col: 6))
        #expect(viewModel.isTarget(row: 5, col: 6))

        viewModel.tap(row: 5, col: 6)

        #expect(viewModel.sideToMove == .blue)
        #expect(viewModel.history.count == 1)
        #expect(viewModel.piece(row: 6, col: 6) == nil)
        #expect(viewModel.piece(row: 5, col: 6) == JunglePiece(side: .red, kind: .rat))
        #expect(viewModel.statusText == "蓝方行棋")
    }

    @Test("悔棋回退并交还行动权")
    func undoRestoresTurn() {
        let viewModel = JungleChessViewModel()
        viewModel.tap(row: 6, col: 6)
        viewModel.tap(row: 5, col: 6)
        viewModel.undo()

        #expect(viewModel.sideToMove == .red)
        #expect(viewModel.history.isEmpty)
        #expect(viewModel.piece(row: 6, col: 6) == JunglePiece(side: .red, kind: .rat))
        #expect(viewModel.piece(row: 5, col: 6) == nil)
    }

    @Test("新局重置棋盘与行动权")
    func newGameResets() {
        let viewModel = JungleChessViewModel()
        viewModel.tap(row: 6, col: 6)
        viewModel.tap(row: 5, col: 6)
        viewModel.newGame()

        #expect(viewModel.sideToMove == .red)
        #expect(viewModel.history.isEmpty)
        #expect(viewModel.pieceCount(for: .red) == 8)
        #expect(viewModel.statusText == "红方行棋")
    }

    @Test("不能选中对方棋子")
    func cannotSelectOpponentPiece() {
        let viewModel = JungleChessViewModel()
        viewModel.tap(row: 2, col: 0)
        #expect(!viewModel.isSelected(row: 2, col: 0))
    }
}