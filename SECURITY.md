# Security & Privacy Policy

## 100% Local & Zero-Telemetry Design

HeroBuddy is architected to run **100% locally** on your device:

- **Zero network requests** at runtime on macOS (`HeroBuddy.app`) and Windows (`HeroBuddy.exe`).
- **Local-only reminders & streaks**: stored in `~/Library/Application Support/MarvelPixelBuddy/state.json` on macOS and `localStorage` in the Mobile PWA.
- **No screen recording**: Window-Top Perching reads only public window bounding rectangles (`kCGWindowBounds` / `GetWindowRect`) — never window pixel contents or keystrokes.

## Reporting a Vulnerability

If you discover a security or privacy issue, please open a GitHub Issue or reach out via [@imBinodB](https://x.com/imBinodB).
