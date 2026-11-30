import AVFoundation
import Foundation

enum SnakeSoundCue: String, CaseIterable {
    case button
    case snack
    case sticker
    case bump
    case levelComplete
    case areaUnlock
}

@MainActor
final class SnakeKidsSoundPlayer {
    private var players: [SnakeSoundCue: AVAudioPlayer] = [:]
    private var followsSystemMute = true

    func updateSystemMuteBehavior(_ shouldFollow: Bool) {
        guard followsSystemMute != shouldFollow else { return }
        followsSystemMute = shouldFollow
        configureAudioSession()
    }

    func play(_ cue: SnakeSoundCue, settings: SnakeSettings) {
        guard settings.soundEnabled else { return }
        updateSystemMuteBehavior(settings.followsSystemMute)

        do {
            let player = try cachedPlayer(for: cue)
            player.currentTime = 0
            player.play()
        } catch {
            return
        }
    }

    private func cachedPlayer(for cue: SnakeSoundCue) throws -> AVAudioPlayer {
        if let player = players[cue] {
            return player
        }

        let player = try AVAudioPlayer(data: Self.wavData(for: cue))
        player.prepareToPlay()
        players[cue] = player
        return player
    }

    private func configureAudioSession() {
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(followsSystemMute ? .ambient : .playback, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            return
        }
        #endif
    }

    private static func wavData(for cue: SnakeSoundCue) -> Data {
        let notes: [(frequency: Double, duration: Double)]

        switch cue {
        case .button:
            notes = [(520, 0.045)]
        case .snack:
            notes = [(660, 0.055), (880, 0.070)]
        case .sticker:
            notes = [(740, 0.060), (980, 0.080), (1240, 0.110)]
        case .bump:
            notes = [(210, 0.080), (160, 0.090)]
        case .levelComplete:
            notes = [(660, 0.070), (830, 0.080), (1040, 0.120)]
        case .areaUnlock:
            notes = [(520, 0.080), (780, 0.080), (1040, 0.090), (1320, 0.130)]
        }

        return makeWavData(notes: notes)
    }

    #if DEBUG
    static func wavDataForTesting(cue: SnakeSoundCue) -> Data {
        wavData(for: cue)
    }
    #endif

    private static func makeWavData(notes: [(frequency: Double, duration: Double)]) -> Data {
        let sampleRate = 44_100
        let amplitude = 0.24
        var samples: [Int16] = []

        for note in notes {
            let sampleCount = max(Int(Double(sampleRate) * note.duration), 1)
            for index in 0..<sampleCount {
                let progress = Double(index) / Double(sampleCount)
                let attack = min(progress / 0.18, 1)
                let release = min((1 - progress) / 0.24, 1)
                let envelope = max(min(attack, release), 0)
                let phase = 2 * Double.pi * note.frequency * Double(index) / Double(sampleRate)
                let value = sin(phase) * envelope * amplitude
                samples.append(Int16(max(min(value, 1), -1) * Double(Int16.max)))
            }
        }

        return wavHeader(sampleCount: samples.count, sampleRate: sampleRate) + pcmData(samples)
    }

    private static func wavHeader(sampleCount: Int, sampleRate: Int) -> Data {
        let byteRate = sampleRate * 2
        let dataSize = sampleCount * 2
        var data = Data()

        data.appendASCII("RIFF")
        data.appendUInt32LE(UInt32(36 + dataSize))
        data.appendASCII("WAVE")
        data.appendASCII("fmt ")
        data.appendUInt32LE(16)
        data.appendUInt16LE(1)
        data.appendUInt16LE(1)
        data.appendUInt32LE(UInt32(sampleRate))
        data.appendUInt32LE(UInt32(byteRate))
        data.appendUInt16LE(2)
        data.appendUInt16LE(16)
        data.appendASCII("data")
        data.appendUInt32LE(UInt32(dataSize))
        return data
    }

    private static func pcmData(_ samples: [Int16]) -> Data {
        var data = Data(capacity: samples.count * 2)
        for sample in samples {
            data.appendUInt16LE(UInt16(bitPattern: sample))
        }
        return data
    }
}

private extension Data {
    mutating func appendASCII(_ string: String) {
        append(contentsOf: string.utf8)
    }

    mutating func appendUInt16LE(_ value: UInt16) {
        var littleEndian = value.littleEndian
        Swift.withUnsafeBytes(of: &littleEndian) { append(contentsOf: $0) }
    }

    mutating func appendUInt32LE(_ value: UInt32) {
        var littleEndian = value.littleEndian
        Swift.withUnsafeBytes(of: &littleEndian) { append(contentsOf: $0) }
    }
}
