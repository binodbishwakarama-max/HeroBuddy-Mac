import AppKit
import CoreGraphics
import Foundation

struct BuddyReminder: Codable, Identifiable, Equatable {
    let id: UUID
    var text: String
    var dueAt: Date
    var isDone: Bool = false
    var isDelivered: Bool = false
}

struct BuddyState: Codable {
    var heroId: String = "thor"          // "thor" | "iron" | "spidey" | "custom"
    var customName: String = "Buddy"
    var soundEnabled: Bool = true
    var stretchIntervalMin: Int = 45     // 30, 45, 60, 90, or 0 (never)
    var buddySize: Int = 96              // 72 (S), 96 (M), 128 (L)
    var duoPartnerId: String = ""        // "" = off, "auto" = iconic rival/partner, or specific heroId
    var chaseCursorEnabled: Bool = false
    var perchOnWindowsEnabled: Bool = true
    var pawsCount: Int = 0
    var streakDays: Int = 0
    var lastWinDayKey: String = ""
    var completedToday: Int = 0
    var lastDayKey: String = ""
    var reminders: [BuddyReminder] = []

    enum CodingKeys: String, CodingKey {
        case heroId, customName, soundEnabled, stretchIntervalMin, buddySize, duoPartnerId
        case chaseCursorEnabled, perchOnWindowsEnabled, pawsCount, streakDays, lastWinDayKey
        case completedToday, lastDayKey, reminders
    }

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        heroId = try c.decodeIfPresent(String.self, forKey: .heroId) ?? "thor"
        customName = try c.decodeIfPresent(String.self, forKey: .customName) ?? "Buddy"
        soundEnabled = try c.decodeIfPresent(Bool.self, forKey: .soundEnabled) ?? true
        stretchIntervalMin = try c.decodeIfPresent(Int.self, forKey: .stretchIntervalMin) ?? 45
        buddySize = try c.decodeIfPresent(Int.self, forKey: .buddySize) ?? 96
        duoPartnerId = try c.decodeIfPresent(String.self, forKey: .duoPartnerId) ?? ""
        chaseCursorEnabled = try c.decodeIfPresent(Bool.self, forKey: .chaseCursorEnabled) ?? false
        perchOnWindowsEnabled = try c.decodeIfPresent(Bool.self, forKey: .perchOnWindowsEnabled) ?? true
        pawsCount = try c.decodeIfPresent(Int.self, forKey: .pawsCount) ?? 0
        streakDays = try c.decodeIfPresent(Int.self, forKey: .streakDays) ?? 0
        lastWinDayKey = try c.decodeIfPresent(String.self, forKey: .lastWinDayKey) ?? ""
        completedToday = try c.decodeIfPresent(Int.self, forKey: .completedToday) ?? 0
        lastDayKey = try c.decodeIfPresent(String.self, forKey: .lastDayKey) ?? ""
        reminders = try c.decodeIfPresent([BuddyReminder].self, forKey: .reminders) ?? []
    }

    var displayName: String {
        if heroId == "custom" { return customName }
        return HeroCatalog.profile(for: heroId).shortName
    }
}

struct HeroProfile {
    let id: String
    let icon: String
    let shortName: String
    let fullName: String
    let realName: String
    let title: String
    let quote: String
    let greeting: String
    let pokeLines: [String]
    let powerLine: String
    let tossLine: String
    let completeLine: String
    let powerKind: String // "dash" | "fly" | "swing" | "smash" | "shield" | "stealth" | "arrow" | "kinetic" | "chaos" | "mystic" | "doom" | "zoomies"
    let sledColor: NSColor
    let particleColors: [NSColor]
}

