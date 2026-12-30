# Contributing to HeroBuddy

Thanks for helping make **HeroBuddy** even more fun across macOS, Windows, and Mobile!

## Repository Layout

- `mac-swift/` — Native macOS AppKit + CoreGraphics engine (`swiftc`, zero external packages)
- `windows-csharp/` — Native Windows 10/11 WinForms + Win32 `EnumWindows` overlay (`csc.exe`, zero external packages)
- `web-mobile/` — Installable offline-first HTML5 Canvas + Web Audio Progressive Web App (iPhone & Android)
- `scripts/` — Pixel-art sprite generator & sprite-pack asset validator
- `pixel_*` & `pixel/` — 16-bit 48×48 (upscaled 8× to 384×384) chroma-keyed sprite sheets

## Adding a New Character or Custom Pet Pack

Every sprite folder (`pixel_<id>/`) contains 10 files on a `#00FF00` background (removed at load via edge-connected BFS flood fill so interior greens stay opaque):

| File | Dimensions | Frames | Purpose |
|---|---|---:|---|
| `idle.png` | `384 × 384` | 1 | Default seated pose |
| `hold.png` | `384 × 384` | 1 | Holding due reminder note |
| `celebrate.png` | `384 × 384` | 1 | Task completed / jump cheer |
| `walk.png` | `1536 × 384` | 4 | Patrol, chase & stretch walk |
| `pat_wag.png` | `1152 × 384` | 3 | Patting stage 1 |
| `pat_happy.png` | `1536 × 384` | 4 | Patting stage 2 (`^ ^` eyes) |
| `pat_tilt.png` | `768 × 384` | 2 | Patting stage 3 (head tilt) |
| `pat_paw.png` | `1536 × 384` | 4 | Patting stage 4 (paw paddle) |
| `pat_belly.png` | `1536 × 384` | 4 | Patting stage 5 (belly wiggle) |
| `photo.jpg` | `600 × 600` | 1 | Proud Moment completion card |

Run `python3 scripts/validate_sprites.py` before opening a Pull Request to verify dimensions.

## Building Locally

- **macOS:** `cd mac-swift && ./build_mac.sh && open HeroBuddy.app`
- **Windows:** Double-click `windows-csharp\Run-HeroBuddy.bat`
- **Mobile / Web:** `npx serve web-mobile` (with `pixel_*` folders alongside `index.html`)
