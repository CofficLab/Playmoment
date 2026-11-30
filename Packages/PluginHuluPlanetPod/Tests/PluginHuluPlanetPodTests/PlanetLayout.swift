import Foundation

@testable import PluginHuluPlanetPod

/// 测试用地图构造辅助。
///
/// 用字符矩阵描述布局，便于在测试中直观看到连通关系：
/// - `.` 空地
/// - `P` 广场（连通性的起点）
/// - `R` 星路、`B` 泡泡桥（两者都参与道路连通）
/// - `H` 小房子、`A` 面包店、`G` 花园（参与连通判定的建筑）
enum PlanetLayout {
    /// 字符到建筑的映射；`.` 映射为 nil 表示空地。
    static func building(for character: Character) -> BuildingKind? {
        switch character {
        case "P": .plaza
        case "R": .road
        case "B": .bridge
        case "H": .house
        case "A": .bakery
        case "G": .garden
        case "E": .energyStation
        case "S": .starlightPort
        default: nil
        }
    }

    /// 按字符矩阵构造地块列表，全部标记为已解锁。
    static func tiles(_ layout: [String]) -> [PlanetTile] {
        var tiles: [PlanetTile] = []
        for (row, line) in layout.enumerated() {
            for (column, character) in line.enumerated() {
                tiles.append(
                    PlanetTile(
                        coordinate: PlanetCoordinate(row: row, column: column),
                        terrain: .meadow,
                        building: building(for: character),
                        isUnlocked: true
                    )
                )
            }
        }
        return tiles
    }

    /// 与 `tiles` 相同，但把指定坐标标记为锁定。
    static func tiles(_ layout: [String], locked coordinates: Set<PlanetCoordinate>) -> [PlanetTile] {
        tiles(layout).map { tile in
            PlanetTile(
                coordinate: tile.coordinate,
                terrain: tile.terrain,
                building: tile.building,
                isUnlocked: !coordinates.contains(tile.coordinate)
            )
        }
    }

    /// 空钱包。
    static func emptyWallet() -> ResourceWallet {
        ResourceWallet()
    }
}
