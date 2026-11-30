import SwiftUI

struct LinkGameTileView: View {
    let tile: LinkGameTile
    let size: CGFloat
    let onTap: () -> Void
    
    // Macaron colors based on content hash or random?
    // Let's use a soft background color.
    
    var body: some View {
        ZStack {
            if !tile.isMatched {
                RoundedRectangle(cornerRadius: 8)
                    .fill(tile.isSelected ? Color.blue.opacity(0.2) : Color.white)
                    .shadow(color: Color.black.opacity(0.1), radius: 2, x: 1, y: 1)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(tile.isSelected ? Color.blue : Color.gray.opacity(0.2), lineWidth: 2)
                    )
                    .padding(2) // Gap between tiles
                
                Text(tile.content)
                    .font(.system(size: size * 0.6))
            }
        }
        .frame(width: size, height: size)
        .contentShape(Rectangle()) // Hit testing
        .onTapGesture {
            onTap()
        }
        .opacity(tile.isMatched ? 0 : 1)
        .scaleEffect(tile.isMatched ? 0.5 : 1)
        // Explicit animation handled by ViewModel state changes triggering view updates
    }
}

struct LinkGamePathView: View {
    let path: [GridPoint]
    let tileSize: CGFloat
    var color: Color = .red
    
    var body: some View {
        Path { p in
            guard let first = path.first else { return }
            let start = centerOf(first)
            p.move(to: start)
            
            for point in path.dropFirst() {
                p.addLine(to: centerOf(point))
            }
        }
        .stroke(color, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
        .shadow(color: color.opacity(0.5), radius: 2)
    }
    
    private func centerOf(_ p: GridPoint) -> CGPoint {
        return CGPoint(
            x: CGFloat(p.c) * tileSize + tileSize / 2,
            y: CGFloat(p.r) * tileSize + tileSize / 2
        )
    }
}
