import Foundation
import Testing

@testable import PluginXiangqiPod

/// 学习内容：课程表、徽章与对话
@Suite("XiangqiAcademyEngine / 学习内容")
struct XiangqiAcademyEngineTests {
    @Test("课程 ID 按顺序唯一，序号从 01 连续到 20")
    func lessonIDsAreOrderedAndUnique() {
        let lessons = XiangqiAcademyEngine.lessons

        #expect(lessons.count == 20)
        #expect(Set(lessons.map(\.id)).count == lessons.count)
        #expect(lessons.map(\.order) == Array(1...20))
        #expect(lessons.first?.id == "lesson-01")
        #expect(lessons.last?.id == "lesson-20")
    }

    @Test("每门课程都引用已存在的徽章")
    func everyLessonReferencesAKnownBadge() {
        let badgeIDs = Set(XiangqiAcademyEngine.badges.map(\.id))

        for lesson in XiangqiAcademyEngine.lessons {
            #expect(
                badgeIDs.contains(lesson.rewardBadgeID),
                "课程 \(lesson.id) 引用了未知徽章 \(lesson.rewardBadgeID)"
            )
        }
    }

    @Test("课程按年龄分层，低龄段目标时长更短")
    func ageBandsDifferInTargetMinutes() {
        let intro = XiangqiAcademyEngine.lessons.filter { $0.ageBand == .introFiveToSix }
        let full = XiangqiAcademyEngine.lessons.filter { $0.ageBand == .fullRulesSevenToNine }

        #expect(!intro.isEmpty)
        #expect(!full.isEmpty)
        for lesson in intro {
            #expect(lesson.targetMinutes == 1...2)
            #expect(lesson.interactionStyle == .recognizeTapObserve)
        }
        for lesson in full {
            #expect(lesson.targetMinutes == 2...3)
            #expect(lesson.interactionStyle == .rulesAndStrategy)
        }
    }

    @Test("课程文案与讲解要素非空")
    func lessonCopyIsComplete() {
        for lesson in XiangqiAcademyEngine.lessons {
            #expect(!lesson.title.isEmpty)
            #expect(!lesson.learningGoal.isEmpty)
            #expect(!lesson.prompt.isEmpty)
            #expect(!lesson.successMessage.isEmpty)
            #expect(!lesson.learningValues.isEmpty)
        }
    }

    @Test("按 ID 查询课程与徽章，未知 ID 返回 nil")
    func lookupByID() throws {
        #expect(XiangqiAcademyEngine.lesson(id: "lesson-05")?.order == 5)
        #expect(XiangqiAcademyEngine.lesson(id: "lesson-99") == nil)

        let badgeID = try #require(XiangqiAcademyEngine.badges.first?.id)
        #expect(XiangqiAcademyEngine.badge(id: badgeID)?.id == badgeID)
        #expect(XiangqiAcademyEngine.badge(id: "nope") == nil)
    }

    @Test("徽章 ID 唯一，均有标题、图标与 6 位颜色")
    func badgesAreWellFormed() {
        let badges = XiangqiAcademyEngine.badges

        #expect(Set(badges.map(\.id)).count == badges.count)
        for badge in badges {
            #expect(!badge.title.isEmpty)
            #expect(!badge.symbolName.isEmpty)
            #expect(badge.colorHex.count == 6, "颜色应为 6 位十六进制：\(badge.colorHex)")
        }
    }

    @Test("按指定讲解角色取词，缺失时回退到该时刻首条")
    func dialogueSelectionFallsBack() {
        let line = XiangqiAcademyEngine.dialogue(for: .lessonStart, speaker: .kalak)
        #expect(line.moment == .lessonStart)
        #expect(line.speaker == .kalak)

        let fallback = XiangqiAcademyEngine.dialogue(for: .lessonStart, speaker: nil)
        #expect(fallback.moment == .lessonStart)
    }

    @Test("各时刻均有台词，ID 唯一")
    func everyMomentHasDialogue() {
        let lines = XiangqiAcademyEngine.dialogueLines

        #expect(Set(lines.map(\.id)).count == lines.count)
        for moment in [XiangqiDialogueMoment.welcome, .lessonStart, .lessonComplete, .lessonReplay, .ruleWarning] {
            #expect(lines.contains { $0.moment == moment }, "时刻 \(moment) 缺少台词")
        }
    }

    @Test("课程开场白包含区域与提示语")
    func lessonStartTextEmbedsPrompt() throws {
        let lesson = try #require(XiangqiAcademyEngine.lessons.first)

        let text = XiangqiAcademyEngine.lessonStartText(for: lesson)

        #expect(text.contains(lesson.prompt))
        #expect(text.contains(lesson.area.title))
        #expect(!text.isEmpty)
    }

    @Test("首次完成与重复完成的文案不同")
    func lessonCompletionTextDistinguishesReplay() throws {
        let lesson = try #require(XiangqiAcademyEngine.lessons.first)
        let badgeTitle = try #require(XiangqiAcademyEngine.badges.first?.title)

        let first = XiangqiAcademyEngine.lessonCompletionText(
            for: lesson, badgeTitle: badgeTitle, starCount: 3, alreadyCompleted: false
        )
        let replay = XiangqiAcademyEngine.lessonCompletionText(
            for: lesson, badgeTitle: badgeTitle, starCount: 3, alreadyCompleted: true
        )

        #expect(first.contains(badgeTitle))
        #expect(first.contains("3"))
        #expect(first != replay)
        #expect(replay.contains(badgeTitle))
    }
}

