import SwiftUI

#if os(macOS)
import AppKit
private typealias PlatformImage = NSImage
#else
import UIKit
private typealias PlatformImage = UIImage
#endif

/// 斗兽棋插画资源：棋子按「兽种 + 阵营」取图，格子按地形取图；缺图时由调用方回退到矢量绘制。
@MainActor
enum JungleArtwork {
    private static let cache = NSCache<NSString, PlatformImage>()

    static func image(named name: String, in directory: String) -> Image? {
        let key = "\(directory)/\(name)" as NSString
        if let cached = cache.object(forKey: key) {
            return Image(platformImage: cached)
        }
        guard let url = Bundle.module.url(forResource: name, withExtension: "png", subdirectory: directory)
            ?? Bundle.module.url(forResource: name, withExtension: "png"),
            let image = loadImage(from: url)
        else { return nil }
        cache.setObject(image, forKey: key)
        return Image(platformImage: image)
    }

    private static func loadImage(from url: URL) -> PlatformImage? {
        #if os(macOS)
        NSImage(contentsOf: url)
        #else
        UIImage(contentsOfFile: url.path)
        #endif
    }
}

@MainActor
enum JunglePieceArtwork {
    static func image(for piece: JunglePiece) -> Image? {
        JungleArtwork.image(
            named: "jungle_piece_\(piece.kind.rawValue)_\(piece.side.rawValue)",
            in: "Pieces"
        )
    }
}

@MainActor
enum JungleCellArtwork {
    static func image(for terrain: JungleTerrain) -> Image? {
        switch terrain {
        case .trap:
            JungleArtwork.image(named: "jungle_cell_trap", in: "Cells")
        case .den(let owner):
            JungleArtwork.image(named: "jungle_cell_den_\(owner.rawValue)", in: "Cells")
        case .water:
            JungleArtwork.image(named: "jungle_cell_water", in: "Cells")
        case .land:
            nil
        }
    }
}

private extension Image {
    init(platformImage: PlatformImage) {
        #if os(macOS)
        self.init(nsImage: platformImage)
        #else
        self.init(uiImage: platformImage)
        #endif
    }
}