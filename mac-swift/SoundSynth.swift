import AppKit
import Foundation

/// Synthesizes short hero/pet arrival sounds purely in code (zero downloaded audio files).
enum SoundSynth {
    private static var activeSound: NSSound?

    static func playArrival(heroId: String) {
        let wavData: Data
        switch heroId {
        case "thor":
            // Mjolnir thunder-chime: low rumble + bright Asgardian chime!
            wavData = buildToneSequence(notes: [
                (freqStart: 220, freqEnd: 130, dur: 0.09, vol: 0.25),
                (freqStart: 587.33, freqEnd: 880, dur: 0.12, vol: 0.22),
                (freqStart: 880, freqEnd: 1174.66, dur: 0.14, vol: 0.18)
            ])
        case "spidey":
            // Crisp ascending web-zip chirp
            wavData = buildToneSequence(notes: [
                (freqStart: 420, freqEnd: 980, dur: 0.08, vol: 0.22),
                (freqStart: 660, freqEnd: 1120, dur: 0.09, vol: 0.18)
            ])
        case "cap":
            // Metallic vibranium shield ping!
            wavData = buildToneSequence(notes: [
                (freqStart: 880, freqEnd: 1320, dur: 0.08, vol: 0.22),
                (freqStart: 660, freqEnd: 990, dur: 0.12, vol: 0.18)
            ])
        case "hulk":
            // Heavy gamma smash thud!
            wavData = buildToneSequence(notes: [
                (freqStart: 140, freqEnd: 65, dur: 0.16, vol: 0.32),
                (freqStart: 110, freqEnd: 55, dur: 0.14, vol: 0.28)
            ])
        case "widow":
            // Crisp electric Widow's Bite sting
            wavData = buildToneSequence(notes: [
                (freqStart: 1100, freqEnd: 460, dur: 0.06, vol: 0.18),
                (freqStart: 1420, freqEnd: 740, dur: 0.07, vol: 0.16)
            ])
        case "hawkeye":
            // Bowstring twang & arrow zip
            wavData = buildToneSequence(notes: [
                (freqStart: 260, freqEnd: 780, dur: 0.07, vol: 0.20),
                (freqStart: 920, freqEnd: 1240, dur: 0.06, vol: 0.14)
            ])
        case "panther":
            // Deep vibranium kinetic pulse
            wavData = buildToneSequence(notes: [
                (freqStart: 190, freqEnd: 380, dur: 0.10, vol: 0.22),
                (freqStart: 520, freqEnd: 260, dur: 0.12, vol: 0.18)
            ])
        case "scarlet":
            // Shimmering chaos magic swell
            wavData = buildToneSequence(notes: [
                (freqStart: 440, freqEnd: 622, dur: 0.11, vol: 0.18),
                (freqStart: 622, freqEnd: 880, dur: 0.14, vol: 0.18)
            ])
        case "strange":
            // Mystical Sling Ring chime
            wavData = buildToneSequence(notes: [
                (freqStart: 523.25, freqEnd: 783.99, dur: 0.12, vol: 0.18),
                (freqStart: 1046.5, freqEnd: 783.99, dur: 0.15, vol: 0.15)
            ])
        case "doom":
            // Dramatic Latverian arcane power chord!
            wavData = buildToneSequence(notes: [
                (freqStart: 185, freqEnd: 146.83, dur: 0.16, vol: 0.26),
                (freqStart: 220, freqEnd: 110, dur: 0.20, vol: 0.24),
                (freqStart: 440, freqEnd: 329.63, dur: 0.14, vol: 0.16)
            ])
        case "custom":
            // Cute soft pup bark / chirp for custom pets
            wavData = buildToneSequence(notes: [
                (freqStart: 320, freqEnd: 540, dur: 0.06, vol: 0.25),
                (freqStart: 460, freqEnd: 240, dur: 0.08, vol: 0.20)
            ])
        default:
            // Iron Buddy warm repulsor power-up chirp
            wavData = buildToneSequence(notes: [
                (freqStart: 360, freqEnd: 740, dur: 0.11, vol: 0.22),
                (freqStart: 740, freqEnd: 988, dur: 0.12, vol: 0.18)
            ])
        }
        play(data: wavData)
    }

    static func playCelebrate() {
        let wavData = buildToneSequence(notes: [
            (freqStart: 523.25, freqEnd: 523.25, dur: 0.08, vol: 0.18),
            (freqStart: 659.25, freqEnd: 659.25, dur: 0.08, vol: 0.18),
            (freqStart: 783.99, freqEnd: 1046.5, dur: 0.18, vol: 0.20)
        ])
        play(data: wavData)
    }

    static func playPatPurr(stage: Int = 0) {
        let base = 420.0 + Double(stage) * 75.0
        let wavData = buildToneSequence(notes: [
            (freqStart: base, freqEnd: base + 140.0, dur: 0.065, vol: 0.13)
        ])
        play(data: wavData)
    }

