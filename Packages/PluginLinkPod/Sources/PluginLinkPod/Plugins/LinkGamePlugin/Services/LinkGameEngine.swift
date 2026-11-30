import Foundation

struct LinkGameEngine {
    
    /// Checks if a path exists between two points with maximum 2 turns.
    /// Returns the array of points representing the path (start -> ... -> end), or nil if no path.
    static func findPath(grid: [[LinkGameTile]], start: GridPoint, end: GridPoint) -> [GridPoint]? {
        // Basic validation
        guard isValid(point: start, in: grid), isValid(point: end, in: grid) else { return nil }
        if start == end { return nil }
        
        // Content must match
        if grid[start.r][start.c].content != grid[end.r][end.c].content { return nil }
        
        // 0 Turns: Straight line
        if let path = getStraightLinePath(grid: grid, start: start, end: end) {
            return path
        }
        
        // 1 Turn: One corner
        if let path = getOneTurnPath(grid: grid, start: start, end: end) {
            return path
        }
        
        // 2 Turns: Two corners
        if let path = getTwoTurnsPath(grid: grid, start: start, end: end) {
            return path
        }
        
        return nil
    }
    
    // MARK: - Helper Methods
    
    private static func isValid(point: GridPoint, in grid: [[LinkGameTile]]) -> Bool {
        return point.r >= 0 && point.r < grid.count && point.c >= 0 && point.c < grid[0].count
    }
    
    /// Check if a point is passable (either it's the start/end point, or it's matched/empty)
    private static func isPassable(grid: [[LinkGameTile]], point: GridPoint, targetStart: GridPoint, targetEnd: GridPoint) -> Bool {
        if point == targetStart || point == targetEnd { return true }
        return grid[point.r][point.c].isMatched
    }
    
    /// Checks if there is a clear straight line between p1 and p2 (horizontal or vertical).
    private static func isLineClear(grid: [[LinkGameTile]], p1: GridPoint, p2: GridPoint, targetStart: GridPoint, targetEnd: GridPoint) -> Bool {
        if p1 == p2 { return true }
        
        if p1.r == p2.r { // Horizontal
            let minC = min(p1.c, p2.c)
            let maxC = max(p1.c, p2.c)
            if minC + 1 >= maxC { return true }
            for c in (minC + 1)..<maxC {
                if !isPassable(grid: grid, point: GridPoint(r: p1.r, c: c), targetStart: targetStart, targetEnd: targetEnd) {
                    return false
                }
            }
        } else if p1.c == p2.c { // Vertical
            let minR = min(p1.r, p2.r)
            let maxR = max(p1.r, p2.r)
            if minR + 1 >= maxR { return true }
            for r in (minR + 1)..<maxR {
                if !isPassable(grid: grid, point: GridPoint(r: r, c: p1.c), targetStart: targetStart, targetEnd: targetEnd) {
                    return false
                }
            }
        } else {
            return false // Not a straight line
        }
        return true
    }
    
    private static func getStraightLinePath(grid: [[LinkGameTile]], start: GridPoint, end: GridPoint) -> [GridPoint]? {
        if start.r == end.r || start.c == end.c {
            if isLineClear(grid: grid, p1: start, p2: end, targetStart: start, targetEnd: end) {
                return [start, end]
            }
        }
        return nil
    }
    
    private static func getOneTurnPath(grid: [[LinkGameTile]], start: GridPoint, end: GridPoint) -> [GridPoint]? {
        // Two potential corners
        let c1 = GridPoint(r: start.r, c: end.c)
        let c2 = GridPoint(r: end.r, c: start.c)
        
        // Check Path via C1
        if isPassable(grid: grid, point: c1, targetStart: start, targetEnd: end) &&
           isLineClear(grid: grid, p1: start, p2: c1, targetStart: start, targetEnd: end) &&
           isLineClear(grid: grid, p1: c1, p2: end, targetStart: start, targetEnd: end) {
            return [start, c1, end]
        }
        
        // Check Path via C2
        if isPassable(grid: grid, point: c2, targetStart: start, targetEnd: end) &&
           isLineClear(grid: grid, p1: start, p2: c2, targetStart: start, targetEnd: end) &&
           isLineClear(grid: grid, p1: c2, p2: end, targetStart: start, targetEnd: end) {
            return [start, c2, end]
        }
        
        return nil
    }
    
    private static func getTwoTurnsPath(grid: [[LinkGameTile]], start: GridPoint, end: GridPoint) -> [GridPoint]? {
        let rows = grid.count
        let cols = grid[0].count
        
        // Scan Horizontal Lines from start
        // Move left/right from start until blocked or out of bounds
        // For each reachable point, check if we can make a 1-turn connection to end
        
        // Check all columns in start's row
        for c in 0..<cols {
            let p = GridPoint(r: start.r, c: c)
            if p == start { continue }
            
            // Check if we can reach p from start
            if isLineClear(grid: grid, p1: start, p2: p, targetStart: start, targetEnd: end) &&
               isPassable(grid: grid, point: p, targetStart: start, targetEnd: end) {
                
                // From p, try to reach end with 1 turn
                if let pathTail = getOneTurnPath(grid: grid, start: p, end: end) {
                    // pathTail is [p, corner, end]
                    // We need to merge [start, p] + [corner, end]
                    return [start] + pathTail
                }
            }
        }
        
        // Check all rows in start's col
        for r in 0..<rows {
            let p = GridPoint(r: r, c: start.c)
            if p == start { continue }
            
            if isLineClear(grid: grid, p1: start, p2: p, targetStart: start, targetEnd: end) &&
               isPassable(grid: grid, point: p, targetStart: start, targetEnd: end) {
                
                if let pathTail = getOneTurnPath(grid: grid, start: p, end: end) {
                    return [start] + pathTail
                }
            }
        }
        
        return nil
    }
    
    /// Checks if there are any valid moves left on the board.
    static func hasAvailableMoves(grid: [[LinkGameTile]]) -> Bool {
        var tiles: [GridPoint] = []
        for r in 0..<grid.count {
            for c in 0..<grid[0].count {
                if !grid[r][c].isMatched {
                    tiles.append(GridPoint(r: r, c: c))
                }
            }
        }
        
        for i in 0..<tiles.count {
            for j in (i + 1)..<tiles.count {
                let p1 = tiles[i]
                let p2 = tiles[j]
                
                if grid[p1.r][p1.c].content == grid[p2.r][p2.c].content {
                    if findPath(grid: grid, start: p1, end: p2) != nil {
                        return true
                    }
                }
            }
        }
        
        return false
    }
}