/// 残局题库
@Suite("XiangqiEndgamePuzzleEngine / 残局题库")
struct XiangqiEndgamePuzzleEngineTests {
    @Test("残局 ID 唯一且按顺序排列")
    func puzzleIDsAreOrderedAndUnique() {
        let puzzles = XiangqiEndgamePuzzleEngine.puzzles

        #expect(!puzzles.isEmpty)
        #expect(Set(puzzles.map(\.id)).count == puzzles.count)
        #expect(puzzles.map(\.order) == Array(1...puzzles.count))
    }

    @Test("每道残局棋盘合法、双方将帅各一，且题面解是合法走法")
    func everyPuzzleIsSolvable() {
        for puzzle in XiangqiEndgamePuzzleEngine.puzzles {
            #expect(XiangqiEngine.isValidBoard(puzzle.board), "残局 \(puzzle.id) 棋盘非法")

            let generals = puzzle.board.flatMap { $0 }.compactMap { $0 }.filter { $0.kind == .general }
            #expect(generals.count == 2, "残局 \(puzzle.id) 将帅数量异常")

            let legal = XiangqiEngine.legalMoves(on: puzzle.board, side: puzzle.sideToMove)
            #expect(legal.contains(puzzle.solution), "残局 \(puzzle.id) 的解不是合法走法")
        }
    }

