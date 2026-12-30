import AppKit
import Foundation

// MARK: - Top-1% Autonomous Full-Screen Hero Engine (Swift + AppKit)

enum HeroActionMode: Equatable {
    case idle
    case napping
    case patrolWalk
    case cursorChase
    case spideyWebSwing
    case spideyUpsideDownHang
    case ironJetFlight
    case thorLightningDash
    case capShieldThrow
    case hulkGammaSmash
    case widowGrappleBite
    case hawkeyeArrowVolley
    case pantherKineticDash
    case scarletChaosOrbit
    case strangePortalStep
    case doomArcaneHover
    case dragged
    case airborneToss
    case sledBackingIn(reminder: BuddyReminder)
    case holdingReminder(reminder: BuddyReminder)
    case stretchWalk
    case celebrate
    case patting(stage: Int)
}

struct PixelParticle {
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var life: CGFloat
    var decay: CGFloat
    var size: CGFloat
    var kind: String // "heart" | "sparkle" | "jet" | "bolt" | "dust" | "zzz"
    var color: NSColor
}

struct FlyingProjectile {
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var rotation: CGFloat
    var kind: String // "shield" | "arrow" | "doombolt"
    var bouncesLeft: Int
    var returning: Bool
    var life: Int
}

struct ShockwaveRing {
    var cx: CGFloat
    var cy: CGFloat
    var radius: CGFloat
    var maxRadius: CGFloat
    var color: NSColor
    var isDiamond: Bool
}

struct MysticPortal {
    var cx: CGFloat
    var cy: CGFloat
    var radius: CGFloat
    var life: Int
    var maxLife: Int
}

struct AfterimageGhost {
    var x: CGFloat
    var y: CGFloat
    var facingRight: Bool
    var life: CGFloat
    var tint: NSColor
}

struct GuestHero {
    var heroId: String
    var sprites: SpritePack
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var facingRight: Bool
    var speech: String?
    var lifeTicks: Int
}

struct DuoPartnerActor {
    var heroId: String
    var sprites: SpritePack
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var facingRight: Bool
    var isWalking: Bool
    var modeTicks: Int
    var speech: String?
    var speechLife: CGFloat
}

struct HeroQuips {
    static func greeting(heroId: String) -> String { HeroCatalog.profile(for: heroId).greeting }
    static func poke(heroId: String) -> String { HeroCatalog.profile(for: heroId).pokeLines.randomElement() ?? "Hi!" }
    static func power(heroId: String) -> String { HeroCatalog.profile(for: heroId).powerLine }
    static func toss(heroId: String) -> String { HeroCatalog.profile(for: heroId).tossLine }
    static func complete(heroId: String) -> String { HeroCatalog.profile(for: heroId).completeLine }

    static func patStage(_ stage: Int) -> String {
        switch stage {
        case 0: return "Ooh, nice!"
        case 1: return "Happy noises ^ ^"
        case 2: return "Right there..."
        case 3: return "*paw paddle*"
        default: return "MAXIMUM BELLY RUB! ♥"
        }
    }
}

final class FullScreenHeroStageView: NSView {
    var sprites: SpritePack!
    var heroId: String = "thor"
    var heroName: String = "Thor"
    var mode: HeroActionMode = .idle
    var animTick: Int = 0
    var spriteFrame: Int = 0

    // Full-screen hero physics coordinates (top-left flipped space)
    var heroX: CGFloat = 200
    var heroY: CGFloat = 400
    var heroVx: CGFloat = 0
    var heroVy: CGFloat = 0
    var facingRight: Bool = true
    var spriteRotationDeg: CGFloat = 0
    var heroAlpha: CGFloat = 1.0

    // Squash & stretch spring
    var scaleX: CGFloat = 1.0
    var scaleY: CGFloat = 1.0
    var targetScaleX: CGFloat = 1.0
    var targetScaleY: CGFloat = 1.0

    // Speech bubble
    var speechText: String?
    var speechLife: CGFloat = 0

    // Web / Grapple anchor
    var webAnchorX: CGFloat = 300
    var webAnchorY: CGFloat = 0

    // Window-top perch surface Y (nil when on desktop floor)
    var perchedSurfaceY: CGFloat? = nil

    // Active patting meter (0..4 when rubbing)
    var patMeterStage: Int? = nil

    // Bespoke FX collections
    var particles: [PixelParticle] = []
    var projectiles: [FlyingProjectile] = []
    var shockwaves: [ShockwaveRing] = []
    var portals: [MysticPortal] = []
    var afterimages: [AfterimageGhost] = []
    var guests: [GuestHero] = []
    var duoPartner: DuoPartnerActor? = nil

    var onClickPartner: (() -> Void)?
    var onClickHero: ((NSEvent.ModifierFlags) -> Void)?
    var onDoubleClickHero: ((NSEvent.ModifierFlags) -> Void)?
    var onDragStart: ((NSPoint) -> Void)?
    var onDragMove: ((NSPoint) -> Void)?
    var onDragEnd: ((CGFloat, CGFloat) -> Void)?
    var onRightRubProgress: ((CGFloat) -> Void)?
    var onRightRubEnd: (() -> Void)?

    private var isDraggingHero = false
    private var dragMoved = false
    private var dragOffset = NSPoint.zero
    private var lastDragPt = NSPoint.zero
    private var lastDragVx: CGFloat = 0
    private var lastDragVy: CGFloat = 0

    private var isRightRubbing = false
    private var lastRubPt = NSPoint.zero

    var spriteSize: CGFloat = 96

    override var isFlipped: Bool { true }

    func heroRect() -> NSRect {
        NSRect(x: heroX, y: heroY, width: spriteSize, height: spriteSize)
    }

    func isPointOnHero(_ pt: NSPoint) -> Bool {
        heroRect().insetBy(dx: -12, dy: -12).contains(pt)
    }

    func isPointOnPartner(_ pt: NSPoint) -> Bool {
        guard let p = duoPartner else { return false }
        return NSRect(x: p.x, y: p.y, width: spriteSize, height: spriteSize).insetBy(dx: -10, dy: -10).contains(pt)
    }

    func applySquash(sx: CGFloat, sy: CGFloat) {
        scaleX = sx
        scaleY = sy
    }

    func showSpeech(_ text: String, durationSec: CGFloat = 2.4) {
        speechText = text
        speechLife = durationSec
    }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.clear.setFill()
        dirtyRect.fill()

        guard let sprites = sprites, let ctx = NSGraphicsContext.current else { return }
        ctx.imageInterpolation = .none
        ctx.shouldAntialias = false

        let floorY = bounds.height - spriteSize - 10

        // 0. Draw Doctor Strange Sling Ring Portals & Shockwave Rings behind characters
        for portal in portals {
            drawMysticPortal(portal)
        }
        for ring in shockwaves {
            drawShockwaveRing(ring)
        }

        // 0b. Draw Permanent Duo / Rival Partner + Guest Squad Cameos
        if let p = duoPartner {
            drawDuoPartner(p, floorY: floorY)
        }
        for g in guests {
            drawGuestHero(g, floorY: floorY)
        }

        // 0c. Draw Kinetic Afterimages (Black Panther / Thor / Widow)
        for ghost in afterimages {
            let gImg = sprites.walkFrames[spriteFrame % sprites.walkFrames.count]
            NSGraphicsContext.saveGraphicsState()
            let gt = NSAffineTransform()
            gt.translateX(by: ghost.x + spriteSize / 2, yBy: ghost.y + spriteSize)
            gt.scaleX(by: ghost.facingRight ? 1 : -1, yBy: 1)
            gt.translateX(by: -spriteSize / 2, yBy: -spriteSize)
            gt.concat()
            gImg.draw(
                in: NSRect(x: 0, y: 0, width: spriteSize, height: spriteSize),
                from: .zero,
                operation: .sourceOver,
                fraction: ghost.life * 0.45,
                respectFlipped: true,
                hints: [.interpolation: NSImageInterpolation.none.rawValue]
            )
            NSGraphicsContext.restoreGraphicsState()
        }

        // 1. Superhero Tether / Sled / Aura FX behind sprite
        switch mode {
        case .spideyWebSwing, .spideyUpsideDownHang:
            drawPixelCable(
                from: NSPoint(x: webAnchorX, y: webAnchorY),
                to: NSPoint(x: heroX + spriteSize / 2, y: heroY + (mode == .spideyUpsideDownHang ? 14 : 24)),
                color: NSColor(calibratedWhite: 0.96, alpha: 0.95)
            )
        case .widowGrappleBite:
            drawPixelCable(
                from: NSPoint(x: webAnchorX, y: webAnchorY),
                to: NSPoint(x: heroX + spriteSize / 2, y: heroY + 18),
                color: NSColor(calibratedRed: 0.25, green: 0.88, blue: 1.0, alpha: 0.92)
            )
        case .doomArcaneHover:
            drawDoomForceSphere()
        case .sledBackingIn, .holdingReminder:
            drawHeroHoverSled(at: NSPoint(x: heroX + spriteSize - 8, y: heroY + spriteSize - 24))
        case .stretchWalk:
            drawStretchSign(at: NSPoint(x: heroX + spriteSize - 22, y: heroY - 24))
        default:
            break
        }

        // Ground or Window-Ledge shadow when near surface
        let shadowSurfaceY = perchedSurfaceY ?? (floorY + spriteSize)
        let heroFeetY = heroY + spriteSize
        let heightAboveSurface = shadowSurfaceY - heroFeetY
        if heightAboveSurface > -14 && heightAboveSurface < 140 && mode != .spideyUpsideDownHang && heroAlpha > 0.2 {
            let factor = max(0.20, 1.0 - max(0, heightAboveSurface) / 160.0)
            NSColor(calibratedWhite: 0.04, alpha: 0.34 * factor * heroAlpha).setFill()
            let sw = (spriteSize * 0.65) * factor * scaleX
            NSRect(x: heroX + (spriteSize - sw) / 2, y: shadowSurfaceY - 5, width: sw, height: 5).fill()
        }

        // 2. Pick Sprite Frame
        let img: NSImage
        switch mode {
        case .idle, .spideyUpsideDownHang, .dragged, .airborneToss, .capShieldThrow, .hawkeyeArrowVolley, .strangePortalStep:
            img = sprites.idle
        case .napping:
            img = sprites.patHappyFrames[0]
        case .patrolWalk, .cursorChase, .sledBackingIn, .stretchWalk, .spideyWebSwing,
             .ironJetFlight, .thorLightningDash, .widowGrappleBite, .pantherKineticDash,
             .scarletChaosOrbit, .doomArcaneHover, .hulkGammaSmash:
            img = sprites.walkFrames[spriteFrame % sprites.walkFrames.count]
        case .holdingReminder:
            img = sprites.hold
        case .celebrate:
            img = sprites.celebrate
        case .patting(let stage):
            switch stage {
            case 0: img = sprites.patWagFrames[spriteFrame % sprites.patWagFrames.count]
            case 1: img = sprites.patHappyFrames[spriteFrame % sprites.patHappyFrames.count]
            case 2: img = sprites.patTiltFrames[spriteFrame % sprites.patTiltFrames.count]
            case 3: img = sprites.patPawFrames[spriteFrame % sprites.patPawFrames.count]
            default: img = sprites.patBellyFrames[spriteFrame % sprites.patBellyFrames.count]
            }
        }

        // 3. Draw Main Hero Sprite
        if heroAlpha > 0.02 {
            let dst = heroRect()
            let bobOffset: CGFloat = (mode == .idle)
                ? round(sin(CGFloat(animTick) * 0.09) * 1.6)
                : (mode == .napping ? round(sin(CGFloat(animTick) * 0.05) * 1.2) + 2 : 0)
            let napSquashY: CGFloat = (mode == .napping) ? 0.92 : 1.0
            let napSquashX: CGFloat = (mode == .napping) ? 1.06 : 1.0

            NSGraphicsContext.saveGraphicsState()
            let t = NSAffineTransform()
            if mode == .spideyUpsideDownHang {
                t.translateX(by: dst.midX, yBy: dst.midY)
                t.rotate(byDegrees: 180 + spriteRotationDeg)
                t.scaleX(by: scaleX, yBy: scaleY)
                t.translateX(by: -dst.width / 2, yBy: -dst.height / 2)
            } else {
                t.translateX(by: dst.midX, yBy: dst.maxY + bobOffset)
                if spriteRotationDeg != 0 { t.rotate(byDegrees: spriteRotationDeg) }
                t.scaleX(by: (facingRight ? 1 : -1) * scaleX * napSquashX, yBy: scaleY * napSquashY)
                t.translateX(by: -dst.width / 2, yBy: -dst.height)
            }
            t.concat()

            img.draw(
                in: NSRect(x: 0, y: 0, width: dst.width, height: dst.height),
                from: .zero,
                operation: .sourceOver,
                fraction: heroAlpha,
                respectFlipped: true,
                hints: [.interpolation: NSImageInterpolation.none.rawValue]
            )
            NSGraphicsContext.restoreGraphicsState()
        }

        // 3b. Scarlet Witch 3D Orbiting Chaos Hex Orbs (drawn in front when z > 0)
        if mode == .scarletChaosOrbit {
            drawScarletChaosOrbs()
        }

        // 4. Flying Projectiles (Cap's Vibranium Shield, Hawkeye's Trick Arrow, Doom's Arcane Bolts)
        for proj in projectiles {
            drawProjectile(proj)
        }

        // 5. Particles
        for p in particles {
            drawPixelParticle(p)
        }

        // 6. Patting 5-Stage Heart Meter
        if let stage = patMeterStage {
            drawPatMeter(stage: stage)
        }

