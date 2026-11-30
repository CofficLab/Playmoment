import AVFoundation
import Foundation

enum XiangqiAudioEvent: String, CaseIterable {
    case pieceSelected
    case piecePlaced
    case illegalMove
    case buttonTap
    case undo
    case check
    case victory
    case draw
    case lessonComplete

    var assetName: String {
        switch self {
        case .pieceSelected: "xiangqi_audio_sfx_piece_select_soft"
        case .piecePlaced: "xiangqi_audio_sfx_piece_place_soft"
        case .illegalMove: "xiangqi_audio_sfx_rule_warning_soft"
        case .buttonTap: "xiangqi_audio_sfx_button_tap_soft"
        case .undo: "xiangqi_audio_sfx_undo_soft"
        case .check: "xiangqi_audio_sfx_check_soft"
        case .victory: "xiangqi_audio_sfx_victory_soft"
        case .draw: "xiangqi_audio_sfx_draw_soft"
        case .lessonComplete: "xiangqi_audio_sfx_lesson_complete_soft"
        }
    }

    var accessibilityPurpose: String {
        switch self {
        case .pieceSelected: "选中棋子音效"
        case .piecePlaced: "落子音效"
        case .illegalMove: "非法走法提示音效"
        case .buttonTap: "按钮音效"
        case .undo: "悔棋音效"
        case .check: "将军音效"
        case .victory: "胜利音效"
        case .draw: "平局音效"
        case .lessonComplete: "关卡完成音效"
        }
    }
}

enum XiangqiAudioLoop: String, CaseIterable {
    case calmBackgroundMusic
    case hallAmbient

    var assetName: String {
        switch self {
        case .calmBackgroundMusic: "xiangqi_audio_bgm_hall_loop_calm"
        case .hallAmbient: "xiangqi_audio_ambience_hall_soft"
        }
    }

    var title: String {
        switch self {
        case .calmBackgroundMusic: "温和背景音乐"
        case .hallAmbient: "小将军棋馆环境音"
        }
    }

    var defaultVolumeScale: Double {
        switch self {
        case .calmBackgroundMusic: 0.42
        case .hallAmbient: 0.24
        }
    }
}

enum XiangqiAudioCatalog {
    static let fileExtension = "wav"

    static var eventAssetNames: [String] {
        XiangqiAudioEvent.allCases.map(\.assetName)
    }

    static var loopAssetNames: [String] {
        XiangqiAudioLoop.allCases.map(\.assetName)
    }

    static var requiredAssetNames: [String] {
        eventAssetNames + loopAssetNames
    }
}

struct XiangqiAudioSettings: Codable, Equatable {
    var isMuted: Bool
    var volume: Double
    var respectsSystemSilence: Bool

    init(isMuted: Bool = false, volume: Double = 0.65, respectsSystemSilence: Bool = true) {
        self.isMuted = isMuted
        self.volume = Self.clampedVolume(volume)
        self.respectsSystemSilence = respectsSystemSilence
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let isMuted = try container.decodeIfPresent(Bool.self, forKey: .isMuted) ?? false
        let volume = try container.decodeIfPresent(Double.self, forKey: .volume) ?? 0.65
        let respectsSystemSilence = try container.decodeIfPresent(Bool.self, forKey: .respectsSystemSilence) ?? true
        self.init(isMuted: isMuted, volume: volume, respectsSystemSilence: respectsSystemSilence)
    }

    static func clampedVolume(_ volume: Double) -> Double {
        guard volume.isFinite else { return 0.65 }
        return min(1, max(0, volume))
    }
}

protocol XiangqiAudioPerforming {
    func play(_ event: XiangqiAudioEvent, settings: XiangqiAudioSettings)
    func setLoops(_ loops: [XiangqiAudioLoop], settings: XiangqiAudioSettings)
}

final class XiangqiAudioController: XiangqiAudioPerforming {
    private var oneShotPlayers: [AVAudioPlayer] = []
    private var loopPlayers: [XiangqiAudioLoop: AVAudioPlayer] = [:]

    func play(_ event: XiangqiAudioEvent, settings: XiangqiAudioSettings) {
        guard !settings.isMuted, settings.volume > 0 else { return }
        configureAudioSession(settings: settings)
        guard let player = makePlayer(assetName: event.assetName, volume: settings.volume) else { return }
        player.numberOfLoops = 0
        player.play()
        oneShotPlayers.removeAll { !$0.isPlaying }
        oneShotPlayers.append(player)
    }

    func setLoops(_ loops: [XiangqiAudioLoop], settings: XiangqiAudioSettings) {
        configureAudioSession(settings: settings)
        guard !settings.isMuted, settings.volume > 0 else {
            loopPlayers.values.forEach { $0.stop() }
            loopPlayers.removeAll()
            return
        }

        for loop in loops {
            let player = loopPlayers[loop] ?? makePlayer(
                assetName: loop.assetName,
                volume: settings.volume * loop.defaultVolumeScale
            )
            guard let player else { continue }
            player.volume = Float(settings.volume * loop.defaultVolumeScale)
            player.numberOfLoops = -1
            if !player.isPlaying {
                player.play()
            }
            loopPlayers[loop] = player
        }

        for staleLoop in Set(loopPlayers.keys).subtracting(loops) {
            loopPlayers[staleLoop]?.stop()
            loopPlayers[staleLoop] = nil
        }
    }

    private func makePlayer(assetName: String, volume: Double) -> AVAudioPlayer? {
        guard let url = Bundle.module.url(forResource: assetName, withExtension: XiangqiAudioCatalog.fileExtension),
              let player = try? AVAudioPlayer(contentsOf: url) else {
            return nil
        }
        player.volume = Float(volume)
        player.prepareToPlay()
        return player
    }

    private func configureAudioSession(settings: XiangqiAudioSettings) {
        #if os(iOS)
        let category: AVAudioSession.Category = settings.respectsSystemSilence ? .ambient : .playback
        try? AVAudioSession.sharedInstance().setCategory(category, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(!settings.isMuted)
        #endif
    }
}
