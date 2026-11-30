import Foundation
import KernelCore
import ProviderContentView
import SwiftUI
import Testing

@testable import PluginChessPod

/// 国际象棋插件：数据模型、规则引擎、对局状态机与生命周期
@Suite("PluginChessPod / 国际象棋插件", .serialized)
@MainActor
struct PluginChessPodTests {
    // MARK: - 数据模型

    @Test("棋子阵营互为对手")
    func sideOpponentIsSymmetric() {
        #expect(ChessSide.white.opponent == .black)
        #expect(ChessSide.black.opponent == .white)
        #expect(ChessSide.white.title == "白方")
        #expect(ChessSide.black.title == "黑方")
        #expect(ChessSide.allCases.count == 2)
    }

    @Test("棋子符号覆盖全部 12 种组合")
    func pieceSymbolsCoverAllCombinations() {
        let expected: [ChessPieceKind: (String, String)] = [
            .king: ("♔", "♚"),
            .queen: ("♕", "♛"),
            .rook: ("♖", "♜"),
            .bishop: ("♗", "♝"),
            .knight: ("♘", "♞"),
            .pawn: ("♙", "♟")
        ]

        #expect(expected.count == 6)
        for kind in [ChessPieceKind.king, .queen, .rook, .bishop, .knight, .pawn] {
            let pair = expected[kind]!
            #expect(ChessPiece(side: .white, kind: kind).symbol == pair.0)
            #expect(ChessPiece(side: .black, kind: kind).symbol == pair.1)
        }
    }