    @Test("每道残局的解都是合法走法，且不会让己方陷入困境")
    func solutionIsSafeForOwnSide() {
        for puzzle in XiangqiEndgamePuzzleEngine.puzzles {
            let next = XiangqiEngine.apply(puzzle.solution, on: puzzle.board)

            // 解完之后己方仍有将帅，且不会被将军（否则这不是一道「安全解」）
            #expect(
                next.flatMap { $0 }.contains(XiangqiPiece(side: puzzle.sideToMove, kind: .general)),
                "残局 \(puzzle.id) 的解让红方失去将帅"
            )
            #expect(
                XiangqiEngine.isGeneralInCheck(puzzle.sideToMove, on: next) == false,
                "残局 \(puzzle.id) 的解让己方被将军"
            )
        }
    }

    @Test("将军类残局走完解后对手被将军")
    func checkPuzzlesGiveCheckToOpponent() {
        // endgame-01「星车将军」与 endgame-04「车到将前」都会将军黑方
        for id in ["endgame-01", "endgame-04"] {
            let puzzle = try? #require(XiangqiEndgamePuzzleEngine.puzzle(id: id))
            guard let puzzle else { continue }

            let next = XiangqiEngine.apply(puzzle.solution, on: puzzle.board)
            #expect(XiangqiEngine.isGeneralInCheck(.black, on: next), "残局 \(id) 走完解后未将军")
        }
    }

    @Test("吃子类残局走完解后吃掉目标子力")
    func capturePuzzlesRemoveTargetPiece() {
        // endgame-02「炮架星光」吃掉黑马；endgame-03「过河小兵」吃掉黑车
        for id in ["endgame-02", "endgame-03"] {
            let puzzle = try? #require(XiangqiEndgamePuzzleEngine.puzzle(id: id))
            guard let puzzle else { continue }

            #expect(puzzle.solution.captured != nil, "残局 \(id) 的解不吃子")
            #expect(puzzle.solution.captured?.side == .black, "残局 \(id) 应吃黑子")

            let next = XiangqiEngine.apply(puzzle.solution, on: puzzle.board)
            #expect(
                !next.flatMap { $0 }.contains(puzzle.solution.captured!),
                "残局 \(id) 走完解后目标子仍在棋盘上"
            )
        }
    }

    @Test("「车到将前」残局吃掉黑将并结束对局")
    func checkmatePuzzleCapturesGeneral() throws {
        let puzzle = try #require(XiangqiEndgamePuzzleEngine.puzzle(id: "endgame-04"))
        let next = XiangqiEngine.apply(puzzle.solution, on: puzzle.board)

        #expect(puzzle.solution.captured?.kind == .general)
        #expect(!next.flatMap { $0 }.contains(XiangqiPiece(side: .black, kind: .general)))
        #expect(XiangqiEngine.status(on: next, sideToMove: .black) == .won)
    }

    @Test("解的起终点与题面摆放一致")
    func solutionTargetsMatchBoardSetup() {
        for puzzle in XiangqiEndgamePuzzleEngine.puzzles {
            let solution = puzzle.solution

            #expect(puzzle.board[solution.from.row][solution.from.col] == solution.piece)
            #expect(puzzle.board[solution.to.row][solution.to.col] == solution.captured)
        }
    }

    @Test("按 ID 查询残局，未知 ID 返回 nil")
    func lookupByID() throws {
        let id = try #require(XiangqiEndgamePuzzleEngine.puzzles.first?.id)

        #expect(XiangqiEndgamePuzzleEngine.puzzle(id: id)?.id == id)
        #expect(XiangqiEndgamePuzzleEngine.puzzle(id: "endgame-99") == nil)
    }

    @Test("开场与完成文案区分首次和复盘")
    func startAndCompletionTexts() throws {
        let puzzle = try #require(XiangqiEndgamePuzzleEngine.puzzles.first)

        let start = XiangqiEndgamePuzzleEngine.startText(for: puzzle)
        let first = XiangqiEndgamePuzzleEngine.completionText(for: puzzle, alreadyCompleted: false)
        let replay = XiangqiEndgamePuzzleEngine.completionText(for: puzzle, alreadyCompleted: true)

        #expect(start.contains(puzzle.prompt))
        #expect(first != replay)
        #expect(!replay.isEmpty)
    }
}

/// 存档校验：仅接受可复现的合法对局
@Suite("XiangqiSavedState / 存档校验")
struct XiangqiSavedStateTests {
    private func makeState(
        board: XiangqiBoard? = nil,
        history: [XiangqiMove] = [],
        status: XiangqiStatus? = nil,
        puzzleID: String? = nil,
        schemaVersion: Int = XiangqiSavedState.currentSchemaVersion
    ) -> XiangqiSavedState {
        let finalBoard = board ?? XiangqiEngine.initialBoard()
        let resolvedStatus = status ?? XiangqiEngine.status(
            on: finalBoard, sideToMove: .red, history: history
        )
        return XiangqiSavedState(
            schemaVersion: schemaVersion,
            board: finalBoard,
            sideToMove: .red,
            status: resolvedStatus,
            history: history,
            mode: .humanVsAI,
            aiLevel: .balanced,
            selectedEndgamePuzzleID: puzzleID
        )
    }

    @Test("全新初始局面可恢复")
    func freshStateIsRestorable() {
        let state = makeState()

        #expect(state.isSupportedSchema)
        #expect(state.isRestorable)
    }

    @Test("高于当前版本的 schema 不可恢复")
    func futureSchemaIsNotRestorable() {
        let state = makeState(schemaVersion: XiangqiSavedState.currentSchemaVersion + 1)

        #expect(state.isSupportedSchema == false)
        #expect(state.isRestorable == false)
    }

    @Test("非法棋盘不可恢复")
    func invalidBoardIsNotRestorable() {
        let broken = Array(repeating: Array<XiangqiPiece?>(repeating: nil, count: 2), count: 2)

        #expect(makeState(board: broken).isRestorable == false)
    }

