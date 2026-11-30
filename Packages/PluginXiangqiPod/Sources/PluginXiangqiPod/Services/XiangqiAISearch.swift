import Foundation

enum XiangqiAISearch {
    private static let mateScore = 1_000_000

    private struct Configuration {
        let maxDepth: Int
        let quiescenceDepth: Int
        let mistakeWindow: Int
        let mistakeCandidates: Int

        static func make(level: XiangqiAILevel, maxDepth: Int, allowsTacticalExtensions: Bool) -> Configuration {
            switch level {
            case .casual:
                Configuration(maxDepth: maxDepth, quiescenceDepth: allowsTacticalExtensions ? 2 : 0, mistakeWindow: 360, mistakeCandidates: 5)
            case .balanced:
                Configuration(maxDepth: maxDepth, quiescenceDepth: allowsTacticalExtensions ? 3 : 0, mistakeWindow: 0, mistakeCandidates: 1)
            case .expert:
                Configuration(maxDepth: maxDepth, quiescenceDepth: allowsTacticalExtensions ? 4 : 0, mistakeWindow: 0, mistakeCandidates: 1)
            }
        }
    }

    private struct ScoredMove {
        let move: XiangqiMove
        let score: Int
    }

    private struct PositionKey: Hashable {
        let board: XiangqiBoard
        let side: XiangqiSide
    }

    private enum Bound {
        case exact
        case lower
        case upper
    }

    private struct TranspositionEntry {
        let depth: Int
        let score: Int
        let bound: Bound
        let bestMove: XiangqiMove?
    }

    static func chooseMove(
        on board: XiangqiBoard,
        side: XiangqiSide,
        level: XiangqiAILevel,
        history: [XiangqiMove],
        maxDepth: Int,
        timeLimitMilliseconds: Int?
    ) -> XiangqiMove? {
        guard XiangqiEngine.isValidBoard(board) else { return nil }
        let moves = XiangqiEngine.legalMoves(on: board, side: side, history: history)
        guard !moves.isEmpty else { return nil }
        let deadline = timeLimitMilliseconds.map {
            ContinuousClock.now.advanced(by: .milliseconds(max(1, $0)))
        }
        var search = Search(
            configuration: Configuration.make(level: level, maxDepth: maxDepth, allowsTacticalExtensions: timeLimitMilliseconds != nil),
            deadline: deadline,
            rootHistoryCount: history.count
        )
        return search.bestMove(on: board, side: side, moves: moves)
    }

    private struct Search {
        let configuration: Configuration
        let deadline: ContinuousClock.Instant?
        let rootHistoryCount: Int
        var transpositionTable: [PositionKey: TranspositionEntry] = [:]
        var historyHeuristic: [String: Int] = [:]
        var visited: Set<PositionKey> = []
        var nodes = 0
        var stopped = false

        mutating func bestMove(on board: XiangqiBoard, side: XiangqiSide, moves: [XiangqiMove]) -> XiangqiMove? {
            visited = [PositionKey(board: board, side: side)]
            var rootMoves = orderedMoves(moves, on: board, side: side, preferred: nil)
            var completed: [ScoredMove] = []

            for depth in 1...configuration.maxDepth {
                if shouldStop() { break }
                var current: [ScoredMove] = []
                current.reserveCapacity(rootMoves.count)

                for move in rootMoves {
                    if shouldStop() { break }
                    let next = XiangqiEngine.apply(move, on: board)
                    let score = -negamax(
                        on: next,
                        side: side.opponent,
                        depth: depth - 1,
                        ply: 1,
                        alpha: -XiangqiAISearch.mateScore,
                        beta: XiangqiAISearch.mateScore
                    )
                    current.append(ScoredMove(move: move, score: score))
                }

                guard !stopped, current.count == rootMoves.count else { break }
                completed = current.sorted(by: Self.ranked)
                rootMoves = completed.map(\.move)
                if let best = completed.first, abs(best.score) >= XiangqiAISearch.mateScore - 100 {
                    break
                }
            }

            if completed.isEmpty {
                completed = rootMoves.map {
                    ScoredMove(move: $0, score: evaluate(XiangqiEngine.apply($0, on: board), for: side))
                }.sorted(by: Self.ranked)
            }
            return selectMove(from: completed)
        }