enum HeroCatalog {
    static let all: [HeroProfile] = [
        HeroProfile(
            id: "thor", icon: "⚡", shortName: "Thor", fullName: "Thor Odinson",
            realName: "God of Thunder", title: "Avenger • Mjolnir",
            quote: "Bring me Thanos!",
            greeting: "For Asgard! ⚡",
            pokeLines: ["I'm worthy!", "Another!", "By Odin's beard!"],
            powerLine: "Thunder strikes! ⚡", tossLine: "Whoa! ⚡", completeLine: "Worthy win! +1 🐾",
            powerKind: "dash",
            sledColor: NSColor(calibratedRed: 0.24, green: 0.30, blue: 0.48, alpha: 1),
            particleColors: [.cyan, .systemYellow, .white]
        ),
        HeroProfile(
            id: "iron", icon: "🦾", shortName: "Iron", fullName: "Iron Man",
            realName: "Tony Stark", title: "Avenger • Mark Armor",
            quote: "I am Iron Man.",
            greeting: "Suit online. Ready! 🦾",
            pokeLines: ["Jarvis says hi.", "Don't scratch the paint.", "3000% charged."],
            powerLine: "Thrusters engaged! 🚀", tossLine: "Stabilizers online!", completeLine: "Genius move! +1 🐾",
            powerKind: "fly",
            sledColor: NSColor(calibratedRed: 0.85, green: 0.16, blue: 0.18, alpha: 1),
            particleColors: [.cyan, .systemYellow, .white]
        ),
        HeroProfile(
            id: "spidey", icon: "🕷️", shortName: "Spidey", fullName: "Spider-Man",
            realName: "Peter Parker", title: "Avenger • Web-Slinger",
            quote: "With great power comes great responsibility.",
            greeting: "Hey! Friendly buddy! 🕷️",
            pokeLines: ["My spider-sense tingled!", "Thwip!", "Need a hand?"],
            powerLine: "Thwip! 🕸️", tossLine: "Wheee! 🕸️", completeLine: "Nailed it! +1 🐾",
            powerKind: "swing",
            sledColor: NSColor(calibratedRed: 0.12, green: 0.37, blue: 0.82, alpha: 1),
            particleColors: [.white, .systemRed, .systemBlue]
        ),
        HeroProfile(
            id: "cap", icon: "🛡️", shortName: "Cap", fullName: "Captain America",
            realName: "Steve Rogers", title: "Avenger • Vibranium Shield",
            quote: "I can do this all day.",
            greeting: "Avengers, assemble! 🛡️",
            pokeLines: ["On your left!", "Language!", "Stay sharp, soldier."],
            powerLine: "Shield ricochet! 🛡️", tossLine: "I can do this all day!", completeLine: "Mission complete! +1 🐾",
            powerKind: "shield",
            sledColor: NSColor(calibratedRed: 0.13, green: 0.34, blue: 0.70, alpha: 1),
            particleColors: [.systemRed, .white, .systemBlue]
        ),
        HeroProfile(
            id: "hulk", icon: "💚", shortName: "Hulk", fullName: "The Hulk",
            realName: "Bruce Banner", title: "Avenger • Gamma Power",
            quote: "Hulk smash!",
            greeting: "HULK READY! 💚",
            pokeLines: ["Hulk is strongest!", "Don't make me angry.", "Always angry."],
            powerLine: "HULK SMASH! 💥", tossLine: "HULK FLY!", completeLine: "PUNY TASK DONE! +1 🐾",
            powerKind: "smash",
            sledColor: NSColor(calibratedRed: 0.46, green: 0.26, blue: 0.60, alpha: 1),
            particleColors: [.systemGreen, .systemPurple, .systemYellow]
        ),
        HeroProfile(
            id: "widow", icon: "🕸️", shortName: "Widow", fullName: "Black Widow",
            realName: "Natasha Romanoff", title: "Avenger • Widow's Bite",
            quote: "I've got red in my ledger.",
            greeting: "Target acquired. 🕶️",
            pokeLines: ["Eyes on the mission.", "Ledger cleared.", "Clean shot."],
            powerLine: "Widow's Bite! ⚡", tossLine: "Tactical vault!", completeLine: "Objective clear. +1 🐾",
            powerKind: "stealth",
            sledColor: NSColor(calibratedRed: 0.18, green: 0.19, blue: 0.24, alpha: 1),
            particleColors: [.cyan, .systemRed, .white]
        ),
        HeroProfile(
            id: "hawkeye", icon: "🏹", shortName: "Hawkeye", fullName: "Hawkeye",
            realName: "Clint Barton", title: "Avenger • Trick Arrows",
            quote: "I got a bow and arrow.",
            greeting: "Bullseye ready! 🏹",
            pokeLines: ["Never miss.", "Trick arrow loaded!", "Hold still!"],
            powerLine: "Bullseye! 🏹", tossLine: "Grapple arrow!", completeLine: "Direct hit! +1 🐾",
            powerKind: "arrow",
            sledColor: NSColor(calibratedRed: 0.52, green: 0.24, blue: 0.77, alpha: 1),
            particleColors: [.systemPurple, .white, .systemYellow]
        ),
        HeroProfile(
            id: "panther", icon: "🐾", shortName: "Panther", fullName: "Black Panther",
            realName: "T'Challa", title: "Avenger • King of Wakanda",
            quote: "Wakanda Forever!",
            greeting: "Wakanda Forever! 🐾",
            pokeLines: ["Vibranium holds.", "I never freeze.", "Lead with honor."],
            powerLine: "Kinetic surge! 💜", tossLine: "Graceful landing!", completeLine: "For Wakanda! +1 🐾",
            powerKind: "kinetic",
            sledColor: NSColor(calibratedRed: 0.20, green: 0.14, blue: 0.34, alpha: 1),
            particleColors: [.systemPurple, .white, .magenta]
        ),
        HeroProfile(
            id: "scarlet", icon: "🔮", shortName: "Wanda", fullName: "Scarlet Witch",
            realName: "Wanda Maximoff", title: "Avenger • Chaos Magic",
            quote: "I don't need you to tell me who I am.",
            greeting: "Reality bends! 🔮",
            pokeLines: ["Chaos obeys.", "Feel that hex?", "Focus, friend."],
            powerLine: "Chaos surge! ❤️‍🔥", tossLine: "Levitating!", completeLine: "Manifested! +1 🐾",
            powerKind: "chaos",
            sledColor: NSColor(calibratedRed: 0.68, green: 0.12, blue: 0.24, alpha: 1),
            particleColors: [.systemRed, .systemPink, .magenta]
        ),
        HeroProfile(
            id: "strange", icon: "👁️", shortName: "Strange", fullName: "Doctor Strange",
            realName: "Stephen Strange", title: "Sorcerer Supreme • Mystic Arts",
            quote: "Dormammu, I've come to bargain.",
            greeting: "Portal open! 👁️",
            pokeLines: ["By the Vishanti!", "Cloak likes you.", "Time keeps ticking."],
            powerLine: "Mystic arts! ✨", tossLine: "Cloak engaged!", completeLine: "1 in 14,000,605! +1 🐾",
            powerKind: "mystic",
            sledColor: NSColor(calibratedRed: 0.72, green: 0.16, blue: 0.20, alpha: 1),
            particleColors: [.systemOrange, .systemYellow, .systemGreen]
        ),
        HeroProfile(
            id: "doom", icon: "👑", shortName: "Doom", fullName: "Doctor Doom",
            realName: "Victor von Doom", title: "Monarch of Latveria • Sorcery & Tech",
            quote: "There is only Doom!",
            greeting: "There is only DOOM! 👑",
            pokeLines: ["You dare poke Doom?!", "Foot dive!", "Hmph. Adequate."],
            powerLine: "Latveria reigns! 🟢", tossLine: "You dare toss Doom?!", completeLine: "Doom approves. +1 🐾",
            powerKind: "doom",
            sledColor: NSColor(calibratedRed: 0.14, green: 0.38, blue: 0.24, alpha: 1),
            particleColors: [.systemGreen, .cyan, .systemYellow]
        ),
        HeroProfile(
            id: "custom", icon: "🐶", shortName: "Custom", fullName: "Custom Buddy",
            realName: "Your Own Pet Pack", title: "pixel/ folder",
            quote: "Good human!",
            greeting: "Woof! Ready to help! 🐾",
            pokeLines: ["*happy tail wag*", "Boop! 🐾", "Treats?"],
            powerLine: "Zoomies! 🐾", tossLine: "Again! Again!", completeLine: "Good human! +1 🐾",
            powerKind: "zoomies",
            sledColor: NSColor(calibratedRed: 0.48, green: 0.34, blue: 0.22, alpha: 1),
            particleColors: [.systemPink, .systemYellow, .cyan]
        )
    ]