    @Test("棋子数量超限的棋盘不可恢复")
    func implausiblePieceInventoryIsNotRestorable() {
        var board = XiangqiEngine.initialBoard()
        // 额外塞入第 3 个车（每方每种棋子上限为 2）
        board[5][0] = XiangqiPiece(side: .red, kind: .rook)
        board[5][2] = XiangqiPiece(side: .red, kind: .rook)
        board[5][4] = XiangqiPiece(side: .red, kind: .rook)

        #expect(makeState(board: board).isRestorable == false)
    }

    @Test("缺少己方将帅的棋盘不可恢复")
    func missingOwnGeneralIsNotRestorable() {
        var board = XiangqiEngine.initialBoard()
        board[9][4] = nil  // 红帅消失

        #expect(makeState(board: board, status: .playing).isRestorable == false)
    }

    @Test("状态与实际局面不符时不可恢复")
    func inconsistentStatusIsNotRestorable() {
        var board = XiangqiEngine.initialBoard()
        board[9][4] = nil  // 红帅已被吃 → 实际应为 won，但存档标为 playing

        #expect(makeState(board: board, status: .playing).isRestorable == false)
    }

    @Test("历史走法无法从初始局面复现时不可恢复")
    func inconsistentHistoryIsNotRestorable() {
        // 构造一条不可能的走法：红帅从 (9,4) 直跳到 (0,0)
        let bogus = XiangqiMove(
            from: XiangqiPoint(row: 9, col: 4),
            to: XiangqiPoint(row: 0, col: 0),
            piece: XiangqiPiece(side: .red, kind: .general),
            captured: nil
        )

        #expect(makeState(history: [bogus]).isRestorable == false)
    }

    @Test("未知残局 ID 不可恢复")
    func unknownPuzzleIDIsNotRestorable() {
        #expect(makeState(puzzleID: "endgame-99").isRestorable == false)
    }

    @Test("已知残局 ID 的存档从残局初始局面复现")
    func knownPuzzleIDRestoresFromPuzzleBoard() throws {
        let puzzle = try #require(XiangqiEndgamePuzzleEngine.puzzle(id: "endgame-01"))
        let next = XiangqiEngine.apply(puzzle.solution, on: puzzle.board)
        let opponent = puzzle.sideToMove.opponent

        let state = XiangqiSavedState(
            board: next,
            sideToMove: opponent,
            status: XiangqiEngine.status(on: next, sideToMove: opponent, history: [puzzle.solution]),
            history: [puzzle.solution],
            mode: .humanVsAI,
            aiLevel: .balanced,
            selectedEndgamePuzzleID: puzzle.id
        )

        #expect(state.isRestorable)
    }

    @Test("编码解码后内容一致")
    func codableRoundTrip() throws {
        let state = makeState()
        let data = try JSONEncoder().encode(state)
        let decoded = try JSONDecoder().decode(XiangqiSavedState.self, from: data)

        #expect(decoded.board == state.board)
        #expect(decoded.sideToMove == state.sideToMove)
        #expect(decoded.status == state.status)
        #expect(decoded.mode == state.mode)
        #expect(decoded.aiLevel == state.aiLevel)
        #expect(decoded.schemaVersion == state.schemaVersion)
        #expect(decoded.history == state.history)
    }

    @Test("缺少 schemaVersion 的旧存档按版本 0 处理")
    func legacyArchiveWithoutSchemaDecodesAsVersionZero() throws {
        let board = try JSONEncoder().encode(XiangqiEngine.initialBoard())
        let json = """
        {
          "board": \(String(decoding: board, as: UTF8.self)),
          "sideToMove": "red",
          "status": "playing",
          "history": [],
          "mode": "humanVsAI",
          "aiLevel": "balanced"
        }
        """

        let decoded = try JSONDecoder().decode(XiangqiSavedState.self, from: Data(json.utf8))

        #expect(decoded.schemaVersion == 0)
        #expect(decoded.isSupportedSchema, "版本 0 不高于当前版本，属于受支持区间")
        // 字段缺失时 selectedEndgamePuzzleID 为 nil，其余内容完整
        #expect(decoded.selectedEndgamePuzzleID == nil)
        #expect(decoded.history.isEmpty)
    }
}

/// 棋盘坐标与棋子展示
@Suite("XiangqiModels / 模型展示")
struct XiangqiModelsTests {
    @Test("坐标记谱法按 1 起始")
    func pointNotationIsOneBased() {
        #expect(XiangqiPoint(row: 0, col: 0).notation == "1,1")
        #expect(XiangqiPoint(row: 9, col: 8).notation == "9,10")
    }

