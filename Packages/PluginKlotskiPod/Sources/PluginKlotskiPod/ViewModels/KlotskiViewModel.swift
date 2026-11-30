import Foundation

/// 华容道对局状态：选择、移动、拖拽、步数、悔棋与换关。
@MainActor
public final class KlotskiViewModel: ObservableObject {
    @Published public private(set) var level: KlotskiLevel
    @Published public private(set) var pieces: [KlotskiPiece]
    @Published public private(set) var selectedPieceID: String?
    @Published public private(set) var moveCount = 0

    private var undoStack: [(pieces: [KlotskiPiece], moveCount: Int)] = []

    public init(level: KlotskiLevel = KlotskiLevel.classic) {
        self.level = level
        pieces = level.pieces
        if KlotskiEngine.isSolved(pieces) {
            selectedPieceID = nil
        }
    }

    public var isSolved: Bool { KlotskiEngine.isSolved(pieces) }

    public var statusText: String { isSolved ? "已逃脱" : "进行中" }

    public var canUndo: Bool { !undoStack.isEmpty }

    public var selectedPiece: KlotskiPiece? {
        guard let selectedPieceID else { return nil }
        return pieces.first { $0.id == selectedPieceID }
    }

    public var selectedName: String? { selectedPiece?.name }

    public func select(_ pieceID: String) {
        guard !isSolved, pieces.contains(where: { $0.id == pieceID }) else { return }
        selectedPieceID = pieceID
    }

    public func canMove(_ direction: KlotskiDirection, for pieceID: String? = nil) -> Bool {
        guard !isSolved, let id = pieceID ?? selectedPieceID else { return false }
        return KlotskiEngine.canMove(id, direction, in: pieces)
    }

    @discardableResult
    public func move(_ direction: KlotskiDirection, for pieceID: String? = nil) -> Bool {
        guard !isSolved, let id = pieceID ?? selectedPieceID,
              let next = KlotskiEngine.moved(id, direction, in: pieces)
        else { return false }

        undoStack.append((pieces, moveCount))
        pieces = next
        moveCount += 1
        selectedPieceID = isSolved ? nil : id
        return true
    }

    @discardableResult
    public func moveSelected(_ direction: KlotskiDirection) -> Bool {
        move(direction)
    }

    @discardableResult
    public func drag(
        pieceID: String,
        translation: CGSize,
        cellSize: CGFloat
    ) -> Bool {
        guard let direction = dragDirection(for: translation, cellSize: cellSize) else {
            select(pieceID)
            return false
        }
        select(pieceID)
        return move(direction, for: pieceID)
    }

    public func undo() {
        guard let entry = undoStack.popLast() else { return }
        pieces = entry.pieces
        moveCount = entry.moveCount
        selectedPieceID = nil
    }

    public func restart() {
        pieces = level.pieces
        selectedPieceID = nil
        moveCount = 0
        undoStack.removeAll()
    }

    public func selectLevel(_ level: KlotskiLevel) {
        self.level = level
        restart()
    }

    private func dragDirection(for translation: CGSize, cellSize: CGFloat) -> KlotskiDirection? {
        let threshold = max(8, cellSize * 0.3)
        let horizontal = abs(translation.width)
        let vertical = abs(translation.height)
        guard max(horizontal, vertical) >= threshold else { return nil }
        if horizontal >= vertical {
            return translation.width > 0 ? .right : .left
        } else {
            return translation.height > 0 ? .down : .up
        }
    }
}