    static func profile(for id: String) -> HeroProfile {
        all.first(where: { $0.id == id }) ?? all[0]
    }

    static func autoRival(for heroId: String) -> String {
        switch heroId {
        case "doom": return "strange"
        case "strange": return "doom"
        case "iron": return "spidey"
        case "spidey": return "iron"
        case "thor": return "hulk"
        case "hulk": return "thor"
        case "cap": return "iron"
        case "widow": return "hawkeye"
        case "hawkeye": return "widow"
        case "scarlet": return "strange"
        case "panther": return "cap"
        default: return "spidey"
        }
    }

    static func banter(mainId: String, partnerId: String) -> (String, String) {
        let pair = Set([mainId, partnerId])
        if pair == Set(["doom", "strange"]) {
            return mainId == "doom"
                ? ("DOOM bows to no sorcerer! 👑", "Careful with that ego, Victor. ✨")
                : ("Mind the cloak, Victor. 👁️", "Bah! Latverian magic is supreme! 👑")
        }
        if pair == Set(["iron", "spidey"]) {
            return mainId == "iron"
                ? ("Kid, don't touch that button. 🦾", "Whoa Mr. Stark, cool upgrade! 🕷️")
                : ("Hey Mr. Stark!! 🕷️", "Eyes on the task, Underoos! 🦾")
        }
        if pair == Set(["thor", "hulk"]) {
            return mainId == "thor"
                ? ("Surely I am strongest Avenger! ⚡", "NO! HULK STRONGEST!! 💚")
                : ("HULK STRONGEST AVENGER! 💚", "Haha! Point Break disagrees! ⚡")
        }
        if pair == Set(["cap", "iron"]) {
            return mainId == "cap"
                ? ("I can do this all day. 🛡️", "Yeah, I know, Cap. I know. 🦾")
                : ("Doth mother know you wear drapes? 🦾", "Focus up, Stark! 🛡️")
        }
        if pair == Set(["widow", "hawkeye"]) {
            return mainId == "widow"
                ? ("Just like Budapest? 🕶️", "We remember Budapest differently! 🏹")
                : ("Bet I don't miss. 🏹", "Show-off. 🕶️")
        }
        if pair == Set(["scarlet", "strange"]) {
            return mainId == "scarlet"
                ? ("Reality bends to me. 🔮", "Keep the multiverse intact, Wanda! 👁️")
                : ("Stick to the Mystic Arts. 👁️", "I make my own rules! 🔮")
        }
        if pair == Set(["panther", "cap"]) {
            return mainId == "panther"
                ? ("Somebody get this man a shield! 🐾", "Wakanda has our back. 🛡️")
                : ("Good to see you, T'Challa. 🛡️", "Wakanda Forever, Captain! 🐾")
        }
        if mainId == "doom" {
            return ("Kneel before DOOM! 👑", HeroCatalog.profile(for: partnerId).quote)
        }
        if partnerId == "doom" {
            return (HeroCatalog.profile(for: mainId).greeting, "Insignificant! There is only DOOM! 👑")
        }
        return (HeroCatalog.profile(for: mainId).greeting, HeroCatalog.profile(for: partnerId).quote)
    }
}