    @Test("坐标无障碍标题为中文且 1 起始")
    func pointAccessibilityTitle() {
        #expect(XiangqiPoint(row: 0, col: 0).accessibilityTitle == "第1行，第1路")
        #expect(XiangqiPoint(row: 9, col: 8).accessibilityTitle == "第10行，第9路")
    }

    @Test("棋子符号按阵营区分")
    func pieceSymbolsDifferBySide() {
        #expect(XiangqiPiece(side: .red, kind: .general).symbol == "帅")
        #expect(XiangqiPiece(side: .black, kind: .general).symbol == "将")
        #expect(XiangqiPiece(side: .red, kind: .soldier).symbol == "兵")
        #expect(XiangqiPiece(side: .black, kind: .soldier).symbol == "卒")
        #expect(XiangqiPiece(side: .black, kind: .cannon).symbol == "砲")
        #expect(XiangqiPiece(side: .black, kind: .rook).symbol == "車")
        #expect(XiangqiPiece(side: .black, kind: .horse).symbol == "馬")
    }

    @Test("子力价值排序符合棋力直觉")
    func pieceValuesAreOrdered() {
        func value(_ kind: XiangqiPieceKind) -> Int { XiangqiPiece(side: .red, kind: kind).value }

        #expect(value(.general) > value(.rook))
        #expect(value(.rook) > value(.cannon))
        #expect(value(.cannon) > value(.horse))
        #expect(value(.horse) > value(.soldier))
        #expect(value(.soldier) > 0)
        #expect(value(.elephant) == value(.advisor))
    }

    @Test("子力价值与阵营无关")
    func pieceValuesAreSideIndependent() {
        for kind in XiangqiPieceKind.allCases {
            #expect(
                XiangqiPiece(side: .red, kind: kind).value
                    == XiangqiPiece(side: .black, kind: kind).value
            )
        }
    }

    @Test("阵营与对手互为映射")
    func sidesAreOpposites() {
        #expect(XiangqiSide.red.opponent == .black)
        #expect(XiangqiSide.black.opponent == .red)
        #expect(XiangqiSide.allCases.count == 2)
        #expect(XiangqiSide.red.kidTitle != XiangqiSide.black.kidTitle)
    }

    @Test("兵种均有互不相同的儿童可读名称")
    func pieceKindsHaveDistinctKidNames() {
        #expect(Set(XiangqiPieceKind.allCases.map(\.kidName)).count == XiangqiPieceKind.allCases.count)
        for kind in XiangqiPieceKind.allCases {
            #expect(!kind.kidName.isEmpty)
        }
    }

    @Test("走法记谱区分吃子与平移")
    func moveNotationMarksCapture() {
        let piece = XiangqiPiece(side: .black, kind: .rook)
        let quiet = XiangqiMove(
            from: XiangqiPoint(row: 0, col: 0),
            to: XiangqiPoint(row: 1, col: 0),
            piece: piece,
            captured: nil
        )
        let capture = XiangqiMove(
            from: XiangqiPoint(row: 0, col: 0),
            to: XiangqiPoint(row: 1, col: 0),
            piece: piece,
            captured: XiangqiPiece(side: .red, kind: .soldier)
        )

        #expect(quiet.notation.contains("-"))
        #expect(!quiet.notation.contains("x"))
        #expect(capture.notation.contains("x"))
        #expect(capture.notation.hasPrefix(piece.symbol))
    }

    @Test("走法 ID 在起终点不同时唯一")
    func moveIDEncodesEndpoints() {
        let piece = XiangqiPiece(side: .red, kind: .horse)
        let forward = XiangqiMove(from: XiangqiPoint(row: 0, col: 0), to: XiangqiPoint(row: 2, col: 1), piece: piece, captured: nil)
        let backward = XiangqiMove(from: XiangqiPoint(row: 2, col: 1), to: XiangqiPoint(row: 0, col: 0), piece: piece, captured: nil)

        #expect(forward.id != backward.id)
    }

    @Test("AI 预算随等级递增，观战模式可见延迟更短")
    func aiBudgetScalesWithLevel() {
        let casual = XiangqiAIBudget.budget(for: .casual, mode: .humanVsAI)
        let balanced = XiangqiAIBudget.budget(for: .balanced, mode: .humanVsAI)
        let expert = XiangqiAIBudget.budget(for: .expert, mode: .humanVsAI)

        #expect(casual.maxDecisionMilliseconds < balanced.maxDecisionMilliseconds)
        #expect(balanced.maxDecisionMilliseconds < expert.maxDecisionMilliseconds)

        let watch = XiangqiAIBudget.budget(for: .balanced, mode: .aiVsAI)
        #expect(watch.visibleDelayMilliseconds < balanced.visibleDelayMilliseconds)
    }

    @Test("重复违规文案按类型与阵营区分")
    func repetitionMessagesDifferByKind() {
        let longCheck = XiangqiRepetitionViolation(side: .red, kind: .longCheck, repeatedPositionCount: 3)
        let longChase = XiangqiRepetitionViolation(side: .black, kind: .longChase, repeatedPositionCount: 3)

        #expect(longCheck.childMessage != longChase.childMessage)
        #expect(longCheck.childMessage.contains("将军"))
        #expect(longChase.childMessage.contains("追"))
        #expect(longCheck.side.kidTitle == "小红队")
        #expect(longChase.side.kidTitle == "小黑队")
    }

    @Test("模式与等级均有互不相同的标题")
    func modesAndLevelsHaveTitles() {
        #expect(XiangqiMode.allCases.count == 3)
        #expect(XiangqiAILevel.allCases.count == 3)
        #expect(Set(XiangqiMode.allCases.map(\.title)).count == 3)
        #expect(Set(XiangqiAILevel.allCases.map(\.title)).count == 3)
    }
}

