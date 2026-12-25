#!/usr/bin/env python3
"""
HCMUE Tales — Hand-Crafted Sea of Stars-Style Pixel Art & 4-Channel Material Pack Builder (Milestone 1).
Authors strict 1:1 pixel-grid Albedo + Sculpted Normal Map + ORM + Emissive PNGs with:
  - ZERO mixels (strict 1px integer coordinates, binary alpha 0 or 255)
  - Warm hue-shifted Sea of Stars palette with colored outlines
  - Physically consistent tangent-space 2D Normal Maps derived from sculpted pixel heightfields
  - Emissive masks for glowing campus landmarks (Pepsi machine, Kebab lamp, LED/heart, Save Star)
"""
from __future__ import annotations
import math
from pathlib import Path
import numpy as np
from PIL import Image

OUT = Path("/home/kimhoanglong/agent-collab/hcmue-tale/game/assets/sprites")
for sub in ("tiles", "buildings", "props", "characters", "portraits"):
    (OUT / sub).mkdir(parents=True, exist_ok=True)


def hex_rgba(h: str, a: int = 255) -> tuple[int, int, int, int]:
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


# ======================== SEA OF STARS WARM MASTER PALETTE ========================
PAL = {
    # Limestone / Neoclassical White (Nhà A & B)
    "w0": hex_rgba("#FFF9EC"), "w1": hex_rgba("#F2E5CF"), "w2": hex_rgba("#D6C2A5"),
    "w3": hex_rgba("#A8927B"), "w4": hex_rgba("#6E5C54"), "w5": hex_rgba("#3E3235"),
    # Terracotta / Salmon Colonnade (Trệt Nhà A & C)
    "t0": hex_rgba("#F4A47E"), "t1": hex_rgba("#DB7B56"), "t2": hex_rgba("#B5553C"),
    "t3": hex_rgba("#82362C"), "t4": hex_rgba("#4E2022"),
    # Mansard Slate Roof & Dark Iron
    "s0": hex_rgba("#7686A0"), "s1": hex_rgba("#526078"), "s2": hex_rgba("#364056"),
    "s3": hex_rgba("#222838"), "s4": hex_rgba("#141724"),
    # Warm Interlocking Pavers & Sidewalk
    "p0": hex_rgba("#CED3DC"), "p1": hex_rgba("#AEB5C2"), "p2": hex_rgba("#8C94A5"),
    "p3": hex_rgba("#6A7285"), "p4": hex_rgba("#4C5366"),
    # Lush Foliage (Hue-shifted yellow-green -> emerald -> deep teal shadow)
    "g0": hex_rgba("#C9EC63"), "g1": hex_rgba("#84CF4C"), "g2": hex_rgba("#48A344"),
    "g3": hex_rgba("#277543"), "g4": hex_rgba("#184E3E"), "g5": hex_rgba("#0F2E2F"),
    # Wood & Bark (Palms, Canteen tables, Trees)
    "b0": hex_rgba("#D4A16A"), "b1": hex_rgba("#AD7747"), "b2": hex_rgba("#825233"),
    "b3": hex_rgba("#5A3625"), "b4": hex_rgba("#38201B"),
    # Sky Glass (Nhà C Rotunda & Windows)
    "c0": hex_rgba("#D8F7FF"), "c1": hex_rgba("#8ADAF8"), "c2": hex_rgba("#4AA9DE"),
    "c3": hex_rgba("#2772AF"), "c4": hex_rgba("#1A4573"),
    # Crimson / Maroon / Red (Sảnh B tables, Kebab, Umbrellas, Heart, Stairs)
    "r0": hex_rgba("#FF8B7A"), "r1": hex_rgba("#E64848"), "r2": hex_rgba("#B8293D"),
    "r3": hex_rgba("#7D1A32"), "r4": hex_rgba("#4A1023"),
    # Gold / Yellow (Save Star, Kebab Cart, Lettering, Hazard Stripes)
    "y0": hex_rgba("#FFF5B8"), "y1": hex_rgba("#FFD659"), "y2": hex_rgba("#EAA128"),
    "y3": hex_rgba("#B36B19"), "y4": hex_rgba("#6B3B12"),
    # Skin & Hair
    "sk0": hex_rgba("#FFE4CA"), "sk1": hex_rgba("#F3C29B"), "sk2": hex_rgba("#D49572"), "sk3": hex_rgba("#995F4B"),
    "hr0": hex_rgba("#4A4458"), "hr1": hex_rgba("#2E293D"), "hr2": hex_rgba("#1B1726"),
    # Teal / Jade IT Jacket & Uniforms
    "tl0": hex_rgba("#7EE8D5"), "tl1": hex_rgba("#38BCA8"), "tl2": hex_rgba("#1F877E"), "tl3": hex_rgba("#145459"),
    # Navy Backpack / Guard / Pants
    "nv0": hex_rgba("#5878A8"), "nv1": hex_rgba("#38517D"), "nv2": hex_rgba("#233354"), "nv3": hex_rgba("#151E36"),
    # Ginger Cat
    "ct0": hex_rgba("#FFCF87"), "ct1": hex_rgba("#E89B48"), "ct2": hex_rgba("#B8672B"),
}