    static func playBounce(intensity: Double = 1.0) {
        let vol = min(0.20, max(0.05, 0.12 * intensity))
        let wavData = buildToneSequence(notes: [
            (freqStart: 150, freqEnd: 290, dur: 0.055, vol: vol)
        ])
        play(data: wavData)
    }

    static func playPop() {
        let wavData = buildToneSequence(notes: [
            (freqStart: 540, freqEnd: 820, dur: 0.045, vol: 0.10)
        ])
        play(data: wavData)
    }

    static func playWhoosh() {
        let wavData = buildToneSequence(notes: [
            (freqStart: 280, freqEnd: 620, dur: 0.07, vol: 0.11),
            (freqStart: 620, freqEnd: 240, dur: 0.08, vol: 0.08)
        ])
        play(data: wavData)
    }

    static func playGrab() {
        let wavData = buildToneSequence(notes: [
            (freqStart: 360, freqEnd: 520, dur: 0.04, vol: 0.10)
        ])
        play(data: wavData)
    }

    static func playShieldClang() {
        let wavData = buildToneSequence(notes: [
            (freqStart: 1046.5, freqEnd: 1567.98, dur: 0.055, vol: 0.18),
            (freqStart: 1318.5, freqEnd: 1174.66, dur: 0.08, vol: 0.14)
        ])
        play(data: wavData)
    }

    static func playShockwave() {
        let wavData = buildToneSequence(notes: [
            (freqStart: 150, freqEnd: 48, dur: 0.18, vol: 0.30),
            (freqStart: 95, freqEnd: 40, dur: 0.14, vol: 0.24)
        ])
        play(data: wavData)
    }

    static func playPortal() {
        let wavData = buildToneSequence(notes: [
            (freqStart: 440, freqEnd: 587.33, dur: 0.07, vol: 0.14),
            (freqStart: 587.33, freqEnd: 880, dur: 0.08, vol: 0.16),
            (freqStart: 880, freqEnd: 1174.66, dur: 0.11, vol: 0.14)
        ])
        play(data: wavData)
    }

    static func playAssembleFanfare() {
        let wavData = buildToneSequence(notes: [
            (freqStart: 392.00, freqEnd: 392.00, dur: 0.10, vol: 0.20),
            (freqStart: 392.00, freqEnd: 523.25, dur: 0.11, vol: 0.20),
            (freqStart: 587.33, freqEnd: 659.25, dur: 0.12, vol: 0.22),
            (freqStart: 783.99, freqEnd: 783.99, dur: 0.22, vol: 0.24)
        ])
        play(data: wavData)
    }

    private static func play(data: Data) {
        DispatchQueue.main.async {
            if let s = NSSound(data: data) {
                activeSound = s
                s.play()
            }
        }
    }

    private static func buildToneSequence(notes: [(freqStart: Double, freqEnd: Double, dur: Double, vol: Double)]) -> Data {
        let sampleRate = 22050
        var samples: [Int16] = []

        for note in notes {
            let count = Int(note.dur * Double(sampleRate))
            var phase = 0.0
            for i in 0..<count {
                let t = Double(i) / Double(max(1, count - 1))
                let freq = note.freqStart + (note.freqEnd - note.freqStart) * t
                let env = sin(Double.pi * t) // smooth fade in/out, zero clicks
                phase += (2.0 * Double.pi * freq) / Double(sampleRate)
                let wave = (sin(phase) * 0.75 + sin(phase * 2.0) * 0.25) * env * note.vol
                let clamped = max(-1.0, min(1.0, wave))
                samples.append(Int16(clamped * 32767.0))
            }
            // Tiny 18ms gap
            samples.append(contentsOf: repeatElement(Int16(0), count: sampleRate / 55))
        }

        return encodePCM16Wav(samples: samples, sampleRate: sampleRate)
    }

    private static func encodePCM16Wav(samples: [Int16], sampleRate: Int) -> Data {
        let dataSize = UInt32(samples.count * 2)
        var data = Data()
        func append(_ str: String) { data.append(str.data(using: .ascii)!) }
        func appendU32(_ v: UInt32) { var le = v.littleEndian; data.append(Data(bytes: &le, count: 4)) }
        func appendU16(_ v: UInt16) { var le = v.littleEndian; data.append(Data(bytes: &le, count: 2)) }

        append("RIFF")
        appendU32(36 + dataSize)
        append("WAVE")
        append("fmt ")
        appendU32(16)
        appendU16(1) // PCM
        appendU16(1) // Mono
        appendU32(UInt32(sampleRate))
        appendU32(UInt32(sampleRate * 2))
        appendU16(2)
        appendU16(16)
        append("data")
        appendU32(dataSize)
        samples.withUnsafeBufferPointer { buf in
            data.append(UnsafeBufferPointer(start: UnsafeRawPointer(buf.baseAddress!).assumingMemoryBound(to: UInt8.self), count: Int(dataSize)))
        }
        return data
    }
}
