import AppKit
import CoreGraphics
import Foundation

struct SpritePack {
    let idle: NSImage
    let hold: NSImage
    let walkFrames: [NSImage]
    let celebrate: NSImage
    let patWagFrames: [NSImage]
    let patHappyFrames: [NSImage]
    let patTiltFrames: [NSImage]
    let patPawFrames: [NSImage]
    let patBellyFrames: [NSImage]
    let proudPhoto: NSImage?
}

enum SpriteLoader {
    /// Removes #00FF00 green screen cleanly via edge-connected flood fill so green heroes (Hulk, Doctor Doom) stay 100% solid!
    static func chromaKeyGreen(cgImage: CGImage) -> CGImage? {
        let width = cgImage.width
        let height = cgImage.height
        let bytesPerPixel = 4
        let bytesPerRow = width * bytesPerPixel
        var data = [UInt8](repeating: 0, count: height * bytesPerRow)

        guard let ctx = CGContext(
            data: &data,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }

        ctx.interpolationQuality = .none
        ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

        func isChromaGreen(_ x: Int, _ y: Int) -> Bool {
            let i = y * bytesPerRow + x * bytesPerPixel
            let r = Int(data[i])
            let g = Int(data[i + 1])
            let b = Int(data[i + 2])
            let a = Int(data[i + 3])
            if a == 0 { return false }
            let maxRB = max(r, b)
            // Classic bright chroma key green (#00FF00 and tight bright spill)
            return g > 175 && (g - maxRB) > 75 && r < 120 && b < 120
        }

        // Edge flood-fill BFS so interior green pixels (Hulk skin, Doom cloak) are preserved!
        var visited = [Bool](repeating: false, count: width * height)
        var queue = [(Int, Int)]()
        queue.reserveCapacity(width * 4)

        for x in 0..<width {
            if isChromaGreen(x, 0) {
                visited[x] = true
                queue.append((x, 0))
            }
            let by = height - 1
            if isChromaGreen(x, by) {
                visited[by * width + x] = true
                queue.append((x, by))
            }
        }
        for y in 1..<(height - 1) {
            if isChromaGreen(0, y) {
                visited[y * width] = true
                queue.append((0, y))
            }
            let rx = width - 1
            if isChromaGreen(rx, y) {
                visited[y * width + rx] = true
                queue.append((rx, y))
            }
        }

        var head = 0
        while head < queue.count {
            let (cx, cy) = queue[head]
            head += 1
            let i = cy * bytesPerRow + cx * bytesPerPixel
            data[i] = 0
            data[i + 1] = 0
            data[i + 2] = 0
            data[i + 3] = 0

            let neighbors = [(cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)]
            for (nx, ny) in neighbors {
                if nx >= 0 && nx < width && ny >= 0 && ny < height {
                    let ni = ny * width + nx
                    if !visited[ni] && isChromaGreen(nx, ny) {
                        visited[ni] = true
                        queue.append((nx, ny))
                    }
                }
            }
        }

        // Clean 1px bright-green anti-aliased fringe adjacent to transparent background
        for y in 1..<(height - 1) {
            for x in 1..<(width - 1) {
                let i = y * bytesPerRow + x * bytesPerPixel
                if data[i + 3] == 0 { continue }
                let touchesClear =
                    data[i - 4 + 3] == 0 || data[i + 4 + 3] == 0 ||
                    data[i - bytesPerRow + 3] == 0 || data[i + bytesPerRow + 3] == 0
                if touchesClear {
                    let r = Int(data[i])
                    let g = Int(data[i + 1])
                    let b = Int(data[i + 2])
                    let maxRB = max(r, b)
                    if g > 140 && (g - maxRB) > 55 && r < 110 && b < 110 {
                        data[i] = 0; data[i + 1] = 0; data[i + 2] = 0; data[i + 3] = 0
                    } else if g > 110 && (g - maxRB) > 35 && r < 100 && b < 100 {
                        data[i + 1] = UInt8(maxRB)
                    }
                }
            }
        }

        return ctx.makeImage()
    }