enum PlainWordParser {
    /// Parses reminders like:
    ///   "drink water in 20 min"
    ///   "call mom at 5pm"
    ///   "stretch in 1 hour"
    ///   "sleep at 10:30pm"
    ///   "read book tonight"
    static func parse(_ raw: String, now: Date = Date()) -> (text: String, dueAt: Date) {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return ("Quick reminder", now.addingTimeInterval(600)) }

        let lower = trimmed.lowercased()
        let cal = Calendar.current

        // 1. Relative: "in X min / mins / minutes / hr / hour / sec"
        let relPattern = #"\bin\s+(\d+)\s*(s|sec|secs|second|seconds|m|min|mins|minute|minutes|h|hr|hrs|hour|hours)\b"#
        if let regex = try? NSRegularExpression(pattern: relPattern, options: .caseInsensitive),
           let m = regex.firstMatch(in: lower, range: NSRange(lower.startIndex..., in: lower)),
           let numRange = Range(m.range(at: 1), in: lower),
           let unitRange = Range(m.range(at: 2), in: lower),
           let value = Double(lower[numRange]) {
            let unit = String(lower[unitRange])
            let seconds: Double
            if unit.hasPrefix("s") { seconds = value }
            else if unit.hasPrefix("h") { seconds = value * 3600 }
            else { seconds = value * 60 }

            let clean = removeMatch(from: trimmed, range: m.range)
            return (clean.isEmpty ? trimmed : clean, now.addingTimeInterval(seconds))
        }