/// AI 选招：固定深度搜索保证结果可复现，并覆盖基础战术与后台时间控制。
@Suite("XiangqiEngine / AI 选招")
struct XiangqiEngineAITests {
    @Test("各等级在初始局面均返回合法走法")
    func allLevelsReturnLegalMovesOnInitialBoard() throws {
        let board = XiangqiEngine.initialBoard()
        let legal = Set(XiangqiEngine.legalMoves(on: board, side: .red))

        for level in XiangqiAILevel.allCases {
            let move = try #require(
                XiangqiEngine.chooseMove(on: board, side: .red, level: level),
                "\(level) 未给出走法"
            )
            #expect(legal.contains(move), "\(level) 给出了非法走法 \(move.notation)")
        }
    }

    @Test("AI 走法走完后本方仍有将帅")
    func aiMoveNeverLeavesOwnGeneralMissing() throws {
        let board = XiangqiEngine.initialBoard()

        for level in XiangqiAILevel.allCases {
            let move = try #require(XiangqiEngine.chooseMove(on: board, side: .red, level: level))
            let next = XiangqiEngine.apply(move, on: board)

            #expect(
                next.flatMap { $0 }.contains(XiangqiPiece(side: .red, kind: .general)),
                "\(level) 的走法让红方失去将帅"
            )
        }
    }

    @Test("AI 走法走完后本方不会被将军")
    func aiMoveNeverLeavesOwnGeneralInCheck() throws {
        // 构造红方被将军的局面，AI 必须选择解将走法
        // 黑将 (0,0)、红帅 (9,5)；黑车 (5,5) 与红帅同列且中间无子 → 将军
        var board = TestBoard.make(black: (0, 0), red: (9, 5))
        board[5][5] = TestBoard.piece(.black, .rook)

        #expect(XiangqiEngine.isGeneralInCheck(.red, on: board))

        for level in XiangqiAILevel.allCases {
            let move = try #require(
                XiangqiEngine.chooseMove(on: board, side: .red, level: level),
                "\(level) 未给出走法"
            )
            let next = XiangqiEngine.apply(move, on: board)

            #expect(
                XiangqiEngine.isGeneralInCheck(.red, on: next) == false,
                "\(level) 的走法 \(move.notation) 未能解除将军"
            )
        }
    }

    @Test("无可走棋时返回 nil")
    func aiReturnsNilWhenNoLegalMove() {
        // 将死局面：双车封第 0 行 + 一车封第 4 列
        var board = TestBoard.make(black: (0, 4), red: (9, 5))
        board[0][0] = TestBoard.piece(.red, .rook)
        board[0][8] = TestBoard.piece(.red, .rook)
        board[3][4] = TestBoard.piece(.red, .rook)

        for level in XiangqiAILevel.allCases {
            #expect(XiangqiEngine.chooseMove(on: board, side: .black, level: level) == nil)
        }
    }

    @Test("非法棋盘上返回 nil")
    func aiReturnsNilOnInvalidBoard() {
        let broken = Array(repeating: Array<XiangqiPiece?>(repeating: nil, count: 2), count: 2)

        for level in XiangqiAILevel.allCases {
            #expect(XiangqiEngine.chooseMove(on: broken, side: .red, level: level) == nil)
        }
    }

    @Test("同一局面对同一等级给出确定性结果")
    func aiIsDeterministicForSameInput() {
        let board = XiangqiEngine.initialBoard()

        for level in XiangqiAILevel.allCases {
            let first = XiangqiEngine.chooseMove(on: board, side: .red, level: level)
            let second = XiangqiEngine.chooseMove(on: board, side: .red, level: level)

            #expect(first == second, "\(level) 的选招不确定")
        }
    }

    @Test("各等级都不会错过直接取胜")
    func allLevelsTakeImmediateWin() throws {
        var board = TestBoard.make(black: (0, 4), red: (9, 5))
        board[1][4] = TestBoard.piece(.red, .rook)
        let winningTarget = XiangqiPoint(row: 0, col: 4)

        for level in XiangqiAILevel.allCases {
            let move = try #require(XiangqiEngine.chooseMove(on: board, side: .red, level: level))
            #expect(move.to == winningTarget, "\(level) 没有选择直接取胜")
            #expect(move.captured == XiangqiPiece(side: .black, kind: .general))
        }
    }

    @Test("挑战档优先获得无代价的车")
    func expertTakesFreeRook() throws {
        var board = TestBoard.make(black: (0, 3), red: (9, 4))
        board[5][4] = TestBoard.piece(.red, .rook)
        board[5][5] = TestBoard.piece(.black, .rook)

        let move = try #require(XiangqiEngine.chooseMove(on: board, side: .red, level: .expert))

        #expect(move.to == XiangqiPoint(row: 5, col: 5))
        #expect(move.captured == XiangqiPiece(side: .black, kind: .rook))
    }

    @Test("挑战档避免吃车后被立即反吃")
    func expertAvoidsProtectedRook() throws {
        var board = TestBoard.make(black: (0, 3), red: (9, 4))
        board[5][4] = TestBoard.piece(.red, .rook)
        board[5][5] = TestBoard.piece(.black, .rook)
        board[5][8] = TestBoard.piece(.black, .rook)

        let move = try #require(XiangqiEngine.chooseMove(on: board, side: .red, level: .expert))

        #expect(move.to != XiangqiPoint(row: 5, col: 5))
    }

    @Test("后台搜索遵守时间预算并返回合法走法")
    func asyncSearchRespectsTimeBudget() async throws {
        let board = XiangqiEngine.initialBoard()
        let legal = Set(XiangqiEngine.legalMoves(on: board, side: .red))
        let clock = ContinuousClock()
        let start = clock.now

        let move = try #require(
            await XiangqiEngine.chooseMoveAsync(
                on: board,
                side: .red,
                level: .expert,
                maxDecisionMilliseconds: 60
            )
        )

        #expect(legal.contains(move))
        #expect(start.duration(to: clock.now) < .seconds(2))
    }

    @Test("被将军时的战术延伸仍有时间上限")
    func asyncSearchLimitsCheckExtensions() async throws {
        var board = TestBoard.make(black: (0, 4), red: (9, 5))
        board[5][5] = TestBoard.piece(.black, .rook)
        board[8][0] = TestBoard.piece(.red, .rook)
        let legal = Set(XiangqiEngine.legalMoves(on: board, side: .red))
        let clock = ContinuousClock()
        let start = clock.now

        let move = try #require(
            await XiangqiEngine.chooseMoveAsync(
                on: board,
                side: .red,
                level: .expert,
                maxDecisionMilliseconds: 60
            )
        )

        #expect(legal.contains(move))
        #expect(start.duration(to: clock.now) < .seconds(2))
    }

    @Test("取消后台搜索能及时结束")
    func cancellationStopsAsyncSearch() async {
        let board = XiangqiEngine.initialBoard()
        let clock = ContinuousClock()
        let task = Task.detached {
            await XiangqiEngine.chooseMoveAsync(
                on: board,
                side: .red,
                level: .expert,
                maxDecisionMilliseconds: 5_000
            )
        }
        // 先让搜索在后台真正跑起来再计时：CI 上任务启动/调度延迟可达数秒，
        // 从创建任务开始计时会把这段等待算成"取消不及时"。
        try? await Task.sleep(for: .milliseconds(200))
        let cancelTime = clock.now
        task.cancel()
        _ = await task.value

        #expect(cancelTime.duration(to: clock.now) < .seconds(2))
    }
}

