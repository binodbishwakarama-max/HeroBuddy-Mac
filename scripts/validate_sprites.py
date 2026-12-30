#!/usr/bin/env python3
"""Validates all 12 HeroBuddy sprite packs for required files and exact frame dimensions."""

import os
import sys
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

PACKS = [
    "pixel", "pixel_thor", "pixel_iron", "pixel_spidey",
    "pixel_cap", "pixel_hulk", "pixel_widow", "pixel_hawkeye",
    "pixel_panther", "pixel_scarlet", "pixel_strange", "pixel_doom",
]

EXPECTED_PNGS = {
    "idle.png": (384, 384),
    "hold.png": (384, 384),
    "celebrate.png": (384, 384),
    "walk.png": (1536, 384),
    "pat_wag.png": (1152, 384),
    "pat_happy.png": (1536, 384),
    "pat_tilt.png": (768, 384),
    "pat_paw.png": (1536, 384),
    "pat_belly.png": (1536, 384),
}


def main() -> int:
    errors = []
    checked = 0
    for pack in PACKS:
        pdir = os.path.join(ROOT, pack)
        if not os.path.isdir(pdir):
            errors.append(f"Missing pack directory: {pack}")
            continue
        for fname, expected_size in EXPECTED_PNGS.items():
            fpath = os.path.join(pdir, fname)
            if not os.path.isfile(fpath):
                errors.append(f"Missing {pack}/{fname}")
                continue
            with Image.open(fpath) as im:
                checked += 1
                if im.size != expected_size:
                    errors.append(f"{pack}/{fname}: expected {expected_size}, got {im.size}")
        photo = os.path.join(pdir, "photo.jpg")
        if not os.path.isfile(photo):
            errors.append(f"Missing {pack}/photo.jpg")
        else:
            with Image.open(photo) as pim:
                checked += 1
                if pim.width < 200 or pim.height < 200:
                    errors.append(f"{pack}/photo.jpg too small: {pim.size}")

    if errors:
        for e in errors:
            print(f"❌ {e}", file=sys.stderr)
        return 1

    print(f"✅ Validated {checked} assets across {len(PACKS)} sprite packs with zero errors!")
    return 0


if __name__ == "__main__":
    sys.exit(main())