        private static func ranked(_ lhs: ScoredMove, _ rhs: ScoredMove) -> Bool {
            lhs.score == rhs.score ? lhs.move.id < rhs.move.id : lhs.score > rhs.score
        }

        private func selectMove(from rankedMoves: [ScoredMove]) -> XiangqiMove? {
            guard let best = rankedMoves.first else { return nil }
            var candidates: [ScoredMove] = []
            for candidate in rankedMoves {
                guard candidate.score >= best.score - configuration.mistakeWindow else { break }
                candidates.append(candidate)
                if candidates.count == configuration.mistakeCandidates { break }
            }
            return candidates[rootHistoryCount % candidates.count].move
        }

        private mutating func negamax(
            on board: XiangqiBoard,
            side: XiangqiSide,
            depth: Int,
            ply: Int,
            alpha: Int,
            beta: Int
        ) -> Int {
            nodes += 1
            if shouldStop() { return evaluate(board, for: side) }
            guard XiangqiEngine.hasGeneral(side, on: board) else { return -XiangqiAISearch.mateScore + ply }
            guard XiangqiEngine.hasGeneral(side.opponent, on: board) else { return XiangqiAISearch.mateScore - ply }

            let key = PositionKey(board: board, side: side)
            if visited.contains(key) { return 0 }
            if depth <= 0 {
                return quiescence(on: board, side: side, remaining: configuration.quiescenceDepth, ply: ply, alpha: alpha, beta: beta)
            }

            var alpha = alpha
            let originalAlpha = alpha
            if let entry = transpositionTable[key], entry.depth >= depth {
                switch entry.bound {
                case .exact:
                    return entry.score
                case .lower:
                    alpha = max(alpha, entry.score)
                case .upper:
                    if entry.score <= alpha { return entry.score }
                }
                if alpha >= beta { return entry.score }
            }

            visited.insert(key)
            defer { visited.remove(key) }

            let moves = XiangqiEngine.legalMoves(on: board, side: side)
            if moves.isEmpty {
                return XiangqiEngine.isGeneralInCheck(side, on: board) ? -XiangqiAISearch.mateScore + ply : 0
            }

            var bestMove: XiangqiMove?
            var bestScore = -XiangqiAISearch.mateScore - 1
            let preferred = transpositionTable[key]?.bestMove
            for move in orderedMoves(moves, on: board, side: side, preferred: preferred) {
                if shouldStop() { return bestScore }
                let next = XiangqiEngine.apply(move, on: board)
                let score = -negamax(
                    on: next,
                    side: side.opponent,
                    depth: depth - 1,
                    ply: ply + 1,
                    alpha: -beta,
                    beta: -alpha
                )
                if stopped { return bestScore }
                if score > bestScore {
                    bestScore = score
                    bestMove = move
                }
                alpha = max(alpha, score)
                if alpha >= beta {
                    if move.captured == nil {
                        historyHeuristic[move.id, default: 0] += depth * depth
                    }
                    break
                }
            }

            if !stopped, transpositionTable.count < 100_000 {
                let bound: Bound = bestScore <= originalAlpha ? .upper : (bestScore >= beta ? .lower : .exact)
                transpositionTable[key] = TranspositionEntry(depth: depth, score: bestScore, bound: bound, bestMove: bestMove)
            }
            return bestScore
        }

