import Foundation

struct MinesweeperAudioSettings: Equatable {
    enum Keys {
        static let isMuted = "dotmine.audio.isMuted"
        static let effectsVolume = "dotmine.audio.effectsVolume"
        static let followsSystemSilentMode = "dotmine.audio.followsSystemSilentMode"
    }

    var isMuted: Bool
    var effectsVolume: Double
    var followsSystemSilentMode: Bool

    init(
        isMuted: Bool = false,
        effectsVolume: Double = 0.75,
        followsSystemSilentMode: Bool = true
    ) {
        self.isMuted = isMuted
        self.effectsVolume = min(1, max(0, effectsVolume))
        self.followsSystemSilentMode = followsSystemSilentMode
    }

    func allowsEffectsPlayback(systemSilentModeActive: Bool) -> Bool {
        guard !isMuted, effectsVolume > 0 else { return false }
        guard !(followsSystemSilentMode && systemSilentModeActive) else { return false }
        return true
    }
}

enum MinesweeperAudioSettingsStore {
    static func load(defaults: UserDefaults = .standard) -> MinesweeperAudioSettings {
        let volume = defaults.object(forKey: MinesweeperAudioSettings.Keys.effectsVolume) as? Double ?? 0.75

        return MinesweeperAudioSettings(
            isMuted: defaults.bool(forKey: MinesweeperAudioSettings.Keys.isMuted),
            effectsVolume: volume,
            followsSystemSilentMode: defaults.object(forKey: MinesweeperAudioSettings.Keys.followsSystemSilentMode) as? Bool ?? true
        )
    }

    static func save(_ settings: MinesweeperAudioSettings, defaults: UserDefaults = .standard) {
        defaults.set(settings.isMuted, forKey: MinesweeperAudioSettings.Keys.isMuted)
        defaults.set(settings.effectsVolume, forKey: MinesweeperAudioSettings.Keys.effectsVolume)
        defaults.set(settings.followsSystemSilentMode, forKey: MinesweeperAudioSettings.Keys.followsSystemSilentMode)
    }
}
