#!/usr/bin/env python3
"""Studio-grade 48x48 (upscaled 8x -> 384x384) 16-bit chibi pixel-art generator.

Matches the exact rounded big-head seated chibi silhouette, multi-tone cel shading,
top-left specular highlights, glossy eyes, and chromatic dark outlines of pixel_iron
and pixel_spidey — for ALL 8 added characters (Avengers + Doctor Doom)."""

import math
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = "/Users/binod/Downloads/HeroBuddy-Mac-Ready"
CHROMA = (0, 255, 0)
GRID = 48
SCALE = 8


def clamp(v, lo=0, hi=255):
    return max(lo, min(hi, int(round(v))))


def mix(c1, c2, t):
    return (
        clamp(c1[0] + (c2[0] - c1[0]) * t),
        clamp(c1[1] + (c2[1] - c1[1]) * t),
        clamp(c1[2] + (c2[2] - c1[2]) * t),
    )


def shade_ramp(base, dark_tint=(26, 18, 38), light_tint=(255, 250, 240)):
    """Builds a 5-tone painter's ramp (deep, shadow, base, light, specular)."""
    return (
        mix(base, dark_tint, 0.56),   # 0 deep shadow
        mix(base, dark_tint, 0.30),   # 1 shadow
        base,                         # 2 mid/base
        mix(base, light_tint, 0.28),  # 3 highlight
        mix(base, light_tint, 0.58),  # 4 specular
    )