        // 7. Floating Speech Bubble
        if let text = speechText, speechLife > 0 {
            drawSpeechBubble(text: text, atX: heroX, atY: heroY, widthRef: spriteSize, alpha: min(1.0, speechLife * 2.5))
        }
    }

    private func drawDuoPartner(_ p: DuoPartnerActor, floorY: CGFloat) {
        let img: NSImage
        if p.vy < -1.5 {
            img = p.sprites.celebrate
        } else if p.isWalking {
            img = p.sprites.walkFrames[spriteFrame % p.sprites.walkFrames.count]
        } else {
            img = p.sprites.idle
        }
        if p.y > floorY - 120 {
            NSColor(calibratedWhite: 0.04, alpha: 0.28).setFill()
            NSRect(x: p.x + spriteSize * 0.18, y: floorY + spriteSize - 6, width: spriteSize * 0.64, height: 5).fill()
        }
        let bob: CGFloat = (!p.isWalking && abs(p.vy) < 0.5) ? round(sin(CGFloat(animTick + 20) * 0.09) * 1.5) : 0
        NSGraphicsContext.saveGraphicsState()
        let t = NSAffineTransform()
        t.translateX(by: p.x + spriteSize / 2, yBy: p.y + spriteSize + bob)
        t.scaleX(by: p.facingRight ? 1 : -1, yBy: 1)
        t.translateX(by: -spriteSize / 2, yBy: -spriteSize)
        t.concat()
        img.draw(
            in: NSRect(x: 0, y: 0, width: spriteSize, height: spriteSize),
            from: .zero,
            operation: .sourceOver,
            fraction: 1.0,
            respectFlipped: true,
            hints: [.interpolation: NSImageInterpolation.none.rawValue]
        )
        NSGraphicsContext.restoreGraphicsState()
        if let sp = p.speech, p.speechLife > 0 {
            drawSpeechBubble(text: sp, atX: p.x, atY: p.y, widthRef: spriteSize, alpha: min(1.0, p.speechLife * 2.5))
        }
    }

    private func drawGuestHero(_ g: GuestHero, floorY: CGFloat) {
        let img = g.vy < -1 ? g.sprites.celebrate : g.sprites.walkFrames[spriteFrame % g.sprites.walkFrames.count]
        let alpha: CGFloat = min(1.0, CGFloat(g.lifeTicks) / 25.0)
        if g.y > floorY - 120 {
            NSColor(calibratedWhite: 0.04, alpha: 0.25 * alpha).setFill()
            NSRect(x: g.x + spriteSize * 0.2, y: floorY + spriteSize - 6, width: spriteSize * 0.6, height: 5).fill()
        }
        NSGraphicsContext.saveGraphicsState()
        let t = NSAffineTransform()
        t.translateX(by: g.x + spriteSize / 2, yBy: g.y + spriteSize)
        t.scaleX(by: g.facingRight ? 1 : -1, yBy: 1)
        t.translateX(by: -spriteSize / 2, yBy: -spriteSize)
        t.concat()
        img.draw(
            in: NSRect(x: 0, y: 0, width: spriteSize, height: spriteSize),
            from: .zero,
            operation: .sourceOver,
            fraction: alpha,
            respectFlipped: true,
            hints: [.interpolation: NSImageInterpolation.none.rawValue]
        )
        NSGraphicsContext.restoreGraphicsState()
        if let sp = g.speech, g.lifeTicks > 35 {
            drawSpeechBubble(text: sp, atX: g.x, atY: g.y, widthRef: spriteSize, alpha: alpha)
        }
    }

    private func drawDoomForceSphere() {
        let cx = heroX + spriteSize / 2
        let cy = heroY + spriteSize / 2
        let pulse = sin(CGFloat(animTick) * 0.16) * 4
        let r = spriteSize * 0.56 + pulse
        NSColor(calibratedRed: 0.18, green: 0.95, blue: 0.55, alpha: 0.16).setFill()
        NSBezierPath(ovalIn: NSRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)).fill()
        // Pixelated emerald rune ring
        NSColor(calibratedRed: 0.35, green: 1.0, blue: 0.68, alpha: 0.85).setFill()
        for i in 0..<20 {
            let ang = CGFloat(i) * (.pi * 2 / 20) + CGFloat(animTick) * 0.05
            let px = round((cx + cos(ang) * r) / 3) * 3
            let py = round((cy + sin(ang) * r) / 3) * 3
            NSRect(x: px, y: py, width: 4, height: 4).fill()
        }
    }

    private func drawScarletChaosOrbs() {
        let cx = heroX + spriteSize / 2
        let cy = heroY + spriteSize * 0.52
        for i in 0..<3 {
            let phase = CGFloat(animTick) * 0.11 + CGFloat(i) * (.pi * 2 / 3)
            let ox = cx + cos(phase) * (spriteSize * 0.58)
            let oy = cy + sin(phase) * 16
            NSColor(calibratedRed: 1.0, green: 0.18, blue: 0.45, alpha: 0.45).setFill()
            NSRect(x: ox - 9, y: oy - 9, width: 18, height: 18).fill()
            NSColor(calibratedRed: 1.0, green: 0.38, blue: 0.64, alpha: 0.95).setFill()
            NSRect(x: ox - 6, y: oy - 6, width: 12, height: 12).fill()
            NSColor.white.setFill()
            NSRect(x: ox - 2, y: oy - 2, width: 4, height: 4).fill()
        }
    }

    private func drawMysticPortal(_ portal: MysticPortal) {
        let alpha = min(1.0, CGFloat(portal.life) / 18.0)
        let r = portal.radius
        // Warm dark mystic interior
        NSColor(calibratedRed: 0.12, green: 0.06, blue: 0.18, alpha: 0.55 * alpha).setFill()
        NSBezierPath(ovalIn: NSRect(x: portal.cx - r * 0.7, y: portal.cy - r, width: r * 1.4, height: r * 2)).fill()
        // Spinning Eldritch orange/gold pixel sparks
        let count = 22
        for i in 0..<count {
            let ang = CGFloat(i) * (.pi * 2 / CGFloat(count)) + CGFloat(animTick) * 0.14
            let px = round((portal.cx + cos(ang) * r * 0.72) / 3) * 3
            let py = round((portal.cy + sin(ang) * r) / 3) * 3
            (i % 2 == 0 ? NSColor.systemOrange : NSColor.systemYellow).withAlphaComponent(alpha).setFill()
            NSRect(x: px, y: py, width: 4, height: 4).fill()
            // Tangential spark tail
            let tx = px - sin(ang) * 6
            let ty = py + cos(ang) * 6
            NSColor.systemOrange.withAlphaComponent(0.6 * alpha).setFill()
            NSRect(x: tx, y: ty, width: 3, height: 3).fill()
        }
    }

    private func drawShockwaveRing(_ ring: ShockwaveRing) {
        let progress = ring.radius / max(1, ring.maxRadius)
        let alpha = max(0, 1.0 - progress)
        ring.color.withAlphaComponent(alpha * 0.9).setFill()
        let count = 28
        for i in 0..<count {
            let ang = CGFloat(i) * (.pi * 2 / CGFloat(count))
            let rx: CGFloat
            let ry: CGFloat
            if ring.isDiamond {
                let ca = cos(ang), sa = sin(ang)
                let norm = abs(ca) + abs(sa)
                rx = (ca / norm) * ring.radius
                ry = (sa / norm) * ring.radius * 0.65
            } else {
                rx = cos(ang) * ring.radius
                ry = sin(ang) * ring.radius * 0.42
            }
            let px = round((ring.cx + rx) / 3) * 3
            let py = round((ring.cy + ry) / 3) * 3
            NSRect(x: px, y: py, width: 5, height: 5).fill()
        }
    }

    private func drawProjectile(_ proj: FlyingProjectile) {
        if proj.kind == "shield" {
            // Crisp spinning pixel Vibranium Shield!
            let r: CGFloat = 18
            NSColor(calibratedRed: 0.10, green: 0.08, blue: 0.14, alpha: 1).setFill()
            NSBezierPath(ovalIn: NSRect(x: proj.x - r - 2, y: proj.y - r - 2, width: (r + 2) * 2, height: (r + 2) * 2)).fill()
            NSColor(calibratedRed: 0.88, green: 0.16, blue: 0.20, alpha: 1).setFill()
            NSBezierPath(ovalIn: NSRect(x: proj.x - r, y: proj.y - r, width: r * 2, height: r * 2)).fill()
            NSColor.white.setFill()
            NSBezierPath(ovalIn: NSRect(x: proj.x - 12, y: proj.y - 12, width: 24, height: 24)).fill()
            NSColor(calibratedRed: 0.88, green: 0.16, blue: 0.20, alpha: 1).setFill()
            NSBezierPath(ovalIn: NSRect(x: proj.x - 8, y: proj.y - 8, width: 16, height: 16)).fill()
            NSColor(calibratedRed: 0.14, green: 0.36, blue: 0.78, alpha: 1).setFill()
            NSBezierPath(ovalIn: NSRect(x: proj.x - 5, y: proj.y - 5, width: 10, height: 10)).fill()
            NSColor.white.setFill()
            NSRect(x: proj.x - 2, y: proj.y - 2, width: 4, height: 4).fill()
        } else if proj.kind == "arrow" {
            let dir: CGFloat = proj.vx >= 0 ? 1 : -1
            NSColor(calibratedWhite: 0.92, alpha: 1).setFill()
            NSRect(x: proj.x - 14, y: proj.y - 1.5, width: 28, height: 3).fill()
            NSColor.systemPurple.setFill()
            NSRect(x: proj.x - dir * 14, y: proj.y - 4, width: 7, height: 8).fill()
            NSColor.cyan.setFill()
            NSRect(x: proj.x + dir * 12, y: proj.y - 3, width: 5, height: 6).fill()
        } else {
            // Doom emerald arcane bolt
            NSColor(calibratedRed: 0.25, green: 1.0, blue: 0.60, alpha: 0.95).setFill()
            NSRect(x: proj.x - 7, y: proj.y - 7, width: 14, height: 14).fill()
            NSColor.white.setFill()
            NSRect(x: proj.x - 3, y: proj.y - 3, width: 6, height: 6).fill()
        }
    }

    private func drawPatMeter(stage: Int) {
        let total = 5
        let spacing: CGFloat = 14
        let startX = heroX + (spriteSize - CGFloat(total - 1) * spacing) / 2
        let y = max(14, heroY - 22)

        let pill = NSRect(x: startX - 10, y: y - 7, width: CGFloat(total - 1) * spacing + 20, height: 16)
        NSColor(calibratedRed: 0.08, green: 0.07, blue: 0.14, alpha: 0.85).setFill()
        NSBezierPath(roundedRect: pill, xRadius: 8, yRadius: 8).fill()

        let pts: [(CGFloat, CGFloat)] = [
            (-2, -1), (-1, -1), (1, -1), (2, -1),
            (-2, 0), (-1, 0), (0, 0), (1, 0), (2, 0),
            (-1, 1), (0, 1), (1, 1), (0, 2)
        ]
        let s: CGFloat = 2
        for i in 0..<total {
            let filled = i <= stage
            (filled ? NSColor.systemPink : NSColor(calibratedWhite: 0.35, alpha: 0.8)).setFill()
            let hx = startX + CGFloat(i) * spacing
            for (dx, dy) in pts {
                NSRect(x: hx + dx * s, y: y + dy * s, width: s, height: s).fill()
            }
        }
    }

    private func drawSpeechBubble(text: String, atX x: CGFloat, atY y: CGFloat, widthRef: CGFloat, alpha: CGFloat) {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedSystemFont(ofSize: 11, weight: .bold),
            .foregroundColor: NSColor(calibratedRed: 0.10, green: 0.08, blue: 0.15, alpha: alpha)
        ]
        let nsStr = text as NSString
        let sz = nsStr.size(withAttributes: attrs)
        let padX: CGFloat = 10
        let padY: CGFloat = 6
        let bw = sz.width + padX * 2
        let bh = sz.height + padY * 2

        let bx = max(12, min(bounds.width - bw - 12, x + widthRef / 2 - bw / 2))
        let preferredTop = (patMeterStage != nil) ? y - bh - 34 : y - bh - 12
        let by = (mode == .spideyUpsideDownHang || preferredTop < 10) ? y + widthRef + 10 : preferredTop

        let rect = NSRect(x: bx, y: by, width: bw, height: bh)
        NSColor(calibratedRed: 0.10, green: 0.08, blue: 0.14, alpha: alpha).setFill()
        NSBezierPath(roundedRect: rect.insetBy(dx: -2.5, dy: -2.5), xRadius: 9, yRadius: 9).fill()
        NSColor(calibratedRed: 1.0, green: 0.98, blue: 0.90, alpha: alpha).setFill()
        NSBezierPath(roundedRect: rect, xRadius: 7, yRadius: 7).fill()

        nsStr.draw(at: NSPoint(x: bx + padX, y: by + padY), withAttributes: attrs)
    }

    private func drawPixelCable(from start: NSPoint, to end: NSPoint, color: NSColor) {
        let steps = max(12, Int(hypot(end.x - start.x, end.y - start.y) / 4))
        color.setFill()
        for i in 0...steps {
            let frac = CGFloat(i) / CGFloat(steps)
            let px = round((start.x + (end.x - start.x) * frac) / 3) * 3
            let py = round((start.y + (end.y - start.y) * frac) / 3) * 3
            NSRect(x: px, y: py, width: 3, height: 3).fill()
        }
        color.withAlphaComponent(0.85).setFill()
        NSRect(x: start.x - 9, y: start.y, width: 18, height: 3).fill()
        NSRect(x: start.x - 6, y: start.y + 3, width: 12, height: 3).fill()
    }

    private func drawHeroHoverSled(at origin: NSPoint) {
        let hover = round(sin(CGFloat(animTick) * 0.22) * 1.8)
        let y = origin.y + hover
        (heroId == "spidey" ? NSColor.white : NSColor.cyan).setFill()
        NSRect(x: origin.x - 16, y: y + 6, width: 18, height: 3).fill()
        NSColor.cyan.withAlphaComponent(0.45).setFill()
        NSRect(x: origin.x + 12, y: y + 21, width: 22, height: 4).fill()
        NSRect(x: origin.x + 112, y: y + 21, width: 22, height: 4).fill()
        NSColor(calibratedRed: 0.10, green: 0.08, blue: 0.14, alpha: 1).setFill()
        NSRect(x: origin.x, y: y, width: 148, height: 18).fill()
        let deckCol = HeroCatalog.profile(for: heroId).sledColor
        deckCol.setFill()
        NSRect(x: origin.x + 3, y: y + 3, width: 142, height: 10).fill()
        NSColor(calibratedRed: 1.0, green: 0.83, blue: 0.23, alpha: 1).setFill()
        NSRect(x: origin.x + 3, y: y + 11, width: 142, height: 4).fill()
    }

    private func drawStretchSign(at origin: NSPoint) {
        let signRect = NSRect(x: origin.x, y: origin.y, width: 158, height: 34)
        NSColor(calibratedRed: 0.54, green: 0.36, blue: 0.20, alpha: 1).setFill()
        NSRect(x: signRect.midX - 3, y: signRect.maxY, width: 6, height: 28).fill()
        NSColor(calibratedRed: 0.10, green: 0.08, blue: 0.14, alpha: 1).setFill()
        signRect.insetBy(dx: -3, dy: -3).fill()
        NSColor(calibratedRed: 1.0, green: 0.96, blue: 0.84, alpha: 1).setFill()
        signRect.fill()
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedSystemFont(ofSize: 11, weight: .bold),
            .foregroundColor: NSColor(calibratedRed: 0.12, green: 0.10, blue: 0.16, alpha: 1)
        ]
        let label = "TIME TO STRETCH! (Click)" as NSString
        let sz = label.size(withAttributes: attrs)
        label.draw(at: NSPoint(x: signRect.midX - sz.width / 2, y: signRect.midY - sz.height / 2), withAttributes: attrs)
    }

    private func drawPixelParticle(_ p: PixelParticle) {
        let col = p.color.withAlphaComponent(max(0, min(1, p.life)))
        col.setFill()
        let s = p.size
        if p.kind == "heart" {
            let pts: [(CGFloat, CGFloat)] = [
                (-2, -1), (-1, -1), (1, -1), (2, -1),
                (-2, 0), (-1, 0), (0, 0), (1, 0), (2, 0),
                (-1, 1), (0, 1), (1, 1), (0, 2)
            ]
            for (dx, dy) in pts {
                NSRect(x: p.x + dx * s, y: p.y + dy * s, width: s, height: s).fill()
            }
        } else if p.kind == "zzz" {
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.monospacedSystemFont(ofSize: 11 * max(0.7, p.life), weight: .heavy),
                .foregroundColor: col
            ]
            ("Z" as NSString).draw(at: NSPoint(x: p.x, y: p.y), withAttributes: attrs)
        } else if p.kind == "bolt" {
            NSRect(x: p.x, y: p.y, width: s, height: s).fill()
            NSRect(x: p.x - s, y: p.y + s, width: s * 2, height: s).fill()
            NSRect(x: p.x, y: p.y + s * 2, width: s, height: s).fill()
        } else if p.kind == "jet" {
            NSRect(x: p.x, y: p.y, width: s * 2, height: s * 2).fill()
        } else if p.kind == "dust" {
            let ds = s * max(0.4, p.life)
            NSRect(x: p.x, y: p.y, width: ds * 2, height: ds * 2).fill()
        } else {
            NSRect(x: p.x, y: p.y - s, width: s, height: s * 3).fill()
            NSRect(x: p.x - s, y: p.y, width: s * 3, height: s).fill()
        }
    }

    override func mouseDown(with event: NSEvent) {
        let pt = convert(event.locationInWindow, from: nil)
        if !isPointOnHero(pt) && isPointOnPartner(pt) {
            onClickPartner?()
            return
        }
        guard isPointOnHero(pt) else { return }
        if event.clickCount >= 2 {
            onDoubleClickHero?(event.modifierFlags)
            return
        }
        isDraggingHero = true
        dragMoved = false
        dragOffset = NSPoint(x: heroX - pt.x, y: heroY - pt.y)
        lastDragPt = pt
        lastDragVx = 0
        lastDragVy = 0
        onDragStart?(pt)
    }

    override func mouseDragged(with event: NSEvent) {
        guard isDraggingHero else { return }
        let pt = convert(event.locationInWindow, from: nil)
        let dx = pt.x - lastDragPt.x
        let dy = pt.y - lastDragPt.y
        if hypot(dx, dy) > 2 { dragMoved = true }
        lastDragVx = dx * 0.72 + lastDragVx * 0.28
        lastDragVy = dy * 0.72 + lastDragVy * 0.28
        lastDragPt = pt
        onDragMove?(NSPoint(x: pt.x + dragOffset.x, y: pt.y + dragOffset.y))
    }

    override func mouseUp(with event: NSEvent) {
        guard isDraggingHero else { return }
        isDraggingHero = false
        if !dragMoved {
            onClickHero?(event.modifierFlags)
        } else {
            onDragEnd?(lastDragVx, lastDragVy)
        }
    }

    override func rightMouseDown(with event: NSEvent) {
        let pt = convert(event.locationInWindow, from: nil)
        guard isPointOnHero(pt) else { return }
        isRightRubbing = true
        lastRubPt = pt
        onRightRubProgress?(12)
    }

    override func rightMouseDragged(with event: NSEvent) {
        guard isRightRubbing else { return }
        let pt = convert(event.locationInWindow, from: nil)
        let dist = hypot(pt.x - lastRubPt.x, pt.y - lastRubPt.y)
        lastRubPt = pt
        if dist > 0.5 { onRightRubProgress?(dist) }
    }

    override func rightMouseUp(with event: NSEvent) {
        if isRightRubbing {
            isRightRubbing = false
            onRightRubEnd?()
        }
    }
}

