# HeroBuddy System Architecture

## 1. Non-Activating Click-Through Desktop Overlay

On **macOS** (`mac-swift/BuddyApp.swift`), HeroBuddy renders inside a borderless `NSPanel` (`FloatingHeroPanel`) spanning `NSScreen.main?.visibleFrame`:
- `canBecomeKey` and `canBecomeMain` return `false` so interacting with your buddy never steals keyboard focus from your active IDE, terminal, or browser.
- A global `NSEvent` mouse monitor (`syncClickThroughAndAwareness`) dynamically toggles `ignoresMouseEvents` in real time — 99% of your screen remains 100% click-through, becoming interactive only when your pointer hovers over the active buddy, Duo partner, or reminder card.

On **Windows** (`windows-csharp/HeroBuddyWin.cs`), `HeroOverlayForm` uses WinForms `TransparencyKey` (`RGB(1, 254, 1)`) paired with `TopMost = true` and `DoubleBuffered = true`, letting the Windows compositor forward clicks on transparent pixels straight to underlying windows with zero global mouse hook overhead.

## 2. Edge Flood-Fill Chroma Keying

Earlier global green-threshold chroma keyers inadvertently erased green characters (**The Hulk** and **Doctor Doom's** forest-green Latverian cloak). All three runtimes (`SpriteLoader.swift`, `HeroBuddyWin.cs`, and `web-mobile/app.js`) implement **edge-connected BFS flood fill**:
1. Seed a queue from all `#00FF00` border pixels along the 4 edges of the sprite sheet.
2. Expand 4-connected neighbors matching bright chroma green (`g > 175 && g - max(r,b) > 75`), setting `alpha = 0`.
3. De-spill 1-pixel anti-aliased fringes touching newly transparent pixels while leaving interior green pigments 100% opaque.

## 3. Occlusion-Aware Window-Top Perching

- **macOS (`WindowLedgeTracker`)**: Queries `CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)` (returned front-to-back), transforms Quartz global top-left coordinates `(qx, qy)` into flipped `stageView` coordinates via `sy = qy - (primaryHeight - visibleFrame.maxY)`, filters out system chrome, and rejects ledges whose midpoint is occluded by any higher z-order window rectangle.
- **Windows (`Win32Windows`)**: Enumerates visible top-level windows front-to-back via `EnumWindows`, `IsWindowVisible`, `IsIconic`, and `GetWindowRect`, applying the same occlusion test.

## 4. Zero-Asset PCM16 Audio Synthesizer

Both desktop engines synthesize multi-note frequency-swept waveforms with a `sin(π·t)` click-free envelope directly into an in-memory 16-bit mono `22.05 kHz` RIFF/WAVE byte buffer (`NSSound(data:)` on macOS, `SoundPlayer(MemoryStream)` on Windows), while the Mobile PWA drives real-time triangle oscillators via Web Audio API.