class PixelCanvas:
    """Strict 1:1 pixel canvas with synchronized Albedo, Heightfield (for Normal), ORM, and Emissive layers."""

    def __init__(self, w: int, h: int, default_rough: float = 0.82):
        self.w = w
        self.h = h
        self.albedo = np.zeros((h, w, 4), dtype=np.uint8)
        self.height = np.zeros((h, w), dtype=np.float32)
        self.normal_override = np.zeros((h, w, 3), dtype=np.float32)
        self.has_normal_override = np.zeros((h, w), dtype=bool)
        self.orm = np.zeros((h, w, 4), dtype=np.uint8)
        self.orm[:, :, 0] = 255
        self.orm[:, :, 1] = int(default_rough * 255)
        self.orm[:, :, 2] = 40
        self.orm[:, :, 3] = 255
        self.emissive = np.zeros((h, w, 4), dtype=np.uint8)
        self.has_emissive = False

    def px(self, x: int, y: int, col: tuple[int, int, int, int], h: float | None = None,
           rough: float | None = None, wet: float | None = None, ao: float | None = None,
           emissive: tuple[int, int, int] | None = None):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.albedo[y, x] = col
            if h is not None:
                self.height[y, x] = h
            if ao is not None:
                self.orm[y, x, 0] = int(np.clip(ao, 0.0, 1.0) * 255)
            if rough is not None:
                self.orm[y, x, 1] = int(np.clip(rough, 0.0, 1.0) * 255)
            if wet is not None:
                self.orm[y, x, 2] = int(np.clip(wet, 0.0, 1.0) * 255)
            if emissive is not None:
                self.emissive[y, x] = (emissive[0], emissive[1], emissive[2], 255)
                self.has_emissive = True

    def rect(self, x: int, y: int, rw: int, rh: int, col: tuple[int, int, int, int], h: float | None = None,
             rough: float | None = None, wet: float | None = None, ao: float | None = None,
             emissive: tuple[int, int, int] | None = None):
        for yy in range(y, y + rh):
            for xx in range(x, x + rw):
                self.px(xx, yy, col, h=h, rough=rough, wet=wet, ao=ao, emissive=emissive)

    def ellipse(self, cx: float, cy: float, rx: float, ry: float, col: tuple[int, int, int, int],
                h_base: float = 1.0, dome_h: float = 0.0, spherical_normal: bool = False):
        x0, x1 = int(math.floor(cx - rx - 1)), int(math.ceil(cx + rx + 1))
        y0, y1 = int(math.floor(cy - ry - 1)), int(math.ceil(cy + ry + 1))
        for y in range(max(0, y0), min(self.h, y1 + 1)):
            for x in range(max(0, x0), min(self.w, x1 + 1)):
                nx = (x + 0.5 - cx) / max(0.5, rx)
                ny = (y + 0.5 - cy) / max(0.5, ry)
                d2 = nx * nx + ny * ny
                if d2 <= 1.0:
                    nz = math.sqrt(max(0.05, 1.0 - d2))
                    self.px(x, y, col, h=h_base + dome_h * nz)
                    if spherical_normal:
                        # Sea of Stars lush canopy normal: tilt slightly upward (+Y in tangent space = -ny)
                        vx, vy, vz = nx * 0.72, -ny * 0.72, max(0.35, nz)
                        ln = math.sqrt(vx * vx + vy * vy + vz * vz)
                        self.normal_override[y, x] = (vx / ln, vy / ln, vz / ln)
                        self.has_normal_override[y, x] = True

    def add_outline(self, outline_col: tuple[int, int, int, int]):
        alpha = self.albedo[:, :, 3] > 0
        out = np.zeros_like(alpha)
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            shifted = np.zeros_like(alpha)
            ys = slice(max(0, dy), self.h + min(0, dy))
            xs = slice(max(0, dx), self.w + min(0, dx))
            yd = slice(max(0, -dy), self.h + min(0, -dy))
            xd = slice(max(0, -dx), self.w + min(0, -dx))
            shifted[yd, xd] = alpha[ys, xs]
            out |= shifted & (~alpha)
        ys_i, xs_i = np.where(out)
        for y, x in zip(ys_i, xs_i):
            self.albedo[y, x] = outline_col
            self.height[y, x] = max(0.0, self.height[y, x] - 0.15)

    def bake_normal(self, strength: float = 1.8, seamless: bool = False) -> np.ndarray:
        """Compute clean unit-length tangent-space normal map from sculpted heightfield + overrides."""
        h = self.height
        if seamless:
            dx = (np.roll(h, -1, axis=1) - np.roll(h, 1, axis=1)) * 0.5 * strength
            dy = (np.roll(h, -1, axis=0) - np.roll(h, 1, axis=0)) * 0.5 * strength
        else:
            pad = np.pad(h, 1, mode="edge")
            dx = (pad[1:-1, 2:] - pad[1:-1, :-2]) * 0.5 * strength
            dy = (pad[2:, 1:-1] - pad[:-2, 1:-1]) * 0.5 * strength
        nx = -dx
        ny = dy # +Y up in Godot tangent space
        nz = np.ones_like(h)
        ln = np.sqrt(nx * nx + ny * ny + nz * nz) + 1e-6
        nx, ny, nz = nx / ln, ny / ln, nz / ln

        # Apply sculpted overrides (spheres, cylinders, tree canopies)
        ov = self.has_normal_override
        nx = np.where(ov, self.normal_override[:, :, 0], nx)
        ny = np.where(ov, self.normal_override[:, :, 1], ny)
        nz = np.where(ov, self.normal_override[:, :, 2], nz)

        # Normalize strictly and encode to RGBA8
        ln2 = np.sqrt(nx * nx + ny * ny + nz * nz) + 1e-6
        nx, ny, nz = nx / ln2, ny / ln2, nz / ln2
        out = np.zeros((self.h, self.w, 4), dtype=np.uint8)
        out[:, :, 0] = np.clip((nx * 0.5 + 0.5) * 255.0, 0, 255).astype(np.uint8)
        out[:, :, 1] = np.clip((ny * 0.5 + 0.5) * 255.0, 0, 255).astype(np.uint8)
        out[:, :, 2] = np.clip((nz * 0.5 + 0.5) * 255.0, 128, 255).astype(np.uint8)
        out[:, :, 3] = np.where(self.albedo[:, :, 3] > 0, 255, 0).astype(np.uint8)
        return out

    def save_pack(self, rel_path: str, normal_strength: float = 1.8, seamless: bool = False, save_orm: bool = True):
        base = OUT / rel_path
        Image.fromarray(self.albedo, "RGBA").save(f"{base}_albedo.png")
        Image.fromarray(self.bake_normal(normal_strength, seamless), "RGBA").save(f"{base}_normal.png")
        if save_orm:
            self.orm[:, :, 3] = np.where(self.albedo[:, :, 3] > 0, 255, 0).astype(np.uint8)
            Image.fromarray(self.orm, "RGBA").save(f"{base}_orm.png")
        if self.has_emissive:
            Image.fromarray(self.emissive, "RGBA").save(f"{base}_emissive.png")