// MARK: - Non-Activating Full-Screen Transparent Panel

final class FloatingHeroPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

// MARK: - Sleek Reminder Card on Hover Sled

final class ReminderCardView: NSView {
    private let titleLabel = NSTextField(labelWithString: "")
    private let hintLabel = NSTextField(labelWithString: "")
    var onSnooze: ((Int) -> Void)?
    var onSnoozeTonight: (() -> Void)?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor(calibratedRed: 1.0, green: 0.98, blue: 0.93, alpha: 0.98).cgColor
        layer?.borderColor = NSColor(calibratedRed: 0.10, green: 0.08, blue: 0.14, alpha: 1).cgColor
        layer?.borderWidth = 3
        layer?.cornerRadius = 10

        titleLabel.font = NSFont.monospacedSystemFont(ofSize: 12, weight: .bold)
        titleLabel.textColor = NSColor(calibratedRed: 0.11, green: 0.09, blue: 0.15, alpha: 1)
        titleLabel.maximumNumberOfLines = 2
        titleLabel.lineBreakMode = .byWordWrapping

        hintLabel.font = NSFont.systemFont(ofSize: 10, weight: .medium)
        hintLabel.textColor = NSColor(calibratedRed: 0.44, green: 0.36, blue: 0.44, alpha: 1)