    static func loadSingle(url: URL) -> NSImage? {
        guard let nsImg = NSImage(contentsOf: url),
              let cg = nsImg.cgImage(forProposedRect: nil, context: nil, hints: nil),
              let keyed = chromaKeyGreen(cgImage: cg) else {
            return nil
        }
        return NSImage(cgImage: keyed, size: NSSize(width: keyed.width, height: keyed.height))
    }

    static func loadStrip(url: URL, frameCount: Int) -> [NSImage] {
        guard let nsImg = NSImage(contentsOf: url),
              let cg = nsImg.cgImage(forProposedRect: nil, context: nil, hints: nil),
              let keyed = chromaKeyGreen(cgImage: cg),
              frameCount > 0 else {
            return []
        }
        let fw = keyed.width / frameCount
        let fh = keyed.height
        var frames: [NSImage] = []
        for idx in 0..<frameCount {
            let rect = CGRect(x: idx * fw, y: 0, width: fw, height: fh)
            if let cropped = keyed.cropping(to: rect) {
                frames.append(NSImage(cgImage: cropped, size: NSSize(width: fw, height: fh)))
            }
        }
        return frames
    }

    static func loadPack(folder: URL) -> SpritePack? {
        guard let idle = loadSingle(url: folder.appendingPathComponent("idle.png")) else {
            return nil
        }
        let hold = loadSingle(url: folder.appendingPathComponent("hold.png")) ?? idle
        let walk = loadStrip(url: folder.appendingPathComponent("walk.png"), frameCount: 4)
        let celebrate = loadSingle(url: folder.appendingPathComponent("celebrate.png")) ?? idle
        let patWag = loadStrip(url: folder.appendingPathComponent("pat_wag.png"), frameCount: 3)
        let patHappy = loadStrip(url: folder.appendingPathComponent("pat_happy.png"), frameCount: 4)
        let patTilt = loadStrip(url: folder.appendingPathComponent("pat_tilt.png"), frameCount: 2)
        let patPaw = loadStrip(url: folder.appendingPathComponent("pat_paw.png"), frameCount: 4)
        let patBelly = loadStrip(url: folder.appendingPathComponent("pat_belly.png"), frameCount: 4)
        let photo = NSImage(contentsOf: folder.appendingPathComponent("photo.jpg"))

        return SpritePack(
            idle: idle,
            hold: hold,
            walkFrames: walk.isEmpty ? [idle] : walk,
            celebrate: celebrate,
            patWagFrames: patWag.isEmpty ? [idle] : patWag,
            patHappyFrames: patHappy.isEmpty ? [celebrate] : patHappy,
            patTiltFrames: patTilt.isEmpty ? [idle] : patTilt,
            patPawFrames: patPaw.isEmpty ? [hold] : patPaw,
            patBellyFrames: patBelly.isEmpty ? [celebrate] : patBelly,
            proudPhoto: photo
        )
    }

    /// Resolves the sprite folder either inside the .app bundle Resources or next to the executable.
    static func resolvePackURL(heroId: String) -> URL {
        let folderName: String
        switch heroId {
        case "iron": folderName = "pixel_iron"
        case "spidey": folderName = "pixel_spidey"
        case "cap": folderName = "pixel_cap"
        case "hulk": folderName = "pixel_hulk"
        case "widow": folderName = "pixel_widow"
        case "hawkeye": folderName = "pixel_hawkeye"
        case "panther": folderName = "pixel_panther"
        case "scarlet": folderName = "pixel_scarlet"
        case "strange": folderName = "pixel_strange"
        case "doom": folderName = "pixel_doom"
        case "custom": folderName = "pixel"
        default: folderName = "pixel_thor"
        }

        let fm = FileManager.default
        if let resURL = Bundle.main.resourceURL {
            let candidate = resURL.appendingPathComponent(folderName)
            if fm.fileExists(atPath: candidate.appendingPathComponent("idle.png").path) {
                return candidate
            }
            let fallback = resURL.appendingPathComponent("pixel")
            if fm.fileExists(atPath: fallback.appendingPathComponent("idle.png").path) {
                return fallback
            }
        }
        let cwd = URL(fileURLWithPath: fm.currentDirectoryPath)
        let local = cwd.appendingPathComponent(folderName)
        if fm.fileExists(atPath: local.appendingPathComponent("idle.png").path) {
            return local
        }
        return cwd.appendingPathComponent("pixel")
    }
}