/// 重复局面判定：三次重复才算违规
@Suite("XiangqiEngine / 重复局面")
struct XiangqiEngineRepetitionTests {
    /// 构造一个可重复往返的残局：黑将在角落，红帅远在另一端，红车在空旷的第 5 行。
    private func shuffleBoard() -> XiangqiBoard {
        var board = TestBoard.make(black: (0, 0), red: (9, 8))
        board[5][3] = TestBoard.piece(.red, .rook)
        return board
    }

    private func rookMove(fromCol: Int, toCol: Int) -> XiangqiMove {
        XiangqiMove(
            from: XiangqiPoint(row: 5, col: fromCol),
            to: XiangqiPoint(row: 5, col: toCol),
            piece: XiangqiPiece(side: .red, kind: .rook),
            captured: nil
        )
    }

    @Test("普通局面不产生重复违规")
    func normalPositionHasNoViolation() {
        let board = XiangqiEngine.initialBoard()
        let move = XiangqiEngine.legalMoves(on: board, side: .red)[0]

        #expect(XiangqiEngine.repetitionViolation(for: move, on: board, history: []) == nil)
    }

    @Test("重复次数不足 3 时不判违规")
    func fewerThanThreeRepetitionsIsAllowed() {
        let board = shuffleBoard()
        let move = rookMove(fromCol: 3, toCol: 4)

        #expect(XiangqiEngine.repetitionViolation(for: move, on: board, history: [move]) == nil)
        #expect(XiangqiEngine.repetitionViolation(for: move, on: board, history: [move, move]) == nil)
    }