# ======================== 1. GROUND TILES (32x32 SEAMLESS) ========================
def build_tiles():
    # A. Interlocking concrete parking pavers (gạch con sâu — HCMUE central parking)
    c = PixelCanvas(32, 32, default_rough=0.88)
    for y in range(32):
        for x in range(32):
            row = y // 8
            sx = (x + (row % 2) * 8) % 16
            sy = y % 8
            is_seam = (sy == 0) or (sx == 0) or (sx == 8 and (sy in (2, 3, 4, 5)))
            if is_seam:
                c.px(x, y, PAL["p4"], h=0.2, ao=0.55)
            else:
                # Warm stone hue variation per paver brick
                hsh = ((x // 8) * 31 + row * 17) % 5
                col = PAL["p1"] if hsh in (0, 2) else (PAL["p2"] if hsh in (1, 3) else PAL["p0"])
                if sy == 1 or sx == 1:
                    col = PAL["p0"] # sunlit top-left bevel
                elif sy == 7:
                    col = PAL["p3"]
                c.px(x, y, col, h=0.9 if sy > 1 else 0.75)
    c.save_pack("tiles/tile_parking_paver", normal_strength=2.2, seamless=True)

    # B. Patterned red-and-grey HCMUE central courtyard pavers (from 360 Photo Sphere!)
    c = PixelCanvas(32, 32, default_rough=0.80)
    for y in range(32):
        for x in range(32):
            bx, by = x % 16, y % 16
            is_red = ((x // 16 + y // 16) % 2 == 0)
            if bx == 0 or by == 0:
                c.px(x, y, PAL["t4"] if is_red else PAL["p4"], h=0.2, ao=0.6)
            elif bx == 1 or by == 1:
                c.px(x, y, PAL["t0"] if is_red else PAL["p0"], h=0.95)
            elif bx == 15 or by == 15:
                c.px(x, y, PAL["t3"] if is_red else PAL["p3"], h=0.65)
            else:
                speck = ((x * 13 + y * 29) % 11 == 0)
                if is_red:
                    c.px(x, y, PAL["t2"] if speck else PAL["t1"], h=0.85)
                else:
                    c.px(x, y, PAL["p2"] if speck else PAL["p1"], h=0.85)
    c.save_pack("tiles/tile_courtyard_redgrey", normal_strength=2.0, seamless=True)

    # C. Glossy cream Sảnh B / Sảnh A 60x60 marble tiles with dark-gray accent diamond
    c = PixelCanvas(32, 32, default_rough=0.28)
    for y in range(32):
        for x in range(32):
            bx, by = x % 16, y % 16
            if bx == 0 or by == 0:
                c.px(x, y, PAL["w3"], h=0.4, rough=0.65, wet=0.2, ao=0.75)
            elif (x - 16) ** 2 + (y - 16) ** 2 <= 9:
                c.px(x, y, PAL["s2"], h=0.88, rough=0.22, wet=0.75)
            else:
                vein = ((x + y * 2) % 19 == 0)
                c.px(x, y, PAL["w1"] if vein else PAL["w0"], h=0.92, rough=0.25, wet=0.65)
    c.save_pack("tiles/tile_sanhb_marble", normal_strength=1.2, seamless=True)

    # D. An Dương Vương Asphalt road + crisp white lane dashes
    c = PixelCanvas(32, 32, default_rough=0.92)
    for y in range(32):
        for x in range(32):
            n = (x * 37 + y * 53) % 17
            col = PAL["s3"] if n < 11 else (PAL["s2"] if n < 15 else PAL["s4"])
            if 14 <= y <= 16 and 4 <= x <= 20:
                col = PAL["w1"]
            c.px(x, y, col, h=0.5 + (0.06 if n > 12 else 0.0))
    c.save_pack("tiles/tile_asphalt_adv", normal_strength=0.9, seamless=True)

    # E. District 5 Sidewalk Pavers
    c = PixelCanvas(32, 32, default_rough=0.84)
    for y in range(32):
        for x in range(32):
            bx, by = x % 8, y % 8
            if bx == 0 or by == 0:
                c.px(x, y, PAL["w4"], h=0.25, ao=0.65)
            elif bx == 1 or by == 1:
                c.px(x, y, PAL["w1"], h=0.9)
            else:
                c.px(x, y, PAL["w2"] if ((x // 8 + y // 8) % 2 == 0) else PAL["p1"], h=0.82)
    c.save_pack("tiles/tile_sidewalk", normal_strength=1.8, seamless=True)

    # F. Lush Sea of Stars Campus Grass / Planter Lawn
    c = PixelCanvas(32, 32, default_rough=0.90)
    for y in range(32):
        for x in range(32):
            v = (x * 19 + y * 41 + (x ^ y) * 7) % 13
            col = PAL["g2"] if v < 7 else (PAL["g3"] if v < 11 else PAL["g1"])
            c.px(x, y, col, h=0.45 + (0.15 if v >= 11 else 0.0))
    # Hand-placed sunlit grass blade clusters & tiny white campus flowers
    for gx, gy in ((4, 5), (14, 12), (25, 7), (9, 24), (22, 26), (28, 18)):
        c.px(gx, gy, PAL["g0"], h=0.85)
        c.px(gx, gy + 1, PAL["g1"], h=0.7)
        c.px(gx + 1, gy + 1, PAL["g3"], h=0.5)
    for fx, fy in ((11, 6), (26, 22)):
        c.px(fx, fy, PAL["y0"], h=0.95)
        c.px(fx + 1, fy, PAL["y1"], h=0.9)
    c.save_pack("tiles/tile_grass_planter", normal_strength=1.5, seamless=True)


# ======================== 2. ARCHITECTURAL MODULAR FACADES ========================
def build_buildings():
    # A. Nhà A Ground Floor — Terracotta/Salmon Neoclassical Colonnade (64x48)
    c = PixelCanvas(64, 48, default_rough=0.78)
    # Base terracotta plaster + recessed arched arcade openings
    c.rect(0, 0, 64, 48, PAL["t1"], h=0.7)
    c.rect(0, 0, 64, 5, PAL["w0"], h=1.0) # cornice molding
    c.rect(0, 5, 64, 2, PAL["w3"], h=0.5, ao=0.6)
    c.rect(0, 42, 64, 6, PAL["w3"], h=0.95) # stone plinth base
    c.rect(0, 42, 64, 1, PAL["w0"], h=1.0)
    # 2 arched colonnade bays
    for ax in (10, 40):
        c.rect(ax, 14, 16, 28, PAL["s3"], h=0.1, ao=0.35)
        for dy in range(6):
            span = int(round(8 * math.sqrt(max(0.0, 1.0 - ((6 - dy) / 6.0) ** 2))))
            c.rect(ax + 8 - span, 8 + dy, span * 2, 1, PAL["s3"], h=0.1, ao=0.35)
            # Warm sunlit interior window glow peeking inside
            if dy >= 2:
                c.rect(ax + 8 - max(0, span - 2), 10 + dy, max(0, (span - 2) * 2), 1, PAL["y2"], h=0.2,
                       emissive=(210, 145, 70))
        # Warm glowing doorway glass
        c.rect(ax + 3, 18, 10, 20, PAL["y3"], h=0.2, rough=0.2, emissive=(165, 110, 55))
        c.rect(ax + 4, 19, 3, 18, PAL["y1"], h=0.22, rough=0.15, emissive=(230, 175, 95))
        # White keystone arch trim
        c.rect(ax - 1, 14, 1, 28, PAL["t0"], h=0.85)
        c.rect(ax + 16, 14, 1, 28, PAL["t3"], h=0.65)
    # 3 Cylindrical pilasters with sculpted X-normals!
    for px0 in (0, 28, 58):
        pw = 6
        for yy in range(6, 42):
            for xx in range(pw):
                u = (xx + 0.5) / pw * 2.0 - 1.0
                col = PAL["t0"] if xx <= 1 else (PAL["t1"] if xx <= 3 else PAL["t2"])
                c.px(px0 + xx, yy, col, h=1.1)
                nx, nz = u * 0.78, math.sqrt(max(0.2, 1.0 - (u * 0.78) ** 2))
                c.normal_override[yy, px0 + xx] = (nx, 0.0, nz)
                c.has_normal_override[yy, px0 + xx] = True
    c.save_pack("buildings/wall_nha_a_ground", normal_strength=2.2)

    # B. Nhà A Upper Neoclassical White Facade (64x64)
    c = PixelCanvas(64, 64, default_rough=0.72)
    c.rect(0, 0, 64, 64, PAL["w1"], h=0.7)
    # Cornices between floors (y=0..4, y=30..33)
    for cy in (0, 30):
        c.rect(0, cy, 64, 3, PAL["w0"], h=1.05)
        c.rect(0, cy + 3, 64, 2, PAL["w3"], h=0.5, ao=0.65)
    # 2x2 arched neoclassical windows
    for fy in (7, 37):
        for wx in (9, 39):
            c.rect(wx - 1, fy - 1, 18, 20, PAL["w0"], h=0.95)
            c.rect(wx, fy, 16, 18, PAL["c4"], h=0.25, rough=0.15, wet=0.8)
            c.rect(wx + 1, fy + 1, 6, 7, PAL["c2"], h=0.28, rough=0.1, wet=0.9, emissive=(115, 165, 200))
            c.rect(wx + 9, fy + 1, 6, 7, PAL["c3"], h=0.28, rough=0.1, wet=0.9, emissive=(95, 130, 170))
            c.rect(wx + 1, fy + 10, 6, 7, PAL["y2"], h=0.28, rough=0.15, emissive=(195, 150, 80))
            c.rect(wx + 9, fy + 10, 6, 7, PAL["y3"], h=0.28, rough=0.15, emissive=(155, 110, 55))
            # White window mullions
            c.rect(wx + 7, fy, 2, 18, PAL["w1"], h=0.8)
            c.rect(wx, fy + 8, 16, 2, PAL["w1"], h=0.8)
            # Bottom sill
            c.rect(wx - 2, fy + 18, 20, 2, PAL["w0"], h=1.15)
            c.rect(wx - 2, fy + 20, 20, 1, PAL["w3"], h=0.5, ao=0.55)
    # White neoclassical pilasters
    for px0 in (1, 29, 57):
        for yy in range(4, 64):
            for xx in range(5):
                u = (xx + 0.5) / 5.0 * 2.0 - 1.0
                c.px(px0 + xx, yy, PAL["w0"] if xx <= 1 else (PAL["w1"] if xx <= 3 else PAL["w2"]), h=1.05)
                c.normal_override[yy, px0 + xx] = (u * 0.65, 0.0, math.sqrt(max(0.25, 1.0 - (u * 0.65) ** 2)))
                c.has_normal_override[yy, px0 + xx] = True
    c.save_pack("buildings/wall_nha_a_upper", normal_strength=2.0)

    # C. Dark Mansard Slate Roof (32x32 seamless)
    c = PixelCanvas(32, 32, default_rough=0.68)
    for y in range(32):
        for x in range(32):
            row = y // 8
            sx = (x + (row % 2) * 4) % 8
            sy = y % 8
            if sy == 7:
                c.px(x, y, PAL["s4"], h=0.2, ao=0.55)
            elif sy == 0:
                c.px(x, y, PAL["s0"], h=0.95)
            elif sx == 0:
                c.px(x, y, PAL["s3"], h=0.45)
            else:
                c.px(x, y, PAL["s1"] if sy < 4 else PAL["s2"], h=0.85 - sy * 0.05)
    c.save_pack("buildings/roof_mansard_slate", normal_strength=2.2, seamless=True)

    # D. Nhà B Modern Open-Corridor White Facade with Silver Louvers (64x64)
    c = PixelCanvas(64, 64, default_rough=0.74)
    c.rect(0, 0, 64, 64, PAL["w0"], h=0.8)
    for fy in (0, 32):
        # Slab overhang + shadow under balcony
        c.rect(0, fy, 64, 4, PAL["w0"], h=1.15)
        c.rect(0, fy + 4, 64, 3, PAL["p3"], h=0.35, ao=0.5)
        # Silver horizontal sun louvers upper half
        for ly in range(fy + 7, fy + 17, 2):
            c.rect(4, ly, 56, 1, PAL["p0"], h=0.95)
            c.rect(4, ly + 1, 56, 1, PAL["s2"], h=0.35, emissive=(55, 70, 95))
        # Recessed shaded corridor interior
        c.rect(4, fy + 17, 56, 7, PAL["s2"], h=0.2, ao=0.45)
        # Classroom glowing windows inside corridor
        c.rect(10, fy + 17, 16, 6, PAL["y1"], h=0.25, emissive=(210, 175, 110))
        c.rect(38, fy + 17, 16, 6, PAL["c1"], h=0.25, emissive=(120, 185, 220))
        # White vertical baluster parapet
        c.rect(0, fy + 23, 64, 2, PAL["w0"], h=1.1)
        for bx in range(2, 62, 4):
            c.rect(bx, fy + 25, 2, 6, PAL["w1"], h=1.0)
            c.rect(bx + 2, fy + 25, 2, 6, PAL["p3"], h=0.3, ao=0.55)
        c.rect(0, fy + 30, 64, 2, PAL["w2"], h=1.05)
    # Structural columns left/right
    c.rect(0, 0, 4, 64, PAL["w0"], h=1.2)
    c.rect(60, 0, 4, 64, PAL["w2"], h=1.1)
    c.save_pack("buildings/wall_nha_b_facade", normal_strength=2.2)

    # E. Nhà C Curved Blue-Green Glass Curtain Wall (64x64)
    c = PixelCanvas(64, 64, default_rough=0.14)
    for y in range(64):
        for x in range(64):
            u = (x + 0.5) / 64.0 * 2.0 - 1.0 # cylindrical rotunda curvature!
            is_frame = (x % 16 == 0) or (y % 16 == 0) or (y % 16 == 15)
            if is_frame:
                c.px(x, y, PAL["s1"], h=1.0, rough=0.55, wet=0.3)
            else:
                # Diagonal sky glint across curved blue glass
                diag = (x + y) % 32
                if 6 <= diag <= 9:
                    col, em = PAL["c0"], (130, 195, 225)
                elif diag in (5, 10, 11):
                    col, em = PAL["c1"], (90, 160, 200)
                elif ((x // 16 + y // 16) % 3 == 0):
                    col, em = PAL["c2"], (140, 130, 90) # warm classroom light behind glass
                else:
                    col, em = PAL["c3"], (40, 85, 130)
                c.px(x, y, col, h=0.65, rough=0.10, wet=0.95, emissive=em)
            # Cylindrical normal curve so sun sweeps across the glass rotunda!
            nx = u * 0.72
            nz = math.sqrt(max(0.25, 1.0 - nx * nx))
            c.normal_override[y, x] = (nx, 0.0, nz)
            c.has_normal_override[y, x] = True
    c.save_pack("buildings/wall_nha_c_glass", normal_strength=1.5)

    # F. Grand Front Stairs of Nhà A (4 Terracotta-Red Runner Bands! 64x48)
    c = PixelCanvas(64, 48, default_rough=0.78)
    for step in range(8):
        sy = step * 6
        for dy in range(6):
            y = sy + dy
            for x in range(64):
                in_red = (6 <= x <= 14) or (20 <= x <= 28) or (35 <= x <= 43) or (49 <= x <= 57)
                if dy == 0:
                    col = PAL["r0"] if in_red else PAL["w0"]
                    h = 1.0 - step * 0.1
                elif dy <= 3:
                    col = PAL["r2"] if in_red else PAL["w1"]
                    h = 0.95 - step * 0.1
                else:
                    col = PAL["r3"] if in_red else PAL["w3"]
                    h = 0.65 - step * 0.1
                c.px(x, y, col, h=h, ao=0.7 if dy >= 4 else 1.0)
    # Flanking low terracotta-capped balustrades
    for bx in (0, 60):
        c.rect(bx, 0, 4, 48, PAL["w1"], h=1.3)
        c.rect(bx + 1, 0, 2, 48, PAL["t1"], h=1.45)
    c.save_pack("buildings/stairs_a_grand", normal_strength=2.4)


# ======================== 3. SIGNATURE HCMUE PROPS & TREES ========================
def build_props():
    # A. Lush Saigon Courtyard Shade Tree (48x64 — Sea of Stars painterly clusters + spherical normals!)
    c = PixelCanvas(48, 64, default_rough=0.86)
    # Gnarled trunk with roots
    for y in range(36, 61):
        tw = 6 if y < 54 else (6 + (y - 54) * 2)
        x0 = 24 - tw // 2
        for dx in range(tw):
            u = (dx + 0.5) / tw * 2.0 - 1.0
            col = PAL["b1"] if u < -0.2 else (PAL["b2"] if u < 0.35 else PAL["b3"])
            if (y + dx) % 5 == 0 and u > -0.3:
                col = PAL["b3"]
            c.px(x0 + dx, y, col, h=0.8)
            c.normal_override[y, x0 + dx] = (u * 0.7, 0.0, math.sqrt(max(0.25, 1.0 - (u * 0.7) ** 2)))
            c.has_normal_override[y, x0 + dx] = True
    # Painterly layered leaf clusters (bottom shadow -> mid -> sunlit crown!)
    clusters = [
        (24, 34, 18, 12, PAL["g4"], 1.0),
        (14, 30, 12, 10, PAL["g3"], 1.3),
        (34, 30, 12, 10, PAL["g3"], 1.3),
        (24, 24, 17, 13, PAL["g2"], 1.7),
        (16, 19, 11, 9,  PAL["g1"], 2.1),
        (31, 20, 11, 9,  PAL["g2"], 1.9),
        (22, 13, 12, 8,  PAL["g1"], 2.4),
        (20, 10, 7,  5,  PAL["g0"], 2.8),
        (30, 14, 6,  4,  PAL["g0"], 2.6),
    ]
    for cx, cy, rx, ry, col, hb in clusters:
        c.ellipse(cx, cy, rx, ry, col, h_base=hb, dome_h=0.9, spherical_normal=True)
    # Leaf texture dither pixels on sunlit upper edges
    for lx, ly in ((12, 15), (17, 9), (24, 8), (28, 12), (34, 17), (15, 22), (25, 18), (31, 24)):
        c.px(lx, ly, PAL["g0"], h=3.0)
    c.add_outline(PAL["g5"])
    c.save_pack("props/prop_tree_shade", normal_strength=2.0)

    # B. Iconic HCMUE Royal Palm (Cây cau vua — 32x64)
    c = PixelCanvas(32, 64, default_rough=0.82)
    # Tall ringed creamy-grey palm trunk + green crownshaft
    for y in range(22, 62):
        tw = 4 if y < 56 else 6
        x0 = 16 - tw // 2
        is_shaft = y < 30
        for dx in range(tw):
            u = (dx + 0.5) / tw * 2.0 - 1.0
            if is_shaft:
                col = PAL["g1"] if dx == 0 else (PAL["g2"] if dx < tw - 1 else PAL["g3"])
            else:
                ring = (y % 4 == 0)
                col = PAL["w3"] if ring else (PAL["w0"] if dx == 0 else (PAL["w1"] if dx < tw - 1 else PAL["w2"]))
            c.px(x0 + dx, y, col, h=1.0)
            c.normal_override[y, x0 + dx] = (u * 0.75, 0.0, math.sqrt(max(0.2, 1.0 - (u * 0.75) ** 2)))
            c.has_normal_override[y, x0 + dx] = True
    # Arching palm fronds radiating from (16, 20)
    fronds = [(-13, 6, -4), (-14, -4, -5), (-9, -14, -3), (0, -16, 0), (9, -14, -3), (14, -4, -5), (13, 6, -4)]
    for fx, fy, arch in fronds:
        steps = 16
        for i in range(steps + 1):
            t = i / steps
            px = int(round(16 + fx * t))
            py = int(round(21 + fy * t + arch * 4 * t * (1 - t)))
            col = PAL["g0"] if t < 0.45 else (PAL["g1"] if t < 0.75 else PAL["g2"])
            c.px(px, py, col, h=2.0 - t * 0.5)
            c.px(px, py + 1, PAL["g3"], h=1.7 - t * 0.5)
            if i % 2 == 0 and t > 0.2:
                c.px(px, py + 2, PAL["g4"], h=1.4)
    c.add_outline(PAL["g5"])
    c.save_pack("props/prop_palm_royal", normal_strength=1.8)

    # C. "I ♥ HCMUE" Front Photo-Spot Sign (48x24)
    c = PixelCanvas(48, 24, default_rough=0.45)
    c.rect(2, 18, 44, 5, PAL["w2"], h=0.8) # stone plinth
    c.rect(2, 17, 44, 1, PAL["w0"], h=1.0)
    # "I"
    c.rect(6, 6, 3, 11, PAL["w0"], h=1.3)
    # Glowing 3D Red Heart!
    heart = [
        ".##.##.",
        "#######",
        "#######",
        ".#####.",
        "..###..",
        "...#...",
    ]
    for dy, row in enumerate(heart):
        for dx, ch in enumerate(row):
            if ch == "#":
                col = PAL["r0"] if dy <= 1 and dx <= 2 else (PAL["r1"] if dy <= 3 else PAL["r2"])
                c.px(12 + dx, 8 + dy, col, h=1.5, rough=0.2, emissive=(255, 70, 80))
    # Tiny crisp "HCMUE" sculptural blocks
    for lx in (22, 27, 32, 37, 42):
        c.rect(lx, 8, 3, 9, PAL["w0"], h=1.35)
        c.rect(lx + 1, 9, 1, 7, PAL["c2"], h=1.25)
    c.add_outline(PAL["w5"])
    c.save_pack("props/prop_love_hcmue", normal_strength=2.2)

    # D. Sảnh B Glowing Pepsi Vending Machine (24x36)
    c = PixelCanvas(24, 36, default_rough=0.32)
    c.rect(2, 2, 20, 32, PAL["c3"], h=1.0)
    c.rect(3, 3, 18, 30, PAL["c2"], h=1.1)
    # Glowing display glass window with colorful drink rows!
    c.rect(4, 5, 12, 18, PAL["c0"], h=0.9, rough=0.1, emissive=(160, 225, 255))
    for ry, dcol in ((7, PAL["r1"]), (11, PAL["g1"]), (15, PAL["y1"]), (19, PAL["c3"])):
        for dx in (5, 8, 11, 13):
            c.rect(dx, ry, 2, 3, dcol, h=0.95, emissive=(dcol[0], dcol[1], dcol[2]))
    # Selection keypad & coin slot
    c.rect(17, 8, 3, 9, PAL["s3"], h=1.15)
    c.px(18, 9, PAL["r1"], h=1.2, emissive=(255, 60, 60))
    c.px(18, 11, PAL["g0"], h=1.2, emissive=(120, 255, 120))
    # Pickup flap
    c.rect(4, 26, 15, 5, PAL["s3"], h=0.45, ao=0.4)
    c.add_outline(PAL["s4"])
    c.save_pack("props/prop_pepsi_vending", normal_strength=2.0)

    # E. Maroon Sảnh B Self-Study Table with Benches (32x24)
    c = PixelCanvas(32, 24, default_rough=0.55)
    # Top & bottom attached benches
    c.rect(4, 2, 24, 3, PAL["r2"], h=0.7)
    c.rect(4, 2, 24, 1, PAL["r0"], h=0.85)
    c.rect(4, 19, 24, 3, PAL["r2"], h=0.7)
    c.rect(4, 19, 24, 1, PAL["r0"], h=0.85)
    # Main maroon tabletop
    c.rect(2, 6, 28, 11, PAL["r2"], h=1.1)
    c.rect(2, 6, 28, 2, PAL["r1"], h=1.2)
    c.rect(2, 16, 28, 1, PAL["r3"], h=0.8)
    # Open study notebook + water bottle prop on table!
    c.rect(7, 8, 7, 5, PAL["w0"], h=1.25)
    c.rect(10, 8, 1, 5, PAL["w3"], h=1.2)
    c.rect(22, 8, 3, 5, PAL["c1"], h=1.35)
    c.add_outline(PAL["r4"])
    c.save_pack("props/prop_table_sanhb", normal_strength=1.8)

    # F. White VNPT Stone Bench (Ghế đá — 32x20)
    c = PixelCanvas(32, 20, default_rough=0.82)
    c.rect(4, 13, 4, 6, PAL["w3"], h=0.6)
    c.rect(24, 13, 4, 6, PAL["w3"], h=0.6)
    c.rect(2, 3, 28, 6, PAL["w0"], h=1.2) # backrest
    c.rect(6, 5, 20, 2, PAL["c3"], h=1.22) # subtle blue sponsor lettering strip
    c.rect(2, 9, 28, 5, PAL["w1"], h=1.0) # seat
    c.rect(2, 9, 28, 1, PAL["w0"], h=1.1)
    c.add_outline(PAL["w5"])
    c.save_pack("props/prop_bench_vnpt", normal_strength=2.0)

    # G. Canteen Döner Kebab Cart + Cartoon Chef Mascot! (40x40)
    c = PixelCanvas(40, 40, default_rough=0.58)
    # Yellow-and-red striped canopy top
    for x in range(3, 31):
        col = PAL["r1"] if ((x // 4) % 2 == 0) else PAL["y1"]
        c.rect(x, 3, 1, 7, col, h=1.3)
    c.rect(3, 10, 28, 2, PAL["r3"], h=0.9)
    # Glass counter + glowing warm lamp + rotating kebab spit!
    c.rect(4, 12, 26, 12, PAL["c0"], h=0.85, rough=0.15, emissive=(255, 220, 140))
    c.rect(13, 14, 6, 9, PAL["b1"], h=1.1) # meat spit!
    c.rect(14, 15, 2, 7, PAL["b0"], h=1.2)
    c.rect(15, 12, 2, 2, PAL["s0"], h=1.1)
    # Lower yellow/red cart body + wheels
    c.rect(3, 24, 28, 12, PAL["y2"], h=1.0)
    c.rect(5, 26, 24, 6, PAL["r1"], h=1.05)
    c.ellipse(9, 36, 3, 3, PAL["s3"], h_base=0.7)
    c.ellipse(25, 36, 3, 3, PAL["s3"], h_base=0.7)
    # Cute Cartoon Chef Mascot Statue on the right (x=31..38)!
    c.rect(32, 16, 6, 4, PAL["w0"], h=1.2) # chef hat
    c.rect(33, 20, 4, 4, PAL["sk0"], h=1.15) # face
    c.rect(32, 24, 6, 10, PAL["w1"], h=1.1) # coat
    c.rect(31, 26, 4, 2, PAL["y1"], h=1.25) # yellow tray!
    c.add_outline(PAL["b4"])
    c.save_pack("props/prop_kebab_cart", normal_strength=2.0)

    # H. Giant Red Market Umbrella (Dù đỏ Sân Nhà C — 40x40)
    c = PixelCanvas(40, 40, default_rough=0.72)
    # Wooden table & pole beneath
    c.rect(19, 18, 2, 20, PAL["b2"], h=0.8)
    c.rect(10, 29, 20, 6, PAL["b1"], h=0.9)
    # Dome red umbrella with alternating lighter sunlit segments!
    for y in range(2, 25):
        for x in range(2, 38):
            nx = (x - 20.0) / 17.5
            ny = (y - 13.5) / 11.0
            d2 = nx * nx + ny * ny
            if d2 <= 1.0:
                ang = math.atan2(ny, nx)
                seg = int((ang + math.pi) / (math.pi / 4.0))
                col = PAL["r1"] if (seg % 2 == 0) else PAL["r2"]
                if ny < -0.25 and seg % 2 == 0:
                    col = PAL["r0"]
                nz = math.sqrt(max(0.1, 1.0 - d2))
                c.px(x, y, col, h=1.2 + nz * 1.4)
                c.normal_override[y, x] = (nx * 0.7, -ny * 0.7, max(0.35, nz))
                c.has_normal_override[y, x] = True
    c.add_outline(PAL["r4"])
    c.save_pack("props/prop_umbrella_red", normal_strength=2.0)

    # I. Motorbike Card-Check Booth with Hanging Vine Curtains (48x48)
    c = PixelCanvas(48, 48, default_rough=0.82)
    # Green corrugated roof + hanging cúc tần Ấn Độ vine curtains!
    for x in range(2, 46):
        col = PAL["g3"] if (x % 3 == 0) else PAL["g2"]
        c.rect(x, 2, 1, 10, col, h=1.4)
    for x in range(3, 45, 2):
        vlen = 6 + ((x * 13) % 8)
        for dy in range(vlen):
            c.px(x, 12 + dy, PAL["g1"] if dy < vlen - 2 else PAL["g0"], h=1.3)
    # Support posts + yellow-and-black steel lane barriers + card booth
    c.rect(4, 12, 3, 34, PAL["s1"], h=1.1)
    c.rect(41, 12, 3, 34, PAL["s1"], h=1.1)
    c.rect(18, 22, 12, 22, PAL["w1"], h=1.0) # attendant booth
    c.rect(20, 25, 8, 7, PAL["c1"], h=0.95, emissive=(160, 210, 235)) # booth window
    # Yellow-black hazard lane rails
    for bx in range(6, 42):
        c.rect(bx, 38, 1, 3, PAL["y1"] if ((bx // 3) % 2 == 0) else PAL["s4"], h=1.2)
    c.add_outline(PAL["s4"])
    c.save_pack("props/prop_card_booth", normal_strength=2.0)

    # J. 12-Door Gray Steel Bag Lockers (32x32)
    c = PixelCanvas(32, 32, default_rough=0.52)
    c.rect(2, 2, 28, 28, PAL["p2"], h=1.0)
    for r in range(3):
        for col_i in range(4):
            lx, ly = 3 + col_i * 7, 3 + r * 9
            c.rect(lx, ly, 6, 8, PAL["p1"], h=1.05)
            c.rect(lx, ly, 6, 1, PAL["p0"], h=1.1)
            c.rect(lx + 4, ly + 4, 1, 2, PAL["c2"], h=1.15) # blue key fob!
            c.rect(lx + 1, ly + 2, 4, 1, PAL["p4"], h=0.7) # vent
    c.add_outline(PAL["p4"])
    c.save_pack("props/prop_lockers_12", normal_strength=1.8)

    # K. Animated Golden Save Point Star (64x16 = 4 frames of 16x16)
    c = PixelCanvas(64, 16, default_rough=0.2)
    for f in range(4):
        ox = f * 16 + 8
        oy = 8
        rad = 6 if f in (0, 2) else (7 if f == 1 else 5)
        for y in range(16):
            for x in range(16):
                dx, dy = abs(x - ox), abs(y - oy)
                # 4-pointed Deltarune save star!
                if (dx + dy <= rad and (dx <= 1 or dy <= 1)) or (dx <= 2 and dy <= 2 and dx + dy <= 3):
                    core = (dx + dy <= 2)
                    col = PAL["y0"] if core else PAL["y1"]
                    c.px(f * 16 + x, y, col, h=1.5, emissive=(255, 240, 130) if core else (255, 195, 55))
    c.save_pack("props/prop_save_star", normal_strength=1.2)

    # L. Sleeping Ginger-and-White Campus Cat (24x16)
    c = PixelCanvas(24, 16, default_rough=0.88)
    c.ellipse(12, 10, 8, 4.5, PAL["ct1"], h_base=0.9, dome_h=0.6, spherical_normal=True)
    c.ellipse(11, 9, 5, 3, PAL["ct0"], h_base=1.1, dome_h=0.5, spherical_normal=True)
    c.ellipse(6, 9, 3.5, 3, PAL["w0"], h_base=1.1, dome_h=0.5, spherical_normal=True) # head
    c.px(4, 6, PAL["ct1"], h=1.2); c.px(7, 6, PAL["ct1"], h=1.2) # ears
    c.px(5, 9, PAL["s4"], h=1.3); c.px(7, 9, PAL["s4"], h=1.3) # closed sleeping eyes
    c.rect(16, 11, 5, 2, PAL["ct2"], h=0.8) # curled tail
    c.add_outline(PAL["b4"])
    c.save_pack("props/prop_campus_cat", normal_strength=1.6)

    # M. Wrought-Iron Campus Gate (48x36)
    c = PixelCanvas(48, 36, default_rough=0.45)
    # Stone gate pillars left/right
    for px0 in (0, 40):
        c.rect(px0, 2, 8, 34, PAL["w1"], h=1.2)
        c.rect(px0, 2, 2, 34, PAL["w0"], h=1.3)
        c.rect(px0 + 6, 2, 2, 34, PAL["w3"], h=1.0)
        c.rect(px0 - 0 if px0 == 0 else px0, 1, 8, 3, PAL["y2"], h=1.4) # lantern cap
        c.rect(px0 + 2, 0, 4, 2, PAL["y0"], h=1.45, emissive=(255, 220, 120))
    # Black iron bars + gold rail emblem
    c.rect(8, 8, 32, 2, PAL["s3"], h=1.0)
    c.rect(8, 28, 32, 2, PAL["s3"], h=1.0)
    for bx in range(10, 39, 3):
        c.rect(bx, 6, 1, 28, PAL["s3"], h=1.05)
        c.px(bx, 5, PAL["y1"], h=1.15) # gold spear tips
    c.rect(20, 14, 8, 8, PAL["y2"], h=1.2)
    c.rect(22, 16, 4, 4, PAL["r1"], h=1.25)
    c.save_pack("props/prop_gate_iron", normal_strength=2.0)


# ======================== 4. CHARACTER SPRITE SHEETS (24x38, 4x4 = 96x152) ========================
def draw_character_frame(c: PixelCanvas, ox: int, oy: int, direction: int, frame: int, style: dict):
    """
    Hand-crafted 24x38 px Sea of Stars-scale character sprite!
    direction: 0=Down, 1=Up, 2=Left, 3=Right
    frame: 0=Idle, 1=StepL, 2=Idle, 3=StepR
    """
    bob = -1 if frame in (1, 3) else 0
    step = -2 if frame == 1 else (2 if frame == 3 else 0)
    cx = ox + 12

    # Ground contact shadow anchor (subtle dark pixels under boots)
    # Legs & Shoes (y = 28..36)
    l_leg_y = oy + 29 + (step if direction in (0, 1) else 0)
    r_leg_y = oy + 29 + (-step if direction in (0, 1) else 0)
    if direction in (0, 1):
        c.rect(cx - 4, oy + 27 + bob, 3, 7, style["pants"], h=0.9)
        c.rect(cx + 1, oy + 27 + bob, 3, 7, style["pants_sh"], h=0.9)
        c.rect(cx - 4, min(oy + 34, l_leg_y + 4), 3, 3, PAL["s3"], h=0.8)
        c.rect(cx + 1, min(oy + 34, r_leg_y + 4), 3, 3, PAL["s4"], h=0.8)
    else:
        dx = step
        c.rect(cx - 2 + dx, oy + 27 + bob, 4, 7, style["pants"], h=0.9)
        c.rect(cx - 2 - dx, oy + 27 + bob, 3, 7, style["pants_sh"], h=0.8)
        c.rect(cx - 2 + dx, oy + 34, 4, 3, PAL["s3"], h=0.8)
        c.rect(cx - 2 - dx, oy + 34, 3, 3, PAL["s4"], h=0.75)

    # Torso / Shirt / Jacket (y = 17..27)
    ty = oy + 17 + bob
    c.rect(cx - 5, ty, 10, 11, style["top"], h=1.2)
    c.rect(cx - 5, ty, 3, 10, style["top_hi"], h=1.28)
    c.rect(cx + 3, ty, 2, 10, style["top_sh"], h=1.1)
    # Tie / Lanyard / Apron accent
    if direction == 0:
        c.rect(cx - 1, ty + 1, 2, 7, style["accent"], h=1.35)
    elif direction == 1 and style.get("backpack"):
        c.rect(cx - 4, ty + 1, 8, 9, style["backpack"], h=1.45)
        c.rect(cx - 3, ty + 2, 6, 3, style["backpack_hi"], h=1.55)
    elif direction in (2, 3) and style.get("backpack"):
        bx = cx + 3 if direction == 2 else cx - 6
        c.rect(bx, ty + 1, 3, 8, style["backpack"], h=1.35)

    # Arms with subtle swing
    arm_swing = step // 2
    if direction in (0, 1):
        c.rect(cx - 7, ty + 1 + arm_swing, 2, 8, style["top_hi"], h=1.1)
        c.rect(cx - 7, ty + 8 + arm_swing, 2, 2, PAL["sk1"], h=1.05)
        c.rect(cx + 5, ty + 1 - arm_swing, 2, 8, style["top_sh"], h=1.1)
        c.rect(cx + 5, ty + 8 - arm_swing, 2, 2, PAL["sk2"], h=1.05)
    else:
        c.rect(cx - 1 - arm_swing, ty + 2, 3, 7, style["top_hi"], h=1.3)
        c.rect(cx - 1 - arm_swing, ty + 9, 2, 2, PAL["sk1"], h=1.25)

    # Head (y = 5..16 — sculpted sphere normals!)
    hy = oy + 11 + bob
    c.ellipse(cx, hy, 5.5, 5.5, PAL["sk1"], h_base=1.3, dome_h=0.9, spherical_normal=True)
    c.ellipse(cx - 1, hy - 1, 3.5, 3.5, PAL["sk0"], h_base=1.5, dome_h=0.7, spherical_normal=True)

    # Eyes & Face detail
    if direction == 0:
        c.rect(cx - 3, hy, 2, 3, PAL["hr2"], h=1.8)
        c.rect(cx + 1, hy, 2, 3, PAL["hr2"], h=1.8)
        c.px(cx - 3, hy, PAL["w0"], h=1.85) # eye catchlight!
        c.px(cx + 1, hy, PAL["w0"], h=1.85)
        c.px(cx - 4, hy + 2, PAL["r0"], h=1.7) # subtle warm blush
        c.px(cx + 3, hy + 2, PAL["r0"], h=1.7)
    elif direction == 2:
        c.rect(cx - 4, hy, 2, 3, PAL["hr2"], h=1.8)
        c.px(cx - 4, hy, PAL["w0"], h=1.85)
    elif direction == 3:
        c.rect(cx + 2, hy, 2, 3, PAL["hr2"], h=1.8)
        c.px(cx + 3, hy, PAL["w0"], h=1.85)

    # Hair / Cap
    if style.get("cap"):
        c.rect(cx - 6, hy - 6, 12, 4, style["cap"], h=1.9)
        c.rect(cx - 7 if direction != 3 else cx - 5, hy - 3, 14 if direction in (0, 1) else 12, 2, PAL["s3"], h=1.95)
        c.px(cx, hy - 5, PAL["y1"], h=2.0) # badge
    else:
        c.ellipse(cx, hy - 3, 6.2, 4.2, style["hair"], h_base=1.6, dome_h=0.8, spherical_normal=True)
        c.ellipse(cx - 1, hy - 4, 3.5, 2.2, style["hair_hi"], h_base=1.9, dome_h=0.6, spherical_normal=True)
        if direction == 1:
            c.rect(cx - 5, hy - 2, 10, 6, style["hair"], h=1.75)
        elif direction == 0:
            # Bangs framing forehead
            c.rect(cx - 5, hy - 3, 2, 4, style["hair"], h=1.85)
            c.rect(cx + 3, hy - 3, 2, 4, style["hair"], h=1.85)
            c.rect(cx - 1, hy - 3, 2, 2, style["hair_hi"], h=1.9)


def build_characters():
    roster = {
        "char_player": {
            "top": PAL["w1"], "top_hi": PAL["w0"], "top_sh": PAL["w2"],
            "accent": PAL["tl1"], "pants": PAL["nv1"], "pants_sh": PAL["nv2"],
            "backpack": PAL["nv0"], "backpack_hi": PAL["c2"],
            "hair": PAL["hr1"], "hair_hi": PAL["hr0"],
        },
        "char_partner": {
            "top": PAL["tl1"], "top_hi": PAL["tl0"], "top_sh": PAL["tl2"],
            "accent": PAL["y1"], "pants": PAL["s2"], "pants_sh": PAL["s3"],
            "backpack": PAL["r2"], "backpack_hi": PAL["r1"],
            "hair": PAL["b3"], "hair_hi": PAL["b1"],
        },
        "char_guard": {
            "top": PAL["c2"], "top_hi": PAL["c1"], "top_sh": PAL["c3"],
            "accent": PAL["nv2"], "pants": PAL["nv2"], "pants_sh": PAL["nv3"],
            "cap": PAL["nv1"], "hair": PAL["s2"], "hair_hi": PAL["s0"],
        },
        "char_kebab": {
            "top": PAL["r1"], "top_hi": PAL["r0"], "top_sh": PAL["r2"],
            "accent": PAL["y1"], "pants": PAL["b3"], "pants_sh": PAL["b4"],
            "hair": PAL["hr1"], "hair_hi": PAL["b2"],
        },
    }
    for name, style in roster.items():
        sheet = PixelCanvas(96, 152, default_rough=0.78)
        for d in range(4):
            for f in range(4):
                sub = PixelCanvas(24, 38, default_rough=0.78)
                draw_character_frame(sub, 0, 0, d, f, style)
                sub.add_outline(PAL["hr2"])
                oy, ox = d * 38, f * 24
                sheet.albedo[oy:oy + 38, ox:ox + 24] = sub.albedo
                sheet.height[oy:oy + 38, ox:ox + 24] = sub.height
                sheet.normal_override[oy:oy + 38, ox:ox + 24] = sub.normal_override
                sheet.has_normal_override[oy:oy + 38, ox:ox + 24] = sub.has_normal_override
        sheet.save_pack(f"characters/{name}", normal_strength=1.8, save_orm=False)


# ======================== 5. DIALOGUE PORTRAITS (64x64) ========================
def build_portraits():
    specs = [
        ("portrait_player", PAL["c4"], PAL["w0"], PAL["tl1"], PAL["hr1"], PAL["hr0"], False, "smile"),
        ("portrait_partner", PAL["tl3"], PAL["tl1"], PAL["y1"], PAL["b3"], PAL["b1"], False, "smirk"),
        ("portrait_guard", PAL["nv2"], PAL["c2"], PAL["y1"], PAL["s2"], PAL["s0"], True, "warm"),
        ("portrait_kebab", PAL["r4"], PAL["r1"], PAL["y1"], PAL["hr1"], PAL["b2"], False, "warm"),
    ]
    for name, bg, shirt, accent, hair, hair_hi, has_cap, expr in specs:
        c = PixelCanvas(64, 64)
        # Warm framed portrait background
        c.rect(0, 0, 64, 64, bg)
        c.rect(2, 2, 60, 60, bg)
        # Shoulders & uniform
        c.ellipse(32, 60, 24, 16, shirt)
        c.rect(27, 46, 10, 18, accent)
        # Neck & face
        c.rect(27, 40, 10, 10, PAL["sk2"])
        c.ellipse(32, 30, 16, 17, PAL["sk1"])
        c.ellipse(29, 27, 11, 12, PAL["sk0"])
        # Eyes
        for ex in (25, 39):
            c.rect(ex - 2, 28, 4, 6, PAL["hr2"])
            c.rect(ex - 2, 28, 2, 2, PAL["w0"])
            c.px(ex + 1, 32, PAL["c1"])
        # Blush & mouth
        c.rect(20, 34, 4, 2, PAL["r0"])
        c.rect(40, 34, 4, 2, PAL["r0"])
        if expr == "smirk":
            c.rect(29, 39, 8, 2, PAL["sk3"])
            c.px(37, 38, PAL["sk3"])
        elif expr == "warm":
            c.rect(28, 38, 8, 3, PAL["r2"])
            c.rect(29, 38, 6, 1, PAL["w0"])
        else:
            c.rect(29, 39, 6, 2, PAL["sk3"])
        # Hair / Guard Cap
        if has_cap:
            c.rect(14, 10, 36, 10, PAL["nv1"])
            c.rect(12, 18, 40, 4, PAL["s3"])
            c.rect(29, 12, 6, 4, PAL["y1"])
            c.rect(26, 36, 12, 2, PAL["s2"]) # mustache!
        else:
            c.ellipse(32, 16, 18, 11, hair)
            c.ellipse(28, 13, 10, 5, hair_hi)
            c.rect(15, 16, 4, 18, hair)
            c.rect(45, 16, 4, 18, hair)
            c.rect(22, 16, 5, 6, hair)
            c.rect(36, 16, 5, 5, hair_hi)
        # Ornate gold pixel border
        c.rect(0, 0, 64, 2, PAL["y2"]); c.rect(0, 62, 64, 2, PAL["y3"])
        c.rect(0, 0, 2, 64, PAL["y2"]); c.rect(62, 0, 2, 64, PAL["y3"])
        Image.fromarray(c.albedo, "RGBA").save(OUT / f"portraits/{name}.png")

    # Cute Cat Portrait (64x64)
    c = PixelCanvas(64, 64)
    c.rect(0, 0, 64, 64, PAL["b4"])
    c.ellipse(32, 38, 19, 16, PAL["ct1"])
    c.ellipse(32, 41, 14, 12, PAL["w0"])
    # Cat ears
    for i in range(10):
        c.rect(15 + i // 2, 16 + i, 10 - i, 1, PAL["ct1"])
        c.rect(39 + i // 2, 16 + i, 10 - i, 1, PAL["ct1"])
    # Happy closed eyes + pink nose + whiskers
    c.rect(22, 35, 6, 2, PAL["b4"]); c.rect(36, 35, 6, 2, PAL["b4"])
    c.rect(30, 40, 4, 2, PAL["r0"])
    c.rect(12, 40, 8, 1, PAL["w2"]); c.rect(44, 40, 8, 1, PAL["w2"])
    c.rect(0, 0, 64, 2, PAL["y2"]); c.rect(0, 62, 64, 2, PAL["y3"])
    c.rect(0, 0, 2, 64, PAL["y2"]); c.rect(62, 0, 2, 64, PAL["y3"])
    Image.fromarray(c.albedo, "RGBA").save(OUT / "portraits/portrait_cat.png")


if __name__ == "__main__":
    build_tiles()
    build_buildings()
    build_props()
    build_characters()
    build_portraits()
    pngs = sorted(OUT.rglob("*.png"))
    print(f"Crafted {len(pngs)} pixel-art & material PNGs under {OUT}")