    @Test("棋子价值按棋力递增")
    func pieceValuesAreOrdered() {
        #expect(ChessPiece(side: .white, kind: .pawn).value == 100)
        #expect(ChessPiece(side: .white, kind: .bishop).value == 320)
        #expect(ChessPiece(side: .white, kind: .knight).value == 320)
        #expect(ChessPiece(side: .white, kind: .rook).value == 500)
        #expect(ChessPiece(side: .white, kind: .queen).value == 900)
        #expect(ChessPiece(side: .white, kind: .king).value == 10_000)
        #expect(ChessPiece(side: .white, kind: .pawn).value
            < ChessPiece(side: .white, kind: .bishop).value)
        #expect(ChessPiece(side: .white, kind: .rook).value
            < ChessPiece(side: .white, kind: .queen).value)
        #expect(ChessPiece(side: .white, kind: .queen).value
            < ChessPiece(side: .white, kind: .king).value)
    }

    @Test("坐标转换为代数记谱")
    func squareAlgebraicMatchesCoordinates() {
        #expect(ChessSquare(row: 0, col: 0).algebraic == "a8")
        #expect(ChessSquare(row: 0, col: 7).algebraic == "h8")
        #expect(ChessSquare(row: 7, col: 0).algebraic == "a1")
        #expect(ChessSquare(row: 7, col: 7).algebraic == "h1")
        #expect(ChessSquare(row: 4, col: 4).algebraic == "e4")
    }

    @Test("走子 ID 稳定且互不相同")
    func moveIDIsStableAndUnique() {
        let pawn = ChessPiece(side: .white, kind: .pawn)
        let first = ChessMove(
            from: ChessSquare(row: 6, col: 4),
            to: ChessSquare(row: 4, col: 4),
            piece: pawn,
            captured: nil,
            promotion: nil
        )
        let second = ChessMove(
            from: ChessSquare(row: 6, col: 3),
            to: ChessSquare(row: 4, col: 3),
            piece: pawn,
            captured: nil,
            promotion: nil
        )

        #expect(first.id == first.id)
        #expect(first.id != second.id)
    }

    @Test("走子记谱覆盖普通走、吃子、王车易位与升变")
    func moveNotationCoversEveryCase() {
        let pawn = ChessPiece(side: .white, kind: .pawn)
        let rook = ChessPiece(side: .white, kind: .rook)
        let capturedPawn = ChessPiece(side: .black, kind: .pawn)

        let plain = ChessMove(
            from: ChessSquare(row: 6, col: 4),
            to: ChessSquare(row: 4, col: 4),
            piece: pawn,
            captured: nil,
            promotion: nil
        )
        let capture = ChessMove(
            from: ChessSquare(row: 4, col: 4),
            to: ChessSquare(row: 3, col: 3),
            piece: pawn,
            captured: capturedPawn,
            promotion: nil
        )
        let shortCastle = ChessMove(
            from: ChessSquare(row: 7, col: 4),
            to: ChessSquare(row: 7, col: 6),
            piece: ChessPiece(side: .white, kind: .king),
            captured: nil,
            promotion: nil,
            isCastling: true
        )
        let longCastle = ChessMove(
            from: ChessSquare(row: 7, col: 4),
            to: ChessSquare(row: 7, col: 2),
            piece: ChessPiece(side: .white, kind: .king),
            captured: nil,
            promotion: nil,
            isCastling: true
        )
        let promotion = ChessMove(
            from: ChessSquare(row: 1, col: 4),
            to: ChessSquare(row: 0, col: 4),
            piece: pawn,
            captured: nil,
            promotion: .queen
        )

        #expect(plain.notation == "♙ e2-e4")
        #expect(capture.notation == "♙ e4xd5")
        #expect(shortCastle.notation == "O-O")
        #expect(longCastle.notation == "O-O-O")
        #expect(promotion.notation == "♙ e7-e8=Q")
        #expect(rook.symbol == "♖")
    }

    @Test("对局模式与 AI 难度覆盖全部档位")
    func modeAndLevelCoverEveryCase() {
        #expect(ChessMode.allCases.count == 3)
        #expect(ChessMode.humanVsAI.title == "人机")
        #expect(ChessMode.humanVsHuman.title == "双人")
        #expect(ChessMode.aiVsAI.title == "电脑")
        #expect(ChessAILevel.allCases.count == 3)
        #expect(ChessAILevel.casual.title == "轻松")
        #expect(ChessAILevel.balanced.title == "均衡")
        #expect(ChessAILevel.expert.title == "专家")
    }

    // MARK: - 规则引擎

    @Test("初始棋盘符合标准摆位")
    func initialBoardHasStandardSetup() {
        let board = ChessEngine.initialBoard()

        #expect(board.count == 8)
        #expect(board.allSatisfy { $0.count == 8 })
        #expect(board.flatMap { $0 }.compactMap { $0 }.count == 32)
        #expect(board[0][0] == ChessPiece(side: .black, kind: .rook))
        #expect(board[0][3] == ChessPiece(side: .black, kind: .queen))
        #expect(board[0][4] == ChessPiece(side: .black, kind: .king))
        #expect(board[1][0] == ChessPiece(side: .black, kind: .pawn))
        #expect(board[6][4] == ChessPiece(side: .white, kind: .pawn))
        #expect(board[7][0] == ChessPiece(side: .white, kind: .rook))
        #expect(board[7][4] == ChessPiece(side: .white, kind: .king))
    }

    @Test("初始局面白方有 20 种合法走法")
    func legalMovesOnInitialBoard() {
        let board = ChessEngine.initialBoard()

        let moves = ChessEngine.legalMoves(on: board, side: .white)

        #expect(moves.count == 20)
        #expect(moves.allSatisfy { $0.piece.side == .white })
    }

    @Test("按起点过滤合法走法")
    func legalMovesFromSquareAreFiltered() {
        let board = ChessEngine.initialBoard()

        let moves = ChessEngine.legalMoves(from: ChessSquare(row: 6, col: 4), on: board, side: .white)

        #expect(moves.count == 2)
        #expect(moves.allSatisfy { $0.from == ChessSquare(row: 6, col: 4) })
        #expect(moves.contains { $0.to == ChessSquare(row: 5, col: 4) })
        #expect(moves.contains { $0.to == ChessSquare(row: 4, col: 4) })
    }

    @Test("应用走子后棋子移动到目标格")
    func applyMovesThePiece() {
        let board = ChessEngine.initialBoard()
        let move = ChessEngine.legalMoves(from: ChessSquare(row: 6, col: 4), on: board, side: .white)
            .first { $0.to == ChessSquare(row: 4, col: 4) }!

        let next = ChessEngine.apply(move, on: board)

        #expect(next[6][4] == nil)
        #expect(next[4][4] == ChessPiece(side: .white, kind: .pawn))
        #expect(board[6][4] == ChessPiece(side: .white, kind: .pawn))
    }

    @Test("应用走子会移除被吃掉的棋子")
    func applyRemovesCapturedPiece() {
        let board = makeBoard([
            (0, 0, ChessPiece(side: .black, kind: .king)),
            (7, 7, ChessPiece(side: .white, kind: .king)),
            (4, 4, ChessPiece(side: .white, kind: .rook)),
            (4, 6, ChessPiece(side: .black, kind: .rook))
        ])
        let move = ChessMove(
            from: ChessSquare(row: 4, col: 4),
            to: ChessSquare(row: 4, col: 6),
            piece: ChessPiece(side: .white, kind: .rook),
            captured: ChessPiece(side: .black, kind: .rook),
            promotion: nil
        )

        let next = ChessEngine.apply(move, on: board)

        #expect(next[4][6] == ChessPiece(side: .white, kind: .rook))
        #expect(next[4][4] == nil)
    }

    @Test("吃过路兵会移除被跳过的兵")
    func applyHandlesEnPassant() {
        let board = makeBoard([
            (0, 0, ChessPiece(side: .black, kind: .king)),
            (7, 7, ChessPiece(side: .white, kind: .king)),
            (3, 4, ChessPiece(side: .white, kind: .pawn)),
            (3, 5, ChessPiece(side: .black, kind: .pawn))
        ])
        let move = ChessMove(
            from: ChessSquare(row: 3, col: 4),
            to: ChessSquare(row: 2, col: 5),
            piece: ChessPiece(side: .white, kind: .pawn),
            captured: ChessPiece(side: .black, kind: .pawn),
            promotion: nil,
            isEnPassant: true
        )

        let next = ChessEngine.apply(move, on: board)

        #expect(next[2][5] == ChessPiece(side: .white, kind: .pawn))
        #expect(next[3][5] == nil)
        #expect(next[3][4] == nil)
    }

    @Test("王车易位会同时移动车")
    func applyHandlesCastling() {
        let board = makeBoard([
            (7, 4, ChessPiece(side: .white, kind: .king)),
            (7, 0, ChessPiece(side: .white, kind: .rook)),
            (7, 7, ChessPiece(side: .white, kind: .rook)),
            (0, 0, ChessPiece(side: .black, kind: .king))
        ])
        let shortCastle = ChessMove(
            from: ChessSquare(row: 7, col: 4),
            to: ChessSquare(row: 7, col: 6),
            piece: ChessPiece(side: .white, kind: .king),
            captured: nil,
            promotion: nil,
            isCastling: true
        )

        let afterShort = ChessEngine.apply(shortCastle, on: board)
        #expect(afterShort[7][6] == ChessPiece(side: .white, kind: .king))
        #expect(afterShort[7][5] == ChessPiece(side: .white, kind: .rook))
        #expect(afterShort[7][7] == nil)

        let longCastle = ChessMove(
            from: ChessSquare(row: 7, col: 4),
            to: ChessSquare(row: 7, col: 2),
            piece: ChessPiece(side: .white, kind: .king),
            captured: nil,
            promotion: nil,
            isCastling: true
        )
        let afterLong = ChessEngine.apply(longCastle, on: board)
        #expect(afterLong[7][2] == ChessPiece(side: .white, kind: .king))
        #expect(afterLong[7][3] == ChessPiece(side: .white, kind: .rook))
        #expect(afterLong[7][0] == nil)
    }

    @Test("兵走到底线升变为后")
    func applyPromotesPawn() {
        let board = makeBoard([
            (0, 0, ChessPiece(side: .black, kind: .king)),
            (7, 7, ChessPiece(side: .white, kind: .king)),
            (1, 4, ChessPiece(side: .white, kind: .pawn))
        ])
        let move = ChessMove(
            from: ChessSquare(row: 1, col: 4),
            to: ChessSquare(row: 0, col: 4),
            piece: ChessPiece(side: .white, kind: .pawn),
            captured: nil,
            promotion: .queen
        )

        let next = ChessEngine.apply(move, on: board)

        #expect(next[0][4] == ChessPiece(side: .white, kind: .queen))
    }

    @Test("初始局面双方都没有被将军")
    func initialPositionHasNoCheck() {
        let board = ChessEngine.initialBoard()

        #expect(ChessEngine.isKingInCheck(.white, on: board) == false)
        #expect(ChessEngine.isKingInCheck(.black, on: board) == false)
    }

    @Test("王被攻击时判定为将军")
    func isKingInCheckDetectsAttack() {
        let board = makeBoard([
            (0, 0, ChessPiece(side: .black, kind: .king)),
            (7, 7, ChessPiece(side: .white, kind: .king)),
            (4, 4, ChessPiece(side: .white, kind: .rook))
        ])

        #expect(ChessEngine.isKingInCheck(.black, on: board) == false)

        let attacking = makeBoard([
            (0, 0, ChessPiece(side: .black, kind: .king)),
            (7, 7, ChessPiece(side: .white, kind: .king)),
            (0, 4, ChessPiece(side: .white, kind: .rook))
        ])

        #expect(ChessEngine.isKingInCheck(.black, on: attacking) == true)
    }

    @Test("找不到王时保守判定为被将军")
    func isKingInCheckTrueWhenKingMissing() {
        let board = makeBoard([])

        #expect(ChessEngine.isKingInCheck(.white, on: board) == true)
    }

    @Test("有合法走法时局面为进行中")
    func statusIsPlayingWhenMovesExist() {
        let board = ChessEngine.initialBoard()

        #expect(ChessEngine.status(on: board, sideToMove: .white) == .playing)
    }

    @Test("无合法走法且被将军时判定为将死")
    func statusDetectsCheckmate() {
        // 黑王 a8，白后 b7（将军），白王 c6 保护白后，黑王无路可走。
        let board = makeBoard([
            (0, 0, ChessPiece(side: .black, kind: .king)),
            (1, 1, ChessPiece(side: .white, kind: .queen)),
            (2, 2, ChessPiece(side: .white, kind: .king))
        ])

        #expect(ChessEngine.isKingInCheck(.black, on: board) == true)
        #expect(ChessEngine.legalMoves(on: board, side: .black).isEmpty)
        #expect(ChessEngine.status(on: board, sideToMove: .black) == .checkmate)
    }

    @Test("无合法走法但未被将军时判定为逼和")
    func statusDetectsStalemate() {
        // 黑王 a8，白后 b6（控制 b8/b7），白王 a6（控制 a7/b7），黑王无路可走但不被将军。
        let board = makeBoard([
            (0, 0, ChessPiece(side: .black, kind: .king)),
            (2, 1, ChessPiece(side: .white, kind: .queen)),
            (2, 0, ChessPiece(side: .white, kind: .king))
        ])

        #expect(ChessEngine.isKingInCheck(.black, on: board) == false)
        #expect(ChessEngine.legalMoves(on: board, side: .black).isEmpty)
        #expect(ChessEngine.status(on: board, sideToMove: .black) == .stalemate)
    }

    @Test("无合法走法时 AI 无棋可走")
    func chooseMoveReturnsNilWithoutMoves() {
        let board = makeBoard([
            (0, 0, ChessPiece(side: .black, kind: .king)),
            (1, 1, ChessPiece(side: .white, kind: .queen)),
            (2, 2, ChessPiece(side: .white, kind: .king))
        ])

        #expect(ChessEngine.chooseMove(on: board, side: .black, level: .balanced) == nil)
    }

    @Test("各难度下 AI 都返回合法走法")
    func chooseMoveAlwaysReturnsLegalMove() {
        let board = ChessEngine.initialBoard()

        for level in [ChessAILevel.casual, .balanced, .expert] {
            let move = ChessEngine.chooseMove(on: board, side: .white, level: level)
            #expect(move != nil)
            if let move {
                #expect(move.piece.side == .white)
                #expect(ChessEngine.legalMoves(on: board, side: .white).contains { $0.id == move.id })
            }
        }
    }

    @Test("均衡难度优先选择吃子")
    func balancedAIPrefersCapture() {
        let board = makeBoard([
            (0, 0, ChessPiece(side: .black, kind: .king)),
            (7, 7, ChessPiece(side: .white, kind: .king)),
            (7, 0, ChessPiece(side: .white, kind: .rook)),
            (7, 3, ChessPiece(side: .black, kind: .queen))
        ])

        let move = ChessEngine.chooseMove(on: board, side: .white, level: .balanced)

        #expect(move?.captured != nil)
        #expect(move?.to == ChessSquare(row: 7, col: 3))
    }

    @Test("王车易位在通路清空且未受威胁时可用")
    func castlingIsAvailableWhenPathIsClear() {
        let board = makeBoard([
            (7, 4, ChessPiece(side: .white, kind: .king)),
            (7, 0, ChessPiece(side: .white, kind: .rook)),
            (7, 7, ChessPiece(side: .white, kind: .rook)),
            (0, 0, ChessPiece(side: .black, kind: .king))
        ])

        let castles = ChessEngine.legalMoves(on: board, side: .white).filter(\.isCastling)

        #expect(castles.count == 2)
        #expect(castles.contains { $0.to == ChessSquare(row: 7, col: 6) })
        #expect(castles.contains { $0.to == ChessSquare(row: 7, col: 2) })
    }

    @Test("短易位通路被占时不可用，长易位仍可用")
    func castlingIsBlockedByOccupiedPath() {
        let board = makeBoard([
            (7, 4, ChessPiece(side: .white, kind: .king)),
            (7, 0, ChessPiece(side: .white, kind: .rook)),
            (7, 7, ChessPiece(side: .white, kind: .rook)),
            (7, 5, ChessPiece(side: .white, kind: .bishop)),
            (0, 0, ChessPiece(side: .black, kind: .king))
        ])

        let castles = ChessEngine.legalMoves(on: board, side: .white).filter(\.isCastling)

        #expect(castles.allSatisfy { $0.to.col != 6 })
        #expect(castles.contains { $0.to.col == 2 })
    }

    @Test("短易位通路受威胁时不可用，长易位仍可用")
    func castlingIsBlockedByAttack() {
        let board = makeBoard([
            (7, 4, ChessPiece(side: .white, kind: .king)),
            (7, 0, ChessPiece(side: .white, kind: .rook)),
            (7, 7, ChessPiece(side: .white, kind: .rook)),
            (0, 5, ChessPiece(side: .black, kind: .rook)),
            (0, 0, ChessPiece(side: .black, kind: .king))
        ])

        let castles = ChessEngine.legalMoves(on: board, side: .white).filter(\.isCastling)

        #expect(castles.allSatisfy { $0.to.col != 6 })
        #expect(castles.contains { $0.to.col == 2 })
    }

    @Test("王车易位在王已经移动过之后不可用")
    func castlingIsUnavailableAfterKingMoved() {
        let board = makeBoard([
            (7, 4, ChessPiece(side: .white, kind: .king)),
            (7, 0, ChessPiece(side: .white, kind: .rook)),
            (7, 7, ChessPiece(side: .white, kind: .rook)),
            (0, 0, ChessPiece(side: .black, kind: .king))
        ])
        let history = [
            ChessMove(
                from: ChessSquare(row: 7, col: 4),
                to: ChessSquare(row: 6, col: 4),
                piece: ChessPiece(side: .white, kind: .king),
                captured: nil,
                promotion: nil
            )
        ]

        let castles = ChessEngine.legalMoves(on: board, side: .white, history: history).filter(\.isCastling)

        #expect(castles.isEmpty)
    }

    @Test("紧邻对方双步兵时可以吃过路兵")
    func enPassantIsGenerated() {
        let board = makeBoard([
            (0, 0, ChessPiece(side: .black, kind: .king)),
            (7, 7, ChessPiece(side: .white, kind: .king)),
            (3, 4, ChessPiece(side: .white, kind: .pawn)),
            (3, 5, ChessPiece(side: .black, kind: .pawn))
        ])
        let history = [
            ChessMove(
                from: ChessSquare(row: 1, col: 5),
                to: ChessSquare(row: 3, col: 5),
                piece: ChessPiece(side: .black, kind: .pawn),
                captured: nil,
                promotion: nil
            )
        ]

        let enPassants = ChessEngine.legalMoves(on: board, side: .white, history: history)
            .filter(\.isEnPassant)

        #expect(enPassants.count == 1)
        #expect(enPassants.first?.to == ChessSquare(row: 2, col: 5))
    }

    @Test("兵走到底线时升变")
    func promotionIsGenerated() {
        let board = makeBoard([
            (0, 0, ChessPiece(side: .black, kind: .king)),
            (7, 7, ChessPiece(side: .white, kind: .king)),
            (1, 4, ChessPiece(side: .white, kind: .pawn))
        ])

        let promotions = ChessEngine.legalMoves(on: board, side: .white).filter { $0.promotion != nil }

        #expect(promotions.count == 1)
        #expect(promotions.first?.promotion == .queen)
    }

    // MARK: - 对局状态机

    @Test("新开局重置全部状态")
    func newGameResetsState() {
        withCleanSave {
            let viewModel = ChessViewModel()

            viewModel.tap(row: 6, col: 4)
            viewModel.tap(row: 4, col: 4)
            #expect(viewModel.history.count == 1)

            viewModel.newGame()

            #expect(viewModel.sideToMove == .white)
            #expect(viewModel.status == .playing)
            #expect(viewModel.history.isEmpty)
            #expect(viewModel.selected == nil)
            #expect(viewModel.legalTargets.isEmpty)
            #expect(viewModel.errorMessage.isEmpty)
            #expect(viewModel.canUndo == false)
        }
    }

    @Test("点击己方棋子会选中并列出目标格")
    func tapSelectsOwnPieceAndTargets() {
        withCleanSave {
            let viewModel = ChessViewModel()

            viewModel.tap(row: 6, col: 4)

            #expect(viewModel.selected == ChessSquare(row: 6, col: 4))
            #expect(viewModel.isSelected(row: 6, col: 4))
            #expect(viewModel.isTarget(row: 5, col: 4))
            #expect(viewModel.isTarget(row: 4, col: 4))
            #expect(viewModel.legalTargets.count == 2)
        }
    }

    @Test("点击对方棋子会取消选中")
    func tapOnOpponentClearsSelection() {
        withCleanSave {
            let viewModel = ChessViewModel()

            viewModel.tap(row: 6, col: 4)
            #expect(viewModel.selected != nil)

            viewModel.tap(row: 0, col: 0)

            #expect(viewModel.selected == nil)
            #expect(viewModel.legalTargets.isEmpty)
        }
    }

    @Test("选中后走到目标格完成一步棋")
    func tapOnTargetExecutesMove() {
        withCleanSave {
            let viewModel = ChessViewModel()

            viewModel.tap(row: 6, col: 4)
            viewModel.tap(row: 4, col: 4)

            #expect(viewModel.history.count == 1)
            #expect(viewModel.sideToMove == .black)
            #expect(viewModel.piece(row: 4, col: 4) == ChessPiece(side: .white, kind: .pawn))
            #expect(viewModel.piece(row: 6, col: 4) == nil)
            #expect(viewModel.canUndo == true)
        }
    }

    @Test("撤销回退一步棋")
    func undoRevertsLastMove() {
        withCleanSave {
            let viewModel = ChessViewModel()

            viewModel.tap(row: 6, col: 4)
            viewModel.tap(row: 4, col: 4)
            #expect(viewModel.sideToMove == .black)

            viewModel.undo()

            #expect(viewModel.history.isEmpty)
            #expect(viewModel.sideToMove == .white)
            #expect(viewModel.piece(row: 6, col: 4) == ChessPiece(side: .white, kind: .pawn))
            #expect(viewModel.piece(row: 4, col: 4) == nil)
        }
    }

    @Test("没有历史时不可撤销")
    func undoIsDisabledWithoutHistory() {
        withCleanSave {
            let viewModel = ChessViewModel()

            #expect(viewModel.canUndo == false)

            viewModel.undo()

            #expect(viewModel.history.isEmpty)
        }
    }

    @Test("切换对局模式会重开一局")
    func changingModeStartsNewGame() {
        withCleanSave {
            let viewModel = ChessViewModel()

            viewModel.tap(row: 6, col: 4)
            viewModel.tap(row: 4, col: 4)
            #expect(viewModel.history.count == 1)

            viewModel.mode = .humanVsHuman

            #expect(viewModel.history.isEmpty)
            #expect(viewModel.sideToMove == .white)
            #expect(viewModel.status == .playing)
        }
    }

    @Test("状态文案随局面变化")
    func statusTextReflectsState() {
        withCleanSave {
            let viewModel = ChessViewModel()

            #expect(viewModel.statusText == "白方 行棋")
            #expect(viewModel.isAITurn == false)
        }
    }

    @Test("重新创建 ViewModel 会恢复上局状态")
    func newViewModelRestoresSavedGame() {
        withCleanSave {
            let first = ChessViewModel()
            first.tap(row: 6, col: 4)
            first.tap(row: 4, col: 4)

            let second = ChessViewModel()

            #expect(second.history.count == 1)
            #expect(second.sideToMove == .black)
            #expect(second.piece(row: 4, col: 4) == ChessPiece(side: .white, kind: .pawn))
            #expect(second.piece(row: 6, col: 4) == nil)
        }
    }

    @Test("电脑对电脑模式下电脑会自行走子")
    func aiVsAIModePlaysAutomatically() async {
        await withCleanSaveAsync {
            let viewModel = ChessViewModel()

            viewModel.mode = .aiVsAI
            try? await Task.sleep(for: .milliseconds(900))

            #expect(viewModel.history.count == 1)
            #expect(viewModel.sideToMove == .black)
        }
    }

    @Test("人机模式下轮到电脑时电脑会自行走子")
    func humanVsAIModeLetsAIPlayBlack() async {
        await withCleanSaveAsync {
            let viewModel = ChessViewModel()

            viewModel.tap(row: 6, col: 4)
            viewModel.tap(row: 4, col: 4)
            #expect(viewModel.isAITurn == true)

            try? await Task.sleep(for: .milliseconds(900))

            #expect(viewModel.history.count == 2)
            #expect(viewModel.sideToMove == .white)
        }
    }

    @Test("人机模式撤销会回退双方各一步")
    func humanVsAIModeUndoRevertsBothSides() async {
        await withCleanSaveAsync {
            let viewModel = ChessViewModel()

            viewModel.tap(row: 6, col: 4)
            viewModel.tap(row: 4, col: 4)
            try? await Task.sleep(for: .milliseconds(900))
            #expect(viewModel.history.count == 2)

            viewModel.undo()

            #expect(viewModel.history.isEmpty)
            #expect(viewModel.sideToMove == .white)
            #expect(viewModel.piece(row: 6, col: 4) == ChessPiece(side: .white, kind: .pawn))
        }
    }

    // MARK: - 插件生命周期

    @Test("插件元信息稳定")
    func pluginMetadataIsStable() {
        let plugin = ChessPodPlugin()

        #expect(plugin.id == "com.coffic.appfactory.plugin.chess")
        #expect(plugin.order == 880)
        #expect(plugin.name == "国际象棋")
        #expect(plugin.metadata.name == "国际象棋")
        #expect(plugin.metadata.description == "国际象棋：与 AI 或好友对弈，从开局练到残局。")
        #expect(plugin.metadata.category == .general)
        #expect(plugin.metadata.stage == .preview)
        #expect(plugin.metadata.policy == .disabledByDefault)
    }

    @Test("启动后把棋盘视图注入宿主内容区")
    func bootInjectsContentView() throws {
        let kernel = KernelCoreContainer()
        let content = RecordingContentViewProvider()
        try kernel.registerProvider((any ContentViewProviding).self, content)

        try kernel.start(plugins: [ChessPodPlugin(policy: .alwaysOn)])

        #expect(content.lastWrittenView != nil)
    }

    @Test("关闭时清空宿主内容视图")
    func shutdownClearsContentView() throws {
        let kernel = KernelCoreContainer()
        let content = RecordingContentViewProvider()
        try kernel.registerProvider((any ContentViewProviding).self, content)

        try kernel.start(plugins: [ChessPodPlugin(policy: .alwaysOn)])
        try kernel.stop()

        #expect(content.lastWrittenView == nil)
    }

    // MARK: - 辅助

    /// 构造一个 8x8 空棋盘并按给定坐标放置棋子。
    private func makeBoard(_ pieces: [(Int, Int, ChessPiece)]) -> ChessBoard {
        var board = Array(repeating: Array<ChessPiece?>(repeating: nil, count: 8), count: 8)
        for (row, col, piece) in pieces {
            board[row][col] = piece
        }
        return board
    }

    /// 清掉棋局存档，避免测试之间互相污染。
    private func withCleanSave(_ body: () -> Void) {
        let key = "ChessPod.savedGame"
        UserDefaults.standard.removeObject(forKey: key)
        body()
        UserDefaults.standard.removeObject(forKey: key)
    }

    /// 清掉棋局存档的异步版本。
    private func withCleanSaveAsync(_ body: () async -> Void) async {
        let key = "ChessPod.savedGame"
        UserDefaults.standard.removeObject(forKey: key)
        await body()
        UserDefaults.standard.removeObject(forKey: key)
    }
}

/// 记录每一次主内容区写入的替身。
@MainActor
private final class RecordingContentViewProvider: ContentViewProviding {
    private(set) var writtenViews: [AnyView?] = []

    var lastWrittenView: AnyView? {
        writtenViews.last ?? nil
    }

    func setContentView(_ view: AnyView?) {
        writtenViews.append(view)
    }

    func makeContentView() -> AnyView {
        AnyView(EmptyView())
    }
}
