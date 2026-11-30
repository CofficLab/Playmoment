import Foundation

enum XiangqiEndgamePuzzleEngine {
    static let puzzles: [XiangqiEndgamePuzzle] = [
        puzzle(
            1,
            "星车将军",
            .fullRulesSevenToNine,
            "用车找到将军路线",
            "让车走到星光正中。",
            "星车照亮了将军路线。",
            board: board { board in
                board[0][4] = XiangqiPiece(side: .black, kind: .general)
                board[9][4] = XiangqiPiece(side: .red, kind: .general)
                board[5][4] = XiangqiPiece(side: .red, kind: .soldier)
                board[1][3] = XiangqiPiece(side: .red, kind: .rook)
            },
            solution: XiangqiMove(
                from: XiangqiPoint(row: 1, col: 3),
                to: XiangqiPoint(row: 1, col: 4),
                piece: XiangqiPiece(side: .red, kind: .rook),
                captured: nil
            )
        ),
        puzzle(
            2,
            "炮架星光",
            .fullRulesSevenToNine,
            "找到炮架并吃子",
            "数一数中间是不是一颗棋。",
            "星炮找到了正确炮架。",
            board: board { board in
                board[0][4] = XiangqiPiece(side: .black, kind: .general)
                board[9][4] = XiangqiPiece(side: .red, kind: .general)
                board[5][4] = XiangqiPiece(side: .red, kind: .soldier)
                board[7][1] = XiangqiPiece(side: .red, kind: .cannon)
                board[5][1] = XiangqiPiece(side: .red, kind: .soldier)
                board[2][1] = XiangqiPiece(side: .black, kind: .horse)
            },
            solution: XiangqiMove(
                from: XiangqiPoint(row: 7, col: 1),
                to: XiangqiPoint(row: 2, col: 1),
                piece: XiangqiPiece(side: .red, kind: .cannon),
                captured: XiangqiPiece(side: .black, kind: .horse)
            )
        ),
        puzzle(
            3,
            "过河小兵",
            .fullRulesSevenToNine,
            "使用过河兵吃子",
            "让过河兵向前找机会。",
            "小兵勇敢又安全。",
            board: board { board in
                board[0][4] = XiangqiPiece(side: .black, kind: .general)
                board[9][4] = XiangqiPiece(side: .red, kind: .general)
                board[5][4] = XiangqiPiece(side: .red, kind: .soldier)
                board[4][6] = XiangqiPiece(side: .red, kind: .soldier)
                board[3][6] = XiangqiPiece(side: .black, kind: .rook)
            },
            solution: XiangqiMove(
                from: XiangqiPoint(row: 4, col: 6),
                to: XiangqiPoint(row: 3, col: 6),
                piece: XiangqiPiece(side: .red, kind: .soldier),
                captured: XiangqiPiece(side: .black, kind: .rook)
            )
        ),
        puzzle(
            4,
            "车到将前",
            .fullRulesSevenToNine,
            "观察一步结束局面",
            "让车走到将前。",
            "小车完成了关键一步。",
            board: board { board in
                board[0][4] = XiangqiPiece(side: .black, kind: .general)
                board[9][4] = XiangqiPiece(side: .red, kind: .general)
                board[5][4] = XiangqiPiece(side: .red, kind: .soldier)
                board[1][4] = XiangqiPiece(side: .red, kind: .rook)
            },
            solution: XiangqiMove(
                from: XiangqiPoint(row: 1, col: 4),
                to: XiangqiPoint(row: 0, col: 4),
                piece: XiangqiPiece(side: .red, kind: .rook),
                captured: XiangqiPiece(side: .black, kind: .general)
            )
        )
    ]

    static func puzzle(id: String) -> XiangqiEndgamePuzzle? {
        puzzles.first { $0.id == id }
    }

    static func startText(for puzzle: XiangqiEndgamePuzzle) -> String {
        "卡拉克：星河残局台准备好了。 \(puzzle.prompt)"
    }

    static func completionText(for puzzle: XiangqiEndgamePuzzle, alreadyCompleted: Bool) -> String {
        alreadyCompleted ? "星星裁判：这题已经点亮，可以再观察一次。" : "卡拉克：\(puzzle.successMessage) 收到1颗星。"
    }

    private static func puzzle(
        _ order: Int,
        _ title: String,
        _ ageBand: XiangqiAcademyAgeBand,
        _ learningGoal: String,
        _ prompt: String,
        _ successMessage: String,
        board: XiangqiBoard,
        solution: XiangqiMove
    ) -> XiangqiEndgamePuzzle {
        XiangqiEndgamePuzzle(
            id: "endgame-\(String(format: "%02d", order))",
            order: order,
            title: title,
            ageBand: ageBand,
            learningGoal: learningGoal,
            prompt: prompt,
            successMessage: successMessage,
            board: board,
            sideToMove: .red,
            solution: solution
        )
    }

    private static func board(_ configure: (inout XiangqiBoard) -> Void) -> XiangqiBoard {
        var board = Array(repeating: Array<XiangqiPiece?>(repeating: nil, count: 9), count: 10)
        configure(&board)
        return board
    }
}