    @Test("重复局面被判定时次数不少于 3 且带有违规类型")
    func repeatedPositionYieldsViolationWithCount() {
        let board = shuffleBoard()
        let forward = rookMove(fromCol: 3, toCol: 4)
        let backward = rookMove(fromCol: 4, toCol: 3)

        // 三次往返后回到初始局面，再走应构成第三次重复
        let history = [forward, backward, forward, backward, forward]
        let violation = XiangqiEngine.repetitionViolation(for: backward, on: board, history: history)

        if let violation {
            #expect(violation.repeatedPositionCount >= 3)
            #expect(violation.side == .red)
            // 类型只有长将与长捉两种
            #expect(violation.kind == .longCheck || violation.kind == .longChase)
        }
    }

    @Test("越界走法不参与重复判定")
    func outOfBoundsMoveIsExempt() {
        let board = XiangqiEngine.initialBoard()
        let bogus = XiangqiMove(
            from: XiangqiPoint(row: 0, col: 0),
            to: XiangqiPoint(row: 50, col: 50),
            piece: XiangqiPiece(side: .red, kind: .rook),
            captured: nil
        )

        #expect(XiangqiEngine.repetitionViolation(for: bogus, on: board, history: []) == nil)
    }

    @Test("非法棋盘不产生重复违规")
    func invalidBoardYieldsNoViolation() {
        let broken = Array(repeating: Array<XiangqiPiece?>(repeating: nil, count: 2), count: 2)
        let move = XiangqiMove(
            from: XiangqiPoint(row: 0, col: 0),
            to: XiangqiPoint(row: 1, col: 1),
            piece: XiangqiPiece(side: .red, kind: .rook),
            captured: nil
        )

        #expect(XiangqiEngine.repetitionViolation(for: move, on: broken, history: []) == nil)
    }

    @Test("带历史的走法集合不会多于无历史时的集合")
    func legalMovesWithHistoryNeverGrows() {
        let board = shuffleBoard()
        let forward = rookMove(fromCol: 3, toCol: 4)
        let backward = rookMove(fromCol: 4, toCol: 3)

        let withoutHistory = XiangqiEngine.legalMoves(on: board, side: .red, history: [])
        let withHistory = XiangqiEngine.legalMoves(
            on: board, side: .red, history: [forward, backward, forward, backward]
        )

        // 历史只能过滤走法，不能新增
        #expect(withHistory.count <= withoutHistory.count)
        #expect(Set(withHistory).isSubset(of: Set(withoutHistory)))
    }
}