        private mutating func quiescence(
            on board: XiangqiBoard,
            side: XiangqiSide,
            remaining: Int,
            ply: Int,
            alpha: Int,
            beta: Int
        ) -> Int {
            nodes += 1
            if shouldStop() { return evaluate(board, for: side) }
            guard XiangqiEngine.hasGeneral(side, on: board) else { return -XiangqiAISearch.mateScore + ply }
            guard XiangqiEngine.hasGeneral(side.opponent, on: board) else { return XiangqiAISearch.mateScore - ply }

            let key = PositionKey(board: board, side: side)
            if visited.contains(key) { return 0 }
            let inCheck = XiangqiEngine.isGeneralInCheck(side, on: board)
            if !inCheck, remaining <= 0 { return evaluate(board, for: side) }

            visited.insert(key)
            defer { visited.remove(key) }

            let moves = XiangqiEngine.legalMoves(on: board, side: side)
            if moves.isEmpty {
                return inCheck ? -XiangqiAISearch.mateScore + ply : 0
            }

            var alpha = alpha
            var bestScore = evaluate(board, for: side)
            if inCheck {
                bestScore = -XiangqiAISearch.mateScore - 1
            } else {
                if bestScore >= beta { return bestScore }
                alpha = max(alpha, bestScore)
            }

            let tacticalMoves = inCheck ? moves : moves.filter {
                $0.captured != nil || XiangqiEngine.isGeneralInCheck(side.opponent, on: XiangqiEngine.apply($0, on: board))
            }
            for move in orderedMoves(tacticalMoves, on: board, side: side, preferred: nil) {
                if shouldStop() { return bestScore }
                let next = XiangqiEngine.apply(move, on: board)
                let score = -quiescence(
                    on: next,
                    side: side.opponent,
                    remaining: remaining - 1,
                    ply: ply + 1,
                    alpha: -beta,
                    beta: -alpha
                )
                if stopped { return bestScore }
                bestScore = max(bestScore, score)
                alpha = max(alpha, score)
                if alpha >= beta { break }
            }
            return bestScore
        }

        private func orderedMoves(
            _ moves: [XiangqiMove],
            on board: XiangqiBoard,
            side: XiangqiSide,
            preferred: XiangqiMove?
        ) -> [XiangqiMove] {
            var scored: [(move: XiangqiMove, score: Int)] = []
            scored.reserveCapacity(moves.count)
            for move in moves {
                var score = historyHeuristic[move.id, default: 0]
                if move == preferred { score += 10_000_000 }
                if let captured = move.captured {
                    score += 100_000 + captured.value * 16 - move.piece.value / 10
                }
                let next = XiangqiEngine.apply(move, on: board)
                if XiangqiEngine.isGeneralInCheck(side.opponent, on: next) {
                    score += 3_000
                }
                scored.append((move, score))
            }
            scored.sort { lhs, rhs in
                lhs.score == rhs.score ? lhs.move.id < rhs.move.id : lhs.score > rhs.score
            }
            return scored.map { $0.move }
        }

        private func evaluate(_ board: XiangqiBoard, for side: XiangqiSide) -> Int {
            guard XiangqiEngine.hasGeneral(side, on: board) else { return -XiangqiAISearch.mateScore }
            guard XiangqiEngine.hasGeneral(side.opponent, on: board) else { return XiangqiAISearch.mateScore }

            var score = 0
            for row in 0..<10 {
                for col in 0..<9 {
                    guard let piece = board[row][col] else { continue }
                    let value = piece.value + Self.positionalValue(for: piece, row: row, col: col)
                    score += piece.side == side ? value : -value
                }
            }
            let ownMobility = XiangqiEngine.pseudoMoves(on: board, side: side).count
            let opponentMobility = XiangqiEngine.pseudoMoves(on: board, side: side.opponent).count
            return score + (ownMobility - opponentMobility) * 2
        }

        private static func positionalValue(for piece: XiangqiPiece, row: Int, col: Int) -> Int {
            let advancedRows = piece.side == .red ? 9 - row : row
            let centerDistance = abs(col - 4)
            switch piece.kind {
            case .general:
                return (advancedRows == 0 ? 12 : 0) + (centerDistance == 0 ? 4 : 0)
            case .advisor:
                return centerDistance == 0 ? 5 : 0
            case .elephant:
                return max(0, 8 - centerDistance)
            case .horse:
                return max(0, 20 - (abs(row - 4) + centerDistance) * 2)
            case .rook:
                return max(0, 8 - centerDistance) + advancedRows / 3
            case .cannon:
                return max(0, 12 - centerDistance * 2) + (advancedRows >= 5 ? 4 : 0)
            case .soldier:
                return advancedRows * 9 + (advancedRows >= 5 ? 25 : 0) + max(0, 8 - centerDistance * 2)
            }
        }

        private mutating func shouldStop() -> Bool {
            if stopped { return true }
            if Task.isCancelled {
                stopped = true
                return true
            }
            guard let deadline, nodes % 64 == 0 else { return false }
            if ContinuousClock.now >= deadline {
                stopped = true
                return true
            }
            return false
        }
    }
}