        // 2. Clock time: "at 5pm", "at 10:30 am", "at 17:45"
        let atPattern = #"\b(?:tomorrow\s+)?at\s+(\d{1,2})(?::(\d{2}))?\s*(am|pm)?\b"#
        if let regex = try? NSRegularExpression(pattern: atPattern, options: .caseInsensitive),
           let m = regex.firstMatch(in: lower, range: NSRange(lower.startIndex..., in: lower)),
           let hrRange = Range(m.range(at: 1), in: lower),
           var hour = Int(lower[hrRange]) {
            var minute = 0
            if m.range(at: 2).location != NSNotFound, let minRange = Range(m.range(at: 2), in: lower) {
                minute = Int(lower[minRange]) ?? 0
            }
            if m.range(at: 3).location != NSNotFound, let apRange = Range(m.range(at: 3), in: lower) {
                let ap = lower[apRange]
                if ap == "pm" && hour < 12 { hour += 12 }
                if ap == "am" && hour == 12 { hour = 0 }
            }

            var comps = cal.dateComponents([.year, .month, .day], from: now)
            comps.hour = min(23, max(0, hour))
            comps.minute = min(59, max(0, minute))
            comps.second = 0

            var target = cal.date(from: comps) ?? now.addingTimeInterval(3600)
            let wantsTomorrow = lower.contains("tomorrow")
            if wantsTomorrow || target <= now {
                target = cal.date(byAdding: .day, value: 1, to: target) ?? target.addingTimeInterval(86400)
            }
            let clean = removeMatch(from: trimmed, range: m.range)
            return (clean.isEmpty ? trimmed : clean, target)
        }

        // 3. Keyword: "tonight" -> 9:00 PM today
        if lower.contains("tonight") {
            let target = tonightDate(from: now)
            let clean = trimmed.replacingOccurrences(of: "tonight", with: "", options: .caseInsensitive)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            return (clean.isEmpty ? trimmed : clean, target)
        }

