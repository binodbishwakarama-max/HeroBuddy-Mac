# Custom Pet & Character Sprite Guide

Want to put your own dog, cat, or original pixel character onto your desktop and phone? HeroBuddy includes a dedicated **`Custom`** slot backed by the `pixel/` folder!

## Quick Swap Steps

1. Prepare 48×48 pixel art upscaled **8× with Nearest-Neighbor** (`384×384` per frame) on a solid `#00FF00` background.
2. Drop your files into:
   - **macOS:** Right-click `HeroBuddy.app` → *Show Package Contents* → `Contents/Resources/pixel/`
   - **Windows:** Open the `pixel\` folder next to `HeroBuddy.exe`
3. Select **🐶 Custom** in the HeroBuddy roster!

## Validating Your Pack

Run the built-in validator from the repository root:

```bash
python3 scripts/validate_sprites.py
```

It checks every folder (`pixel` and `pixel_*`) to verify file presence, RGB/RGBA readability, and exact frame-strip widths (`walk.png` = 4 frames, `pat_wag.png` = 3, `pat_happy.png` = 4, `pat_tilt.png` = 2, `pat_paw.png` = 4, `pat_belly.png` = 4).
