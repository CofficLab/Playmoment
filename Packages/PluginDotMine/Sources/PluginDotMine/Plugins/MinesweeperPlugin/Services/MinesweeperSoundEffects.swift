import AVFoundation
import Combine
import Foundation

#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

/// AVAudioSession 配置：让「跟随系统静音」开关真正生效。
/// - followsSystemSilentMode = true → `.ambient`：随铃声 / 静音开关静音；
/// - false → `.playback`：静音开关下仍然出声。
/// 两种类别都带 `.mixWithOthers`，不打断其他 App 的音频。
/// （模式参照 PluginXiangqiPod/Services/XiangqiAudio.swift 的会话配置。）
@MainActor
enum MinesweeperAudioSessionConfigurator {
    static func configure(settings: MinesweeperAudioSettings = MinesweeperAudioSettingsStore.load()) {
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        let category: AVAudioSession.Category = settings.followsSystemSilentMode ? .ambient : .playback
        try? session.setCategory(category, options: [.mixWithOthers])
        try? session.setActive(!settings.isMuted)
        #endif
    }
}

@MainActor
final class MinesweeperSoundEffectPlayer: ObservableObject {
    private var players: [MinesweeperAudioCue: AVAudioPlayer] = [:]

    init() {
        // 应用启动 / 视图创建时按当前设置激活会话。
        MinesweeperAudioSessionConfigurator.configure()
    }

    func play(_ cue: MinesweeperAudioCue?) {
        guard let cue else { return }
        let settings = MinesweeperAudioSettingsStore.load()
        guard settings.allowsEffectsPlayback(systemSilentModeActive: false) else { return }
        guard let player = player(for: cue) else { return }

        player.volume = Float(settings.effectsVolume)
        player.currentTime = 0
        player.play()
    }

    private func player(for cue: MinesweeperAudioCue) -> AVAudioPlayer? {
        if let existing = players[cue] {
            return existing
        }

        guard let url = Bundle.module.url(forResource: cue.assetName, withExtension: "wav") else {
            return nil
        }

        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.prepareToPlay()
            players[cue] = player
            return player
        } catch {
            return nil
        }
    }
}

@MainActor
final class MinesweeperBackgroundMusicPlayer: ObservableObject {
    private var currentCue: MinesweeperAmbientCue?
    private var player: AVAudioPlayer?

    init() {
        MinesweeperAudioSessionConfigurator.configure()
    }

    func play(_ cue: MinesweeperAmbientCue) {
        let settings = MinesweeperAudioSettingsStore.load()
        guard settings.allowsEffectsPlayback(systemSilentModeActive: false) else {
            stop()
            return
        }
        guard currentCue != cue || player?.isPlaying != true else { return }
        guard let url = Bundle.module.url(forResource: cue.assetName, withExtension: "wav") else { return }

        do {
            let nextPlayer = try AVAudioPlayer(contentsOf: url)
            nextPlayer.numberOfLoops = -1
            nextPlayer.volume = Float(settings.effectsVolume * 0.34)
            nextPlayer.prepareToPlay()
            nextPlayer.play()
            player = nextPlayer
            currentCue = cue
        } catch {
            stop()
        }
    }

    func stop() {
        player?.stop()
        player = nil
        currentCue = nil
    }
}