class PixelCanvas:
    def __init__(self, w=GRID, h=GRID):
        self.w = w
        self.h = h
        self.buf = [[None for _ in range(w)] for _ in range(h)]

    def put(self, x, y, col):
        ix, iy = int(round(x)), int(round(y))
        if 0 <= ix < self.w and 0 <= iy < self.h and col is not None:
            self.buf[iy][ix] = col

    def get(self, x, y):
        ix, iy = int(round(x)), int(round(y))
        if 0 <= ix < self.w and 0 <= iy < self.h:
            return self.buf[iy][ix]
        return None

    def shaded_ellipse(self, cx, cy, rx, ry, base_col, light_dir=(-0.45, -0.55), specular=True, clip_fn=None, dark_tint=(26, 18, 38)):
        """Draws a rounded cel-shaded ellipse with crisp 5-tone 16-bit shading."""
        ramp = shade_ramp(base_col, dark_tint=dark_tint)
        x0, x1 = max(0, int(cx - rx - 1)), min(self.w - 1, int(cx + rx + 1))
        y0, y1 = max(0, int(cy - ry - 1)), min(self.h - 1, int(cy + ry + 1))
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                nx = (x - cx) / max(0.01, rx)
                ny = (y - cy) / max(0.01, ry)
                d2 = nx * nx + ny * ny
                if d2 <= 1.0:
                    if clip_fn and not clip_fn(x, y):
                        continue
                    nz = math.sqrt(max(0.0, 1.0 - d2))
                    lambert = nx * light_dir[0] + ny * light_dir[1] + nz * 0.72
                    # Slight rim darkening for rounded 3D chibi volume
                    edge = math.sqrt(d2)
                    if edge > 0.86 and lambert < 0.55:
                        col = ramp[1]
                    elif specular and lambert > 0.94 and nx < 0.15 and ny < 0.1:
                        col = ramp[4]
                    elif lambert > 0.72:
                        col = ramp[3]
                    elif lambert > 0.36:
                        col = ramp[2]
                    elif lambert > 0.12:
                        col = ramp[1]
                    else:
                        col = ramp[0]
                    self.put(x, y, col)

    def shaded_rounded_rect(self, x0, y0, x1, y1, r, base_col, specular=True):
        """Draws a rounded rectangle with smooth pillow-shaded 16-bit gradient."""
        ramp = shade_ramp(base_col)
        cx = (x0 + x1) * 0.5
        cy = (y0 + y1) * 0.5
        hw = max(0.5, (x1 - x0) * 0.5)
        hh = max(0.5, (y1 - y0) * 0.5)
        for y in range(max(0, int(y0)), min(self.h, int(y1) + 1)):
            for x in range(max(0, int(x0)), min(self.w, int(x1) + 1)):
                dx = max(0.0, abs(x - cx) - (hw - r))
                dy = max(0.0, abs(y - cy) - (hh - r))
                if dx * dx + dy * dy <= r * r + 0.01:
                    nx = (x - cx) / hw
                    ny = (y - cy) / hh
                    lambert = nx * -0.4 + ny * -0.48 + 0.65
                    if specular and lambert > 0.95 and ny < 0.05:
                        col = ramp[4]
                    elif lambert > 0.72:
                        col = ramp[3]
                    elif lambert > 0.42:
                        col = ramp[2]
                    elif lambert > 0.18:
                        col = ramp[1]
                    else:
                        col = ramp[0]
                    self.put(x, y, col)

    def disc(self, cx, cy, r, col):
        for y in range(int(cy - r - 1), int(cy + r + 2)):
            for x in range(int(cx - r - 1), int(cx + r + 2)):
                if (x - cx) ** 2 + (y - cy) ** 2 <= r * r:
                    self.put(x, y, col)

    def line(self, x0, y0, x1, y1, col):
        steps = max(1, int(max(abs(x1 - x0), abs(y1 - y0))))
        for i in range(steps + 1):
            t = i / steps
            self.put(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, col)

    def to_rgba(self, add_outline=True):
        img = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0))
        px = img.load()
        for y in range(self.h):
            for x in range(self.w):
                c = self.buf[y][x]
                if c is not None:
                    px[x, y] = c + (255,)
        if add_outline:
            out = img.copy()
            dst = out.load()
            for y in range(self.h):
                for x in range(self.w):
                    if px[x, y][3] == 0:
                        neigh = []
                        for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                            if 0 <= nx < self.w and 0 <= ny < self.h and px[nx, ny][3] > 0:
                                neigh.append(px[nx, ny][:3])
                        if neigh:
                            avg = tuple(sum(c[i] for c in neigh) // len(neigh) for i in range(3))
                            # Chromatic dark outline (never muddy gray!)
                            dst[x, y] = mix(avg, (20, 14, 28), 0.78) + (255,)
            return out
        return img


def composite_on_chroma(rgba):
    bg = Image.new("RGB", rgba.size, CHROMA)
    bg.paste(rgba, (0, 0), rgba)
    return bg.resize((rgba.width * SCALE, rgba.height * SCALE), Image.NEAREST)


def make_strip(frames):
    strip = Image.new("RGBA", (GRID * len(frames), GRID), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        strip.paste(f, (i * GRID, 0), f)
    return composite_on_chroma(strip)


def draw_heart(c, cx, cy, col=(255, 78, 140)):
    hi = mix(col, (255, 255, 255), 0.45)
    pts = [(-1, -1), (1, -1), (-2, 0), (-1, 0), (0, 0), (1, 0), (2, 0), (-1, 1), (0, 1), (1, 1), (0, 2)]
    for dx, dy in pts:
        c.put(cx + dx, cy + dy, col)
    c.put(cx - 1, cy - 1, hi)


def draw_sparkle(c, cx, cy, col=(255, 234, 112), core=(255, 255, 255)):
    for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
        c.put(cx + dx, cy + dy, col)
    c.put(cx, cy, core)


def draw_cute_eye(c, cx, cy, iris=(64, 178, 255), size="big"):
    ix, iy = int(round(cx)), int(round(cy))
    if size == "big":
        # Crisp Thor-style glossy anime/chibi eyes (4x5 with dark frame + specular catchlight)
        frame = (24, 18, 32)
        dark_iris = mix(iris, (20, 20, 40), 0.35)
        light_iris = mix(iris, (255, 255, 255), 0.45)
        for dy in range(-2, 3):
            for dx in range(-2, 3):
                c.put(ix + dx, iy + dy, frame)
        for dy in range(-1, 2):
            for dx in range(-1, 2):
                c.put(ix + dx, iy + dy, iris)
        # Inner dark pupil & upper specular shine
        c.put(ix - 1, iy + 1, dark_iris)
        c.put(ix, iy + 1, dark_iris)
        c.put(ix + 1, iy + 1, dark_iris)
        c.put(ix - 1, iy - 1, (255, 255, 255))
        c.put(ix, iy - 1, light_iris)
    else:
        # Glowing masked eye slit (Doctor Doom)
        bright = mix(iris, (255, 255, 255), 0.50)
        for dx in range(-1, 2):
            c.put(ix + dx, iy, iris)
            c.put(ix + dx, iy - 1, bright)
        c.put(ix - 1, iy - 1, (255, 255, 255))


def draw_happy_eye(c, cx, cy, col=(28, 20, 36)):
    c.put(cx - 2, cy + 1, col)
    c.put(cx - 1, cy, col)
    c.put(cx, cy, col)
    c.put(cx + 1, cy + 1, col)


def render_hero(cfg, pose="idle", frame=0):
    c = PixelCanvas()
    hid = cfg["id"]
    cx = 23.5

    # Animation offsets
    bob = 0
    l_foot_dx = r_foot_dx = 0
    l_foot_dy = r_foot_dy = 0
    arms_up = False
    eyes_happy = False
    hold_note = False
    belly = False

    if pose == "walk":
        cyc = frame % 4
        bob = -1 if cyc in (1, 3) else 0
        if cyc == 0:
            l_foot_dx, r_foot_dx = -2, 2
            l_foot_dy, r_foot_dy = 0, -1
        elif cyc == 2:
            l_foot_dx, r_foot_dx = 2, -2
            l_foot_dy, r_foot_dy = -1, 0
    elif pose == "celebrate":
        arms_up = True
        bob = -2
    elif pose == "hold":
        hold_note = True
    elif pose == "pat_wag":
        bob = -1 if frame % 2 == 0 else 0
        l_foot_dx = -1 if frame % 2 == 0 else 1
        r_foot_dx = -l_foot_dx
    elif pose == "pat_happy":
        eyes_happy = True
        bob = -1 if frame % 2 == 0 else 0
        arms_up = (frame % 2 == 0)
    elif pose == "pat_paw":
        eyes_happy = True
    elif pose == "pat_belly":
        belly = True
        eyes_happy = True

    if belly:
        # Adorable rolled-on-back wiggle pose matching the chibi proportions!
        if cfg.get("cape"):
            c.shaded_rounded_rect(7, 25, 40, 38, 6, cfg["cape"])
        c.shaded_ellipse(25, 31, 13, 7, cfg["suit"])
        if cfg.get("accent"):
            c.shaded_ellipse(25, 31, 7, 4, cfg["accent"])
        # Cute head left
        head_col = cfg.get("mask_col", cfg["skin"])
        c.shaded_ellipse(14, 24, 9.5, 8.5, head_col)
        if hid == "doom":
            c.shaded_ellipse(13, 24, 11, 10, (34, 104, 62))
            c.shaded_ellipse(14, 24, 7.5, 7, (176, 184, 196))
        draw_happy_eye(c, 11, 24, (28, 22, 36))
        draw_happy_eye(c, 17, 24, (28, 22, 36))
        # Wiggling paws & boots
        w = 1 if frame % 2 == 0 else -1
        c.shaded_ellipse(22, 23 + w, 3.2, 3.6, cfg["gloves"])
        c.shaded_ellipse(30, 22 - w, 3.2, 3.6, cfg["gloves"])
        c.shaded_ellipse(38, 27 + w, 3.6, 3.8, cfg["boots"])
        c.shaded_ellipse(38, 34 - w, 3.6, 3.8, cfg["boots"])
        if frame % 2 == 0:
            draw_heart(c, 22, 12)
        else:
            draw_heart(c, 31, 11)
        return c.to_rgba()

    # Exact rounded seated chibi proportions matching Iron Man & Spidey!
    head_cy = 18.0 + bob
    head_rx = 11.2 + cfg.get("bulk", 0) * 1.4
    head_ry = 10.6 + cfg.get("bulk", 0) * 0.7
    body_cy = 34.5 + bob
    body_rx = 7.8 + cfg.get("bulk", 0) * 1.6
    body_ry = 6.8 + cfg.get("bulk", 0) * 0.6

    # 1. Back Cloak / Cape (Doctor Strange, Scarlet Witch, Doctor Doom)
    if cfg.get("cape"):
        sway = (1 if frame % 2 == 0 else -1) if pose in ("walk", "celebrate", "pat_wag") else 0
        c.shaded_rounded_rect(10 + sway, 24 + bob, 37 + sway, 42 + bob, 6, cfg["cape"])
        if hid == "strange":
            # High upturned crimson Cloak of Levitation collar
            c.shaded_ellipse(12, 22 + bob, 4.2, 5.5, cfg["cape"])
            c.shaded_ellipse(35, 22 + bob, 4.2, 5.5, cfg["cape"])
            c.line(10, 18 + bob, 14, 24 + bob, (245, 200, 62))
            c.line(37, 18 + bob, 33, 24 + bob, (245, 200, 62))

    # Hawkeye quiver tucked cleanly behind shoulder (not hanging off face)
    if hid == "hawkeye":
        c.shaded_rounded_rect(12, 24 + bob, 16, 33 + bob, 1.5, (108, 70, 44))
        c.put(12, 22 + bob, (198, 96, 255))
        c.put(13, 21 + bob, (248, 248, 255))
        c.put(14, 22 + bob, (198, 96, 255))

    # 2. Seated Chubby Legs / Outward Boots (matching Iron Man & Spidey!)
    boot_col = cfg["boots"]
    c.shaded_ellipse(15 + l_foot_dx, 39.5 + bob + l_foot_dy, 4.2, 4.8, boot_col)
    c.shaded_ellipse(32 + r_foot_dx, 39.5 + bob + r_foot_dy, 4.2, 4.8, boot_col)
    # Boot soles highlight
    c.put(13 + l_foot_dx, 41 + bob + l_foot_dy, mix(boot_col, (255, 255, 255), 0.35))
    c.put(31 + r_foot_dx, 41 + bob + r_foot_dy, mix(boot_col, (255, 255, 255), 0.35))

    # 3. Torso
    c.shaded_ellipse(cx, body_cy, body_rx, body_ry, cfg["suit"])
    # Belt
    c.shaded_rounded_rect(cx - body_rx + 1, body_cy + 2.5, cx + body_rx - 1, body_cy + 5.2, 1.0, cfg["belt"], specular=False)
    # Inner thighs / shorts
    if hid == "hulk":
        c.shaded_rounded_rect(15, 36 + bob, 32, 42 + bob, 2.5, (124, 62, 164))
        c.put(17, 42 + bob, (78, 138, 66))
        c.put(29, 42 + bob, (78, 138, 66))

    # Character Chest Emblems
    if hid == "cap":
        c.shaded_rounded_rect(cx - 5, body_cy - 1, cx + 5, body_cy + 2, 0.8, (220, 40, 48), specular=False)
        c.put(cx - 2, body_cy, (248, 250, 255)); c.put(cx + 2, body_cy, (248, 250, 255))
        c.disc(cx, body_cy - 3, 1.7, (248, 250, 255))
    elif hid == "widow":
        c.put(cx, body_cy + 3, (238, 42, 48))
        c.put(cx - 1, body_cy + 4, (238, 42, 48))
        c.put(cx + 1, body_cy + 4, (238, 42, 48))
    elif hid == "panther":
        for kx in range(18, 30, 2):
            c.put(kx, body_cy - 5, (218, 224, 240))
        c.line(19, body_cy - 1, 21, body_cy + 1, (196, 98, 255))
        c.line(28, body_cy - 1, 26, body_cy + 1, (196, 98, 255))
    elif hid == "hawkeye":
        c.line(cx - 4, body_cy - 4, cx, body_cy + 1, (164, 78, 236))
        c.line(cx + 4, body_cy - 4, cx, body_cy + 1, (164, 78, 236))
    elif hid == "strange":
        c.disc(cx, body_cy - 2.5, 2.5, (245, 198, 56))
        c.disc(cx, body_cy - 2.5, 1.2, (82, 238, 168))
    elif hid == "scarlet":
        c.shaded_rounded_rect(cx - 2.5, body_cy - 4, cx + 2.5, body_cy + 1, 1.0, (245, 62, 92))
    elif hid == "doom":
        # Forest green tunic over steel chestplate + iconic twin gold cape clasps!
        c.shaded_rounded_rect(cx - 6, body_cy - 5.5, cx + 6, body_cy + 3.5, 2.0, (32, 102, 62))
        c.disc(cx - 5.5, body_cy - 4.0, 2.0, (245, 204, 68))
        c.disc(cx + 5.5, body_cy - 4.0, 2.0, (245, 204, 68))
        c.shaded_rounded_rect(cx - 6, body_cy + 2.5, cx + 6, body_cy + 4.8, 0.8, (124, 86, 46), specular=False)
        c.shaded_rounded_rect(cx - 1.5, body_cy + 2.2, cx + 1.5, body_cy + 5.0, 0.5, (238, 198, 64), specular=False)

    # 4. Cute Stubby Arms
    arm_y_off = -5 if arms_up else (0 if pose != "pat_paw" else (-3 if frame % 2 == 0 else -1))
    arm_y_r = -5 if arms_up else (0 if pose != "pat_paw" else (-1 if frame % 2 == 0 else -3))
    c.shaded_ellipse(cx - body_rx - 1.5, body_cy - 1 + arm_y_off, 2.8, 4.0, cfg["suit"])
    c.shaded_ellipse(cx - body_rx - 1.5, body_cy + 2.5 + arm_y_off, 2.6, 2.4, cfg["gloves"])
    c.shaded_ellipse(cx + body_rx + 1.5, body_cy - 1 + arm_y_r, 2.8, 4.0, cfg["suit"])
    c.shaded_ellipse(cx + body_rx + 1.5, body_cy + 2.5 + arm_y_r, 2.6, 2.4, cfg["gloves"])

    # Widow's Bite cyan gauntlets glow
    if hid == "widow":
        c.line(cx - body_rx - 3, body_cy + 1.5 + arm_y_off, cx - body_rx, body_cy + 1.5 + arm_y_off, (76, 232, 255))
        c.line(cx + body_rx, body_cy + 1.5 + arm_y_r, cx + body_rx + 3, body_cy + 1.5 + arm_y_r, (76, 232, 255))

    # 5. Rounded Big Chibi Head (signature Iron Man & Spidey look!)
    if hid == "doom":
        # Iconic forest-green rounded Latverian hood framing recessed metallic steel iron mask
        c.shaded_ellipse(cx, head_cy, head_rx + 1.8, head_ry + 1.6, (30, 96, 58))
        # Dark hood recess shadow
        c.shaded_ellipse(cx, head_cy + 0.8, head_rx - 1.2, head_ry - 1.0, (18, 46, 32), specular=False)
        # Contoured glossy steel iron mask
        c.shaded_rounded_rect(cx - 7.5, head_cy - 6.8, cx + 7.5, head_cy + 7.6, 4.2, (176, 184, 198))
        # Brow ridge + rivets + mouth grille vents
        c.line(cx - 6, head_cy - 2.5, cx + 6, head_cy - 2.5, (112, 120, 134))
        for gx in range(int(cx - 4), int(cx + 5), 2):
            c.put(gx, head_cy + 4, (74, 82, 94))
            c.put(gx, head_cy + 5.5, (74, 82, 94))
        c.put(cx - 6, head_cy - 5, (238, 244, 255))
        c.put(cx + 6, head_cy - 5, (238, 244, 255))
    elif hid == "panther":
        # Sleek obsidian cowl + pointed cat ears
        c.shaded_ellipse(cx, head_cy, head_rx, head_ry, (34, 34, 46))
        for ex in (-7.5, 7.5):
            for dy in range(5):
                half = max(0, 2 - dy // 2)
                for dx in range(-half, half + 1):
                    c.put(cx + ex + dx, head_cy - head_ry + 2 - dy, (40, 38, 56))
            c.put(cx + ex, head_cy - head_ry + 1, (196, 102, 255))
        # Subtle silver vibranium seam lines on forehead
        c.line(cx - 5, head_cy - 5, cx, head_cy - 2, (98, 92, 138))
        c.line(cx + 5, head_cy - 5, cx, head_cy - 2, (98, 92, 138))
    elif hid == "cap":
        # Warm rosy skin shadow (no gray chin!) + glossy rounded blue helmet with 'A' & side wings
        c.shaded_ellipse(cx, head_cy, head_rx, head_ry, cfg["skin"], light_dir=(-0.25, -0.35), specular=False, dark_tint=(214, 142, 114))
        c.shaded_ellipse(cx, head_cy, head_rx + 0.3, head_ry + 0.2, (34, 88, 182), clip_fn=lambda x, y: y < head_cy + 1.5 or abs(x - cx) > 6.8)
        # Cute white wings on helmet
        for side in (-1, 1):
            c.put(cx + side * (head_rx + 0.5), head_cy - 2, (248, 250, 255))
            c.put(cx + side * (head_rx + 1.2), head_cy - 3, (248, 250, 255))
            c.put(cx + side * (head_rx + 1.2), head_cy - 1, (220, 228, 240))
        # Crisp white 'A' on forehead (pixel-perfect symmetry)
        ax, ay = int(round(cx)), int(round(head_cy)) - 7
        c.put(ax, ay, (250, 252, 255))
        c.put(ax - 1, ay + 1, (250, 252, 255)); c.put(ax + 1, ay + 1, (250, 252, 255))
        c.put(ax - 1, ay + 2, (250, 252, 255)); c.put(ax, ay + 2, (250, 252, 255)); c.put(ax + 1, ay + 2, (250, 252, 255))
        c.put(ax - 2, ay + 3, (250, 252, 255)); c.put(ax + 2, ay + 3, (250, 252, 255))
    elif hid == "hulk":
        c.shaded_ellipse(cx, head_cy, head_rx, head_ry, cfg["skin"], light_dir=(-0.30, -0.40), dark_tint=(34, 78, 30))
    else:
        # Warm rosy-peach skin shading so human faces stay bright, cute, and clean!
        c.shaded_ellipse(cx, head_cy, head_rx, head_ry, cfg["skin"], light_dir=(-0.22, -0.35), specular=False, dark_tint=(214, 142, 114))

    # Hair / Headgear for Human Heroes
    if hid == "widow":
        c.shaded_ellipse(cx, head_cy - 2.0, head_rx + 1.2, head_ry - 0.5, (206, 56, 36), clip_fn=lambda x, y: y < head_cy - 1.5 or abs(x - cx) > 7.4)
        c.shaded_ellipse(cx - 10, head_cy + 5, 3.6, 6.2, (192, 48, 32))
        c.shaded_ellipse(cx + 10, head_cy + 5, 3.6, 6.2, (192, 48, 32))
        # Cute front bangs
        c.line(cx - 5, head_cy - 3, cx - 2, head_cy - 1, (226, 82, 52))
        c.line(cx + 2, head_cy - 3, cx + 5, head_cy - 1, (226, 82, 52))
    elif hid == "scarlet":
        c.shaded_ellipse(cx, head_cy - 2.0, head_rx + 1.0, head_ry - 0.5, (124, 52, 38), clip_fn=lambda x, y: y < head_cy - 1.2 or abs(x - cx) > 7.8)
        c.shaded_ellipse(cx - 10, head_cy + 5, 3.2, 6.0, (112, 46, 34))
        c.shaded_ellipse(cx + 10, head_cy + 5, 3.2, 6.0, (112, 46, 34))
        # Bold iconic crimson Scarlet Witch crown tiara (pixel crisp)
        tx, ty = int(round(cx)), int(round(head_cy))
        for dx, dy in [(-7, -2), (-6, -3), (-6, -4), (-5, -5), (-5, -6), (-4, -7),
                       (-4, -5), (-3, -4), (-2, -3), (-1, -2), (0, -2), (1, -2),
                       (2, -3), (3, -4), (4, -5), (4, -7), (5, -6), (5, -5),
                       (6, -4), (6, -3), (7, -2)]:
            c.put(tx + dx, ty + dy, (218, 28, 48))
            c.put(tx + dx, ty + dy + 1, (164, 18, 34))
        c.put(tx - 4, ty - 7, (255, 118, 148))
        c.put(tx + 4, ty - 7, (255, 118, 148))
        c.put(tx, ty - 2, (255, 128, 162))
    elif hid == "strange":
        c.shaded_ellipse(cx, head_cy - 2.5, head_rx + 0.6, head_ry - 1.5, (42, 34, 38), clip_fn=lambda x, y: y < head_cy - 2.2)
        # Signature silver temples!
        c.line(cx - 10, head_cy - 2, cx - 9, head_cy + 2, (226, 232, 242))
        c.line(cx + 10, head_cy - 2, cx + 9, head_cy + 2, (226, 232, 242))
        # Cute goatee
        c.line(cx - 1, head_cy + 8, cx + 1, head_cy + 8, (42, 34, 38))
        c.put(cx, head_cy + 7, (42, 34, 38))
    elif hid == "hawkeye":
        c.shaded_ellipse(cx, head_cy - 2.6, head_rx + 0.8, head_ry - 1.6, (148, 102, 66), clip_fn=lambda x, y: y < head_cy - 2.2)
        # Spiky hair tufts
        hx, hy = int(round(cx)), int(round(head_cy))
        for dx in (-5, -2, 1, 4):
            c.put(hx + dx, hy - 11, (164, 116, 76))
            c.put(hx + dx, hy - 10, (148, 102, 66))
        # Sleek purple tactical goggles resting on forehead so expressive eyes shine below!
        c.shaded_rounded_rect(cx - 8.5, head_cy - 5.8, cx + 8.5, head_cy - 3.0, 1.0, (146, 68, 218))
        c.put(hx - 4, hy - 5, (232, 198, 255))
        c.put(hx + 3, hy - 5, (232, 198, 255))
    elif hid == "hulk":
        c.shaded_ellipse(cx, head_cy - 3.0, head_rx + 0.8, head_ry - 2.2, (34, 32, 40), clip_fn=lambda x, y: y < head_cy - 2.5)
        hx, hy = int(round(cx)), int(round(head_cy))
        # Messy jagged hair fringe + fierce cute brows
        for dx in (-6, -3, 0, 3, 6):
            c.put(hx + dx, hy - 3, (34, 32, 40))
        c.line(hx - 7, hy - 2, hx - 3, hy - 1, (32, 66, 28))
        c.line(hx + 7, hy - 2, hx + 3, hy - 1, (32, 66, 28))

    # 6. Expressive Glossy Chibi Eyes
    ey = head_cy + 1.5
    if eyes_happy:
        draw_happy_eye(c, cx - 4.5, ey, (28, 22, 36))
        draw_happy_eye(c, cx + 4.5, ey, (28, 22, 36))
    elif hid == "doom":
        # Glowing emerald arcane eye slits behind steel mask
        draw_cute_eye(c, cx - 3.6, ey, iris=(88, 242, 146), size="slit")
        draw_cute_eye(c, cx + 3.6, ey, iris=(88, 242, 146), size="slit")
    elif hid == "panther":
        # Crisp glowing silver-white almond mask eyes (exact symmetry)
        px_l = [(-6, -1), (-5, -1), (-4, 0), (-3, 0), (-2, 1), (-6, 0), (-5, 0), (-4, 1), (-3, 1)]
        for dx, dy in px_l:
            c.put(int(round(cx)) + dx, int(round(ey)) + dy, (242, 238, 255))
            c.put(int(round(cx)) - dx, int(round(ey)) + dy, (242, 238, 255))
    else:
        iris = {
            "cap": (62, 148, 248),
            "hulk": (92, 222, 92),
            "widow": (68, 208, 132),
            "hawkeye": (168, 92, 244),
            "scarlet": (242, 68, 98),
            "strange": (98, 168, 236),
        }.get(hid, (64, 178, 255))
        draw_cute_eye(c, cx - 4.5, ey, iris=iris, size="big")
        draw_cute_eye(c, cx + 4.5, ey, iris=iris, size="big")

    # Cute subtle cheek blush for human heroes
    if hid in ("cap", "widow", "hawkeye", "scarlet", "strange"):
        c.put(cx - 7.5, ey + 3, (250, 146, 150))
        c.put(cx + 7.5, ey + 3, (250, 146, 150))

    # Cute mouth
    if hid not in ("doom", "panther"):
        if hid == "hulk":
            # Cute fierce white-toothed Hulk grit grin!
            mx, my = int(round(cx)), int(round(ey)) + 5
            for dx in range(-3, 4):
                c.put(mx + dx, my, (242, 246, 240) if dx % 2 == 0 else (34, 68, 30))
        else:
            mx, my = int(round(cx)), int(round(ey)) + 5
            c.put(mx - 1, my, (132, 74, 66))
            c.put(mx, my, (132, 74, 66))
            c.put(mx + 1, my, (132, 74, 66))

    # 7. Signature Props & Magic FX
    if hid == "cap":
        # Iconic round shaded Vibranium Shield held at right side!
        sx, sy = 36, 33 + bob + (arm_y_r // 2)
        c.shaded_ellipse(sx, sy, 6.2, 6.2, (224, 38, 46))
        c.disc(sx, sy, 4.4, (246, 248, 252))
        c.disc(sx, sy, 3.0, (224, 38, 46))
        c.disc(sx, sy, 1.8, (32, 88, 182))
        c.put(sx, sy, (255, 255, 255))
    elif hid == "hawkeye":
        # Curved recurve bow
        bx, by = 37, 32 + bob
        c.line(bx - 2, by - 7, bx + 2, by - 2, (124, 72, 198))
        c.line(bx + 2, by - 2, bx + 2, by + 2, (62, 56, 76))
        c.line(bx + 2, by + 2, bx - 2, by + 7, (124, 72, 198))
        c.line(bx - 2, by - 6, bx - 2, by + 6, (230, 232, 240))
    elif hid == "scarlet":
        dy = -1 if frame % 2 == 0 else 1
        c.shaded_ellipse(9, 32 + bob + dy, 3.2, 3.2, (255, 58, 108))
        draw_sparkle(c, 9, 32 + bob + dy, (255, 168, 206))
        c.shaded_ellipse(38, 30 + bob - dy, 3.2, 3.2, (255, 58, 108))
        draw_sparkle(c, 38, 30 + bob - dy, (255, 168, 206))
    elif hid == "strange":
        # Glowing golden Sling Ring mandala
        mx, my = 38, 33 + bob
        for a in range(0, 360, 45):
            rad = math.radians(a)
            c.put(mx + math.cos(rad) * 4.2, my + math.sin(rad) * 4.2, (255, 188, 52))
        draw_sparkle(c, mx, my, (255, 232, 128))
    elif hid == "doom":
        # Emerald arcane-tech energy spark
        draw_sparkle(c, 38, 33 + bob, (92, 244, 152), (235, 255, 240))

    # Reminder Note Prop
    if hold_note:
        c.shaded_rounded_rect(31, 28 + bob, 42, 38 + bob, 1.0, (255, 248, 214), specular=False)
        c.line(33, 31 + bob, 39, 31 + bob, (78, 62, 86))
        c.line(33, 34 + bob, 38, 34 + bob, (78, 62, 86))

    # FX overlays for celebrate / pat_happy
    if pose == "celebrate":
        draw_sparkle(c, 9, 10, cfg["accent"])
        draw_sparkle(c, 38, 12, (255, 238, 118))
    elif pose == "pat_happy":
        draw_heart(c, 10 + (frame % 2), 9 - (frame % 2))
        draw_heart(c, 37 - (frame % 2), 10)

    return c.to_rgba()


def make_emblem_photo(cfg, out_path):
    W, H = 600, 600
    bg = cfg["card_bg"]
    accent = cfg["accent"]
    img = Image.new("RGB", (W, H), bg)
    d = ImageDraw.Draw(img)
    d.rectangle([14, 14, W - 15, H - 15], outline=accent, width=10)
    d.rectangle([34, 34, W - 35, H - 35], outline=(255, 255, 255), width=2)
    for r, alpha_mix in ((198, 0.14), (146, 0.24), (98, 0.34)):
        col = tuple(min(255, int(bg[i] * (1 - alpha_mix) + accent[i] * alpha_mix)) for i in range(3))
        d.ellipse([W // 2 - r, 256 - r, W // 2 + r, 256 + r], fill=col)
    hero_rgba = render_hero(cfg, pose="celebrate", frame=0)
    big = hero_rgba.resize((48 * 7, 48 * 7), Image.NEAREST)
    img.paste(big, (W // 2 - big.width // 2, 72), big)
    try:
        font_big = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Bold.ttf", 40)
        font_sub = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial.ttf", 22)
    except Exception:
        font_big = ImageFont.load_default()
        font_sub = ImageFont.load_default()
    name_txt = cfg["full_name"].upper()
    nb = d.textbbox((0, 0), name_txt, font=font_big)
    d.text((W // 2 - (nb[2] - nb[0]) // 2, 455), name_txt, fill=(255, 255, 255), font=font_big)
    sub_txt = cfg["subtitle"]
    sb = d.textbbox((0, 0), sub_txt, font=font_sub)
    d.text((W // 2 - (sb[2] - sb[0]) // 2, 512), sub_txt, fill=accent, font=font_sub)
    img.save(out_path, "JPEG", quality=92)


ROSTER = [
    {"id": "cap", "folder": "pixel_cap", "full_name": "Captain America", "subtitle": "Steve Rogers • Vibranium Shield",
     "skin": (246, 204, 172), "suit": (34, 88, 182), "accent": (235, 58, 64), "boots": (176, 42, 42), "gloves": (176, 42, 42), "belt": (124, 76, 46), "card_bg": (22, 42, 88)},
    {"id": "hulk", "folder": "pixel_hulk", "full_name": "The Hulk", "subtitle": "Bruce Banner • Gamma Smash",
     "bulk": 1, "skin": (82, 146, 68), "suit": (82, 146, 68), "accent": (162, 96, 218), "boots": (82, 146, 68), "gloves": (82, 146, 68), "belt": (124, 62, 164), "card_bg": (32, 60, 38)},
    {"id": "widow", "folder": "pixel_widow", "full_name": "Black Widow", "subtitle": "Natasha Romanoff • Widow's Bite",
     "skin": (248, 210, 186), "suit": (44, 46, 58), "accent": (76, 232, 255), "boots": (34, 34, 46), "gloves": (44, 46, 58), "belt": (62, 64, 78), "card_bg": (28, 28, 42)},
    {"id": "hawkeye", "folder": "pixel_hawkeye", "full_name": "Hawkeye", "subtitle": "Clint Barton • Trick Arrows",
     "skin": (244, 202, 172), "suit": (48, 40, 66), "accent": (168, 92, 236), "boots": (36, 30, 50), "gloves": (106, 56, 162), "belt": (132, 62, 196), "card_bg": (44, 26, 70)},
    {"id": "panther", "folder": "pixel_panther", "full_name": "Black Panther", "subtitle": "T'Challa • Wakanda Forever",
     "skin": (36, 36, 48), "mask_col": (34, 34, 46), "suit": (34, 34, 46), "accent": (196, 102, 255), "boots": (28, 26, 38), "gloves": (146, 76, 216), "belt": (92, 62, 134), "card_bg": (30, 20, 52)},
    {"id": "scarlet", "folder": "pixel_scarlet", "full_name": "Scarlet Witch", "subtitle": "Wanda Maximoff • Chaos Magic",
     "skin": (248, 212, 194), "suit": (172, 34, 52), "cape": (198, 28, 52), "accent": (255, 86, 138), "boots": (122, 22, 38), "gloves": (222, 58, 88), "belt": (218, 46, 68), "card_bg": (76, 18, 36)},
    {"id": "strange", "folder": "pixel_strange", "full_name": "Doctor Strange", "subtitle": "Stephen Strange • Sorcerer Supreme",
     "skin": (242, 200, 172), "suit": (34, 66, 136), "cape": (202, 36, 44), "accent": (255, 198, 62), "boots": (34, 48, 96), "gloves": (242, 198, 60), "belt": (124, 74, 42), "card_bg": (22, 32, 76)},
    {"id": "doom", "folder": "pixel_doom", "full_name": "Doctor Doom", "subtitle": "Victor von Doom • Ruler of Latveria",
     "skin": (166, 174, 188), "mask_col": (176, 184, 198), "suit": (132, 140, 154), "cape": (32, 98, 62), "accent": (92, 244, 152), "boots": (92, 100, 114), "gloves": (146, 154, 168), "belt": (124, 86, 46), "card_bg": (18, 50, 34)},
]


def build_pack(cfg):
    out_dir = os.path.join(ROOT, cfg["folder"])
    os.makedirs(out_dir, exist_ok=True)
    idle = render_hero(cfg, "idle", 0)
    hold = render_hero(cfg, "hold", 0)
    celebrate = render_hero(cfg, "celebrate", 0)
    composite_on_chroma(idle).save(os.path.join(out_dir, "idle.png"))
    composite_on_chroma(hold).save(os.path.join(out_dir, "hold.png"))
    composite_on_chroma(celebrate).save(os.path.join(out_dir, "celebrate.png"))
    make_strip([render_hero(cfg, "walk", i) for i in range(4)]).save(os.path.join(out_dir, "walk.png"))
    make_strip([render_hero(cfg, "pat_wag", i) for i in range(3)]).save(os.path.join(out_dir, "pat_wag.png"))
    make_strip([render_hero(cfg, "pat_happy", i) for i in range(4)]).save(os.path.join(out_dir, "pat_happy.png"))
    make_strip([idle.rotate(-10, Image.NEAREST), idle.rotate(10, Image.NEAREST)]).save(os.path.join(out_dir, "pat_tilt.png"))
    make_strip([render_hero(cfg, "pat_paw", i) for i in range(4)]).save(os.path.join(out_dir, "pat_paw.png"))
    make_strip([render_hero(cfg, "pat_belly", i) for i in range(4)]).save(os.path.join(out_dir, "pat_belly.png"))
    make_emblem_photo(cfg, os.path.join(out_dir, "photo.jpg"))
    print(f"✅ Upgraded {cfg['folder']} ({cfg['full_name']})")


def main():
    for cfg in ROSTER:
        build_pack(cfg)
    print(f"🎨 Rendered {len(ROSTER)} shaded 16-bit chibi packs!")


if __name__ == "__main__":
    main()