        let b10 = makeBtn("10m", #selector(tap10))
        let b60 = makeBtn("1 hr", #selector(tap60))
        let bNight = makeBtn("Tonight", #selector(tapTonight))
        let row = NSStackView(views: [b10, b60, bNight])
        row.orientation = .horizontal
        row.spacing = 4
        row.distribution = .fillEqually

        let stack = NSStackView(views: [titleLabel, hintLabel, row])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 5
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -10),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8),
            row.widthAnchor.constraint(equalTo: stack.widthAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func setReminderText(_ text: String, buddyName: String) {
        titleLabel.stringValue = text
        hintLabel.stringValue = "Click \(buddyName) to mark done!"
    }

    private func makeBtn(_ title: String, _ sel: Selector) -> NSButton {
        let b = NSButton(title: title, target: self, action: sel)
        b.bezelStyle = .rounded
        b.controlSize = .small
        b.font = NSFont.systemFont(ofSize: 10, weight: .semibold)
        return b
    }

    @objc private func tap10() { onSnooze?(10) }
    @objc private func tap60() { onSnooze?(60) }
    @objc private func tapTonight() { onSnoozeTonight?() }
}

// MARK: - Proud Moment Popup Panel

final class ProudMomentPanel: NSPanel {
    static func show(photo: NSImage?, name: String) {
        guard let screen = NSScreen.main else { return }
        let w: CGFloat = 314
        let h: CGFloat = 362
        let f = screen.visibleFrame
        let rect = NSRect(x: f.midX - w / 2, y: f.midY - h / 2, width: w, height: h)

        let panel = ProudMomentPanel(contentRect: rect, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.level = .floating
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true

        let card = NSView(frame: NSRect(x: 0, y: 0, width: w, height: h))
        card.wantsLayer = true
        card.layer?.backgroundColor = NSColor(calibratedRed: 0.09, green: 0.11, blue: 0.21, alpha: 0.98).cgColor
        card.layer?.borderColor = NSColor(calibratedRed: 1.0, green: 0.83, blue: 0.23, alpha: 1).cgColor
        card.layer?.borderWidth = 4
        card.layer?.cornerRadius = 18

        let imgView = NSImageView(frame: NSRect(x: 27, y: 92, width: 260, height: 246))
        imgView.image = photo
        imgView.imageScaling = .scaleProportionallyUpOrDown
        imgView.wantsLayer = true
        imgView.layer?.cornerRadius = 12
        imgView.layer?.masksToBounds = true
        card.addSubview(imgView)

        let msg = NSTextField(labelWithString: "The real \(name) is very proud of you! ⚡🐾")
        msg.frame = NSRect(x: 16, y: 46, width: w - 32, height: 38)
        msg.alignment = .center
        msg.font = NSFont.boldSystemFont(ofSize: 14)
        msg.textColor = .white
        msg.maximumNumberOfLines = 2
        card.addSubview(msg)

        let closeBtn = NSButton(title: "Awesome! ⚡", target: panel, action: #selector(closeSelf))
        closeBtn.frame = NSRect(x: w / 2 - 58, y: 12, width: 116, height: 26)
        closeBtn.bezelStyle = .rounded
        card.addSubview(closeBtn)

        panel.contentView = card
        panel.orderFrontRegardless()
        DispatchQueue.main.asyncAfter(deadline: .now() + 9.0) { panel.orderOut(nil) }
    }

    @objc private func closeSelf() { orderOut(nil) }
}

// MARK: - Frosted-Glass Menu Bar Popover Controller

final class MenuPopoverController: NSViewController, NSTextFieldDelegate {
    var onAddReminder: ((String) -> Void)?
    var onCompleteReminder: ((UUID) -> Void)?
    var onDeleteReminder: ((UUID) -> Void)?
    var onSwitchHero: ((String) -> Void)?
    var onChangeSize: ((Int) -> Void)?
    var onToggleChaseCursor: ((Bool) -> Void)?
    var onTogglePerchWindows: ((Bool) -> Void)?
    var onHopToWindow: (() -> Void)?
    var onChangeDuoPartner: ((String) -> Void)?
    var onTriggerBanter: (() -> Void)?
    var onChangeStretch: ((Int) -> Void)?
    var onStartFocus: ((Int) -> Void)?
    var onToggleSound: ((Bool) -> Void)?
    var onTriggerSignaturePower: (() -> Void)?
    var onAssembleSquad: (() -> Void)?
    var onDemoSled: (() -> Void)?
    var onDemoStretch: (() -> Void)?
    var onDemoProud: (() -> Void)?
    var onQuit: (() -> Void)?

    private let inputField = NSTextField()
    private let pawsLabel = NSTextField(labelWithString: "")
    private let focusStatusLabel = NSTextField(labelWithString: "")
    private let remindersStack = NSStackView()
    private var rosterButtons: [String: NSButton] = [:]
    private let loreTitleLabel = NSTextField(labelWithString: "")
    private let loreQuoteLabel = NSTextField(labelWithString: "")
    private let sizeSegment = NSSegmentedControl(labels: ["S", "M", "L"], trackingMode: .selectOne, target: nil, action: nil)
    private let chaseCheck = NSButton(checkboxWithTitle: "🎯 Chase Cursor", target: nil, action: nil)
    private let perchCheck = NSButton(checkboxWithTitle: "🪟 Perch on Windows", target: nil, action: nil)
    private let duoPopup = NSPopUpButton()
    private let stretchPopup = NSPopUpButton()
    private let soundCheck = NSButton(checkboxWithTitle: "Synthesized Hero Sound", target: nil, action: nil)
    private var sigPowerBtn: NSButton?

    override func loadView() {
        let fx = NSVisualEffectView(frame: NSRect(x: 0, y: 0, width: 382, height: 748))
        fx.material = .popover
        fx.blendingMode = .behindWindow
        fx.state = .active
        view = fx

        let title = NSTextField(labelWithString: "⚡ Avengers + Doom Buddy")
        title.font = NSFont.boldSystemFont(ofSize: 15)

        pawsLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .bold)
        pawsLabel.textColor = .systemOrange

        let header = NSStackView(views: [title, NSView(), pawsLabel])
        header.orientation = .horizontal

        inputField.placeholderString = "drink water in 20 min / call mom at 5pm"
        inputField.delegate = self
        let addBtn = NSButton(title: "Add", target: self, action: #selector(handleAdd))
        addBtn.bezelStyle = .rounded
        addBtn.keyEquivalent = "\r"
        let inputRow = NSStackView(views: [inputField, addBtn])
        inputRow.orientation = .horizontal
        inputRow.spacing = 6

        let quickRow = NSStackView(views: [
            makeSmall("💧 20m Water", #selector(quickWater)),
            makeSmall("🧘 45m Break", #selector(quickBreak)),
            makeSmall("🚶 1h Walk", #selector(quickWalk))
        ])
        quickRow.orientation = .horizontal
        quickRow.spacing = 4
        quickRow.distribution = .fillEqually

        remindersStack.orientation = .vertical
        remindersStack.alignment = .leading
        remindersStack.spacing = 4

        // 3x4 Avengers + Doctor Doom Roster Grid
        let rosterGrid = NSStackView()
        rosterGrid.orientation = .vertical
        rosterGrid.alignment = .leading
        rosterGrid.spacing = 4
        let profiles = HeroCatalog.all
        for rowIdx in stride(from: 0, to: profiles.count, by: 4) {
            let chunk = profiles[rowIdx..<min(rowIdx + 4, profiles.count)]
            var btns: [NSButton] = []
            for p in chunk {
                let b = NSButton(title: "\(p.icon) \(p.shortName)", target: self, action: #selector(handleRosterTap(_:)))
                b.bezelStyle = .rounded
                b.controlSize = .small
                b.font = NSFont.systemFont(ofSize: 10.5, weight: .semibold)
                b.identifier = NSUserInterfaceItemIdentifier(p.id)
                rosterButtons[p.id] = b
                btns.append(b)
            }
            let r = NSStackView(views: btns)
            r.orientation = .horizontal
            r.spacing = 4
            r.distribution = .fillEqually
            rosterGrid.addArrangedSubview(r)
            r.widthAnchor.constraint(equalTo: rosterGrid.widthAnchor).isActive = true
        }

        // Hero Lore Card
        let loreBox = NSView()
        loreBox.wantsLayer = true
        loreBox.layer?.backgroundColor = NSColor.controlBackgroundColor.withAlphaComponent(0.55).cgColor
        loreBox.layer?.cornerRadius = 8
        loreBox.layer?.borderWidth = 1
        loreBox.layer?.borderColor = NSColor.separatorColor.cgColor
        loreTitleLabel.font = NSFont.systemFont(ofSize: 11, weight: .bold)
        loreTitleLabel.lineBreakMode = .byTruncatingTail
        loreQuoteLabel.font = NSFont.systemFont(ofSize: 10, weight: .regular)
        loreQuoteLabel.textColor = .secondaryLabelColor
        loreQuoteLabel.maximumNumberOfLines = 2
        let loreStack = NSStackView(views: [loreTitleLabel, loreQuoteLabel])
        loreStack.orientation = .vertical
        loreStack.alignment = .leading
        loreStack.spacing = 2
        loreStack.translatesAutoresizingMaskIntoConstraints = false
        loreBox.addSubview(loreStack)
        NSLayoutConstraint.activate([
            loreStack.topAnchor.constraint(equalTo: loreBox.topAnchor, constant: 6),
            loreStack.leadingAnchor.constraint(equalTo: loreBox.leadingAnchor, constant: 8),
            loreStack.trailingAnchor.constraint(equalTo: loreBox.trailingAnchor, constant: -8),
            loreStack.bottomAnchor.constraint(equalTo: loreBox.bottomAnchor, constant: -6)
        ])

        // Size & Play Mode Row
        let sizeLabel = NSTextField(labelWithString: "Size:")
        sizeLabel.font = NSFont.systemFont(ofSize: 12)
        sizeSegment.target = self
        sizeSegment.action = #selector(handleSizeChanged)
        chaseCheck.target = self
        chaseCheck.action = #selector(handleChaseToggle)
        chaseCheck.font = NSFont.systemFont(ofSize: 11.5, weight: .medium)
        let sizeRow = NSStackView(views: [sizeLabel, sizeSegment, NSView(), chaseCheck])
        sizeRow.orientation = .horizontal
        sizeRow.spacing = 8

        // Window-Top Perching Row
        perchCheck.target = self
        perchCheck.action = #selector(handlePerchToggle)
        perchCheck.font = NSFont.systemFont(ofSize: 11.5, weight: .medium)
        let hopBtn = makeSmall("🪟 Hop to Window", #selector(tapHopWindow))
        let perchRow = NSStackView(views: [perchCheck, NSView(), hopBtn])
        perchRow.orientation = .horizontal
        perchRow.spacing = 6

        // Permanent Duo / Rivalry Mode Row
        let duoLabel = NSTextField(labelWithString: "🤝 Duo:")
        duoLabel.font = NSFont.systemFont(ofSize: 12)
        duoPopup.addItem(withTitle: "Off (Solo)")
        duoPopup.lastItem?.representedObject = ""
        duoPopup.addItem(withTitle: "⚡ Auto Iconic Rival")
        duoPopup.lastItem?.representedObject = "auto"
        for p in HeroCatalog.all where p.id != "custom" {
            duoPopup.addItem(withTitle: "\(p.icon) \(p.fullName)")
            duoPopup.lastItem?.representedObject = p.id
        }
        duoPopup.controlSize = .small
        duoPopup.font = NSFont.systemFont(ofSize: 11)
        duoPopup.target = self
        duoPopup.action = #selector(handleDuoChanged)
        let banterBtn = makeSmall("💬 Banter!", #selector(tapBanter))
        let duoRow = NSStackView(views: [duoLabel, duoPopup, banterBtn])
        duoRow.orientation = .horizontal
        duoRow.spacing = 6

        // Bespoke Power + Avengers Assemble Action Row!
        let pBtn = makeSmall("⚡ Unleash Hero Power", #selector(tapSigPower))
        sigPowerBtn = pBtn
        let assembleBtn = makeSmall("🦸‍♂️ Avengers Assemble!", #selector(tapAssemble))
        let powerRow = NSStackView(views: [pBtn, assembleBtn])
        powerRow.orientation = .horizontal
        powerRow.spacing = 6
        powerRow.distribution = .fillEqually

        let stretchLabel = NSTextField(labelWithString: "Stretch walk:")
        stretchLabel.font = NSFont.systemFont(ofSize: 12)
        stretchPopup.addItems(withTitles: ["Every 30 min", "Every 45 min", "Every 60 min", "Every 90 min", "Never"])
        stretchPopup.target = self
        stretchPopup.action = #selector(handleStretchChanged)
        let stretchRow = NSStackView(views: [stretchLabel, stretchPopup])
        stretchRow.orientation = .horizontal

        let quietLabel = NSTextField(labelWithString: "Focus (+2🐾):")
        quietLabel.font = NSFont.systemFont(ofSize: 12)
        let focusRow = NSStackView(views: [
            quietLabel,
            makeSmall("15m", #selector(focus15)),
            makeSmall("25m", #selector(focus25)),
            makeSmall("45m", #selector(focus45)),
            makeSmall("Off", #selector(focusOff))
        ])
        focusRow.orientation = .horizontal
        focusRow.spacing = 4

        focusStatusLabel.font = NSFont.systemFont(ofSize: 11)
        focusStatusLabel.textColor = .secondaryLabelColor

        soundCheck.target = self
        soundCheck.action = #selector(handleSoundToggle)

        let demoRow = NSStackView(views: [
            makeSmall("🛷 Sled", #selector(tapDemoSled)),
            makeSmall("🚶 Stretch", #selector(tapDemoStretch)),
            makeSmall("📸 Proud", #selector(tapDemoProud)),
            makeSmall("Quit", #selector(tapQuit))
        ])
        demoRow.orientation = .horizontal
        demoRow.spacing = 4
        demoRow.distribution = .fillEqually

        let tip = NSTextField(labelWithString: "2x Click: signature power · ⌥-Click: toggle cursor chase · Right-rub: 5 pat stages")
        tip.font = NSFont.systemFont(ofSize: 10)
        tip.textColor = .secondaryLabelColor
        tip.maximumNumberOfLines = 2

        let main = NSStackView(views: [
            header, inputRow, quickRow, remindersStack, rosterGrid, loreBox, sizeRow,
            perchRow, duoRow, powerRow, stretchRow, focusRow, focusStatusLabel, soundCheck, tip, demoRow
        ])
        main.orientation = .vertical
        main.alignment = .leading
        main.spacing = 8
        main.translatesAutoresizingMaskIntoConstraints = false
        fx.addSubview(main)

        NSLayoutConstraint.activate([
            main.topAnchor.constraint(equalTo: fx.topAnchor, constant: 14),
            main.leadingAnchor.constraint(equalTo: fx.leadingAnchor, constant: 14),
            main.trailingAnchor.constraint(equalTo: fx.trailingAnchor, constant: -14),
            header.widthAnchor.constraint(equalTo: main.widthAnchor),
            inputRow.widthAnchor.constraint(equalTo: main.widthAnchor),
            quickRow.widthAnchor.constraint(equalTo: main.widthAnchor),
            remindersStack.widthAnchor.constraint(equalTo: main.widthAnchor),
            rosterGrid.widthAnchor.constraint(equalTo: main.widthAnchor),
            loreBox.widthAnchor.constraint(equalTo: main.widthAnchor),
            sizeRow.widthAnchor.constraint(equalTo: main.widthAnchor),
            perchRow.widthAnchor.constraint(equalTo: main.widthAnchor),
            duoRow.widthAnchor.constraint(equalTo: main.widthAnchor),
            powerRow.widthAnchor.constraint(equalTo: main.widthAnchor),
            demoRow.widthAnchor.constraint(equalTo: main.widthAnchor)
        ])
    }

    private func makeSmall(_ title: String, _ sel: Selector) -> NSButton {
        let b = NSButton(title: title, target: self, action: sel)
        b.bezelStyle = .rounded
        b.controlSize = .small
        return b
    }

    func refresh(state: BuddyState, focusRemainingSec: Int) {
        if !isViewLoaded { _ = view }
        let streakTxt = state.streakDays > 0 ? "🔥\(state.streakDays)d · " : ""
        pawsLabel.stringValue = "\(streakTxt)🐾 \(state.pawsCount)"
        let profile = HeroCatalog.profile(for: state.heroId)
        for (id, btn) in rosterButtons {
            let active = (id == state.heroId)
            btn.contentTintColor = active ? .controlAccentColor : nil
            btn.state = active ? .on : .off
            btn.bezelColor = active ? NSColor.controlAccentColor : nil
        }
        loreTitleLabel.stringValue = "\(profile.icon) \(profile.fullName) — \(profile.realName)"
        loreQuoteLabel.stringValue = "\(profile.title) · \"\(profile.quote)\""
        sigPowerBtn?.title = "\(profile.icon) \(profile.shortName) Power!"

        switch state.buddySize {
        case 72: sizeSegment.selectedSegment = 0
        case 128: sizeSegment.selectedSegment = 2
        default: sizeSegment.selectedSegment = 1
        }
        chaseCheck.state = state.chaseCursorEnabled ? .on : .off
        perchCheck.state = state.perchOnWindowsEnabled ? .on : .off
        for i in 0..<duoPopup.numberOfItems {
            if let rep = duoPopup.item(at: i)?.representedObject as? String, rep == state.duoPartnerId {
                duoPopup.selectItem(at: i)
                break
            }
        }
        let stretchMap = [30: 0, 45: 1, 60: 2, 90: 3, 0: 4]
        stretchPopup.selectItem(at: stretchMap[state.stretchIntervalMin] ?? 1)
        soundCheck.state = state.soundEnabled ? .on : .off

        if focusRemainingSec > 0 {
            focusStatusLabel.stringValue = String(format: "Quiet Focus active — %02d:%02d left (+2🐾 on finish!)", focusRemainingSec / 60, focusRemainingSec % 60)
        } else {
            focusStatusLabel.stringValue = "Auto-hides during full-screen videos & naps quietly when idle"
        }

        remindersStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let pending = state.reminders.filter { !$0.isDone }.sorted { $0.dueAt < $1.dueAt }
        if pending.isEmpty {
            let empty = NSTextField(labelWithString: "All clear! Add a reminder or tap a quick preset above.")
            empty.font = NSFont.systemFont(ofSize: 11)
            empty.textColor = .secondaryLabelColor
            remindersStack.addArrangedSubview(empty)
        } else {
            let fmt = DateFormatter()
            fmt.timeStyle = .short
            for r in pending.prefix(5) {
                let lbl = NSTextField(labelWithString: "\(r.text)  (\(fmt.string(from: r.dueAt)))")
                lbl.font = NSFont.systemFont(ofSize: 11, weight: .medium)
                lbl.lineBreakMode = .byTruncatingTail
                lbl.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

                let doneBtn = NSButton(title: "✓", target: self, action: #selector(handleCompleteRow(_:)))
                doneBtn.bezelStyle = .rounded
                doneBtn.controlSize = .mini
                doneBtn.identifier = NSUserInterfaceItemIdentifier(r.id.uuidString)

                let delBtn = NSButton(title: "✕", target: self, action: #selector(handleDeleteRow(_:)))
                delBtn.bezelStyle = .rounded
                delBtn.controlSize = .mini
                delBtn.identifier = NSUserInterfaceItemIdentifier(r.id.uuidString)

                let row = NSStackView(views: [lbl, doneBtn, delBtn])
                row.orientation = .horizontal
                row.spacing = 4
                row.widthAnchor.constraint(equalToConstant: 350).isActive = true
                remindersStack.addArrangedSubview(row)
            }
        }
    }

    @objc private func handleCompleteRow(_ sender: NSButton) {
        if let raw = sender.identifier?.rawValue, let id = UUID(uuidString: raw) {
            onCompleteReminder?(id)
        }
    }
    @objc private func handleDeleteRow(_ sender: NSButton) {
        if let raw = sender.identifier?.rawValue, let id = UUID(uuidString: raw) {
            onDeleteReminder?(id)
        }
    }
    @objc private func handleAdd() {
        let txt = inputField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !txt.isEmpty else { return }
        inputField.stringValue = ""
        onAddReminder?(txt)
    }
    @objc private func quickWater() { onAddReminder?("Drink water in 20 min") }
    @objc private func quickBreak() { onAddReminder?("Eye break in 45 min") }
    @objc private func quickWalk() { onAddReminder?("Short walk in 1 hour") }
    @objc private func handleRosterTap(_ sender: NSButton) {
        if let heroId = sender.identifier?.rawValue {
            onSwitchHero?(heroId)
        }
    }
    @objc private func handleSizeChanged() {
        let sizes = [72, 96, 128]
        onChangeSize?(sizes[max(0, min(2, sizeSegment.selectedSegment))])
    }
    @objc private func handleChaseToggle() { onToggleChaseCursor?(chaseCheck.state == .on) }
    @objc private func handlePerchToggle() { onTogglePerchWindows?(perchCheck.state == .on) }
    @objc private func tapHopWindow() { onHopToWindow?() }
    @objc private func handleDuoChanged() {
        let val = (duoPopup.selectedItem?.representedObject as? String) ?? ""
        onChangeDuoPartner?(val)
    }
    @objc private func tapBanter() { onTriggerBanter?() }
    @objc private func handleStretchChanged() {
        let vals = [30, 45, 60, 90, 0]
        onChangeStretch?(vals[max(0, min(4, stretchPopup.indexOfSelectedItem))])
    }
    @objc private func focus15() { onStartFocus?(15) }
    @objc private func focus25() { onStartFocus?(25) }
    @objc private func focus45() { onStartFocus?(45) }
    @objc private func focusOff() { onStartFocus?(0) }
    @objc private func handleSoundToggle() { onToggleSound?(soundCheck.state == .on) }
    @objc private func tapSigPower() { onTriggerSignaturePower?() }
    @objc private func tapAssemble() { onAssembleSquad?() }
    @objc private func tapDemoSled() { onDemoSled?() }
    @objc private func tapDemoStretch() { onDemoStretch?() }
    @objc private func tapDemoProud() { onDemoProud?() }
    @objc private func tapQuit() { onQuit?() }
}

// MARK: - Main App Delegate (60fps Full-Screen Click-Through + Bespoke Powers + Squad Cameo)

final class BuddyAppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popover = NSPopover()
    private var popoverVC = MenuPopoverController()

    private var heroPanel: FloatingHeroPanel!
    private var stageView: FullScreenHeroStageView!
    private var reminderCard: ReminderCardView!

    private var animTimer: Timer?
    private var schedulerTimer: Timer?
    private var mouseMonitor: Any?

    private var spriteCache: [String: SpritePack] = [:]
    private var currentReminder: BuddyReminder?
    private var lastStretchDate = Date()
    private var lastInteractionDate = Date()
    private var focusEndDate: Date?
    private var hadScheduledFocus = false
    private var isHiddenQuiet = false

    private var modeTicks: Int = 0
    private var flightTarget = NSPoint.zero
    private var portalExit = NSPoint.zero
    private var didTeleport = false
    private var swingAngle: CGFloat = 0
    private var swingRadius: CGFloat = 180
    private var rubAccumulator: CGFloat = 0
    private var lastRubStage = -1
    private var chaseCatchCooldown: Int = 0

    // Window-Top Perching state
    private var cachedLedges: [WindowLedge] = []
    private var perchedWindowId: Int? = nil
    private var perchedOffsetX: CGFloat = 40
    private var lastPerchAnnounceTime = Date.distantPast
    private var banterCooldownTicks: Int = 240

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        setupMenuBar()
        setupFullScreenOverlay()
        loadActiveSprites()
        syncDuoPartner(announce: false)
        applyBuddySize()
        startTimers()
        refreshPopover()
        stageView.showSpeech(HeroQuips.greeting(heroId: StateStore.shared.state.heroId), durationSec: 2.8)
        if StateStore.shared.state.chaseCursorEnabled {
            stageView.mode = .cursorChase
        }

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleScreenChange),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let m = mouseMonitor { NSEvent.removeMonitor(m) }
        animTimer?.invalidate()
        schedulerTimer?.invalidate()
    }

    @objc private func handleScreenChange() {
        guard let screen = NSScreen.main?.visibleFrame else { return }
        heroPanel.setFrame(screen, display: true)
        stageView.frame = NSRect(origin: .zero, size: screen.size)
        stageView.heroX = min(stageView.heroX, max(20, screen.width - stageView.spriteSize - 20))
        stageView.heroY = min(stageView.heroY, max(20, screen.height - stageView.spriteSize - 10))
        repositionReminderCard()
        stageView.needsDisplay = true
    }

    private func cachedPack(for heroId: String) -> SpritePack? {
        if let hit = spriteCache[heroId] { return hit }
        let folder = SpriteLoader.resolvePackURL(heroId: heroId)
        if let pack = SpriteLoader.loadPack(folder: folder) {
            spriteCache[heroId] = pack
            return pack
        }
        return nil
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        updateStatusItemTitle()
        if let btn = statusItem.button {
            btn.action = #selector(togglePopover)
            btn.target = self
        }
        popover.contentSize = NSSize(width: 382, height: 748)
        popover.behavior = .transient
        popover.contentViewController = popoverVC

        popoverVC.onAddReminder = { [weak self] raw in
            let parsed = PlainWordParser.parse(raw)
            StateStore.shared.state.reminders.append(BuddyReminder(id: UUID(), text: parsed.text, dueAt: parsed.dueAt))
            if StateStore.shared.state.soundEnabled { SoundSynth.playPop() }
            self?.stageView.showSpeech("Got it! 📌", durationSec: 1.6)
            self?.stageView.applySquash(sx: 1.15, sy: 0.88)
            self?.refreshPopover()
        }
        popoverVC.onCompleteReminder = { [weak self] id in
            if let rem = StateStore.shared.state.reminders.first(where: { $0.id == id }) {
                self?.completeReminder(rem)
            }
        }
        popoverVC.onDeleteReminder = { [weak self] id in
            StateStore.shared.state.reminders.removeAll(where: { $0.id == id })
            if self?.currentReminder?.id == id {
                self?.currentReminder = nil
                self?.reminderCard.isHidden = true
                self?.stageView.mode = .idle
            }
            self?.refreshPopover()
        }
        popoverVC.onSwitchHero = { [weak self] heroId in
            StateStore.shared.state.heroId = heroId
            self?.lastInteractionDate = Date()
            self?.loadActiveSprites()
            if StateStore.shared.state.duoPartnerId == "auto" {
                self?.syncDuoPartner(announce: false)
            }
            self?.stageView.heroAlpha = 1.0
            self?.stageView.applySquash(sx: 1.24, sy: 0.78)
            self?.stageView.showSpeech(HeroQuips.greeting(heroId: heroId), durationSec: 2.2)
            if StateStore.shared.state.soundEnabled { SoundSynth.playArrival(heroId: heroId) }
            self?.refreshPopover()
        }
        popoverVC.onChangeSize = { [weak self] size in
            StateStore.shared.state.buddySize = size
            self?.applyBuddySize()
            self?.stageView.applySquash(sx: 1.2, sy: 0.82)
            self?.refreshPopover()
        }
        popoverVC.onToggleChaseCursor = { [weak self] enabled in
            self?.setChaseCursor(enabled)
        }
        popoverVC.onTogglePerchWindows = { [weak self] enabled in
            StateStore.shared.state.perchOnWindowsEnabled = enabled
            if !enabled {
                self?.clearPerch(dropIfAirborne: true)
            }
            self?.refreshPopover()
        }
        popoverVC.onHopToWindow = { [weak self] in
            self?.popover.performClose(nil)
            self?.startWindowHop()
        }
        popoverVC.onChangeDuoPartner = { [weak self] partnerPref in
            StateStore.shared.state.duoPartnerId = partnerPref
            self?.syncDuoPartner(announce: true)
            self?.refreshPopover()
        }
        popoverVC.onTriggerBanter = { [weak self] in
            self?.popover.performClose(nil)
            if StateStore.shared.state.duoPartnerId.isEmpty {
                StateStore.shared.state.duoPartnerId = "auto"
                self?.syncDuoPartner(announce: false)
                self?.refreshPopover()
            }
            self?.triggerDuoBanter()
        }
        popoverVC.onChangeStretch = { [weak self] mins in
            StateStore.shared.state.stretchIntervalMin = mins
            self?.lastStretchDate = Date()
            self?.refreshPopover()
        }
        popoverVC.onStartFocus = { [weak self] mins in
            self?.focusEndDate = mins > 0 ? Date().addingTimeInterval(TimeInterval(mins * 60)) : nil
            self?.hadScheduledFocus = (mins > 0)
            self?.updateQuietVisibility()
            self?.refreshPopover()
        }
        popoverVC.onToggleSound = { StateStore.shared.state.soundEnabled = $0 }
        popoverVC.onTriggerSignaturePower = { [weak self] in
            self?.popover.performClose(nil)
            self?.unleashSignaturePower()
        }
        popoverVC.onAssembleSquad = { [weak self] in
            self?.popover.performClose(nil)
            self?.triggerAvengersAssemble()
        }
        popoverVC.onDemoSled = { [weak self] in
            let demo = BuddyReminder(id: UUID(), text: "Drink water & hero check! 💧", dueAt: Date())
            StateStore.shared.state.reminders.append(demo)
            self?.startSledDelivery(reminder: demo)
            self?.popover.performClose(nil)
            self?.updateStatusItemTitle()
        }
        popoverVC.onDemoStretch = { [weak self] in
            self?.startStretchWalk()
            self?.popover.performClose(nil)
        }
        popoverVC.onDemoProud = { [weak self] in
            self?.showProudMoment()
            self?.popover.performClose(nil)
        }
        popoverVC.onQuit = { NSApp.terminate(nil) }
    }

    private func syncDuoPartner(announce: Bool) {
        let pref = StateStore.shared.state.duoPartnerId
        guard !pref.isEmpty else {
            stageView.duoPartner = nil
            stageView.needsDisplay = true
            return
        }
        let mainId = StateStore.shared.state.heroId
        var pid = (pref == "auto") ? HeroCatalog.autoRival(for: mainId) : pref
        if pid == mainId {
            pid = HeroCatalog.autoRival(for: mainId)
        }
        guard let pack = cachedPack(for: pid) else { return }
        let floorY = stageView.bounds.height - stageView.spriteSize - 10
        let startX = max(30, min(stageView.bounds.width - stageView.spriteSize - 30, stageView.heroX > stageView.bounds.width * 0.5 ? stageView.heroX - 180 : stageView.heroX + 180))
        stageView.duoPartner = DuoPartnerActor(
            heroId: pid,
            sprites: pack,
            x: startX,
            y: floorY - 80,
            vx: 0,
            vy: -4,
            facingRight: startX < stageView.heroX,
            isWalking: false,
            modeTicks: 120,
            speech: announce ? HeroCatalog.profile(for: pid).greeting : nil,
            speechLife: announce ? 2.2 : 0
        )
        if announce {
            if StateStore.shared.state.soundEnabled { SoundSynth.playArrival(heroId: pid) }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
                self?.triggerDuoBanter()
            }
        }
    }

    private func triggerDuoBanter() {
        guard let partner = stageView.duoPartner else { return }
        let mainId = StateStore.shared.state.heroId
        let (line1, line2) = HeroCatalog.banter(mainId: mainId, partnerId: partner.heroId)
        stageView.facingRight = partner.x >= stageView.heroX
        stageView.duoPartner?.facingRight = stageView.heroX >= partner.x
        stageView.showSpeech(line1, durationSec: 2.6)
        if StateStore.shared.state.soundEnabled { SoundSynth.playPop() }
        banterCooldownTicks = 660 // ~11s before next auto-banter
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { [weak self] in
            guard let self = self, self.stageView.duoPartner != nil else { return }
            self.stageView.duoPartner?.speech = line2
            self.stageView.duoPartner?.speechLife = 2.8
            self.stageView.duoPartner?.vy = -5.5
            if StateStore.shared.state.soundEnabled { SoundSynth.playPop() }
        }
    }

    private func clearPerch(dropIfAirborne: Bool = false) {
        perchedWindowId = nil
        stageView.perchedSurfaceY = nil
        if dropIfAirborne {
            let floorY = stageView.bounds.height - stageView.spriteSize - 10
            if stageView.heroY < floorY - 6 && (stageView.mode == .idle || stageView.mode == .patrolWalk || stageView.mode == .napping) {
                stageView.heroVy = 1.0
                stageView.mode = .airborneToss
            }
        }
    }

    private func activePerchLedge() -> WindowLedge? {
        guard StateStore.shared.state.perchOnWindowsEnabled, let wid = perchedWindowId else { return nil }
        return cachedLedges.first(where: { $0.windowId == wid })
    }

    private func landOnLedge(_ ledge: WindowLedge, announce: Bool = true) {
        perchedWindowId = ledge.windowId
        stageView.perchedSurfaceY = ledge.y
        stageView.heroY = ledge.y - stageView.spriteSize + 4
        let clampedX = max(ledge.minX, min(ledge.maxX - stageView.spriteSize, stageView.heroX))
        stageView.heroX = clampedX
        perchedOffsetX = clampedX - ledge.minX
        stageView.heroVx = 0
        stageView.heroVy = 0
        stageView.spriteRotationDeg = 0
        stageView.applySquash(sx: 1.24, sy: 0.78)
        spawnDustPuff(atX: stageView.heroX + stageView.spriteSize / 2, y: ledge.y + 2, count: 6)
        if StateStore.shared.state.soundEnabled { SoundSynth.playBounce(intensity: 0.55) }

        if announce && Date().timeIntervalSince(lastPerchAnnounceTime) > 4.0 {
            lastPerchAnnounceTime = Date()
            stageView.showSpeech("Perched on \(ledge.ownerName)! 🪟", durationSec: 2.0)
        }
    }

    private func startWindowHop() {
        lastInteractionDate = Date()
        cachedLedges = WindowLedgeTracker.visibleLedges(spriteSize: stageView.spriteSize)
        guard StateStore.shared.state.perchOnWindowsEnabled else {
            stageView.showSpeech("Enable Window Perch first! 🪟", durationSec: 1.8)
            return
        }
        // Pick a different window if already perched on one, else pick front-most visible window
        let targetLedge = cachedLedges.first(where: { $0.windowId != perchedWindowId }) ?? cachedLedges.first
        guard let ledge = targetLedge else {
            stageView.showSpeech("Open a window for me to perch on! 🪟", durationSec: 2.2)
            return
        }

        clearPerch()
        let destX = CGFloat.random(in: ledge.minX...max(ledge.minX, ledge.maxX - stageView.spriteSize))
        let destY = ledge.y - stageView.spriteSize + 4
        let dx = destX - stageView.heroX
        let dy = destY - stageView.heroY
        // Smooth parabolic launch aimed cleanly over the target window ledge
        let flightFrames: CGFloat = 34.0
        let gravity: CGFloat = 0.42
        stageView.heroVx = max(-14, min(14, dx / flightFrames))
        let neededVy = (dy - 0.5 * gravity * flightFrames * flightFrames) / flightFrames
        stageView.heroVy = max(-16.5, min(-6.5, neededVy - 1.5))
        stageView.facingRight = dx >= 0
        stageView.applySquash(sx: 0.80, sy: 1.26)
        stageView.showSpeech("Hopping to \(ledge.ownerName)! 🪟", durationSec: 1.6)
        stageView.mode = .airborneToss
        if StateStore.shared.state.soundEnabled { SoundSynth.playWhoosh() }
    }

    private func setChaseCursor(_ enabled: Bool) {
        StateStore.shared.state.chaseCursorEnabled = enabled
        lastInteractionDate = Date()
        if enabled {
            clearPerch()
            stageView.mode = .cursorChase
            stageView.showSpeech("On your trail! 🎯", durationSec: 1.8)
        } else if stageView.mode == .cursorChase {
            stageView.mode = .idle
            modeTicks = 160
            stageView.showSpeech("Standing guard! 🛡️", durationSec: 1.5)
        }
        refreshPopover()
    }

    private func updateStatusItemTitle() {
        let pendingCount = StateStore.shared.state.reminders.filter { !$0.isDone }.count
        let icon = HeroCatalog.profile(for: StateStore.shared.state.heroId).icon
        if focusEndDate != nil && focusEndDate! > Date() {
            statusItem.button?.title = "🌙"
        } else if pendingCount > 0 {
            statusItem.button?.title = "\(icon) \(pendingCount)"
        } else {
            statusItem.button?.title = icon
        }
    }

    private func applyBuddySize() {
        let newSize = CGFloat(StateStore.shared.state.buddySize)
        stageView.spriteSize = newSize
        let floorY = stageView.bounds.height - newSize - 10
        if stageView.mode == .idle || stageView.mode == .patrolWalk || stageView.mode == .napping {
            stageView.heroY = floorY
        }
        repositionReminderCard()
        stageView.needsDisplay = true
    }

    private func setupFullScreenOverlay() {
        let screen = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1280, height: 800)
        heroPanel = FloatingHeroPanel(contentRect: screen, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        heroPanel.level = .floating
        heroPanel.isOpaque = false
        heroPanel.backgroundColor = .clear
        heroPanel.hasShadow = false
        heroPanel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        heroPanel.ignoresMouseEvents = true

        stageView = FullScreenHeroStageView(frame: NSRect(origin: .zero, size: screen.size))
        stageView.heroX = screen.width - 180
        stageView.heroY = screen.height - stageView.spriteSize - 10

        stageView.onClickPartner = { [weak self] in
            guard let self = self, let p = self.stageView.duoPartner else { return }
            self.stageView.duoPartner?.vy = -7.5
            self.stageView.duoPartner?.speech = HeroCatalog.profile(for: p.heroId).pokeLines.randomElement() ?? "Hey!"
            self.stageView.duoPartner?.speechLife = 2.0
            if StateStore.shared.state.soundEnabled { SoundSynth.playArrival(heroId: p.heroId) }
        }
        stageView.onClickHero = { [weak self] flags in
            if flags.contains(.option) {
                self?.setChaseCursor(!StateStore.shared.state.chaseCursorEnabled)
            } else {
                self?.handleHeroClick()
            }
        }
        stageView.onDoubleClickHero = { [weak self] flags in
            if flags.contains(.option) {
                self?.triggerAvengersAssemble()
            } else {
                self?.unleashSignaturePower()
            }
        }
        stageView.onDragStart = { [weak self] _ in
            guard let self = self else { return }
            self.lastInteractionDate = Date()
            self.clearPerch()
            self.reminderCard.isHidden = true
            self.stageView.heroAlpha = 1.0
            self.stageView.mode = .dragged
            self.stageView.spriteRotationDeg = 0
            self.stageView.applySquash(sx: 0.90, sy: 1.15)
            if StateStore.shared.state.soundEnabled { SoundSynth.playGrab() }
        }
        stageView.onDragMove = { [weak self] pos in
            guard let self = self else { return }
            self.stageView.heroX = max(8, min(self.stageView.bounds.width - self.stageView.spriteSize - 8, pos.x))
            self.stageView.heroY = max(8, min(self.stageView.bounds.height - self.stageView.spriteSize - 8, pos.y))
            self.stageView.needsDisplay = true
        }
        stageView.onDragEnd = { [weak self] vx, vy in
            self?.handleTossRelease(vx: vx, vy: vy)
        }
        stageView.onRightRubProgress = { [weak self] d in self?.handleRightRub(d) }
        stageView.onRightRubEnd = { [weak self] in self?.handleRightRubEnd() }

        reminderCard = ReminderCardView(frame: NSRect(x: 0, y: 0, width: 192, height: 88))
        reminderCard.isHidden = true
        reminderCard.onSnooze = { [weak self] mins in self?.snoozeActive(minutes: mins) }
        reminderCard.onSnoozeTonight = { [weak self] in self?.snoozeTonight() }
        stageView.addSubview(reminderCard)

        heroPanel.contentView = stageView
        heroPanel.orderFrontRegardless()

        mouseMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved, .leftMouseDragged, .rightMouseDragged]) { [weak self] _ in
            self?.syncClickThroughAndAwareness()
        }
    }

    private func currentCursorInStage() -> NSPoint {
        let mouse = NSEvent.mouseLocation
        let inPanel = heroPanel.convertPoint(fromScreen: mouse)
        return stageView.convert(inPanel, from: nil)
    }

    private func syncClickThroughAndAwareness() {
        guard !isHiddenQuiet else {
            heroPanel.ignoresMouseEvents = true
            return
        }
        let pt = currentCursorInStage()
        let overHero = stageView.isPointOnHero(pt)
        let overPartner = stageView.isPointOnPartner(pt)
        let overCard = !reminderCard.isHidden && reminderCard.frame.contains(pt)
        let interactive = overHero || overPartner || overCard || stageView.mode == .dragged
        if heroPanel.ignoresMouseEvents == interactive {
            heroPanel.ignoresMouseEvents = !interactive
        }

        let centerX = stageView.heroX + stageView.spriteSize / 2
        let centerY = stageView.heroY + stageView.spriteSize / 2
        let dist = hypot(pt.x - centerX, pt.y - centerY)

        if stageView.mode == .napping && dist < 110 {
            // Wake up startled when cursor brushes close!
            lastInteractionDate = Date()
            stageView.mode = .idle
            stageView.heroVy = -4.5
            stageView.applySquash(sx: 0.86, sy: 1.18)
            stageView.showSpeech("Huh?! Ready! ⚡", durationSec: 1.5)
            modeTicks = 180
            if StateStore.shared.state.soundEnabled { SoundSynth.playPop() }
        } else if stageView.mode == .idle && dist < 240 && dist > 16 {
            lastInteractionDate = Date()
            stageView.facingRight = pt.x >= centerX
        }
    }

    private func repositionReminderCard() {
        guard let rem = currentReminder, !reminderCard.isHidden else { return }
        reminderCard.setReminderText(rem.text, buddyName: StateStore.shared.state.displayName)
        let w = stageView.bounds.width
        let cardW = reminderCard.frame.width
        let rightSpace = w - (stageView.heroX + stageView.spriteSize + 12)
        let cardX = rightSpace >= cardW + 8
            ? stageView.heroX + stageView.spriteSize + 10
            : max(8, stageView.heroX - cardW - 10)
        let cardY = max(8, min(stageView.bounds.height - reminderCard.frame.height - 8, stageView.heroY - 4))
        reminderCard.frame = NSRect(x: cardX, y: cardY, width: cardW, height: reminderCard.frame.height)
    }

    private func loadActiveSprites() {
        let heroId = StateStore.shared.state.heroId
        if let pack = cachedPack(for: heroId) {
            stageView.sprites = pack
            stageView.heroId = heroId
            stageView.heroName = StateStore.shared.state.displayName
            stageView.needsDisplay = true
        }
    }

    private func startTimers() {
        animTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            self?.tickPhysicsAndPowers()
        }
        schedulerTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tickScheduler()
        }
    }

    private func updateQuietVisibility() {
        let focusActive = (focusEndDate != nil && focusEndDate! > Date())
        if !focusActive && focusEndDate != nil {
            focusEndDate = nil
            if hadScheduledFocus {
                hadScheduledFocus = false
                StateStore.shared.recordWin(points: 2, countTask: false)
                heroPanel.orderFrontRegardless()
                isHiddenQuiet = false
                stageView.showSpeech("Focus session done! +2 🐾", durationSec: 3.2)
                triggerCelebrate()
            }
        }
        let shouldHide = focusActive || FullScreenDetector.isAnotherAppFullScreen()
        if shouldHide != isHiddenQuiet {
            isHiddenQuiet = shouldHide
            if shouldHide { heroPanel.orderOut(nil) }
            else { heroPanel.orderFrontRegardless() }
        }
        updateStatusItemTitle()
    }

    private func tickScheduler() {
        StateStore.shared.rollDayIfNeeded()
        updateQuietVisibility()
        syncClickThroughAndAwareness()
        if popover.isShown { refreshPopover() }
        if isHiddenQuiet { return }

        let now = Date()
        let canInterrupt = (stageView.mode == .idle || stageView.mode == .patrolWalk || stageView.mode == .napping || stageView.mode == .cursorChase)
        if canInterrupt {
            if let due = StateStore.shared.state.reminders.first(where: { !$0.isDone && !$0.isDelivered && $0.dueAt <= now }) {
                startSledDelivery(reminder: due)
                return
            }
            let stretchMin = StateStore.shared.state.stretchIntervalMin
            if stretchMin > 0 && now.timeIntervalSince(lastStretchDate) >= TimeInterval(stretchMin * 60) {
                lastStretchDate = now
                startStretchWalk()
                return
            }
        }

        // Enter cozy auto-nap if resting undisturbed for 45s (and not chasing cursor)
        if stageView.mode == .idle && !StateStore.shared.state.chaseCursorEnabled && now.timeIntervalSince(lastInteractionDate) > 45 {
            stageView.mode = .napping
        }
    }

    // MARK: - Bespoke Signature Powers & Squad Assemble!

    private func unleashSignaturePower() {
        lastInteractionDate = Date()
        clearPerch()
        stageView.heroAlpha = 1.0
        let profile = HeroCatalog.profile(for: StateStore.shared.state.heroId)
        stageView.applySquash(sx: 0.80, sy: 1.28)

        switch profile.id {
        case "spidey":
            if Bool.random() { startSpideySwing() } else { startSpideyHang() }
        case "iron":
            startIronJetFlight()
        case "thor":
            startThorDash()
        case "cap":
            startCapShieldThrow()
        case "hulk":
            startHulkGammaSmash()
        case "widow":
            startWidowGrappleBite()
        case "hawkeye":
            startHawkeyeArrowVolley()
        case "panther":
            startPantherKineticDash()
        case "scarlet":
            startScarletChaosOrbit()
        case "strange":
            startStrangePortalTeleport()
        case "doom":
            startDoomArcaneHover()
        default:
            stageView.showSpeech(profile.powerLine, durationSec: 1.6)
            stageView.heroVx = Bool.random() ? 6 : -6
            stageView.heroVy = -9.5
            stageView.mode = .airborneToss
            if StateStore.shared.state.soundEnabled { SoundSynth.playWhoosh() }
        }
    }

    private func triggerAvengersAssemble() {
        lastInteractionDate = Date()
        let activeId = StateStore.shared.state.heroId
        let candidates = HeroCatalog.all.filter { $0.id != activeId && $0.id != "custom" }.shuffled().prefix(3)
        let w = stageView.bounds.width
        let floorY = stageView.bounds.height - stageView.spriteSize - 10

        stageView.guests.removeAll()
        for (idx, p) in candidates.enumerated() {
            guard let pack = cachedPack(for: p.id) else { continue }
            let fromLeft = (idx % 2 == 0)
            let startX: CGFloat = fromLeft ? -90 - CGFloat(idx * 45) : w + 30 + CGFloat(idx * 45)
            stageView.guests.append(GuestHero(
                heroId: p.id,
                sprites: pack,
                x: startX,
                y: floorY - CGFloat.random(in: 30...140),
                vx: fromLeft ? CGFloat.random(in: 4.5...6.5) : -CGFloat.random(in: 4.5...6.5),
                vy: -4,
                facingRight: fromLeft,
                speech: p.greeting,
                lifeTicks: 420
            ))
        }
        stageView.showSpeech(activeId == "doom" ? "DOOM SUMMONS ALL! 👑" : "AVENGERS, ASSEMBLE! ⚡", durationSec: 3.0)
        triggerCelebrate()
        if StateStore.shared.state.soundEnabled { SoundSynth.playAssembleFanfare() }
    }

    private func triggerAutonomousHeroMove() {
        if StateStore.shared.state.chaseCursorEnabled {
            stageView.mode = .cursorChase
            return
        }
        let roll = Int.random(in: 0...100)
        if StateStore.shared.state.perchOnWindowsEnabled && !cachedLedges.isEmpty && roll < 32 {
            startWindowHop()
        } else if roll < 70 {
            unleashSignaturePower()
        } else {
            startPatrolWalk()
        }
    }

    private func startPatrolWalk() {
        if let ledge = activePerchLedge() {
            let maxX = max(ledge.minX, ledge.maxX - stageView.spriteSize)
            if maxX - ledge.minX > 24 {
                let mid = (ledge.minX + maxX) * 0.5
                stageView.facingRight = stageView.heroX < mid
                stageView.heroVx = stageView.facingRight ? 1.6 : -1.6
                stageView.spriteRotationDeg = 0
                stageView.mode = .patrolWalk
                modeTicks = Int.random(in: 110...210)
                return
            }
        }
        let w = stageView.bounds.width
        stageView.facingRight = stageView.heroX < w * 0.35 ? true : (stageView.heroX > w * 0.65 ? false : Bool.random())
        stageView.heroVx = stageView.facingRight ? 1.9 : -1.9
        stageView.spriteRotationDeg = 0
        stageView.mode = .patrolWalk
        modeTicks = Int.random(in: 140...260)
    }

    private func startCapShieldThrow() {
        let w = stageView.bounds.width
        let goRight = stageView.heroX < w * 0.55
        stageView.facingRight = goRight
        stageView.mode = .capShieldThrow
        stageView.showSpeech("Shield ricochet! 🛡️", durationSec: 1.8)
        modeTicks = 175
        stageView.projectiles.removeAll(where: { $0.kind == "shield" })
        stageView.projectiles.append(FlyingProjectile(
            x: stageView.heroX + (goRight ? stageView.spriteSize : 0),
            y: stageView.heroY + stageView.spriteSize * 0.52,
            vx: goRight ? 12.5 : -12.5,
            vy: -1.8,
            rotation: 0,
            kind: "shield",
            bouncesLeft: 2,
            returning: false,
            life: 220
        ))
        if StateStore.shared.state.soundEnabled { SoundSynth.playShieldClang() }
    }

    private func startHulkGammaSmash() {
        let w = stageView.bounds.width
        let goRight = stageView.heroX < w * 0.5
        stageView.facingRight = goRight
        stageView.heroVx = goRight ? 5.2 : -5.2
        stageView.heroVy = -14.5
        stageView.mode = .hulkGammaSmash
        stageView.showSpeech("HULK SMASH!! 💥", durationSec: 1.8)
        if StateStore.shared.state.soundEnabled { SoundSynth.playWhoosh() }
    }

    private func startWidowGrappleBite() {
        let w = stageView.bounds.width
        let targetX = CGFloat.random(in: 120...(max(180, w - 220)))
        stageView.webAnchorX = targetX + stageView.spriteSize / 2
        stageView.webAnchorY = 0
        flightTarget = NSPoint(x: targetX, y: min(200, stageView.bounds.height * 0.28))
        stageView.facingRight = targetX >= stageView.heroX
        stageView.mode = .widowGrappleBite
        stageView.showSpeech("Widow's Bite! ⚡", durationSec: 1.7)
        modeTicks = 135
        if StateStore.shared.state.soundEnabled { SoundSynth.playArrival(heroId: "widow") }
    }

    private func startHawkeyeArrowVolley() {
        let w = stageView.bounds.width
        let goRight = stageView.heroX < w * 0.55
        stageView.facingRight = goRight
        stageView.mode = .hawkeyeArrowVolley
        stageView.showSpeech("Trick arrow out! 🏹", durationSec: 1.6)
        modeTicks = 85
        for idx in 0..<2 {
            stageView.projectiles.append(FlyingProjectile(
                x: stageView.heroX + stageView.spriteSize / 2,
                y: stageView.heroY + 34 + CGFloat(idx * 12),
                vx: goRight ? (13.0 + CGFloat(idx) * 2) : (-13.0 - CGFloat(idx) * 2),
                vy: -2.4 - CGFloat(idx) * 1.1,
                rotation: 0,
                kind: "arrow",
                bouncesLeft: 0,
                returning: false,
                life: 44 + idx * 10
            ))
        }
        if StateStore.shared.state.soundEnabled { SoundSynth.playArrival(heroId: "hawkeye") }
    }

    private func startPantherKineticDash() {
        let w = stageView.bounds.width
        let h = stageView.bounds.height
        flightTarget = NSPoint(
            x: CGFloat.random(in: 80...(max(160, w - 180))),
            y: h - stageView.spriteSize - 10 - CGFloat.random(in: 10...140)
        )
        stageView.facingRight = flightTarget.x >= stageView.heroX
        stageView.mode = .pantherKineticDash
        stageView.showSpeech("Wakanda Forever! 💜", durationSec: 1.7)
        stageView.shockwaves.append(ShockwaveRing(
            cx: stageView.heroX + stageView.spriteSize / 2,
            cy: stageView.heroY + stageView.spriteSize * 0.6,
            radius: 14,
            maxRadius: 120,
            color: .systemPurple,
            isDiamond: true
        ))
        modeTicks = 75
        if StateStore.shared.state.soundEnabled { SoundSynth.playArrival(heroId: "panther") }
    }

    private func startScarletChaosOrbit() {
        let w = stageView.bounds.width
        let h = stageView.bounds.height
        flightTarget = NSPoint(
            x: CGFloat.random(in: 100...(max(180, w - 200))),
            y: CGFloat.random(in: 110...(max(180, h * 0.55)))
        )
        stageView.facingRight = flightTarget.x >= stageView.heroX
        stageView.mode = .scarletChaosOrbit
        stageView.showSpeech("Chaos magic! 🔮", durationSec: 1.9)
        modeTicks = 210
        if StateStore.shared.state.soundEnabled { SoundSynth.playArrival(heroId: "scarlet") }
    }

    private func startStrangePortalTeleport() {
        let w = stageView.bounds.width
        let h = stageView.bounds.height
        let enterPt = NSPoint(x: stageView.heroX + stageView.spriteSize / 2, y: stageView.heroY + stageView.spriteSize / 2)
        let destX = stageView.heroX < w * 0.5
            ? CGFloat.random(in: max(200, w * 0.58)...max(240, w - 160))
            : CGFloat.random(in: 90...max(150, w * 0.42))
        let destY = CGFloat.random(in: 100...max(180, h - stageView.spriteSize - 80))
        portalExit = NSPoint(x: destX, y: destY)
        didTeleport = false

        stageView.portals.removeAll()
        stageView.portals.append(MysticPortal(cx: enterPt.x, cy: enterPt.y, radius: stageView.spriteSize * 0.58, life: 95, maxLife: 95))
        stageView.portals.append(MysticPortal(cx: destX + stageView.spriteSize / 2, cy: destY + stageView.spriteSize / 2, radius: stageView.spriteSize * 0.58, life: 115, maxLife: 115))

        stageView.mode = .strangePortalStep
        stageView.showSpeech("Portal open! ✨", durationSec: 1.8)
        modeTicks = 85
        if StateStore.shared.state.soundEnabled { SoundSynth.playPortal() }
    }

    private func startDoomArcaneHover() {
        let w = stageView.bounds.width
        let h = stageView.bounds.height
        flightTarget = NSPoint(
            x: CGFloat.random(in: 110...(max(180, w - 200))),
            y: CGFloat.random(in: 95...(max(160, h * 0.48)))
        )
        stageView.facingRight = flightTarget.x >= stageView.heroX
        stageView.mode = .doomArcaneHover
        stageView.showSpeech("Bow before DOOM! 👑", durationSec: 2.2)
        modeTicks = 210
        if StateStore.shared.state.soundEnabled { SoundSynth.playArrival(heroId: "doom") }
    }

    private func startSpideyHang() {
        let w = stageView.bounds.width
        let targetX = CGFloat.random(in: 120...(max(180, w - 220)))
        stageView.webAnchorX = targetX + stageView.spriteSize / 2
        stageView.webAnchorY = 0
        stageView.heroX = targetX
        stageView.heroY = 24
        stageView.heroVx = 0; stageView.heroVy = 0
        stageView.mode = .spideyUpsideDownHang
        stageView.showSpeech("Hanging around! 🕷️", durationSec: 2.0)
        modeTicks = 300
        if StateStore.shared.state.soundEnabled { SoundSynth.playArrival(heroId: "spidey") }
    }

    private func startSpideySwing() {
        let w = stageView.bounds.width
        let goRight = stageView.heroX < w * 0.5
        stageView.facingRight = goRight
        stageView.webAnchorX = max(160, min(w - 160, stageView.heroX + (goRight ? 240 : -240)))
        stageView.webAnchorY = 0
        swingRadius = min(stageView.bounds.height * 0.52, 290)
        swingAngle = goRight ? -0.95 : 0.95
        stageView.mode = .spideyWebSwing
        stageView.showSpeech("Thwip! 🕸️", durationSec: 1.5)
        modeTicks = 155
        if StateStore.shared.state.soundEnabled { SoundSynth.playWhoosh() }
    }

    private func startIronJetFlight() {
        let w = stageView.bounds.width
        let h = stageView.bounds.height
        flightTarget = NSPoint(
            x: CGFloat.random(in: 90...(max(160, w - 180))),
            y: CGFloat.random(in: 80...(max(140, h * 0.52)))
        )
        stageView.facingRight = flightTarget.x >= stageView.heroX
        stageView.mode = .ironJetFlight
        stageView.showSpeech(HeroQuips.power(heroId: "iron"), durationSec: 1.6)
        modeTicks = 220
        if StateStore.shared.state.soundEnabled { SoundSynth.playArrival(heroId: "iron") }
    }

    private func startThorDash() {
        let w = stageView.bounds.width
        let h = stageView.bounds.height
        flightTarget = NSPoint(
            x: CGFloat.random(in: 90...(max(160, w - 180))),
            y: CGFloat.random(in: 120...(max(160, h - 180)))
        )
        stageView.facingRight = flightTarget.x >= stageView.heroX
        stageView.mode = .thorLightningDash
        stageView.showSpeech(HeroQuips.power(heroId: "thor"), durationSec: 1.5)
        modeTicks = 140
        if StateStore.shared.state.soundEnabled { SoundSynth.playArrival(heroId: "thor") }
    }

    private func spawnDustPuff(atX x: CGFloat, y: CGFloat, count: Int = 6, color: NSColor = NSColor(calibratedWhite: 0.90, alpha: 0.75)) {
        for _ in 0..<count {
            stageView.particles.append(PixelParticle(
                x: x + CGFloat.random(in: -14...14),
                y: y - CGFloat.random(in: 0...4),
                vx: CGFloat.random(in: -2.4...2.4),
                vy: CGFloat.random(in: -1.8 ... -0.2),
                life: 0.78,
                decay: 0.032,
                size: CGFloat.random(in: 2.5...4.0),
                kind: "dust",
                color: color
            ))
        }
    }

    private func spawnFireworkBurst(atX x: CGFloat, y: CGFloat, colors: [NSColor]) {
        for _ in 0..<14 {
            let ang = CGFloat.random(in: 0...(.pi * 2))
            let spd = CGFloat.random(in: 1.8...4.6)
            stageView.particles.append(PixelParticle(
                x: x,
                y: y,
                vx: cos(ang) * spd,
                vy: sin(ang) * spd,
                life: 1.0,
                decay: 0.028,
                size: 3,
                kind: Bool.random() ? "sparkle" : "bolt",
                color: colors.randomElement() ?? .systemPurple
            ))
        }
    }

    private func handleTossRelease(vx: CGFloat, vy: CGFloat) {
        let hero = StateStore.shared.state.heroId
        if vy < -5.5 && ["iron", "spidey", "thor", "strange", "scarlet", "doom", "widow"].contains(hero) {
            unleashSignaturePower()
            return
        }
        stageView.heroVx = max(-14, min(14, vx * 0.75))
        stageView.heroVy = max(-14, min(9, vy * 0.75))
        stageView.applySquash(sx: 0.85, sy: 1.20)
        if hypot(stageView.heroVx, stageView.heroVy) > 5 {
            stageView.showSpeech(HeroQuips.toss(heroId: hero), durationSec: 1.3)
            if StateStore.shared.state.soundEnabled { SoundSynth.playWhoosh() }
        }
        stageView.mode = .airborneToss
    }

    private func tickPhysicsAndPowers() {
        if isHiddenQuiet { return }
        stageView.animTick += 1
        if stageView.animTick % 6 == 0 {
            stageView.spriteFrame += 1
        }
        if stageView.animTick % 12 == 0 && StateStore.shared.state.perchOnWindowsEnabled {
            cachedLedges = WindowLedgeTracker.visibleLedges(spriteSize: stageView.spriteSize)
        }
        if chaseCatchCooldown > 0 { chaseCatchCooldown -= 1 }

        stageView.scaleX += (stageView.targetScaleX - stageView.scaleX) * 0.18
        stageView.scaleY += (stageView.targetScaleY - stageView.scaleY) * 0.18

        if stageView.speechLife > 0 {
            stageView.speechLife -= 1.0 / 60.0
            if stageView.speechLife <= 0 {
                stageView.speechText = nil
                stageView.speechLife = 0
            }
        }

        let w = stageView.bounds.width
        let h = stageView.bounds.height
        let floorY = h - stageView.spriteSize - 10

        // Update particles
        for i in stride(from: stageView.particles.count - 1, through: 0, by: -1) {
            stageView.particles[i].x += stageView.particles[i].vx
            stageView.particles[i].y += stageView.particles[i].vy
            if stageView.particles[i].kind == "sparkle" {
                stageView.particles[i].vy += 0.07
            }
            stageView.particles[i].life -= stageView.particles[i].decay
            if stageView.particles[i].life <= 0 { stageView.particles.remove(at: i) }
        }

        // Update shockwaves
        for i in stride(from: stageView.shockwaves.count - 1, through: 0, by: -1) {
            stageView.shockwaves[i].radius += 5.2
            if stageView.shockwaves[i].radius >= stageView.shockwaves[i].maxRadius {
                stageView.shockwaves.remove(at: i)
            }
        }

        // Update portals
        for i in stride(from: stageView.portals.count - 1, through: 0, by: -1) {
            stageView.portals[i].life -= 1
            if stageView.portals[i].life <= 0 {
                stageView.portals.remove(at: i)
            }
        }

        // Update afterimages
        for i in stride(from: stageView.afterimages.count - 1, through: 0, by: -1) {
            stageView.afterimages[i].life -= 0.07
            if stageView.afterimages[i].life <= 0 {
                stageView.afterimages.remove(at: i)
            }
        }

        // Update projectiles (Cap Shield, Hawkeye Arrow, Doom Bolt)
        for i in stride(from: stageView.projectiles.count - 1, through: 0, by: -1) {
            stageView.projectiles[i].x += stageView.projectiles[i].vx
            stageView.projectiles[i].y += stageView.projectiles[i].vy
            stageView.projectiles[i].life -= 1

            let kind = stageView.projectiles[i].kind
            if kind == "shield" {
                if !stageView.projectiles[i].returning {
                    if stageView.projectiles[i].x < 22 || stageView.projectiles[i].x > w - 22 {
                        stageView.projectiles[i].vx = -stageView.projectiles[i].vx
                        stageView.projectiles[i].vy = CGFloat.random(in: -3.5...3.5)
                        stageView.projectiles[i].bouncesLeft -= 1
                        spawnFireworkBurst(atX: stageView.projectiles[i].x, y: stageView.projectiles[i].y, colors: [.white, .cyan, .systemRed])
                        if StateStore.shared.state.soundEnabled { SoundSynth.playShieldClang() }
                        if stageView.projectiles[i].bouncesLeft <= 0 {
                            stageView.projectiles[i].returning = true
                        }
                    }
                    if stageView.projectiles[i].y < 22 || stageView.projectiles[i].y > h - 22 {
                        stageView.projectiles[i].vy = -stageView.projectiles[i].vy
                    }
                } else {
                    // Homing return to Cap's hand!
                    let tx = stageView.heroX + stageView.spriteSize / 2
                    let ty = stageView.heroY + stageView.spriteSize / 2
                    let dx = tx - stageView.projectiles[i].x
                    let dy = ty - stageView.projectiles[i].y
                    let d = max(1, hypot(dx, dy))
                    stageView.projectiles[i].vx = (dx / d) * 15.0
                    stageView.projectiles[i].vy = (dy / d) * 15.0
                    if d < 24 {
                        stageView.projectiles.remove(at: i)
                        stageView.applySquash(sx: 1.18, sy: 0.84)
                        if StateStore.shared.state.soundEnabled { SoundSynth.playPop() }
                        continue
                    }
                }
            } else if kind == "arrow" {
                stageView.projectiles[i].vy += 0.08
                if stageView.projectiles[i].life <= 1 || stageView.projectiles[i].x < 24 || stageView.projectiles[i].x > w - 24 {
                    spawnFireworkBurst(atX: stageView.projectiles[i].x, y: stageView.projectiles[i].y, colors: [.systemPurple, .systemYellow, .cyan])
                    if StateStore.shared.state.soundEnabled { SoundSynth.playPop() }
                    stageView.projectiles.remove(at: i)
                    continue
                }
            } else if kind == "doombolt" {
                if stageView.animTick % 2 == 0 {
                    stageView.particles.append(PixelParticle(
                        x: stageView.projectiles[i].x, y: stageView.projectiles[i].y,
                        vx: 0, vy: 0, life: 0.6, decay: 0.06, size: 2.5, kind: "jet", color: .systemGreen
                    ))
                }
            }

            if i < stageView.projectiles.count && stageView.projectiles[i].life <= 0 {
                stageView.projectiles.remove(at: i)
            }
        }

        // Update Guest Squad Heroes ("Avengers Assemble!")
        for i in stride(from: stageView.guests.count - 1, through: 0, by: -1) {
            stageView.guests[i].x += stageView.guests[i].vx
            stageView.guests[i].vy += 0.40
            stageView.guests[i].y += stageView.guests[i].vy
            if stageView.guests[i].y >= floorY {
                stageView.guests[i].y = floorY
                stageView.guests[i].vy = Bool.random() ? -6.5 : 0
            }
            if stageView.guests[i].x < 30 && stageView.guests[i].vx < 0 {
                stageView.guests[i].vx = abs(stageView.guests[i].vx)
                stageView.guests[i].facingRight = true
            } else if stageView.guests[i].x > w - stageView.spriteSize - 30 && stageView.guests[i].vx > 0 {
                stageView.guests[i].vx = -abs(stageView.guests[i].vx)
                stageView.guests[i].facingRight = false
            }
            stageView.guests[i].lifeTicks -= 1
            if stageView.guests[i].lifeTicks == 30 {
                stageView.guests[i].vy = -12
            }
            if stageView.guests[i].lifeTicks <= 0 {
                stageView.guests.remove(at: i)
            }
        }

        // Update Permanent Duo / Rival Partner & Automatic Banter!
        if var p = stageView.duoPartner {
            if p.speechLife > 0 {
                p.speechLife -= 1.0 / 60.0
                if p.speechLife <= 0 { p.speech = nil; p.speechLife = 0 }
            }
            p.vy += 0.44
            p.y += p.vy
            if p.y >= floorY {
                p.y = floorY
                p.vy = 0
            }
            if p.isWalking {
                p.x += p.vx
                if p.x < 24 { p.x = 24; p.vx = abs(p.vx); p.facingRight = true }
                if p.x > w - stageView.spriteSize - 24 { p.x = w - stageView.spriteSize - 24; p.vx = -abs(p.vx); p.facingRight = false }
            }
            p.modeTicks -= 1
            if p.modeTicks <= 0 {
                if p.isWalking {
                    p.isWalking = false
                    p.vx = 0
                    p.modeTicks = Int.random(in: 110...200)
                } else {
                    p.isWalking = true
                    // Bias walking gently toward main hero so they hang out & banter!
                    let goRight = abs(stageView.heroX - p.x) > 220 ? (stageView.heroX > p.x) : Bool.random()
                    p.facingRight = goRight
                    p.vx = goRight ? 1.8 : -1.8
                    p.modeTicks = Int.random(in: 120...220)
                }
            }
            stageView.duoPartner = p

            if banterCooldownTicks > 0 {
                banterCooldownTicks -= 1
            } else if abs(p.x - stageView.heroX) < 260 && abs(p.y - stageView.heroY) < 90 && stageView.speechText == nil && p.speech == nil {
                triggerDuoBanter()
            }
        }

        switch stageView.mode {
        case .idle:
            stageView.spriteRotationDeg = 0
            stageView.heroAlpha = 1.0
            if let wid = perchedWindowId {
                if let ledge = activePerchLedge() {
                    // Ride smoothly along with the perched window if moved or resized!
                    stageView.perchedSurfaceY = ledge.y
                    stageView.heroY = ledge.y - stageView.spriteSize + 4
                    let maxX = max(ledge.minX, ledge.maxX - stageView.spriteSize)
                    stageView.heroX = max(ledge.minX, min(maxX, ledge.minX + perchedOffsetX))
                } else {
                    // Window closed, minimized, or covered — tumble gracefully!
                    _ = wid
                    clearPerch()
                    stageView.heroVy = 1.2
                    stageView.showSpeech("Whoa! 🪟", durationSec: 1.2)
                    stageView.mode = .airborneToss
                    break
                }
            } else if stageView.heroY < floorY {
                stageView.heroVy += 0.55
                stageView.heroY = min(floorY, stageView.heroY + stageView.heroVy)
                if stageView.heroY >= floorY {
                    stageView.heroVy = 0
                    stageView.applySquash(sx: 1.22, sy: 0.78)
                    spawnDustPuff(atX: stageView.heroX + stageView.spriteSize / 2, y: floorY + stageView.spriteSize)
                }
            }
            modeTicks -= 1
            if modeTicks <= 0 {
                if StateStore.shared.state.chaseCursorEnabled {
                    stageView.mode = .cursorChase
                } else if Int.random(in: 0...100) < 70 {
                    triggerAutonomousHeroMove()
                } else {
                    modeTicks = 180
                }
            }

        case .napping:
            if let ledge = activePerchLedge() {
                stageView.perchedSurfaceY = ledge.y
                stageView.heroY = ledge.y - stageView.spriteSize + 4
                let maxX = max(ledge.minX, ledge.maxX - stageView.spriteSize)
                stageView.heroX = max(ledge.minX, min(maxX, ledge.minX + perchedOffsetX))
            } else if perchedWindowId != nil {
                clearPerch()
                stageView.heroVy = 1.2
                stageView.showSpeech("Huh?! Falling! 🪟", durationSec: 1.3)
                stageView.mode = .airborneToss
                break
            } else {
                stageView.heroY = floorY
            }
            stageView.spriteRotationDeg = 0
            if stageView.animTick % 45 == 0 {
                stageView.particles.append(PixelParticle(
                    x: stageView.heroX + stageView.spriteSize * 0.65,
                    y: stageView.heroY + 8,
                    vx: 0.35,
                    vy: -0.75,
                    life: 1.0,
                    decay: 0.014,
                    size: 3,
                    kind: "zzz",
                    color: .cyan
                ))
            }

        case .cursorChase:
            if !StateStore.shared.state.chaseCursorEnabled {
                stageView.mode = .idle
                modeTicks = 140
                break
            }
            let pt = currentCursorInStage()
            let targetX = max(16, min(w - stageView.spriteSize - 16, pt.x - stageView.spriteSize / 2))
            let targetY = max(16, min(floorY, pt.y - stageView.spriteSize / 2))
            let dx = targetX - stageView.heroX
            let dy = targetY - stageView.heroY
            let dist = hypot(dx, dy)
            let canFly = ["iron", "thor", "scarlet", "strange", "doom"].contains(StateStore.shared.state.heroId)

            if abs(dx) > 6 { stageView.facingRight = dx >= 0 }
            if dist > 48 {
                if canFly && targetY < floorY - 40 {
                    stageView.heroX += dx * 0.06
                    stageView.heroY += dy * 0.06
                    stageView.spriteRotationDeg = max(-14, min(14, dx * 0.05))
                } else {
                    stageView.spriteRotationDeg = 0
                    let step = max(-5.4, min(5.4, dx * 0.09))
                    stageView.heroX += step
                    if stageView.heroY < floorY {
                        stageView.heroVy += 0.5
                        stageView.heroY = min(floorY, stageView.heroY + stageView.heroVy)
                    } else if pt.y < floorY - 80 && abs(dx) < 130 {
                        // Playful hop toward high cursor!
                        stageView.heroVy = -10.5
                        stageView.heroY += stageView.heroVy
                    }
                }
            } else {
                stageView.spriteRotationDeg = 0
                if stageView.heroY < floorY && !canFly {
                    stageView.heroVy += 0.5
                    stageView.heroY = min(floorY, stageView.heroY + stageView.heroVy)
                }
                if chaseCatchCooldown == 0 {
                    chaseCatchCooldown = 160
                    stageView.applySquash(sx: 1.2, sy: 0.82)
                    stageView.showSpeech("Caught up! 🎯", durationSec: 1.3)
                }
            }

        case .patrolWalk:
            if perchedWindowId != nil {
                if let ledge = activePerchLedge() {
                    stageView.perchedSurfaceY = ledge.y
                    stageView.heroY = ledge.y - stageView.spriteSize + 4
                    stageView.heroX += stageView.heroVx
                    let maxX = max(ledge.minX, ledge.maxX - stageView.spriteSize)
                    if stageView.heroX <= ledge.minX {
                        stageView.heroX = ledge.minX
                        stageView.heroVx = abs(stageView.heroVx)
                        stageView.facingRight = true
                    } else if stageView.heroX >= maxX {
                        stageView.heroX = maxX
                        stageView.heroVx = -abs(stageView.heroVx)
                        stageView.facingRight = false
                    }
                    perchedOffsetX = stageView.heroX - ledge.minX
                } else {
                    clearPerch()
                    stageView.heroVy = 1.2
                    stageView.mode = .airborneToss
                    break
                }
            } else {
                stageView.heroX += stageView.heroVx
                stageView.heroY = floorY
                if stageView.heroX < 24 { stageView.heroX = 24; stageView.heroVx = abs(stageView.heroVx); stageView.facingRight = true }
                if stageView.heroX > w - stageView.spriteSize - 24 { stageView.heroX = w - stageView.spriteSize - 24; stageView.heroVx = -abs(stageView.heroVx); stageView.facingRight = false }
            }
            modeTicks -= 1
            if modeTicks <= 0 { stageView.mode = .idle; modeTicks = 175 }

        case .capShieldThrow, .hawkeyeArrowVolley:
            if stageView.heroY < floorY {
                stageView.heroVy += 0.55
                stageView.heroY = min(floorY, stageView.heroY + stageView.heroVy)
            }
            modeTicks -= 1
            if modeTicks <= 0 && stageView.projectiles.isEmpty {
                stageView.mode = .idle
                modeTicks = 160
            }

        case .hulkGammaSmash:
            stageView.heroVy += 0.52
            stageView.heroX = max(16, min(w - stageView.spriteSize - 16, stageView.heroX + stageView.heroVx))
            stageView.heroY += stageView.heroVy
            if stageView.heroY >= floorY && stageView.heroVy > 0 {
                stageView.heroY = floorY
                stageView.heroVx = 0; stageView.heroVy = 0
                stageView.applySquash(sx: 1.42, sy: 0.62)
                stageView.shockwaves.append(ShockwaveRing(
                    cx: stageView.heroX + stageView.spriteSize / 2,
                    cy: floorY + stageView.spriteSize - 6,
                    radius: 16,
                    maxRadius: 170,
                    color: .systemGreen,
                    isDiamond: false
                ))
                spawnDustPuff(atX: stageView.heroX + stageView.spriteSize / 2, y: floorY + stageView.spriteSize, count: 14, color: .systemGreen)
                if StateStore.shared.state.soundEnabled { SoundSynth.playShockwave() }
                stageView.mode = .idle
                modeTicks = 180
            }

        case .widowGrappleBite:
            let dx = flightTarget.x - stageView.heroX
            let dy = flightTarget.y - stageView.heroY
            stageView.heroX += dx * 0.08
            stageView.heroY += dy * 0.08
            if stageView.animTick % 3 == 0 {
                stageView.particles.append(PixelParticle(
                    x: stageView.heroX + stageView.spriteSize / 2 + CGFloat.random(in: -26...26),
                    y: stageView.heroY + stageView.spriteSize / 2 + CGFloat.random(in: -20...20),
                    vx: CGFloat.random(in: -1.6...1.6),
                    vy: CGFloat.random(in: -1.6...1.6),
                    life: 0.75,
                    decay: 0.05,
                    size: 3,
                    kind: "bolt",
                    color: .cyan
                ))
            }
            modeTicks -= 1
            if modeTicks <= 0 {
                stageView.heroVx = stageView.facingRight ? 3.0 : -3.0
                stageView.heroVy = 1.0
                stageView.mode = .airborneToss
            }

        case .pantherKineticDash:
            if stageView.animTick % 2 == 0 {
                stageView.afterimages.append(AfterimageGhost(
                    x: stageView.heroX, y: stageView.heroY, facingRight: stageView.facingRight, life: 0.9, tint: .systemPurple
                ))
            }
            let dx = flightTarget.x - stageView.heroX
            let dy = flightTarget.y - stageView.heroY
            stageView.heroX += dx * 0.13
            stageView.heroY += dy * 0.13
            modeTicks -= 1
            if modeTicks <= 0 || hypot(dx, dy) < 14 {
                stageView.shockwaves.append(ShockwaveRing(
                    cx: stageView.heroX + stageView.spriteSize / 2,
                    cy: stageView.heroY + stageView.spriteSize * 0.6,
                    radius: 14,
                    maxRadius: 135,
                    color: .systemPurple,
                    isDiamond: true
                ))
                stageView.heroVx = 0; stageView.heroVy = 1.0
                stageView.mode = .airborneToss
            }

        case .scarletChaosOrbit:
            let dx = flightTarget.x - stageView.heroX
            let dy = flightTarget.y - stageView.heroY
            stageView.heroX += dx * 0.035
            stageView.heroY += dy * 0.035 + sin(CGFloat(stageView.animTick) * 0.09) * 0.9
            stageView.facingRight = dx >= 0
            if stageView.animTick % 4 == 0 {
                stageView.particles.append(PixelParticle(
                    x: stageView.heroX + stageView.spriteSize / 2 + CGFloat.random(in: -24...24),
                    y: stageView.heroY + stageView.spriteSize / 2 + CGFloat.random(in: -24...24),
                    vx: CGFloat.random(in: -0.8...0.8),
                    vy: CGFloat.random(in: -1.6 ... -0.3),
                    life: 0.85,
                    decay: 0.03,
                    size: 3,
                    kind: "sparkle",
                    color: Bool.random() ? .systemPink : .systemRed
                ))
            }
            modeTicks -= 1
            if modeTicks <= 0 {
                stageView.mode = .airborneToss
                stageView.heroVx = 0; stageView.heroVy = 0.8
            }

        case .strangePortalStep:
            modeTicks -= 1
            if modeTicks > 45 {
                stageView.heroAlpha = max(0.0, stageView.heroAlpha - 0.06)
                stageView.scaleX = max(0.3, stageView.scaleX * 0.94)
            } else if !didTeleport {
                didTeleport = true
                stageView.heroX = portalExit.x
                stageView.heroY = portalExit.y
                stageView.applySquash(sx: 0.4, sy: 1.35)
                if StateStore.shared.state.soundEnabled { SoundSynth.playPortal() }
            } else {
                stageView.heroAlpha = min(1.0, stageView.heroAlpha + 0.08)
            }
            if modeTicks <= 0 {
                stageView.heroAlpha = 1.0
                stageView.heroVx = 0; stageView.heroVy = 0.8
                stageView.mode = .airborneToss
            }

        case .doomArcaneHover:
            let dx = flightTarget.x - stageView.heroX
            let dy = flightTarget.y - stageView.heroY
            stageView.heroX += dx * 0.035
            stageView.heroY += dy * 0.035 + sin(CGFloat(stageView.animTick) * 0.08) * 0.8
            stageView.facingRight = dx >= 0
            if stageView.animTick % 36 == 0 {
                let dir: CGFloat = stageView.facingRight ? 1 : -1
                stageView.projectiles.append(FlyingProjectile(
                    x: stageView.heroX + stageView.spriteSize / 2 + dir * 24,
                    y: stageView.heroY + stageView.spriteSize * 0.5,
                    vx: dir * 9.5,
                    vy: CGFloat.random(in: -1.5...2.5),
                    rotation: 0,
                    kind: "doombolt",
                    bouncesLeft: 0,
                    returning: false,
                    life: 52
                ))
            }
            modeTicks -= 1
            if modeTicks <= 0 {
                stageView.mode = .airborneToss
                stageView.heroVx = 0; stageView.heroVy = 0.8
            }

        case .spideyUpsideDownHang:
            let dropTarget: CGFloat = 118
            if stageView.heroY < dropTarget { stageView.heroY += 3.5 }
            stageView.spriteRotationDeg = sin(CGFloat(stageView.animTick) * 0.06) * 9.0
            modeTicks -= 1
            if modeTicks <= 0 {
                stageView.spriteRotationDeg = 0
                stageView.heroVy = 1.5
                stageView.mode = .airborneToss
            }

        case .spideyWebSwing:
            let dir: CGFloat = stageView.facingRight ? 1 : -1
            swingAngle += dir * 0.020
            stageView.heroX = stageView.webAnchorX + sin(swingAngle) * swingRadius - stageView.spriteSize / 2
            stageView.heroY = stageView.webAnchorY + cos(swingAngle) * swingRadius - stageView.spriteSize / 2
            stageView.spriteRotationDeg = -swingAngle * 28
            modeTicks -= 1
            if modeTicks <= 0 || abs(swingAngle) > 1.25 {
                stageView.spriteRotationDeg = 0
                stageView.heroVx = dir * 4.5
                stageView.heroVy = -3.0
                stageView.mode = .airborneToss
            }

        case .ironJetFlight:
            let dx = flightTarget.x - stageView.heroX
            let dy = flightTarget.y - stageView.heroY
            stageView.heroX += dx * 0.036
            stageView.heroY += dy * 0.036 + sin(CGFloat(stageView.animTick) * 0.11) * 0.7
            stageView.facingRight = dx >= 0
            stageView.spriteRotationDeg = max(-18, min(18, dx * 0.06))
            if stageView.animTick % 2 == 0 {
                stageView.particles.append(PixelParticle(
                    x: stageView.heroX + (stageView.facingRight ? 28 : stageView.spriteSize - 32),
                    y: stageView.heroY + stageView.spriteSize - 8,
                    vx: (stageView.facingRight ? -1.8 : 1.8) + CGFloat.random(in: -0.6...0.6),
                    vy: CGFloat.random(in: 1.0...2.4),
                    life: 0.85,
                    decay: 0.035,
                    size: 3,
                    kind: "jet",
                    color: Bool.random() ? NSColor.cyan : NSColor.white
                ))
            }
            modeTicks -= 1
            if modeTicks <= 0 {
                stageView.spriteRotationDeg = 0
                stageView.mode = .airborneToss
                stageView.heroVx = 0; stageView.heroVy = 0.8
            }

        case .thorLightningDash:
            if stageView.animTick % 3 == 0 {
                stageView.afterimages.append(AfterimageGhost(
                    x: stageView.heroX, y: stageView.heroY, facingRight: stageView.facingRight, life: 0.75, tint: .cyan
                ))
            }
            let dx = flightTarget.x - stageView.heroX
            let dy = flightTarget.y - stageView.heroY
            stageView.heroX += dx * 0.065
            stageView.heroY += dy * 0.065
            stageView.facingRight = dx >= 0
            stageView.spriteRotationDeg = max(-16, min(16, dx * 0.08))
            if stageView.animTick % 2 == 0 {
                stageView.particles.append(PixelParticle(
                    x: stageView.heroX + stageView.spriteSize / 2 + CGFloat.random(in: -22...22),
                    y: stageView.heroY + stageView.spriteSize / 2 + CGFloat.random(in: -22...22),
                    vx: CGFloat.random(in: -1...1),
                    vy: CGFloat.random(in: -1...1),
                    life: 0.72,
                    decay: 0.04,
                    size: 3,
                    kind: "bolt",
                    color: Bool.random() ? NSColor.cyan : NSColor.systemYellow
                ))
            }
            modeTicks -= 1
            if modeTicks <= 0 {
                stageView.spriteRotationDeg = 0
                stageView.mode = .airborneToss
                stageView.heroVx = 0; stageView.heroVy = 1.0
            }

        case .airborneToss:
            stageView.heroAlpha = 1.0
            let prevFeetY = stageView.heroY + stageView.spriteSize - 4
            stageView.heroVy += 0.42
            stageView.heroX += stageView.heroVx
            stageView.heroY += stageView.heroVy
            if stageView.heroX < 10 {
                stageView.heroX = 10
                stageView.heroVx = abs(stageView.heroVx) * 0.62
                stageView.facingRight = true
                stageView.applySquash(sx: 0.78, sy: 1.22)
                spawnDustPuff(atX: 12, y: stageView.heroY + stageView.spriteSize / 2, count: 4)
                if StateStore.shared.state.soundEnabled { SoundSynth.playBounce(intensity: 0.6) }
            }
            if stageView.heroX > w - stageView.spriteSize - 10 {
                stageView.heroX = w - stageView.spriteSize - 10
                stageView.heroVx = -abs(stageView.heroVx) * 0.62
                stageView.facingRight = false
                stageView.applySquash(sx: 0.78, sy: 1.22)
                spawnDustPuff(atX: w - 12, y: stageView.heroY + stageView.spriteSize / 2, count: 4)
                if StateStore.shared.state.soundEnabled { SoundSynth.playBounce(intensity: 0.6) }
            }
            if stageView.heroY < 8 {
                stageView.heroY = 8
                stageView.heroVy = abs(stageView.heroVy) * 0.5
                stageView.applySquash(sx: 1.20, sy: 0.80)
            }

            // Window-Top Perching landing check while falling downward!
            if StateStore.shared.state.perchOnWindowsEnabled && stageView.heroVy > 0 && currentReminder == nil {
                let newFeetY = stageView.heroY + stageView.spriteSize - 4
                let footCenterX = stageView.heroX + stageView.spriteSize * 0.5
                if let hitLedge = cachedLedges.first(where: { ledge in
                    footCenterX >= ledge.minX + 6 &&
                    footCenterX <= ledge.maxX - 6 &&
                    prevFeetY <= ledge.y + 10 &&
                    newFeetY >= ledge.y
                }) {
                    landOnLedge(hitLedge, announce: true)
                    stageView.mode = StateStore.shared.state.chaseCursorEnabled ? .cursorChase : .idle
                    modeTicks = 200
                    break
                }
            }

            if stageView.heroY >= floorY {
                stageView.heroY = floorY
                if abs(stageView.heroVy) > 3.2 {
                    stageView.applySquash(sx: 1.28, sy: 0.72)
                    spawnDustPuff(atX: stageView.heroX + stageView.spriteSize / 2, y: floorY + stageView.spriteSize)
                    if StateStore.shared.state.soundEnabled { SoundSynth.playBounce(intensity: min(1.0, Double(abs(stageView.heroVy)) / 10.0)) }
                    stageView.heroVy = -stageView.heroVy * 0.38
                    stageView.heroVx *= 0.68
                } else {
                    stageView.heroVx = 0; stageView.heroVy = 0
                    stageView.applySquash(sx: 1.18, sy: 0.84)
                    spawnDustPuff(atX: stageView.heroX + stageView.spriteSize / 2, y: floorY + stageView.spriteSize, count: 5)
                    if let rem = currentReminder {
                        stageView.mode = .holdingReminder(reminder: rem)
                        reminderCard.isHidden = false
                        repositionReminderCard()
                    } else if StateStore.shared.state.chaseCursorEnabled {
                        stageView.mode = .cursorChase
                    } else {
                        stageView.mode = .idle
                        modeTicks = 180
                    }
                }
            }

        case .sledBackingIn(let rem):
            let stopX = max(24, w - stageView.spriteSize - 216)
            stageView.heroY = floorY
            stageView.heroX -= 3.8
            if stageView.heroX <= stopX {
                stageView.heroX = stopX
                stageView.mode = .holdingReminder(reminder: rem)
                reminderCard.isHidden = false
                repositionReminderCard()
                stageView.applySquash(sx: 1.16, sy: 0.86)
                spawnDustPuff(atX: stageView.heroX + stageView.spriteSize / 2, y: floorY + stageView.spriteSize)
                if StateStore.shared.state.soundEnabled { SoundSynth.playArrival(heroId: StateStore.shared.state.heroId) }
            }

        case .stretchWalk:
            stageView.heroY = floorY
            stageView.heroX += 2.6
            if stageView.heroX > w + 40 {
                stageView.heroX = max(24, w - stageView.spriteSize - 80)
                stageView.mode = StateStore.shared.state.chaseCursorEnabled ? .cursorChase : .idle
                modeTicks = 190
            }

        default:
            break
        }

        stageView.needsDisplay = true
    }

    // MARK: - Reminders, Snooze, Patting & Proud Moment

    private func startSledDelivery(reminder: BuddyReminder) {
        currentReminder = reminder
        clearPerch()
        lastInteractionDate = Date()
        stageView.heroAlpha = 1.0
        if let idx = StateStore.shared.state.reminders.firstIndex(where: { $0.id == reminder.id }) {
            StateStore.shared.state.reminders[idx].isDelivered = true
        }
        reminderCard.isHidden = true
        stageView.heroX = stageView.bounds.width + 10
        stageView.heroY = stageView.bounds.height - stageView.spriteSize - 10
        stageView.facingRight = true
        stageView.spriteRotationDeg = 0
        stageView.mode = .sledBackingIn(reminder: reminder)
        updateStatusItemTitle()
    }

    private func startStretchWalk() {
        clearPerch()
        lastInteractionDate = Date()
        stageView.heroAlpha = 1.0
        reminderCard.isHidden = true
        stageView.heroX = -170
        stageView.heroY = stageView.bounds.height - stageView.spriteSize - 10
        stageView.facingRight = true
        stageView.spriteRotationDeg = 0
        stageView.mode = .stretchWalk
        stageView.showSpeech("Time to stretch! 🧘", durationSec: 2.5)
        if StateStore.shared.state.soundEnabled { SoundSynth.playArrival(heroId: StateStore.shared.state.heroId) }
    }

    private func handleHeroClick() {
        lastInteractionDate = Date()
        stageView.heroAlpha = 1.0
        stageView.applySquash(sx: 1.24, sy: 0.78)
        if stageView.mode == .stretchWalk {
            StateStore.shared.recordWin(points: 1, countTask: false)
            stageView.showSpeech("Nice stretch! +1 🐾", durationSec: 2.0)
            triggerCelebrate()
            refreshPopover()
            return
        }
        if let rem = currentReminder {
            completeReminder(rem)
        } else if stageView.mode == .spideyUpsideDownHang {
            stageView.spriteRotationDeg = 0
            stageView.heroVy = 1.5
            stageView.mode = .airborneToss
        } else {
            stageView.showSpeech(HeroQuips.poke(heroId: StateStore.shared.state.heroId), durationSec: 1.9)
            triggerCelebrate()
        }
    }

    private func completeReminder(_ rem: BuddyReminder) {
        if let idx = StateStore.shared.state.reminders.firstIndex(where: { $0.id == rem.id }) {
            StateStore.shared.state.reminders[idx].isDone = true
        }
        StateStore.shared.recordWin(points: 1, countTask: true)
        if currentReminder?.id == rem.id {
            currentReminder = nil
            reminderCard.isHidden = true
        }
        stageView.showSpeech(HeroQuips.complete(heroId: StateStore.shared.state.heroId), durationSec: 2.2)
        triggerCelebrate()
        refreshPopover()

        if StateStore.shared.state.reminders.filter({ !$0.isDone }).isEmpty && StateStore.shared.state.completedToday > 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { [weak self] in self?.showProudMoment() }
        }
    }

    private func snoozeActive(minutes: Int) {
        guard let rem = currentReminder else { return }
        if let idx = StateStore.shared.state.reminders.firstIndex(where: { $0.id == rem.id }) {
            StateStore.shared.state.reminders[idx].dueAt = Date().addingTimeInterval(TimeInterval(minutes * 60))
            StateStore.shared.state.reminders[idx].isDelivered = false
        }
        currentReminder = nil
        reminderCard.isHidden = true
        stageView.showSpeech("Snoozed \(minutes)m! ⏰", durationSec: 1.6)
        stageView.mode = StateStore.shared.state.chaseCursorEnabled ? .cursorChase : .idle
        modeTicks = 180
        refreshPopover()
    }

    private func snoozeTonight() {
        guard let rem = currentReminder else { return }
        if let idx = StateStore.shared.state.reminders.firstIndex(where: { $0.id == rem.id }) {
            StateStore.shared.state.reminders[idx].dueAt = PlainWordParser.tonightDate()
            StateStore.shared.state.reminders[idx].isDelivered = false
        }
        currentReminder = nil
        reminderCard.isHidden = true
        stageView.showSpeech("See you tonight! 🌙", durationSec: 1.8)
        stageView.mode = StateStore.shared.state.chaseCursorEnabled ? .cursorChase : .idle
        modeTicks = 180
        refreshPopover()
    }

    private func triggerCelebrate() {
        stageView.mode = .celebrate
        stageView.spriteRotationDeg = 0
        stageView.applySquash(sx: 0.85, sy: 1.24)
        if StateStore.shared.state.soundEnabled { SoundSynth.playCelebrate() }
        let palette = HeroCatalog.profile(for: StateStore.shared.state.heroId).particleColors
        for _ in 0..<14 {
            stageView.particles.append(PixelParticle(
                x: stageView.heroX + CGFloat.random(in: 12...(stageView.spriteSize - 12)),
                y: stageView.heroY + CGFloat.random(in: 12...(stageView.spriteSize * 0.65)),
                vx: CGFloat.random(in: -2.6...2.6),
                vy: CGFloat.random(in: -4.2 ... -1.6),
                life: 1.0,
                decay: 0.024,
                size: 3,
                kind: Bool.random() ? "sparkle" : "bolt",
                color: palette.randomElement() ?? .cyan
            ))
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { [weak self] in
            if self?.stageView.mode == .celebrate {
                self?.stageView.mode = StateStore.shared.state.chaseCursorEnabled ? .cursorChase : .idle
                self?.modeTicks = 180
            }
        }
    }

    private func handleRightRub(_ dist: CGFloat) {
        lastInteractionDate = Date()
        stageView.heroAlpha = 1.0
        rubAccumulator += dist
        let stage = min(4, Int(rubAccumulator / 65.0))
        stageView.mode = .patting(stage: stage)
        stageView.patMeterStage = stage
        stageView.spriteRotationDeg = 0
        if stage != lastRubStage {
            lastRubStage = stage
            stageView.applySquash(sx: 1.18, sy: 0.86)
            stageView.showSpeech(HeroQuips.patStage(stage), durationSec: 1.8)
            if StateStore.shared.state.soundEnabled { SoundSynth.playPatPurr(stage: stage) }
        }
        if stage >= 1 && Int.random(in: 0...4) == 0 {
            stageView.particles.append(PixelParticle(
                x: stageView.heroX + CGFloat.random(in: 16...(stageView.spriteSize - 16)),
                y: stageView.heroY + CGFloat.random(in: 12...40),
                vx: CGFloat.random(in: -1.0...1.0),
                vy: CGFloat.random(in: -2.2 ... -1.0),
                life: 1.0,
                decay: 0.025,
                size: 3,
                kind: "heart",
                color: [NSColor.systemPink, NSColor.systemRed, NSColor.systemYellow].randomElement()!
            ))
        }
    }

    private func handleRightRubEnd() {
        rubAccumulator = 0
        lastRubStage = -1
        stageView.patMeterStage = nil
        if let rem = currentReminder {
            stageView.mode = .holdingReminder(reminder: rem)
            reminderCard.isHidden = false
            repositionReminderCard()
        } else if StateStore.shared.state.chaseCursorEnabled {
            stageView.mode = .cursorChase
        } else {
            stageView.mode = .idle
            modeTicks = 180
        }
    }

    private func showProudMoment() {
        ProudMomentPanel.show(photo: stageView.sprites.proudPhoto, name: StateStore.shared.state.displayName)
    }

    @objc private func togglePopover() {
        if popover.isShown {
            popover.performClose(nil)
        } else if let btn = statusItem.button {
            refreshPopover()
            popover.show(relativeTo: btn.bounds, of: btn, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    private func refreshPopover() {
        let remSec = max(0, Int(focusEndDate?.timeIntervalSinceNow ?? 0))
        popoverVC.refresh(state: StateStore.shared.state, focusRemainingSec: remSec)
        updateStatusItemTitle()
    }
}

@main
struct HeroBuddyMain {
    static func main() {
        let app = NSApplication.shared
        let delegate = BuddyAppDelegate()
        app.delegate = delegate
        app.run()
    }
}
