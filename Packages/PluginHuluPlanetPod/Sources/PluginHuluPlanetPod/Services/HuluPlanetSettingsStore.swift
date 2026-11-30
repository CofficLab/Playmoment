import Foundation

enum HuluPlanetSettingsStore {
    private static let mutedKey = "HuluPlanetPod.playback.isMuted"
    private static let volumeKey = "HuluPlanetPod.playback.volume"
    private static let reduceMotionKey = "HuluPlanetPod.playback.reduceMotionEnabled"
    private static let lowReadingModeKey = "HuluPlanetPod.accessibility.lowReadingModeEnabled"

    static func load(defaults: UserDefaults = .standard) -> HuluPlanetPlaybackSettings {
        let hasVolume = defaults.object(forKey: volumeKey) != nil
        return HuluPlanetPlaybackSettings(
            isMuted: defaults.bool(forKey: mutedKey),
            volume: hasVolume ? defaults.double(forKey: volumeKey) : 0.65,
            reduceMotionEnabled: defaults.bool(forKey: reduceMotionKey),
            lowReadingModeEnabled: defaults.bool(forKey: lowReadingModeKey)
        )
    }

    static func save(_ settings: HuluPlanetPlaybackSettings, defaults: UserDefaults = .standard) {
        defaults.set(settings.isMuted, forKey: mutedKey)
        defaults.set(settings.volume, forKey: volumeKey)
        defaults.set(settings.reduceMotionEnabled, forKey: reduceMotionKey)
        defaults.set(settings.lowReadingModeEnabled, forKey: lowReadingModeKey)
    }
}