        // Fallback: 15 minutes from now
        return (trimmed, now.addingTimeInterval(15 * 60))
    }

    static func tonightDate(from now: Date = Date()) -> Date {
        let cal = Calendar.current
        var comps = cal.dateComponents([.year, .month, .day], from: now)
        comps.hour = 21
        comps.minute = 0
        comps.second = 0
        var target = cal.date(from: comps) ?? now.addingTimeInterval(3600 * 3)
        if target <= now {
            target = now.addingTimeInterval(3600 * 2)
        }
        return target
    }

    private static func removeMatch(from text: String, range: NSRange) -> String {
        guard let r = Range(range, in: text) else { return text }
        var copy = text
        copy.removeSubrange(r)
        return copy.replacingOccurrences(of: "  ", with: " ").trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

final class StateStore {
    static let shared = StateStore()
    private let fileURL: URL

    var state: BuddyState {
        didSet { save() }
    }

    private init() {
        let fm = FileManager.default
        let support = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = support.appendingPathComponent("MarvelPixelBuddy", isDirectory: true)
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("state.json")

        if let data = try? Data(contentsOf: fileURL),
           let decoded = try? JSONDecoder().decode(BuddyState.self, from: data) {
            state = decoded
        } else {
            state = BuddyState()
        }
        rollDayIfNeeded()
    }

    func rollDayIfNeeded() {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let today = fmt.string(from: Date())
        if state.lastDayKey != today {
            state.lastDayKey = today
            state.completedToday = 0
            state.reminders.removeAll(where: { $0.isDone })
        }
    }

    func recordWin(points: Int = 1, countTask: Bool = true) {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let now = Date()
        let today = fmt.string(from: now)
        let yesterday = fmt.string(from: Calendar.current.date(byAdding: .day, value: -1, to: now) ?? now)

        if state.lastWinDayKey != today {
            if state.lastWinDayKey == yesterday {
                state.streakDays += 1
            } else {
                state.streakDays = max(1, state.streakDays == 0 ? 1 : 1)
            }
            state.lastWinDayKey = today
        } else if state.streakDays == 0 {
            state.streakDays = 1
        }
        state.pawsCount += points
        if countTask {
            state.completedToday += 1
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(state) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }
}

enum FullScreenDetector {
    /// Detects if another application is running a full-screen video, game, or slideshow.
    static func isAnotherAppFullScreen() -> Bool {
        guard let mainScreen = NSScreen.main else { return false }
        let screenFrame = mainScreen.frame
        let myPid = ProcessInfo.processInfo.processIdentifier

        guard let windowList = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else {
            return false
        }

        for info in windowList {
            guard let pid = info[kCGWindowOwnerPID as String] as? Int32, pid != myPid else { continue }
            guard let layer = info[kCGWindowLayer as String] as? Int, layer == 0 else { continue }
            guard let owner = info[kCGWindowOwnerName as String] as? String,
                  owner != "Window Server", owner != "Dock", owner != "Finder" else { continue }
            guard let boundsDict = info[kCGWindowBounds as String] as? [String: Any],
                  let w = boundsDict["Width"] as? CGFloat,
                  let h = boundsDict["Height"] as? CGFloat else { continue }

            if w >= screenFrame.width - 2 && h >= screenFrame.height - 2 {
                return true
            }
        }
        return false
    }
}

struct WindowLedge: Equatable {
    let windowId: Int
    let ownerName: String
    let minX: CGFloat
    let maxX: CGFloat
    let y: CGFloat      // Top edge of the window in flipped stageView coordinates
    let frame: CGRect   // Full window rect in flipped stageView coordinates
}

enum WindowLedgeTracker {
    private static let ignoredOwners: Set<String> = [
        "Window Server", "Dock", "Finder", "Control Center",
        "Notification Center", "SystemUIServer", "Spotlight",
        "Wallpaper", "TextInputMenuAgent", "AutoFill"
    ]

    /// Returns visible, unobstructed top-edge window ledges in flipped stageView coordinates (front-to-back).
    static func visibleLedges(spriteSize: CGFloat) -> [WindowLedge] {
        guard let mainScreen = NSScreen.main else { return [] }
        let primaryHeight = NSScreen.screens.first?.frame.height ?? mainScreen.frame.height
        let vis = mainScreen.visibleFrame
        let visTopQuartz = primaryHeight - vis.maxY
        let myPid = ProcessInfo.processInfo.processIdentifier

        guard let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else {
            return []
        }

        var ledges: [WindowLedge] = []
        var higherRects: [CGRect] = []

        for info in list {
            guard let pid = info[kCGWindowOwnerPID as String] as? Int32, pid != myPid else { continue }
            guard let layer = info[kCGWindowLayer as String] as? Int, layer == 0 else { continue }
            guard let owner = info[kCGWindowOwnerName as String] as? String, !ignoredOwners.contains(owner) else { continue }
            if let alpha = info[kCGWindowAlpha as String] as? Double, alpha < 0.2 { continue }
            guard let wid = info[kCGWindowNumber as String] as? Int else { continue }
            guard let b = info[kCGWindowBounds as String] as? [String: Any],
                  let qx = b["X"] as? CGFloat,
                  let qy = b["Y"] as? CGFloat,
                  let qw = b["Width"] as? CGFloat,
                  let qh = b["Height"] as? CGFloat else { continue }

            // Ignore tiny utility popups/toolbars
            guard qw >= 200 && qh >= 120 else { continue }

            // Convert Quartz top-left -> stageView flipped coordinates
            let sx = qx - vis.minX
            let sy = qy - visTopQuartz
            let rect = CGRect(x: sx, y: sy, width: qw, height: qh)

            // Only keep ledges where the buddy has room to stand without clipping the menu bar or bottom dock
            let minHeadroom = max(44, spriteSize * 0.65)
            let maxY = vis.height - spriteSize * 0.6
            if sy >= minHeadroom && sy <= maxY {
                let clippedMinX = max(8, sx + 14)
                let clippedMaxX = min(vis.width - 8, sx + qw - 14)
                if clippedMaxX - clippedMinX >= spriteSize * 1.1 {
                    // Check if the center of the top edge is covered by an earlier (front-most) window
                    let midPt = CGPoint(x: (clippedMinX + clippedMaxX) * 0.5, y: sy + 2)
                    let covered = higherRects.contains(where: { $0.contains(midPt) })
                    if !covered {
                        ledges.append(WindowLedge(
                            windowId: wid,
                            ownerName: owner,
                            minX: clippedMinX,
                            maxX: clippedMaxX,
                            y: sy,
                            frame: rect
                        ))
                    }
                }
            }

            higherRects.append(rect)
        }
        return ledges
    }
}
