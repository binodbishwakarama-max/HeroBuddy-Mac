# Changelog

All notable changes to **HeroBuddy** are documented in this file.

## [1.2.0] - 2026-12-30

### Added
- **Permanent Duo & Rivalry Mode** across macOS, Windows, and Mobile PWA with live 2-part banter (*Doctor Doom vs. Doctor Strange*, *Iron Man + Spidey*, *Thor + Hulk*, *Cap + Iron Man*, *Widow + Hawkeye*).
- **GitHub Actions Windows CI** (`.github/workflows/build-windows.yml`) compiling standalone native `HeroBuddy.exe` on `windows-latest`.
- **1-Click Smartphone Share** (`navigator.share`) and desktop download shortcut in the Mobile PWA.
- **macOS Launch-at-Login helper** (`mac-swift/enable_autostart.sh`) and automated macOS/asset CI checks.

## [1.1.0] - 2026-12-30

### Added
- **Window-Top Perching** on macOS (`CGWindowListCopyWindowInfo`) and Windows (`EnumWindows` + `GetWindowRect`): buddies land on open app title bars, patrol edge-to-edge, ride moving windows, and tumble when closed.
- **Bespoke Visual Superpowers** for all 12 characters: bouncing Vibranium Shield, Sling Ring Portals, Gamma Shockwave Ring, Latverian Force-Sphere & Doom-Bolts, 3D Chaos Orbs, Kinetic Afterimages, Trick Arrow Fireworks, and Widow's Bite grapple.
- **Avengers Assemble!** 4-hero squad cameo, **Cursor Chase** play mode, **Cozy Auto-Nap (`Zzz`)**, and **Daily Streak (`🔥`)**.

## [1.0.0] - 2026-12-30

### Added
- Initial 60 fps native macOS Swift + AppKit engine, plain-word local reminders, hover sled delivery, 5-stage patting heart meter, Quiet Focus timer, and in-code PCM16 WAV sound synthesizer.
- Expanded 12-character roster (11 Avengers + Doctor Doom + Custom pet pack) with edge flood-fill green-screen keying.
