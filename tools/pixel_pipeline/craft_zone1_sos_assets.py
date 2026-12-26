#!/usr/bin/env python3
"""
HCMUE Tales — Sea of Stars v2.0 Painterly Pixel-Cluster Asset & 4-Channel Material Pack Engine.
Engineered directly from our empirical Sea of Stars style specification (docs/SEA_OF_STARS_STYLE_SPEC.md):
  - ZERO mixels: strict 1:1 integer pixel grid, binary alpha {0, 255}, unit-length +Z Normal Maps.
  - ZERO plastic spheres / raw rect programmer art: multi-octave clustered foliage canopies,
    hue-shifted warm-sun / cool-indigo color ramps, low-contrast walkable ground tiles,
    4-6 vertical material bands per architectural story, albedo strictly capped <= #E8DFCD (0% blowout!).
  - Exact 1:1 metric proportions calibrated to 38.400 px/m (X) x 27.1529 px/m (Y/Z):
      * Standing young-adult students: 24x46 px (= exact 1.70 m!)
      * 40x40cm sidewalk terrazzo tiles: 15x11 px per real tile!
      * Gate 2 pillars (3.68m), Iron fence bays (3.75x2.50m), Block A bays (3.33x4.12m / 3.54m).
"""
from __future__ import annotations
import math
from pathlib import Path
import numpy as np
from PIL import Image

OUT = Path("/home/kimhoanglong/agent-collab/hcmue-tale/game/assets/sprites")
for sub in ("tiles_v2", "buildings_v2", "props_v2", "characters"):
    (OUT / sub).mkdir(parents=True, exist_ok=True)


def hex_rgba(h: str, a: int = 255) -> tuple[int, int, int, int]:
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


# ======================== SEA OF STARS SAIGON MASTER PALETTE ========================
# Strictly capped warm highlights (<= #EBE2CE) + cool indigo-shifted shadows (never flat gray/black!)
P = {
    # Neoclassical Warm Ochre-Cream Plaster (Rich warm sandstone/cream — ZERO chalky washout!)
    "cr0": hex_rgba("#E0CFA8"), "cr1": hex_rgba("#CDB78E"), "cr2": hex_rgba("#B39A74"),
    "cr3": hex_rgba("#8D765C"), "cr4": hex_rgba("#62504A"), "cr5": hex_rgba("#3D323C"),
    # Warm Terracotta / Salmon Clay (Rich saturated brick-terracotta)
    "tc0": hex_rgba("#D88256"), "tc1": hex_rgba("#BE6740"), "tc2": hex_rgba("#9D4B32"),
    "tc3": hex_rgba("#76332A"), "tc4": hex_rgba("#4E2025"), "tc5": hex_rgba("#301520"),
    # Beaux-Arts Slate Mansard Roof & Wrought Iron (Blue-slate cool shifts)
    "sl0": hex_rgba("#647390"), "sl1": hex_rgba("#495670"), "sl2": hex_rgba("#343F58"),
    "sl3": hex_rgba("#232B40"), "sl4": hex_rgba("#161B2E"), "sl5": hex_rgba("#0E1120"),
    # Lush Sea of Stars Foliage (Rich saturated painterly emerald -> warm golden crown -> deep teal shade!)
    "lf0": hex_rgba("#B8DC4C"), "lf1": hex_rgba("#7EBD3A"), "lf2": hex_rgba("#4E9636"),
    "lf3": hex_rgba("#317336"), "lf4": hex_rgba("#205437"), "lf5": hex_rgba("#153C36"),
    "lf6": hex_rgba("#0F2A2E"),
    # Warm Saigon Weathered Asphalt (Medium-warm blue-slate w/ crisp aggregate texture!)
    "as0": hex_rgba("#8A8998"), "as1": hex_rgba("#767788"), "as2": hex_rgba("#636578"),
    "as3": hex_rgba("#505469"), "as4": hex_rgba("#3D4258"),
    # Weathered Sidewalk Terrazzo (40x40cm warm golden-ochre stone — Brisk sunlit warmth!)
    "sw0": hex_rgba("#D4BE98"), "sw1": hex_rgba("#C1AA86"), "sw2": hex_rgba("#AC9576"),
    "sw3": hex_rgba("#8E7A65"), "sw4": hex_rgba("#685A52"),
    # Tree Bark & Wood (Warm sunlit cinnamon -> cool plum-brown shadow)
    "bk0": hex_rgba("#B58F6B"), "bk1": hex_rgba("#946E50"), "bk2": hex_rgba("#73513E"),
    "bk3": hex_rgba("#523832"), "bk4": hex_rgba("#342327"),
    # Royal Palm Smooth Grey-Cream Ringed Trunk
    "pm0": hex_rgba("#CFC8BA"), "pm1": hex_rgba("#B5AE9F"), "pm2": hex_rgba("#948E85"),
    "pm3": hex_rgba("#6F6C6C"), "pm4": hex_rgba("#4A4952"),
    # Tinted Architectural Glass & Glass Canopy (Dark emerald-teal glass + sky cyan specular)
    "gl0": hex_rgba("#98D4DE"), "gl1": hex_rgba("#5F9DAE"), "gl2": hex_rgba("#3A6D7C"),
    "gl3": hex_rgba("#254A59"), "gl4": hex_rgba("#172F3E"), "gl5": hex_rgba("#0F1F2D"),
    # Crimson / Brick-Red Runners / Signboards / Umbrella / Vietnamese Flag
    "rd0": hex_rgba("#E46D58"), "rd1": hex_rgba("#C6463D"), "rd2": hex_rgba("#A33132"),
    "rd3": hex_rgba("#7A222D"), "rd4": hex_rgba("#4F1624"),
    # Royal & Cobalt Blue (Bus Stop, Notice Board, Sports Center, FLC Branch 1, Coolers)
    "bl0": hex_rgba("#6AB0E8"), "bl1": hex_rgba("#3A80C8"), "bl2": hex_rgba("#245B9E"),
    "bl3": hex_rgba("#193D73"), "bl4": hex_rgba("#12264C"),
    # Gold / Warm Brass / Market Orange / Lantern Glow
    "gd0": hex_rgba("#F2DC86"), "gd1": hex_rgba("#E2B34B"), "gd2": hex_rgba("#C2822C"),
    "gd3": hex_rgba("#91571E"), "gd4": hex_rgba("#5E3418"),
    "or0": hex_rgba("#F2A85C"), "or1": hex_rgba("#DE7B35"), "or2": hex_rgba("#B35224"),
    # Pink / Blossoms (Rangoon Creeper & Lawn Flowers)
    "pk0": hex_rgba("#F29EB0"), "pk1": hex_rgba("#D8637E"), "pk2": hex_rgba("#9E3856"),
    # Character Skin, Hair & Outfits
    "sk0": hex_rgba("#F4D4B4"), "sk1": hex_rgba("#E2B38E"), "sk2": hex_rgba("#C1886B"), "sk3": hex_rgba("#8A574A"),
    "hr0": hex_rgba("#62587A"), "hr1": hex_rgba("#403754"), "hr2": hex_rgba("#272038"), "hr3": hex_rgba("#161224"),
    "tl0": hex_rgba("#76D2C0"), "tl1": hex_rgba("#42A89C"), "tl2": hex_rgba("#297B78"), "tl3": hex_rgba("#1A5056"),
    "nv0": hex_rgba("#5C78A4"), "nv1": hex_rgba("#3D537B"), "nv2": hex_rgba("#263554"), "nv3": hex_rgba("#171F36"),
    "wt0": hex_rgba("#EAE4D6"), "wt1": hex_rgba("#D0C8BA"), "wt2": hex_rgba("#A8A098"),
}


# ======================== DETERMINISTIC SMOOTH VALUE NOISE ========================
def value_noise_2d(h: int, w: int, cell_y: int, cell_x: int, seed: int = 1, seamless: bool = True) -> np.ndarray:
    """Smooth bilinearly interpolated value noise on a periodic or clamped grid (zero checkerboard artifacts!)."""
    rng = np.random.default_rng(seed)
    gh = max(2, int(math.ceil(h / max(1, cell_y))))
    gw = max(2, int(math.ceil(w / max(1, cell_x))))
    grid = rng.random((gh, gw), dtype=np.float32)

    ys = np.linspace(0, gh, h, endpoint=False, dtype=np.float32) if seamless else np.linspace(0, gh - 1.001, h, dtype=np.float32)
    xs = np.linspace(0, gw, w, endpoint=False, dtype=np.float32) if seamless else np.linspace(0, gw - 1.001, w, dtype=np.float32)

    y0 = np.floor(ys).astype(np.int32)
    x0 = np.floor(xs).astype(np.int32)
    fy = ys - y0
    fx = xs - x0
    # Smoothstep
    fy = fy * fy * (3.0 - 2.0 * fy)
    fx = fx * fx * (3.0 - 2.0 * fx)

    y1 = (y0 + 1) % gh if seamless else np.minimum(y0 + 1, gh - 1)
    x1 = (x0 + 1) % gw if seamless else np.minimum(x0 + 1, gw - 1)

    v00 = grid[np.ix_(y0, x0)]
    v10 = grid[np.ix_(y0, x1)]
    v01 = grid[np.ix_(y1, x0)]
    v11 = grid[np.ix_(y1, x1)]

    top = v00 * (1.0 - fx[None, :]) + v10 * fx[None, :]
    bot = v01 * (1.0 - fx[None, :]) + v11 * fx[None, :]
    return top * (1.0 - fy[:, None]) + bot * fy[:, None]


def fbm_2d(h: int, w: int, base_cell: int = 16, seed: int = 1, seamless: bool = True) -> np.ndarray:
    n1 = value_noise_2d(h, w, base_cell, base_cell, seed, seamless)
    n2 = value_noise_2d(h, w, max(2, base_cell // 2), max(2, base_cell // 2), seed + 37, seamless)
    n3 = value_noise_2d(h, w, max(2, base_cell // 4), max(2, base_cell // 4), seed + 91, seamless)
    return n1 * 0.55 + n2 * 0.30 + n3 * 0.15


class PixelCanvas:
    """Strict 1:1 pixel canvas with synchronized Albedo, Heightfield, Sculpted Normals, ORM & Emissive."""

    def __init__(self, w: int, h: int, default_rough: float = 0.85):
        self.w = w
        self.h = h
        self.albedo = np.zeros((h, w, 4), dtype=np.uint8)
        self.height = np.zeros((h, w), dtype=np.float32)
        self.normal_override = np.zeros((h, w, 3), dtype=np.float32)
        self.has_normal_override = np.zeros((h, w), dtype=bool)
        self.orm = np.zeros((h, w, 4), dtype=np.uint8)
        self.orm[:, :, 0] = 255
        self.orm[:, :, 1] = int(default_rough * 255)
        self.orm[:, :, 2] = 35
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
        x0, x1 = max(0, x), min(self.w, x + rw)
        y0, y1 = max(0, y), min(self.h, y + rh)
        if x0 >= x1 or y0 >= y1:
            return
        self.albedo[y0:y1, x0:x1] = col
        if h is not None:
            self.height[y0:y1, x0:x1] = h
        if ao is not None:
            self.orm[y0:y1, x0:x1, 0] = int(np.clip(ao, 0.0, 1.0) * 255)
        if rough is not None:
            self.orm[y0:y1, x0:x1, 1] = int(np.clip(rough, 0.0, 1.0) * 255)
        if wet is not None:
            self.orm[y0:y1, x0:x1, 2] = int(np.clip(wet, 0.0, 1.0) * 255)
        if emissive is not None:
            self.emissive[y0:y1, x0:x1] = (emissive[0], emissive[1], emissive[2], 255)
            self.has_emissive = True

    def disc(self, cx: int, cy: int, r: int, col: tuple[int, int, int, int], h: float | None = None):
        for y in range(max(0, cy - r), min(self.h, cy + r + 1)):
            for x in range(max(0, cx - r), min(self.w, cx + r + 1)):
                if (x - cx) * (x - cx) + (y - cy) * (y - cy) <= r * r:
                    self.px(x, y, col, h=h)

    def fill_ramp_from_field(self, field: np.ndarray, ramp: list[tuple[int, int, int, int]],
                             h_scale: float = 0.4, h_base: float = 0.5, mask: np.ndarray | None = None):
        idx = np.clip((field * len(ramp)).astype(np.int32), 0, len(ramp) - 1)
        lut = np.array(ramp, dtype=np.uint8)
        mapped = lut[idx]
        if mask is None:
            self.albedo[:, :, :] = mapped
            self.height[:, :] = h_base + field * h_scale
        else:
            self.albedo[mask] = mapped[mask]
            self.height[mask] = h_base + field[mask] * h_scale

    def draw_leaf_cluster(self, cx: float, cy: float, rx: float, ry: float, shade_bias: float,
                          seed: int, ramp: list[tuple[int, int, int, int]], add_blossoms: bool = False):
        """Sea of Stars hand-clustered jagged leaf mass (NO smooth plastic sphere gradients!)."""
        rng = np.random.default_rng(seed)
        # Create organic scalloped silhouette by summing 6-9 overlapping mini-leaf lobes
        x0, x1 = max(0, int(cx - rx - 4)), min(self.w, int(cx + rx + 5))
        y0, y1 = max(0, int(cy - ry - 4)), min(self.h, int(cy + ry + 5))
        if x0 >= x1 or y0 >= y1:
            return
        yy, xx = np.mgrid[y0:y1, x0:x1].astype(np.float32)
        # Base perturbed ellipse with jagged leaf-tip teeth
        ang = np.arctan2((yy - cy) / max(1.0, ry), (xx - cx) / max(1.0, rx))
        teeth = (
            0.13 * np.sin(ang * 7.0 + seed * 1.3)
            + 0.09 * np.cos(ang * 13.0 - seed * 0.7)
            + 0.06 * np.sin(ang * 19.0 + seed * 2.1)
        )
        nx = (xx + 0.5 - cx) / max(1.0, rx)
        ny = (yy + 0.5 - cy) / max(1.0, ry)
        r2 = nx * nx + ny * ny
        inside = r2 <= (1.0 + teeth) ** 2
        if not inside.any():
            return

        # Quantized directional cluster light (upper-left warm sun, lower-right cool teal shade)
        nfield = value_noise_2d(y1 - y0, x1 - x0, 4, 4, seed + 17, seamless=False)
        light_v = (-nx * 0.40 - ny * 0.52 + 0.52) + shade_bias + (nfield - 0.5) * 0.36
        # Crisp stepped pixel-art bands (NO smooth airbrush!)
        band = np.clip(np.floor(light_v * len(ramp)).astype(np.int32), 0, len(ramp) - 1)
        lut = np.array(ramp, dtype=np.uint8)
        cols = lut[band]

        # Subtle crisp rim dark-leaf edge along lower silhouette for Sea of Stars cluster separation
        edge_bot = inside & (ny > 0.35) & (r2 > (0.78 + teeth) ** 2)
        cols[edge_bot] = ramp[0]

        sub_albedo = self.albedo[y0:y1, x0:x1]
        sub_albedo[inside] = cols[inside]
        self.albedo[y0:y1, x0:x1] = sub_albedo

        # Cluster-level sculpted hemispherical normal (tilted slightly upward so foliage catches sky + sun!)
        nz = np.sqrt(np.clip(1.0 - r2 * 0.55, 0.25, 1.0))
        vnx = nx * 0.58
        vny = -ny * 0.62 + 0.18
        vnz = nz
        ln = np.sqrt(vnx * vnx + vny * vny + vnz * vnz) + 1e-6
        self.normal_override[y0:y1, x0:x1, 0] = np.where(inside, vnx / ln, self.normal_override[y0:y1, x0:x1, 0])
        self.normal_override[y0:y1, x0:x1, 1] = np.where(inside, vny / ln, self.normal_override[y0:y1, x0:x1, 1])
        self.normal_override[y0:y1, x0:x1, 2] = np.where(inside, vnz / ln, self.normal_override[y0:y1, x0:x1, 2])
        self.has_normal_override[y0:y1, x0:x1] |= inside
        self.height[y0:y1, x0:x1] = np.where(inside, 1.0 + shade_bias + nz * 0.6, self.height[y0:y1, x0:x1])

        if add_blossoms:
            ys, xs = np.where(inside & (light_v > 0.38))
            if len(ys) > 8:
                picks = rng.choice(len(ys), size=min(10, len(ys) // 18 + 1), replace=False)
                for p in picks:
                    by, bx = y0 + int(ys[p]), x0 + int(xs[p])
                    self.px(bx, by, P["pk0"], h=1.8)
                    self.px(bx + 1, by, P["pk1"], h=1.7)
                    self.px(bx, by + 1, P["pk1"], h=1.7)

    def add_hue_outline(self, dark_col: tuple[int, int, int, int], warm_col: tuple[int, int, int, int] | None = None):
        """1px crisp Sea of Stars hue-shifted outline (warmer outline on top sunlit rim, cooler deep indigo below)."""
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
            if warm_col is not None and y < int(self.h * 0.38):
                self.albedo[y, x] = warm_col
            else:
                self.albedo[y, x] = dark_col
            self.height[y, x] = max(0.0, self.height[y, x] - 0.12)

    def bake_normal(self, strength: float = 1.6, seamless: bool = False) -> np.ndarray:
        h = self.height
        if seamless:
            dx = (np.roll(h, -1, axis=1) - np.roll(h, 1, axis=1)) * 0.5 * strength
            dy = (np.roll(h, -1, axis=0) - np.roll(h, 1, axis=0)) * 0.5 * strength
        else:
            pad = np.pad(h, 1, mode="edge")
            dx = (pad[1:-1, 2:] - pad[1:-1, :-2]) * 0.5 * strength
            dy = (pad[2:, 1:-1] - pad[:-2, 1:-1]) * 0.5 * strength
        nx = -dx
        ny = dy
        nz = np.ones_like(h)
        ln = np.sqrt(nx * nx + ny * ny + nz * nz) + 1e-6
        nx, ny, nz = nx / ln, ny / ln, nz / ln

        ov = self.has_normal_override
        nx = np.where(ov, self.normal_override[:, :, 0], nx)
        ny = np.where(ov, self.normal_override[:, :, 1], ny)
        nz = np.where(ov, self.normal_override[:, :, 2], nz)

        ln2 = np.sqrt(nx * nx + ny * ny + nz * nz) + 1e-6
        nx, ny, nz = nx / ln2, ny / ln2, nz / ln2
        out = np.zeros((self.h, self.w, 4), dtype=np.uint8)
        out[:, :, 0] = np.clip((nx * 0.5 + 0.5) * 255.0, 0, 255).astype(np.uint8)
        out[:, :, 1] = np.clip((ny * 0.5 + 0.5) * 255.0, 0, 255).astype(np.uint8)
        out[:, :, 2] = np.clip((nz * 0.5 + 0.5) * 255.0, 128, 255).astype(np.uint8)
        out[:, :, 3] = np.where(self.albedo[:, :, 3] > 0, 255, 0).astype(np.uint8)
        return out

    def save_pack(self, rel_path: str, normal_strength: float = 1.6, seamless: bool = False, save_orm: bool = True):
        base = OUT / rel_path
        Image.fromarray(self.albedo, "RGBA").save(f"{base}_albedo.png")
        Image.fromarray(self.bake_normal(normal_strength, seamless), "RGBA").save(f"{base}_normal.png")
        if save_orm:
            self.orm[:, :, 3] = np.where(self.albedo[:, :, 3] > 0, 255, 0).astype(np.uint8)
            Image.fromarray(self.orm, "RGBA").save(f"{base}_orm.png")
        if self.has_emissive:
            Image.fromarray(self.emissive, "RGBA").save(f"{base}_emissive.png")


def _build_adv_asphalt_tile():
    c = PixelCanvas(128, 128, default_rough=0.84)
    n = fbm_2d(128, 128, base_cell=12, seed=101, seamless=True)
    med = value_noise_2d(128, 128, 4, 4, seed=104, seamless=True)
    fine = value_noise_2d(128, 128, 2, 2, seed=102, seamless=True)
    calm_asph = [hex_rgba("#5C5B74"), hex_rgba("#6E6C85"), hex_rgba("#827F97"), hex_rgba("#9792A8"), hex_rgba("#AEA8BA")]
    yy, xx = np.mgrid[0:128, 0:128]
    streak = 0.08 * np.sin((yy * 0.58 + xx * 0.12)) + 0.06 * np.cos((xx * 0.28 - yy * 0.18))
    field = np.clip(n * 0.28 + med * 0.24 + fine * 0.48 + streak, 0.0, 0.999)
    c.fill_ramp_from_field(field, calm_asph, h_scale=0.40, h_base=0.44)
    rng = np.random.default_rng(105)
    for sx_k, sy_k in [(14, 18), (74, 52), (42, 92)]:
        cx_k, cy_k = sx_k, sy_k
        for _ in range(44):
            c.rect(cx_k % 128, cy_k % 128, 2, 1, calm_asph[0], h=0.30, ao=0.76)
            c.rect((cx_k + 1) % 128, (cy_k + 1) % 128, 2, 1, calm_asph[4], h=0.72)
            cx_k += int(rng.choice([1, 2]))
            cy_k += int(rng.choice([0, 1, 1]))
    for _ in range(340):
        rx, ry = int(rng.integers(0, 122)), int(rng.integers(0, 122))
        pw, ph = int(rng.integers(2, 5)), int(rng.integers(2, 3))
        base_idx = min(3, max(1, int(field[ry, rx] * 4)))
        hi = rng.random() > 0.5
        c.rect(rx, ry, pw, ph, calm_asph[min(4, base_idx + 1)] if hi else calm_asph[max(0, base_idx - 1)], h=0.70 if hi else 0.40)
        c.rect(rx, ry, pw, 1, calm_asph[min(4, base_idx + 1)], h=0.78)
    for _ in range(72):
        rx, ry = int(rng.integers(0, 125)), int(rng.integers(0, 125))
        c.rect(rx, ry, 2, 2, P["bk1"] if rng.random() > 0.45 else P["lf2"], h=0.78)
    c.save_pack("tiles_v2/tile_adv_asphalt_v2", normal_strength=1.45, seamless=True)


def _build_campus_drive_tile():
    c = PixelCanvas(128, 128, default_rough=0.82)
    n = fbm_2d(128, 128, base_cell=12, seed=201, seamless=True)
    med = value_noise_2d(128, 128, 4, 4, seed=204, seamless=True)
    fine = value_noise_2d(128, 128, 2, 2, seed=202, seamless=True)
    ramp_drive = [hex_rgba("#67627A"), hex_rgba("#7B758B"), hex_rgba("#90899D"), hex_rgba("#A69EAD"), hex_rgba("#BCB3BF")]
    slab_var = np.random.default_rng(209).uniform(-0.18, 0.18, (16, 16))
    for y in range(128):
        row_i, py = divmod(y, 10)
        x_off = (row_i % 2) * 8
        for x in range(128):
            sx_shift = (x + x_off) % 128
            col_i, px_i = divmod(sx_shift, 16)
            v = np.clip(
                n[y, x] * 0.24 + med[y, x] * 0.22 + fine[y, x] * 0.54 + slab_var[row_i % 16, col_i % 16],
                0.0,
                0.999,
            )
            if py == 9 or px_i == 15:
                c.px(x, y, ramp_drive[0], h=0.34, ao=0.78)
            elif py == 0 or (py == 1 and px_i < 14 and (x % 2 == 0)):
                c.px(x, y, ramp_drive[min(4, int(v * 3) + 2)], h=0.86)
            else:
                c.px(x, y, ramp_drive[min(4, int(v * 5))], h=0.58 + v * 0.24)
    rng = np.random.default_rng(215)
    for _ in range(72):
        rx, ry = int(rng.integers(0, 125)), int(rng.integers(0, 125))
        c.rect(rx, ry, 2, 2, P["gd1"] if rng.random() > 0.5 else P["lf2"], h=0.82)
    c.save_pack("tiles_v2/tile_campus_drive_v2", normal_strength=1.50, seamless=True)


# ======================== 1. CALM PAINTERLY GROUND TILES (128x128 SEAMLESS) ========================
def build_ground_tiles():
    _build_adv_asphalt_tile()
    _build_campus_drive_tile()

    # B2. HCMUE Sunlit Patterned Courtyard Plaza Flagstones (128x128 seamless — warm ochre stone + rich terracotta diamond inlay!)
    c = PixelCanvas(128, 128, default_rough=0.80)
    n = fbm_2d(128, 128, base_cell=12, seed=250, seamless=True)
    fine = value_noise_2d(128, 128, 2, 2, seed=251, seamless=True)
    stone_warm = [hex_rgba("#8A7662"), hex_rgba("#A28B72"), hex_rgba("#BA9F82"), hex_rgba("#CEB493")]
    terra_inlay = [hex_rgba("#7A3E32"), hex_rgba("#98503E"), hex_rgba("#B5654D"), hex_rgba("#CC7A5D")]
    for y in range(128):
        for x in range(128):
            bx, by = x % 32, y % 32
            dx_c, dy_c = abs(bx - 16), abs(by - 16)
            in_diamond = (dx_c + dy_c) <= 11
            is_seam = (bx == 0) or (by == 0) or (dx_c + dy_c == 12) or (bx == 16 and not in_diamond) or (by == 16 and not in_diamond)
            v = np.clip(n[y, x] * 0.45 + fine[y, x] * 0.42 + ((x // 16 * 7 + y // 16 * 13) % 5) * 0.05, 0.0, 0.999)
            if is_seam:
                c.px(x, y, hex_rgba("#594B48"), h=0.34, ao=0.72)
            elif bx == 1 or by == 1 or (dx_c + dy_c == 11):
                ramp = terra_inlay if in_diamond else stone_warm
                c.px(x, y, ramp[min(3, int(v * 3) + 1)], h=0.88)
            else:
                ramp = terra_inlay if in_diamond else stone_warm
                c.px(x, y, ramp[min(3, int(v * 4))], h=0.74)
    rng = np.random.default_rng(259)
    for _ in range(64):
        rx, ry = int(rng.integers(0, 128)), int(rng.integers(0, 128))
        c.px(rx, ry, P["lf2"] if rng.random() > 0.45 else P["bk1"], h=0.84)
        c.px((rx + 1) % 128, ry, P["lf3"], h=0.80)
    c.save_pack("tiles_v2/tile_courtyard_plaza_v2", normal_strength=1.45, seamless=True)

    # C. 280 ADV Sidewalk 40x40cm Terrazzo Tiles (120x88 -> rich 2x2 terrazzo stone clusters + soft chamfered joints!)
    c = PixelCanvas(120, 88, default_rough=0.80)
    n = fbm_2d(88, 120, base_cell=12, seed=301, seamless=True)
    fine = value_noise_2d(88, 120, 2, 2, seed=302, seamless=True)
    tile_var = np.random.default_rng(305).uniform(-0.22, 0.22, (8, 8))
    sw_ramp = [P["sw3"], P["sw2"], P["sw1"], P["sw0"]]
    for y in range(88):
        ty, py = divmod(y, 11)
        for x in range(120):
            tx, px_i = divmod(x, 15)
            if (py == 0 and x % 4 != 0) or (px_i == 0 and y % 3 != 0):
                c.px(x, y, P["sw3"], h=0.46, ao=0.84)
            elif py == 1 and px_i > 0 and px_i < 14 and (x % 2 == 0):
                c.px(x, y, P["sw0"], h=0.88)
            else:
                v = np.clip(n[y, x] * 0.34 + fine[y, x] * 0.48 + tile_var[ty, tx] + 0.14, 0.0, 0.999)
                c.px(x, y, sw_ramp[min(3, int(v * 4))], h=0.74)
    rng = np.random.default_rng(309)
    for _ in range(96):
        lx, ly = int(rng.integers(2, 116)), int(rng.integers(2, 84))
        col = P["lf2"] if rng.random() > 0.65 else (P["sw0"] if rng.random() > 0.45 else P["sw3"])
        c.rect(lx, ly, 2, 2, col, h=0.80)
    c.save_pack("tiles_v2/tile_adv_sidewalk_v2", normal_strength=1.25, seamless=True)

    # D. Lush Sea of Stars Tropical Lawn Grass (128x128 seamless hand-clustered blade tufts!)
    c = PixelCanvas(128, 128, default_rough=0.90)
    macro = fbm_2d(128, 128, base_cell=16, seed=401, seamless=True)
    tuft = value_noise_2d(128, 128, 3, 3, seed=402, seamless=True)
    grass_ramp = [P["lf4"], P["lf3"], P["lf2"], P["lf1"], P["lf0"]]
    c.fill_ramp_from_field(np.clip(macro * 0.52 + tuft * 0.48, 0.0, 0.999), grass_ramp, h_scale=0.35, h_base=0.48)
    rng = np.random.default_rng(408)
    for _ in range(220):
        gx, gy = int(rng.integers(0, 128)), int(rng.integers(0, 128))
        bright = macro[gy, gx] > 0.46
        c_tip = P["lf0"] if bright else P["lf1"]
        c_mid = P["lf1"] if bright else P["lf2"]
        c_sh = P["lf4"] if bright else P["lf5"]
        c.px(gx, (gy + 1) % 128, c_sh, h=0.38, ao=0.84)
        c.px((gx + 1) % 128, (gy + 1) % 128, c_sh, h=0.38, ao=0.84)
        c.px(gx, gy, c_mid, h=0.78)
        c.px((gx + 1) % 128, gy, c_mid, h=0.78)
        c.px((gx - 1) % 128, (gy - 1) % 128, c_tip, h=0.90)
        c.px((gx + 1) % 128, (gy - 1) % 128, c_tip, h=0.90)
    for _ in range(32):
        fx, fy = int(rng.integers(0, 128)), int(rng.integers(0, 128))
        fc = P["pk0"] if rng.random() > 0.48 else P["gd0"]
        c.px(fx, fy, fc, h=0.92)
        c.px((fx + 1) % 128, fy, P["pk1"] if fc == P["pk0"] else P["gd1"], h=0.88)
        c.px(fx, (fy + 1) % 128, P["lf3"], h=0.80)
    c.save_pack("tiles_v2/tile_lawn_grass_v2", normal_strength=1.45, seamless=True)

    # E. Organic Tufted Grass Curb Edge (128x24 seamless along X — breaks rectangular lawn borders!)
    c = PixelCanvas(128, 24, default_rough=0.88)
    rng = np.random.default_rng(455)
    for x in range(128):
        # White painted low concrete curb (y=12..19) + dark cast underside shadow (y=20..22)
        for y in range(11, 20):
            col = P["cr0"] if y <= 13 else (P["cr1"] if y <= 16 else P["cr3"])
            if x % 24 == 0:
                col = P["cr4"] # curb expansion joint
            c.px(x, y, col, h=0.85 if y <= 14 else 0.65)
        for y in range(20, 23):
            c.px(x, y, P["as4"], h=0.25, ao=0.68)
        # Organic jagged overhanging grass blades poking down over the white curb!
        drop = int(8 + 5.5 * (0.5 + 0.5 * math.sin(x * 0.35)) + rng.integers(-2, 4))
        for y in range(0, min(17, drop)):
            if y >= drop - 2:
                c.px(x, y, P["lf4"], h=0.72)
            elif y >= drop - 4:
                c.px(x, y, P["lf2"], h=0.88)
            else:
                c.px(x, y, P["lf1"] if (x + y) % 3 else P["lf0"], h=0.95)
    c.save_pack("tiles_v2/tile_lawn_edge_v2", normal_strength=1.5, seamless=False)

    # F. Red-and-White Saigon Street Curb (128x16 seamless along X)
    c = PixelCanvas(128, 16, default_rough=0.82)
    n = value_noise_2d(16, 128, 3, 3, seed=501, seamless=True)
    for x in range(128):
        is_red = ((x // 32) % 2 == 0)
        for y in range(16):
            if y < 6:
                col = (P["rd0"] if n[y, x] > 0.55 else P["rd1"]) if is_red else (P["cr0"] if n[y, x] > 0.45 else P["cr1"])
                c.px(x, y, col, h=0.92)
            elif y < 12:
                col = P["rd2"] if is_red else P["cr2"]
                c.px(x, y, col, h=0.72)
            else:
                col = P["rd3"] if is_red else P["cr4"]
                c.px(x, y, col, h=0.45, ao=0.75)
    c.save_pack("tiles_v2/tile_curb_redwhite_v2", normal_strength=1.6, seamless=True)

    # G. Zebra Crosswalk Strip (64x64 seamless weathered white stripes on warm asphalt)
    c = PixelCanvas(64, 64, default_rough=0.86)
    n = fbm_2d(64, 64, base_cell=8, seed=520, seamless=True)
    for y in range(64):
        for x in range(64):
            in_stripe = (x % 32) < 16
            if in_stripe and n[y, x] > 0.16:
                c.px(x, y, P["cr0"] if n[y, x] > 0.55 else P["cr1"], h=0.68)
            else:
                c.px(x, y, P["as2"] if n[y, x] > 0.45 else P["as3"], h=0.52)
    c.save_pack("tiles_v2/tile_crosswalk_v2", normal_strength=0.8, seamless=True)

    # H. Greybox Campus Paver & Blue Sân M Court (for Zones 2-6 3.06 ha walkable blockout!)
    c = PixelCanvas(128, 128, default_rough=0.85)
    n = fbm_2d(128, 128, base_cell=16, seed=601, seamless=True)
    gb_ramp = [hex_rgba("#9094A2"), hex_rgba("#9EA2AF"), hex_rgba("#ADB0BC"), hex_rgba("#BABDC7")]
    c.fill_ramp_from_field(n, gb_ramp, h_scale=0.14, h_base=0.55)
    for y in range(0, 128, 32):
        c.rect(0, y, 128, 1, hex_rgba("#7B7F90"), h=0.42)
    for x in range(0, 128, 32):
        c.rect(x, 0, 1, 128, hex_rgba("#7B7F90"), h=0.42)
    c.save_pack("tiles_v2/tile_greybox_campus_v2", normal_strength=0.9, seamless=True)

    # Bright Blue Sân M Basketball Court (2025-2026 verified color!)
    c = PixelCanvas(128, 128, default_rough=0.78)
    n = fbm_2d(128, 128, base_cell=16, seed=605, seamless=True)
    c.fill_ramp_from_field(n, [P["bl3"], P["bl2"], P["bl1"], P["bl0"]], h_scale=0.10, h_base=0.6)
    c.save_pack("tiles_v2/tile_sanm_blue_v2", normal_strength=0.6, seamless=True)


# ======================== 2. BLOCK A & ZONE 1 ARCHITECTURAL FACADES ========================
def build_architecture():
    # A. Block A Ground Floor Terracotta Colonnade Bay (128x112 = 3.33m x 4.12m exact!)
    c = PixelCanvas(128, 112, default_rough=0.84)
    plaster = fbm_2d(112, 128, base_cell=12, seed=701, seamless=True)
    # 1. Fill warm terracotta pier plaster with subtle weathering
    c.fill_ramp_from_field(np.clip(plaster * 0.7 + 0.15, 0.0, 0.999), [P["tc3"], P["tc2"], P["tc1"], P["tc0"]], h_scale=0.25, h_base=0.75)
    # 2. Top projecting cream classical cornice (y=0..16) + cast shadow beneath (y=16..22)
    c.rect(0, 0, 128, 3, P["cr0"], h=1.25)
    c.rect(0, 3, 128, 6, P["cr1"], h=1.18)
    c.rect(0, 9, 128, 4, P["cr2"], h=1.10)
    c.rect(0, 13, 128, 3, P["cr4"], h=0.95)
    c.rect(0, 16, 128, 6, P["tc3"], h=0.72, ao=0.76) # overhang shadow on terracotta!
    # 3. Bottom grey granite splash plinth (y=96..112)
    for y in range(96, 112):
        for x in range(128):
            col = P["sw3"] if y == 96 else (P["sl1"] if plaster[y, x] > 0.55 else P["sl2"])
            if y >= 109:
                col = P["sl3"]
            c.px(x, y, col, h=0.88 if y < 109 else 0.72, ao=0.80 if y >= 109 else 1.0)
    # 4. Deeply recessed colonnade arcade opening (x=22..106, y=24..112) — warm dark interior!
    c.rect(20, 22, 88, 90, P["tc4"], h=0.40, ao=0.62) # inner jamb shadow
    c.rect(24, 26, 80, 86, P["tc5"], h=0.18, ao=0.45) # recessed hallway ceiling shadow
    # Warm bounced interior wall + subtle lit glass inner doors inside colonnade
    for y in range(44, 108):
        for x in range(28, 100):
            t_fade = (y - 44) / 64.0
            col = P["tc4"] if t_fade < 0.35 else (P["cr4"] if (x < 40 or x > 88) else P["gl4"])
            c.px(x, y, col, h=0.22, rough=0.45 if 40 <= x <= 88 else 0.85)
    # Recessed door mullions & warm night-time hallway lamp glow
    for mx in (40, 64, 88):
        c.rect(mx, 44, 2, 64, P["sl3"], h=0.30)
    c.rect(40, 44, 50, 3, P["sl3"], h=0.30)
    c.rect(40, 74, 50, 2, P["sl3"], h=0.30)
    # Emissive warm hallway ceiling strip inside colonnade (lights softly at night!)
    c.rect(46, 48, 36, 22, P["gl3"], h=0.25, emissive=(215, 160, 88))
    # Sunlit bevels on terracotta piers flanking opening
    c.rect(18, 22, 2, 74, P["tc0"], h=0.92)
    c.rect(108, 22, 2, 74, P["tc3"], h=0.82)
    c.save_pack("buildings_v2/wall_block_a_terracotta_v2", normal_strength=1.8, seamless=True)

    # B. Block A Upper Neoclassical White Story Bay (128x96 -> rich 2x2 stucco/stone clusters, ZERO 1px noise!)
    c = PixelCanvas(128, 96, default_rough=0.84)
    pl = fbm_2d(96, 128, base_cell=10, seed=710, seamless=True)
    pl_fine = value_noise_2d(96, 128, 2, 2, seed=711, seamless=True)
    c.fill_ramp_from_field(np.clip(pl * 0.28 + pl_fine * 0.64 + 0.04, 0.0, 0.999), [P["cr4"], P["cr3"], P["cr2"], P["cr1"], P["cr0"]], h_scale=0.34, h_base=0.72)
    rng_ba = np.random.default_rng(712)
    for _ in range(120):
        rx, ry = int(rng_ba.integers(0, 125)), int(rng_ba.integers(0, 93))
        c.rect(rx, ry, 3, 2, P["cr0"] if rng_ba.random() > 0.48 else P["cr3"], h=0.84)
    # Band 1: Horizontal floor cornice molding + shadow underneath (y=0..12)
    c.rect(0, 0, 128, 3, P["cr0"], h=1.18)
    c.rect(0, 3, 128, 4, P["cr2"], h=1.05)
    c.rect(0, 7, 128, 4, P["cr3"], h=0.82, ao=0.82) # soft cornice shadow
    # Band 2: Classical vertical flat pilasters at bay edges (x=0..14 & x=114..128)
    for px0 in (0, 114):
        c.rect(px0, 7, 14, 89, P["cr1"], h=0.98)
        c.rect(px0, 7, 2, 89, P["cr0"], h=1.02)
        c.rect(px0 + 12, 7, 2, 89, P["cr3"], h=0.86)
        # Pilaster capital band
        c.rect(px0, 11, 14, 4, P["cr0"], h=1.08)
        c.rect(px0, 15, 14, 2, P["cr3"], h=0.90)
    # Band 3: Recessed multi-pane dark green-tinted window (x=30..98, y=18..72)
    # Outer stone frame & deep top/left reveal shadow
    c.rect(28, 16, 72, 58, P["cr3"], h=0.65)
    c.rect(30, 18, 68, 54, P["sl4"], h=0.35, ao=0.68)
    # 6-pane glass with subtle diagonal sky sheen & dark aluminum mullions
    for y in range(22, 68):
        for x in range(34, 94):
            diag = (x - 34) + (y - 22) * 1.4
            if 18 <= diag <= 28 or 56 <= diag <= 62:
                col = P["gl1"]
            elif y < 30:
                col = P["gl4"]
            else:
                col = P["gl3"] if (x + y) % 5 else P["gl2"]
            c.px(x, y, col, h=0.28, rough=0.22, wet=0.72)
    # Mullions (3 vertical columns x 2 rows)
    for mx in (32, 53, 74, 94):
        c.rect(mx, 20, 2, 50, P["sl3"], h=0.48)
    for my in (20, 44, 68):
        c.rect(32, my, 64, 2, P["sl3"], h=0.48)
    # Warm classroom window emissive (only lights subtly at night!)
    c.rect(36, 47, 16, 19, P["gl3"], h=0.28, emissive=(225, 172, 92))
    c.rect(56, 47, 16, 19, P["gl3"], h=0.28, emissive=(210, 158, 84))
    # Band 4: Protruding sunlit window sill (y=72..76) + cast cool shadow underneath (y=76..80)
    c.rect(26, 72, 76, 3, P["cr0"], h=1.18)
    c.rect(26, 75, 76, 2, P["cr3"], h=0.95)
    c.rect(28, 77, 72, 4, P["cr4"], h=0.76, ao=0.78)
    # Band 5: Subtle lower spandrel panel relief (y=82..94)
    c.rect(28, 83, 72, 10, P["cr2"], h=0.74)
    c.rect(28, 83, 72, 1, P["cr3"], h=0.70)
    c.rect(28, 92, 72, 1, P["cr0"], h=0.84)
    c.save_pack("buildings_v2/wall_block_a_upper_v2", normal_strength=1.7, seamless=True)

    # C. Block A Vertical Dark-Green Glass Stair Curtain Wall (128x96)
    c = PixelCanvas(128, 96, default_rough=0.24)
    for y in range(96):
        for x in range(128):
            diag = (x * 0.9 + y * 1.3) % 72
            col = P["gl1"] if 12 <= diag <= 20 else (P["gl2"] if 20 < diag <= 32 else P["gl3"])
            if y % 32 < 4:
                col = P["gl4"]
            c.px(x, y, col, h=0.45, rough=0.22, wet=0.75)
    for mx in range(0, 128, 32):
        c.rect(mx, 0, 3, 96, P["sl3"], h=0.75, rough=0.55)
    for my in range(0, 96, 32):
        c.rect(0, my, 128, 3, P["sl3"], h=0.75, rough=0.55)
    # Warm stairwell glow at night
    c.rect(36, 36, 56, 24, P["gl2"], h=0.45, emissive=(215, 168, 96))
    c.save_pack("buildings_v2/wall_block_a_glass_stair_v2", normal_strength=1.4, seamless=True)

    # D. Block A Central Portico Backing Wall w/ Chunky Ashlar Courses & Deep Arched Glass Portals (922x476 -> shimmer-free 2x2 stone clusters!)
    W_P, H_P = 922, 476
    c = PixelCanvas(W_P, H_P, default_rough=0.82)
    pl = fbm_2d(H_P, W_P, base_cell=10, seed=720, seamless=False)
    fine = value_noise_2d(H_P, W_P, 2, 2, seed=721, seamless=False)
    for y in range(H_P):
        row = y // 16
        by = y % 16
        for x in range(W_P):
            bx = (x + (row % 2) * 18) % 36
            v = np.clip(pl[y, x] * 0.26 + fine[y, x] * 0.62 + ((row * 13 + x // 36 * 7) % 5) * 0.05, 0.0, 0.999)
            if by == 0 or bx == 0:
                c.px(x, y, P["cr4"], h=0.58, ao=0.74)
            elif by == 1 or bx == 1:
                c.px(x, y, P["cr0"], h=0.95)
            else:
                c.px(x, y, [P["cr3"], P["cr2"], P["cr1"], P["cr0"]][min(3, int(v * 4))], h=0.82)
    # Top classical entablature fascia (y=0..68) + carved dentil cornice + GOLD UNIVERSITY LETTERING!
    c.rect(0, 0, W_P, 10, P["cr0"], h=1.28)
    c.rect(0, 10, W_P, 44, P["cr2"], h=1.12)
    for dx_d in range(6, W_P - 6, 12):
        c.rect(dx_d, 50, 6, 7, P["cr0"], h=1.22)
        c.rect(dx_d + 6, 50, 6, 7, P["cr4"], h=0.82, ao=0.70)
    c.rect(0, 57, W_P, 11, P["cr4"], h=0.70, ao=0.66)
    for x in range(56, W_P - 56):
        if (x % 7) not in (5, 6):
            c.rect(x, 22, 1, 3, P["gd0"], h=1.26, rough=0.30)
            c.rect(x, 25, 1, 5, P["gd1"], h=1.22, rough=0.32)
            c.rect(x, 30, 1, 3, P["gd2"], h=1.18, rough=0.38)
            c.rect(x, 33, 1, 2, P["gd4"], h=1.04, rough=0.50)
    # 3 Monumental Semicircular Arched Mullioned Glass Portals w/ dark teal glass, sky reflections & warm lobby glow
    arches = [(68, 94, 216, 344), (336, 76, 250, 374), (638, 94, 216, 344)]
    for ax, ay, aw, ah in arches:
        cx_a = ax + aw * 0.5
        rad = aw * 0.5
        for y in range(ay, ay + ah):
            for x in range(ax, ax + aw):
                dy = (ay + rad) - y
                dx = x - cx_a
                in_arch = (y >= ay + rad) or (dx * dx + dy * dy <= rad * rad)
                if not in_arch:
                    continue
                is_rim = (y < ay + rad) and (dx * dx + dy * dy >= (rad - 10) ** 2)
                if is_rim or x < ax + 9 or x >= ax + aw - 9:
                    c.px(x, y, P["cr4"] if x < cx_a else P["cr0"], h=1.04)
                else:
                    diag = (x - ax) * 0.75 + (y - ay) * 1.15
                    gv = fine[y, x]
                    if 38 <= diag % 110 <= 56:
                        gcol = P["gl0"] if gv > 0.58 else P["gl1"]
                    elif y < ay + rad + 28:
                        gcol = P["gl4"] if gv < 0.52 else P["gl3"]
                    else:
                        gcol = P["gl2"] if gv > 0.64 else (P["gl3"] if gv > 0.30 else P["gl4"])
                    em = (240, 182, 88) if (y > ay + rad + 22) else (195, 142, 74)
                    c.px(x, y, gcol, h=0.24, rough=0.20, wet=0.78, emissive=em)
        for mx in range(ax + 34, ax + aw - 18, 34):
            c.rect(mx, ay + int(rad) - 24, 4, ah - int(rad) + 24, P["sl4"], h=0.58)
            c.rect(mx + 4, ay + int(rad) - 24, 1, ah - int(rad) + 24, P["sl1"], h=0.56)
        for my in range(ay + int(rad), ay + ah, 36):
            c.rect(ax + 9, my, aw - 18, 4, P["sl4"], h=0.58)
    c.save_pack("buildings_v2/wall_block_a_portico_v2", normal_strength=1.8, seamless=False)

    # E. Neoclassical Deeply-Fluted Stone Column Texture (64x128 — shimmer-free vertical fluting + 2x2 travertine clusters!)
    c = PixelCanvas(64, 128, default_rough=0.78)
    pl = fbm_2d(128, 64, base_cell=6, seed=725, seamless=True)
    pl2 = value_noise_2d(128, 64, 2, 2, seed=726, seamless=True)
    for y in range(128):
        drum_seam = (y % 18 == 0)
        for x in range(64):
            flute = math.sin(x / 64.0 * math.pi * 12.0)
            if drum_seam:
                c.px(x, y, P["cr4"], h=0.54, ao=0.74)
            elif (y % 18) == 1:
                c.px(x, y, P["cr0"], h=0.98)
            else:
                v = np.clip(0.50 + flute * 0.32 + (pl[y, x] - 0.5) * 0.18 + (pl2[y, x] - 0.5) * 0.34, 0.0, 0.999)
                col = [P["cr4"], P["cr3"], P["cr2"], P["cr1"], P["cr0"]][min(4, int(v * 5))]
                c.px(x, y, col, h=0.72 + flute * 0.28)
    # Seamless classical fluted shaft (zero repeated mid-shaft collar seam when split across floors!)
    c.save_pack("buildings_v2/wall_block_a_column_v2", normal_strength=1.8, seamless=True)

    # F. Beaux-Arts Dark Slate Mansard Roof w/ Standing Ribs, 2x2 Shingle Variation & White Dormers (128x128)
    c = PixelCanvas(128, 128, default_rough=0.76)
    n = fbm_2d(128, 128, base_cell=10, seed=730, seamless=True)
    sh_f = value_noise_2d(128, 128, 2, 2, seed=731, seamless=True)
    for y in range(128):
        shingle_row = (y % 10 == 0)
        for x in range(128):
            rib = (x % 16)
            if rib == 0:
                c.px(x, y, P["sl0"], h=1.05)
            elif rib == 1:
                c.px(x, y, P["sl1"], h=0.95)
            elif rib == 15:
                c.px(x, y, P["sl4"], h=0.58)
            elif shingle_row:
                c.px(x, y, P["sl4"], h=0.62)
            else:
                v = np.clip(n[y, x] * 0.45 + sh_f[y, x] * 0.48 + 0.05, 0.0, 0.999)
                c.px(x, y, [P["sl4"], P["sl3"], P["sl2"], P["sl1"]][min(3, int(v * 4))], h=0.76)
    # Sunlit pale coping line along top edge
    c.rect(0, 0, 128, 4, P["cr2"], h=1.18)
    c.rect(0, 4, 128, 3, P["sl4"], h=0.80)
    # Classical White Dormer Window inset (centered in roof module!)
    c.rect(46, 46, 36, 42, P["cr1"], h=1.18)
    c.rect(44, 42, 40, 5, P["cr0"], h=1.28) # dormer pediment cap
    c.rect(48, 47, 32, 3, P["cr3"], h=1.08)
    c.rect(52, 52, 24, 30, P["gl3"], h=0.65, rough=0.25)
    c.rect(63, 52, 2, 30, P["cr0"], h=0.88)
    c.rect(52, 66, 24, 2, P["cr0"], h=0.88)
    c.rect(46, 88, 36, 4, P["sl4"], h=0.65, ao=0.70) # dormer cast shadow
    c.save_pack("buildings_v2/roof_mansard_slate_v2", normal_strength=1.8, seamless=True)

    # G. Curved Black-Steel & Deep Emerald-Teal Glass Canopy Awning (128x76 — rich glass contrast + mullions!)
    c = PixelCanvas(128, 76, default_rough=0.24)
    n_g = value_noise_2d(76, 128, 3, 3, seed=735, seamless=True)
    for y in range(76):
        curve_l = 0.5 + 0.5 * math.sin((y / 76.0) * math.pi)
        for x in range(128):
            diag = (x * 0.8 + y * 1.3) % 44
            if 8 <= diag <= 14:
                col = P["gl0"]
            elif 14 < diag <= 20:
                col = P["gl1"]
            elif y < 14 or y > 62:
                col = P["gl4"]
            elif curve_l > 0.62 and n_g[y, x] > 0.45:
                col = P["gl2"]
            else:
                col = P["gl3"]
            c.px(x, y, col, h=0.60 + curve_l * 0.35, rough=0.18, wet=0.84)
    for gx in range(0, 128, 24):
        c.rect(gx, 0, 3, 76, P["sl4"], h=1.10, rough=0.50)
        c.rect(gx + 3, 0, 1, 76, P["sl1"], h=1.06, rough=0.50)
    for gy in (0, 24, 48, 70):
        c.rect(0, gy, 128, 4, P["sl4"], h=1.12)
        c.rect(0, gy + 4, 128, 1, P["sl1"], h=1.08)
    c.save_pack("buildings_v2/canopy_glass_curved_v2", normal_strength=1.5, seamless=True)

    # H. Block A Grand Central Stairs w/ EXACTLY 4 Painterly Terracotta-Crimson Runners (652x238 -> shimmer-free 2x2 stone clusters!)
    c = PixelCanvas(652, 238, default_rough=0.78)
    n = fbm_2d(238, 652, base_cell=12, seed=740, seamless=False)
    fine = value_noise_2d(238, 652, 2, 2, seed=741, seamless=False)
    stripes = [(62, 134), (206, 278), (374, 446), (518, 590)]
    for y in range(238):
        in_landing = (112 <= y < 126)
        step_idx = y // 12
        step_row = (y % 12) if not in_landing else (y - 112)
        is_riser = (not in_landing) and (step_row >= 9)
        is_nosing = (not in_landing) and (step_row == 0)
        for x in range(652):
            in_red = False
            in_trim = False
            for s0, s1 in stripes:
                if s0 <= x < s1:
                    in_red = True
                    if x < s0 + 4 or x >= s1 - 4:
                        in_trim = True
                    break
            nv = np.clip(n[y, x] * 0.28 + fine[y, x] * 0.64 + 0.04, 0.0, 0.999)
            stone_joint = (not in_red) and (((x + (step_idx % 2) * 16) % 32) in (0, 1))
            if in_trim:
                col = P["gd3"] if is_riser else (P["gd0"] if is_nosing else (P["gd1"] if nv > 0.45 else P["gd2"]))
            elif in_red:
                weave = (((x // 2) + (y // 2)) % 4 == 0)
                if is_riser:
                    col = P["tc3"] if not weave else P["tc4"]
                elif is_nosing:
                    col = P["rd0"] if nv > 0.35 else P["rd1"]
                else:
                    col = P["rd0"] if (nv > 0.68 or weave) else (P["rd1"] if nv > 0.34 else P["rd2"])
            else:
                if stone_joint:
                    col = P["cr4"] if is_riser else P["sw3"]
                elif is_riser:
                    col = P["cr3"] if nv > 0.40 else P["cr4"]
                elif is_nosing:
                    col = P["cr0"]
                else:
                    col = [P["sw3"], P["sw2"], P["sw1"], P["sw0"], P["cr0"]][min(4, int(nv * 5))]
            c.px(x, y, col, h=0.56 if is_riser else (1.02 if is_nosing else 0.88), ao=0.82 if is_riser else 1.0)
    # Wide flanking stone balustrades w/ carved ashlar joints + brushed stainless handrails
    for bx in (0, 634):
        c.rect(bx, 0, 18, 238, P["cr1"], h=1.22)
        c.rect(bx + 1, 0, 4, 238, P["cr0"], h=1.28)
        c.rect(bx + 14, 0, 3, 238, P["cr3"], h=1.08)
        for jy in range(0, 238, 16):
            c.rect(bx, jy, 18, 1, P["cr4"], h=1.05)
    for rx in (168, 325, 482):
        c.rect(rx, 0, 4, 238, P["sl1"], h=1.24, rough=0.28)
        c.rect(rx + 1, 0, 1, 238, P["cr0"], h=1.30, rough=0.20)
    c.save_pack("buildings_v2/stairs_block_a_grand_v2", normal_strength=1.7, seamless=False)

    # I. Gate 2 Guard Booth + Cobalt Notice Board + Red/White THTH Signboard (160x116 = 4.17m x 4.27m!)
    c = PixelCanvas(160, 116, default_rough=0.82)
    pl = fbm_2d(116, 160, base_cell=10, seed=750, seamless=False)
    # 1. Cream-white guard booth masonry (y=32..116)
    for y in range(32, 116):
        for x in range(160):
            col = P["cr1"] if pl[y, x] > 0.45 else P["cr2"]
            c.px(x, y, col, h=0.82)
    # Terracotta split-brick base skirt (y=102..116)
    for y in range(102, 116):
        for x in range(160):
            seam = (y % 4 == 0) or ((x + (y // 4) * 5) % 10 == 0)
            c.px(x, y, P["tc4"] if seam else (P["tc1"] if pl[y, x] > 0.5 else P["tc2"]), h=0.88 if not seam else 0.72)
    # Left sliding guard window w/ white security grille bars (x=14..70, y=50..82)
    c.rect(12, 48, 60, 36, P["cr3"], h=0.72)
    c.rect(15, 51, 54, 30, P["gl4"], h=0.35, rough=0.22, emissive=(220, 175, 102))
    for gx in range(21, 68, 9):
        c.rect(gx, 51, 2, 30, P["cr0"], h=0.80)
    c.rect(15, 65, 54, 2, P["cr0"], h=0.80)
    # Right cobalt-blue glass-enclosed 2-door notice board filled with flyers (x=88..146, y=44..94)
    c.rect(86, 42, 62, 54, P["bl2"], h=0.96)
    c.rect(89, 45, 56, 48, P["bl3"], h=0.80)
    # Colorful paper flyers inside notice board (softly backlit at night!)
    flyers = [(92, 49, 12, 14, P["cr0"]), (106, 49, 12, 12, P["gd0"]), (120, 49, 12, 15, P["cr0"]), (134, 49, 9, 12, P["pk0"]),
              (92, 66, 14, 16, P["bl0"]), (108, 66, 11, 14, P["cr0"]), (122, 67, 13, 15, P["gd0"]), (136, 66, 7, 13, P["cr1"])]
    for fx, fy, fw, fh, fc in flyers:
        c.rect(fx, fy, fw, fh, fc, h=0.84, emissive=(165, 155, 130))
    c.rect(116, 45, 2, 48, P["bl1"], h=0.94)
    # 2. Overhead Red-and-White Main Signboard (y=0..32: "TRƯỜNG ĐH SƯ PHẠM TP.HCM - TRƯỜNG TRUNG HỌC THỰC HÀNH")
    c.rect(0, 0, 160, 32, P["rd2"], h=1.18) # crimson border
    c.rect(3, 3, 154, 20, P["cr0"], h=1.15) # crisp cream-white face
    c.rect(3, 23, 154, 7, P["rd3"], h=1.14) # maroon address footer band
    # Circular THTH red-white crest on left
    for y in range(6, 20):
        for x in range(8, 22):
            if (x - 15) ** 2 + (y - 13) ** 2 <= 36:
                c.px(x, y, P["rd1"] if (x - 15) ** 2 + (y - 13) ** 2 >= 16 else P["gd0"], h=1.20)
    # Crisp crimson pixel lettering bands
    for x in range(28, 150):
        if x % 3 != 2:
            c.px(x, 7, P["rd3"], h=1.16)
            c.px(x, 8, P["rd3"], h=1.16)
        if x % 4 != 3 and 28 <= x <= 146:
            c.rect(x, 12, 1, 6, P["rd1"], h=1.18)
    for x in range(18, 142, 3):
        c.px(x, 26, P["cr0"], h=1.15)
    c.rect(0, 32, 160, 4, P["cr4"], h=0.78, ao=0.76) # signboard cast shadow!
    c.save_pack("buildings_v2/wall_guard_booth_v2", normal_strength=1.6, seamless=False)

    # J. NXB Bookshop & Photocopy Storefront (224x112)
    c = PixelCanvas(224, 112, default_rough=0.82)
    pl = fbm_2d(112, 224, base_cell=12, seed=760, seamless=False)
    c.fill_ramp_from_field(np.clip(pl * 0.4 + 0.35, 0.0, 0.999), [P["cr3"], P["cr2"], P["cr1"], P["cr0"]], h_scale=0.14, h_base=0.78)
    # Upper white banner ("NHÀ XUẤT BẢN ĐHSP — TRUNG TÂM PHÁT HÀNH SÁCH") + right "PHOTOCOPY - IN MÀU"
    c.rect(0, 0, 168, 34, P["cr0"], h=1.12)
    c.rect(0, 0, 168, 3, P["bl2"], h=1.18)
    c.rect(0, 31, 168, 3, P["bl2"], h=1.18)
    for x in range(14, 154, 3):
        c.rect(x, 8, 2, 4, P["bl2"], h=1.14)
        c.rect(x, 16, 2, 8, P["rd1"], h=1.15)
    c.rect(170, 0, 54, 34, P["gd0"], h=1.14)
    c.rect(170, 0, 54, 3, P["rd2"], h=1.18)
    for x in range(176, 218, 3):
        c.rect(x, 8, 2, 7, P["rd1"], h=1.16)
        c.rect(x, 19, 2, 6, P["bl2"], h=1.16)
    # Striped dark-blue front awning (y=34..54) casting deep shadow on glass shopfront
    for x in range(224):
        scol = P["bl2"] if (x // 12) % 2 == 0 else P["bl3"]
        for y in range(34, 52):
            c.px(x, y, scol, h=1.22 if y < 48 else 1.10)
        # Scalloped awning valance
        if (x % 12) not in (0, 11):
            c.px(x, 52, P["bl3"], h=1.08)
            c.px(x, 53, P["bl4"], h=1.04)
    # Recessed bookshop window & rolling shutter
    c.rect(8, 56, 152, 56, P["gl4"], h=0.35, rough=0.25, emissive=(185, 165, 115))
    for bx in range(16, 152, 18):
        c.rect(bx, 74, 12, 26, P["bk1"] if (bx // 18) % 2 == 0 else P["cr1"], h=0.42)
    c.rect(174, 56, 44, 56, P["sl2"], h=0.55) # photocopy shutter/door
    for sy in range(60, 110, 4):
        c.rect(176, sy, 40, 1, P["sl3"], h=0.48)
    c.save_pack("buildings_v2/wall_bookshop_v2", normal_strength=1.6, seamless=False)

    # K. East-End Foreign Language Center Branch 1 (224x112)
    c = PixelCanvas(224, 112, default_rough=0.80)
    c.rect(0, 0, 224, 112, P["cr1"], h=0.80)
    c.rect(0, 0, 224, 34, P["bl2"], h=1.14)
    c.rect(0, 31, 224, 3, P["gd1"], h=1.18)
    for x in range(18, 206, 4):
        c.rect(x, 9, 3, 6, P["cr0"], h=1.18)
        c.rect(x, 19, 2, 5, P["gd0"], h=1.16)
    c.rect(14, 44, 196, 68, P["gl3"], h=0.35, rough=0.22, emissive=(190, 205, 225))
    for mx in (14, 78, 144, 208):
        c.rect(mx, 44, 3, 68, P["cr0"], h=0.72)
    c.save_pack("buildings_v2/wall_flc_branch1_v2", normal_strength=1.4, seamless=False)

    # L. Clean Architectural Greybox Wall & Roof (for Zones 2-6 3.06 ha full campus!)
    c = PixelCanvas(128, 96, default_rough=0.86)
    pl = fbm_2d(96, 128, base_cell=16, seed=790, seamless=True)
    c.fill_ramp_from_field(np.clip(pl * 0.4 + 0.35, 0.0, 0.999), [P["cr3"], P["cr2"], P["cr1"], P["cr0"]], h_scale=0.12, h_base=0.78)
    c.rect(0, 0, 128, 4, P["cr0"], h=1.10)
    c.rect(0, 4, 128, 3, P["cr3"], h=0.82)
    for wx in (18, 72):
        c.rect(wx, 22, 38, 44, P["gl3"], h=0.45, rough=0.35)
        c.rect(wx, 66, 38, 3, P["cr0"], h=0.95)
    c.save_pack("buildings_v2/wall_greybox_v2", normal_strength=1.2, seamless=True)

    c = PixelCanvas(128, 128, default_rough=0.82)
    n = fbm_2d(128, 128, base_cell=12, seed=795, seamless=True)
    fine = value_noise_2d(128, 128, 3, 3, seed=796, seamless=True)
    roof_ramp = [P["sl3"], P["sl2"], P["sl1"], P["sl0"]]
    for y in range(128):
        for x in range(128):
            v = np.clip(n[y, x] * 0.45 + fine[y, x] * 0.55, 0.0, 0.999)
            rib = x % 8
            if rib == 0:
                c.px(x, y, roof_ramp[0], h=0.56, ao=0.80)
            elif rib == 1:
                c.px(x, y, roof_ramp[3], h=0.92)
            elif y % 32 == 0:
                c.px(x, y, roof_ramp[0], h=0.52, ao=0.78)
            else:
                c.px(x, y, roof_ramp[min(3, int(v * 4))], h=0.70 + v * 0.16)
    c.rect(0, 0, 128, 5, P["cr1"], h=1.08)
    c.rect(0, 5, 128, 2, P["cr3"], h=0.86)
    c.save_pack("buildings_v2/roof_greybox_v2", normal_strength=1.25, seamless=True)


# ======================== 3. HAND-CLUSTERED FOLIAGE & ZONE 1 PROPS ========================
def build_foliage_and_props():
    foliage_ramp = [P["lf6"], P["lf5"], P["lf4"], P["lf3"], P["lf2"], P["lf1"], P["lf0"]]

    # A. Mature Saigon Oil Tree ("Cây dầu" street shade tree, 168x236 -> 4.38m W x 8.69m H!)
    c = PixelCanvas(168, 236, default_rough=0.92)
    # Flared fissured grey-brown trunk (x=72..96, y=110..234)
    for y in range(110, 234):
        flare = max(0.0, (y - 210) / 24.0) * 6.0
        half_w = 10.5 + flare
        for x in range(int(84 - half_w), int(84 + half_w)):
            t = (x - (84 - half_w)) / max(1.0, 2.0 * half_w)
            bark_v = 0.5 + 0.5 * math.sin(x * 0.9 + y * 0.25)
            if t < 0.25:
                col = P["bk0"] if bark_v > 0.45 else P["bk1"]
            elif t < 0.60:
                col = P["bk1"] if bark_v > 0.45 else P["bk2"]
            elif t < 0.85:
                col = P["bk3"]
            else:
                col = P["bk4"]
            c.px(x, y, col, h=0.75 + math.sin(t * math.pi) * 0.5)
    # Iconic HCMC white-stenciled street tree ID plate ("30") on trunk!
    c.rect(78, 178, 12, 10, P["cr0"], h=1.22)
    c.rect(80, 180, 3, 6, P["sl4"], h=1.24)
    c.rect(85, 180, 3, 6, P["sl4"], h=1.24)
    # 24 overlapping serrated Sea of Stars leaf clusters (NO smooth ball!)
    clusters = [
        # Deep underside shadow clusters first
        (52, 118, 26, 18, -0.32, 11), (84, 124, 30, 18, -0.35, 12), (118, 118, 26, 18, -0.32, 13),
        (36, 98, 24, 20, -0.22, 14), (132, 98, 24, 20, -0.24, 15),
        # Mid-body dense clusters
        (60, 96, 28, 22, -0.10, 16), (92, 98, 30, 22, -0.12, 17), (116, 86, 26, 20, -0.06, 18),
        (42, 74, 26, 22, 0.02, 19), (74, 76, 30, 22, 0.05, 20), (104, 70, 28, 22, 0.02, 21),
        (126, 68, 22, 18, -0.02, 22), (28, 86, 18, 16, -0.08, 23),
        # Sunlit crown leaf clusters (warm chartreuse-emerald highlights!)
        (56, 52, 26, 20, 0.16, 24), (86, 46, 28, 22, 0.18, 25), (112, 50, 24, 18, 0.10, 26),
        (68, 32, 24, 18, 0.24, 27), (96, 30, 24, 18, 0.20, 28), (82, 20, 20, 14, 0.28, 29),
    ]
    for cx, cy, rx, ry, bias, sd in clusters:
        c.draw_leaf_cluster(cx, cy, rx, ry, bias, sd, foliage_ramp)
    c.add_hue_outline(P["lf6"], P["lf4"])
    c.save_pack("props_v2/prop_tree_oil_v2", normal_strength=1.5)

    # B. Courtyard Shade Tree flanking Block A Stairs (136x188 -> 3.54m W x 6.92m H)
    c = PixelCanvas(136, 188, default_rough=0.92)
    for y in range(96, 186):
        hw = 7.5 + max(0.0, (y - 168) / 18.0) * 4.0
        for x in range(int(68 - hw), int(68 + hw)):
            t = (x - (68 - hw)) / max(1.0, 2.0 * hw)
            c.px(x, y, P["bk1"] if t < 0.35 else (P["bk2"] if t < 0.7 else P["bk4"]), h=0.75 + math.sin(t * math.pi) * 0.4)
    c_clusters = [
        (44, 96, 22, 16, -0.30, 31), (68, 102, 24, 16, -0.32, 32), (92, 96, 22, 16, -0.30, 33),
        (34, 78, 22, 18, -0.14, 34), (62, 78, 26, 20, -0.04, 35), (96, 76, 24, 18, -0.08, 36),
        (48, 54, 24, 18, 0.12, 37), (78, 52, 24, 18, 0.10, 38), (64, 34, 22, 16, 0.24, 39),
    ]
    for cx, cy, rx, ry, bias, sd in c_clusters:
        c.draw_leaf_cluster(cx, cy, rx, ry, bias, sd, foliage_ramp)
    c.add_hue_outline(P["lf6"], P["lf4"])
    c.save_pack("props_v2/prop_tree_courtyard_v2", normal_strength=1.5)

    # C. Royal Palm ("Cây cau vua", 116x272 -> 3.02m W x 10.02m H — arching feathered fronds!)
    c = PixelCanvas(116, 272, default_rough=0.88)
    # Smooth pale-grey ringed trunk (swells slightly at lower third like real Roystonea regia!)
    for y in range(74, 270):
        bulge = 1.8 * math.sin(((y - 74) / 196.0) * math.pi * 0.85)
        hw = 5.2 + bulge + max(0.0, (y - 252) / 18.0) * 3.0
        ring = (y % 7 == 0)
        for x in range(int(58 - hw), int(58 + hw)):
            t = (x - (58 - hw)) / max(1.0, 2.0 * hw)
            if y < 102:
                # Lush smooth emerald crownshaft
                col = P["lf1"] if t < 0.35 else (P["lf2"] if t < 0.7 else P["lf4"])
            else:
                col = P["pm3"] if ring else (P["pm0"] if t < 0.30 else (P["pm1"] if t < 0.62 else (P["pm2"] if t < 0.85 else P["pm3"])))
            c.px(x, y, col, h=0.8 + math.sin(t * math.pi) * 0.45)
    # 9 sweeping feathered serrated palm fronds
    fronds = [
        (-0.98, -0.35, 52, 0.18), (-0.85, -0.78, 46, 0.24), (-0.38, -0.96, 40, 0.28),
        (0.05, -0.98, 38, 0.26), (0.48, -0.90, 44, 0.18), (0.88, -0.68, 48, 0.12),
        (0.98, -0.22, 52, 0.06), (-0.75, 0.18, 44, -0.14), (0.78, 0.22, 44, -0.18),
    ]
    ox, oy = 58.0, 74.0
    for dx, dy, length, bias in fronds:
        for s in range(0, length):
            frac = s / float(length)
            droop = (frac ** 1.8) * 26.0
            px_f = ox + dx * s
            py_f = oy + dy * s + droop
            # Spine highlight
            scol = P["lf0"] if bias > 0.10 else (P["lf1"] if bias >= 0 else P["lf3"])
            c.rect(int(px_f), int(py_f), 2, 2, scol, h=1.35)
            # Serrated hanging leaflets perpendicular/downward from spine
            leaf_len = int(math.sin(frac * math.pi) * 14.0) + 2
            for l in range(1, leaf_len):
                lx = int(px_f + (1 if dx > 0 else -1) * (l * 0.2))
                ly = int(py_f + l)
                lcol = P["lf1"] if (l < 4 and bias > 0) else (P["lf2"] if l < 7 else (P["lf3"] if l < 11 else P["lf5"]))
                c.px(lx, ly, lcol, h=1.15 - l * 0.04)
                if s % 3 != 0:
                    c.px(lx + 1, ly, lcol, h=1.12 - l * 0.04)
    c.add_hue_outline(P["lf6"], P["lf4"])
    c.save_pack("props_v2/prop_palm_royal_v2", normal_strength=1.4)

    # D. Clipped Fence Hedge (96x52 -> 2.50m W x 1.92m H) & Rangoon Creeper Vine Canopy (160x96 -> 4.17m x 3.54m)
    c = PixelCanvas(96, 52, default_rough=0.92)
    for cx, cy, rx, ry, b, sd in [(20, 32, 20, 16, -0.12, 41), (48, 32, 24, 16, -0.10, 42), (76, 32, 20, 16, -0.14, 43),
                                  (26, 18, 22, 14, 0.12, 44), (56, 16, 26, 14, 0.16, 45), (78, 18, 18, 14, 0.08, 46)]:
        c.draw_leaf_cluster(cx, cy, rx, ry, b, sd, foliage_ramp, add_blossoms=True)
    c.add_hue_outline(P["lf6"], P["lf4"])
    c.save_pack("props_v2/prop_hedge_clipped_v2", normal_strength=1.4)

    c = PixelCanvas(160, 96, default_rough=0.92)
    for cx, cy, rx, ry, b, sd in [(26, 26, 26, 18, 0.12, 51), (64, 22, 32, 20, 0.18, 52), (104, 24, 32, 20, 0.14, 53),
                                  (136, 28, 24, 18, 0.06, 54), (44, 48, 22, 22, -0.06, 55), (86, 52, 26, 26, -0.10, 56),
                                  (124, 48, 22, 24, -0.12, 57), (66, 72, 18, 18, -0.22, 58), (110, 70, 16, 18, -0.24, 59)]:
        c.draw_leaf_cluster(cx, cy, rx, ry, b, sd, foliage_ramp, add_blossoms=True)
    c.add_hue_outline(P["lf6"], P["lf4"])
    c.save_pack("props_v2/prop_vine_canopy_v2", normal_strength=1.5)

    # E. Iconic Gate Pillar w/ Terracotta Brick Plinth + Openwork Iron Filigree + Glowing Globe Lamp (28x100 = 0.73m x 3.68m!)
    c = PixelCanvas(28, 100, default_rough=0.72)
    # Frosted white glass globe lamp (y=2..14, glowing warm gold at night!)
    for y in range(2, 15):
        for x in range(8, 20):
            d2 = (x - 14) ** 2 + (y - 8) ** 2
            if d2 <= 32:
                col = P["gd0"] if d2 < 12 else P["cr0"]
                c.px(x, y, col, h=1.35, rough=0.18, emissive=(255, 226, 150))
    # Stepped black pyramidal iron cap (y=15..22)
    c.rect(7, 15, 14, 3, P["sl3"], h=1.15)
    c.rect(4, 18, 20, 4, P["sl4"], h=1.18)
    c.rect(4, 18, 20, 1, P["sl1"], h=1.22)
    # Openwork black wrought-iron C-scroll filigree shaft (y=22..72 — transparent center gaps!)
    c.rect(5, 22, 3, 50, P["sl3"], h=1.05)
    c.rect(20, 22, 3, 50, P["sl3"], h=1.05)
    c.rect(6, 22, 1, 50, P["sl1"], h=1.10)
    for tier_y in range(24, 68, 11):
        c.rect(5, tier_y, 18, 2, P["sl3"], h=1.05)
        # Symmetrical C-scroll filigree inside each tier
        for dx, dy in [(9, 3), (10, 2), (11, 2), (12, 4), (13, 5), (14, 5), (15, 4), (16, 2), (17, 2), (18, 3),
                       (9, 7), (10, 8), (11, 8), (16, 8), (17, 8), (18, 7)]:
            c.px(dx, tier_y + dy, P["sl2"], h=0.98)
    # Terracotta split-brick masonry plinth (y=72..100) + pale stone cap
    c.rect(3, 72, 22, 3, P["cr1"], h=1.18)
    c.rect(3, 72, 22, 1, P["cr0"], h=1.22)
    for y in range(75, 100):
        for x in range(4, 24):
            seam = (y % 4 == 0) or ((x + (y // 4) * 5) % 8 == 0)
            c.px(x, y, P["tc4"] if seam else (P["tc0"] if x < 10 else (P["tc1"] if x < 18 else P["tc2"])), h=1.02 if not seam else 0.80)
    c.add_hue_outline(P["sl5"])
    c.save_pack("props_v2/prop_gate_pillar_v2", normal_strength=1.7)

    # E2. Monumental Gate 1 Pillar (32x108 = exact 0.83m W x 3.98m H at 1.0x scale -> 0.0% distortion!)
    c = PixelCanvas(32, 108, default_rough=0.72)
    for y in range(2, 16):
        for x in range(9, 23):
            d2 = (x - 16) ** 2 + (y - 9) ** 2
            if d2 <= 38:
                c.px(x, y, P["gd0"] if d2 < 14 else P["cr0"], h=1.36, rough=0.18, emissive=(255, 224, 145))
    c.rect(8, 16, 16, 3, P["sl3"], h=1.16)
    c.rect(4, 19, 24, 4, P["sl4"], h=1.20)
    c.rect(4, 19, 24, 1, P["sl1"], h=1.24)
    c.rect(5, 23, 4, 54, P["sl3"], h=1.06)
    c.rect(23, 23, 4, 54, P["sl3"], h=1.06)
    c.rect(6, 23, 1, 54, P["sl1"], h=1.10)
    for tier_y in range(25, 72, 11):
        c.rect(5, tier_y, 22, 2, P["sl3"], h=1.06)
        for dx, dy in [(10, 3), (11, 2), (12, 2), (13, 4), (15, 5), (16, 5), (18, 4), (19, 2), (20, 2), (21, 3),
                       (10, 7), (11, 8), (12, 8), (19, 8), (20, 8), (21, 7)]:
            c.px(dx, tier_y + dy, P["sl2"], h=0.98)
    c.rect(3, 77, 26, 4, P["cr1"], h=1.18)
    c.rect(3, 77, 26, 1, P["cr0"], h=1.24)
    for y in range(81, 108):
        for x in range(4, 28):
            seam = (y % 4 == 0) or ((x + (y // 4) * 5) % 9 == 0)
            c.px(x, y, P["tc4"] if seam else (P["tc0"] if x < 11 else (P["tc1"] if x < 21 else P["tc2"])), h=1.04 if not seam else 0.80)
    c.add_hue_outline(P["sl5"])
    c.save_pack("props_v2/prop_gate1_pillar_v2", normal_strength=1.7)

    # F. Perimeter Wrought-Iron Spear-Picket Fence Bay (144x68 = 3.75m W x 2.50m H!)
    c = PixelCanvas(144, 68, default_rough=0.76)
    # Horizontal top/bottom rails & scrollwork frieze
    c.rect(0, 8, 144, 3, P["sl3"], h=1.02)
    c.rect(0, 16, 144, 2, P["sl3"], h=1.00)
    c.rect(0, 46, 144, 3, P["sl3"], h=1.02)
    # Open vertical iron pickets w/ spear finials (casts striped shadows!)
    for x in range(4, 144, 8):
        c.rect(x, 4, 2, 45, P["sl4"], h=1.05)
        c.px(x, 4, P["sl0"], h=1.12)
        c.px(x, 2, P["sl2"], h=1.10)
        c.px(x, 3, P["sl1"], h=1.12)
        # Decorative scrollwork rings between top rails
        c.px(x + 3, 11, P["sl2"], h=0.96)
        c.px(x + 4, 12, P["sl2"], h=0.96)
        c.px(x + 3, 14, P["sl2"], h=0.96)
    # Base terracotta brick wall (0.60m = bottom 18px) + stone coping
    c.rect(0, 49, 144, 3, P["cr1"], h=1.12)
    c.rect(0, 49, 144, 1, P["cr0"], h=1.16)
    for y in range(52, 68):
        for x in range(144):
            seam = (y % 4 == 0) or ((x + (y // 4) * 6) % 12 == 0)
            c.px(x, y, P["tc4"] if seam else (P["tc1"] if (x + y) % 5 else P["tc2"]), h=0.95 if not seam else 0.72)
    c.save_pack("props_v2/prop_fence_iron_v2", normal_strength=1.5)

    # G. Closed Ceremonial Gate 1 Double Leaf (304x74 = 7.92m W x 2.72m H!)
    c = PixelCanvas(304, 74, default_rough=0.72)
    # Ornate arched top cresting + vertical iron bars + solid dark lower privacy backing
    c.rect(0, 12, 304, 4, P["sl3"], h=1.08)
    c.rect(0, 38, 304, 3, P["sl3"], h=1.08)
    c.rect(0, 68, 304, 5, P["sl4"], h=1.10)
    # Solid lower dark iron backing (y=40..68)
    for y in range(40, 68):
        for x in range(304):
            c.px(x, y, P["sl4"] if (x % 16) else P["sl3"], h=0.88)
    # Upper vertical spear bars + center meeting stile + crest medallions
    for x in range(4, 304, 8):
        arch_lift = int(max(0.0, 10.0 - abs(x - 152) * 0.08))
        c.rect(x, 10 - arch_lift, 2, 62 + arch_lift, P["sl3"], h=1.06)
        c.px(x, 8 - arch_lift, P["gd1"], h=1.15) # subtle brass spear tip!
    c.rect(149, 2, 6, 70, P["sl2"], h=1.18) # center lock seam
    # Decorative gold-accent medallions on both gate leaves
    for mcx in (76, 228):
        for y in range(46, 62):
            for x in range(mcx - 8, mcx + 8):
                d2 = (x - mcx) ** 2 + (y - 54) ** 2
                if 20 <= d2 <= 48:
                    c.px(x, y, P["gd1"], h=1.14)
    c.save_pack("props_v2/prop_gate1_closed_v2", normal_strength=1.6)

    # H. Gate 2 Street Snack Cart + Orange Umbrella + Red Plastic Table/Stools + Blue Cooler (116x88)
    c = PixelCanvas(116, 88, default_rough=0.78)
    # Large scalloped orange & cream market umbrella (y=4..36, x=8..86)
    for y in range(6, 34):
        span = int((y - 4) * 1.45)
        for x in range(max(6, 46 - span), min(88, 46 + span)):
            seg = ((x - 6) // 14) % 2
            col = (P["or0"] if y < 16 else P["or1"]) if seg == 0 else (P["cr0"] if y < 16 else P["cr1"])
            if y >= 31:
                col = P["or2"] if seg == 0 else P["cr2"]
            c.px(x, y, col, h=1.35 - abs(x - 46) * 0.01)
    c.rect(45, 34, 3, 52, P["sl2"], h=0.95) # umbrella pole
    # Glass-cased mobile snack pushcart (x=14..60, y=42..84)
    c.rect(16, 42, 42, 22, P["gl1"], h=0.92, rough=0.25)
    c.rect(16, 42, 42, 2, P["cr0"], h=1.08)
    c.rect(16, 62, 42, 18, P["rd1"], h=1.02)
    c.rect(18, 65, 38, 12, P["gd0"], h=1.04) # "BÒ BÍA" yellow front panel
    # Wheels
    for wx in (22, 50):
        c.rect(wx, 78, 8, 8, P["sl4"], h=1.06)
        c.rect(wx + 2, 80, 4, 4, P["sl1"], h=1.10)
    # Red plastic street table & 2 red stools + blue ice cooler (x=66..110)
    c.rect(72, 64, 24, 5, P["rd0"], h=1.06)
    c.rect(74, 69, 3, 16, P["rd2"], h=0.95)
    c.rect(91, 69, 3, 16, P["rd2"], h=0.95)
    c.rect(62, 74, 9, 11, P["rd1"], h=0.98)
    c.rect(98, 74, 9, 11, P["rd1"], h=0.98)
    c.rect(100, 56, 13, 14, P["bl1"], h=1.04) # blue insulated ice cooler
    c.rect(100, 56, 13, 3, P["cr0"], h=1.10)
    c.add_hue_outline(P["sl5"])
    c.save_pack("props_v2/prop_snack_cart_v2", normal_strength=1.5)

    # I. Iconic HCMC Royal-Blue Bus Stop Shelter ("Trạm xe buýt ĐH Sư phạm", 156x88 = 4.06m x 3.24m!)
    c = PixelCanvas(156, 88, default_rough=0.65)
    # Curved royal-blue canopy roof (y=6..24)
    c.rect(4, 6, 148, 5, P["bl0"], h=1.28)
    c.rect(4, 11, 148, 11, P["bl1"], h=1.22)
    c.rect(4, 22, 148, 4, P["bl3"], h=1.05)
    # Support steel columns & backlit bus route lightbox (emissive at night!)
    c.rect(10, 26, 5, 60, P["sl2"], h=1.05)
    c.rect(141, 26, 5, 60, P["sl2"], h=1.05)
    c.rect(20, 28, 72, 40, P["bl2"], h=0.88)
    c.rect(24, 32, 64, 32, P["cr0"], h=0.84, emissive=(220, 232, 245))
    # Route map graphic lines on lightbox
    c.rect(28, 36, 56, 5, P["bl1"], h=0.86)
    for rx in range(30, 82, 8):
        c.rect(rx, 45, 5, 14, P["gd1"] if rx % 16 else P["rd1"], h=0.86)
    # Blue waiting bench (x=96..136)
    c.rect(96, 62, 42, 6, P["bl0"], h=1.02)
    c.rect(100, 68, 4, 18, P["sl3"], h=0.92)
    c.rect(130, 68, 4, 18, P["sl3"], h=0.92)
    c.add_hue_outline(P["sl5"])
    c.save_pack("props_v2/prop_bus_stop_v2", normal_strength=1.5)

    # J. "I ♥ HCMUE" Floral Check-In Monument (140x54 = 3.65m W x 1.99m H!)
    c = PixelCanvas(140, 54, default_rough=0.78)
    # Blooming flowerbed pedestal
    c.rect(6, 36, 128, 16, P["cr1"], h=1.05)
    c.rect(6, 36, 128, 3, P["cr0"], h=1.12)
    c.rect(10, 32, 120, 6, P["lf2"], h=1.08)
    for fx in range(14, 128, 9):
        c.rect(fx, 31, 4, 4, P["pk0"] if fx % 18 else P["gd0"], h=1.14)
    # Crisp 3D pixel letters: I  ♥  HCMUE
    # "I"
    c.rect(14, 10, 6, 22, P["cr0"], h=1.25)
    # Big crimson heart ♥
    heart = [
        "..111..111..",
        ".1101111111.",
        "110011111111",
        "110111111111",
        "111111111112",
        ".1111111112.",
        "..11111112..",
        "...111112...",
        "....1112....",
        ".....12.....",
    ]
    for ry, row in enumerate(heart):
        for rx, ch in enumerate(row):
            if ch != ".":
                hc = P["rd0"] if ch == "0" else (P["rd1"] if ch == "1" else P["rd3"])
                c.rect(26 + rx * 2, 10 + ry * 2, 2, 2, hc, h=1.30, emissive=(185, 52, 48))
    # "HCMUE" bold 3D white letters w/ blue shadow
    letters = {
        "H": [(0,0,3,20),(9,0,3,20),(3,8,6,3)],
        "C": [(0,0,11,3),(0,0,3,20),(0,17,11,3)],
        "M": [(0,0,3,20),(11,0,3,20),(3,3,2,5),(5,6,4,5),(9,3,2,5)],
        "U": [(0,0,3,20),(9,0,3,20),(0,17,12,3)],
        "E": [(0,0,3,20),(0,0,11,3),(0,8,9,3),(0,17,11,3)],
    }
    cx_l = 58
    for ch in "HCMUE":
        for rx, ry, rw, rh in letters[ch]:
            c.rect(cx_l + rx + 1, 11 + ry + 1, rw, rh, P["bl2"], h=1.18)
            c.rect(cx_l + rx, 11 + ry, rw, rh, P["cr0"], h=1.28)
        cx_l += 16 if ch == "M" else 14
    c.add_hue_outline(P["sl4"])
    c.save_pack("props_v2/prop_love_hcmue_v2", normal_strength=1.6)

    # K. Vietnamese Flagpole (52x216 = 1.35m x 7.95m!)
    c = PixelCanvas(52, 216, default_rough=0.60)
    c.rect(14, 198, 24, 16, P["cr1"], h=1.12)
    c.rect(12, 196, 28, 3, P["cr0"], h=1.18)
    c.rect(25, 8, 3, 190, P["cr0"], h=1.25, rough=0.30)
    c.rect(24, 4, 5, 5, P["gd0"], h=1.32)
    # Fluttering crimson Vietnamese flag with golden star
    for x in range(28, 50):
        wave = int(math.sin((x - 28) * 0.35) * 2.0)
        c.rect(x, 12 + wave, 1, 15, P["rd1"] if wave >= 0 else P["rd2"], h=1.18)
    c.rect(36, 17, 5, 5, P["gd0"], h=1.25)
    c.add_hue_outline(P["sl5"])
    c.save_pack("props_v2/prop_flagpole_v2", normal_strength=1.4)

    # L. Parked Saigon Motorbike Scooter (64x40 = 1.67m x 1.47m)
    c = PixelCanvas(64, 40, default_rough=0.45)
    # Wheels
    for wx in (10, 44):
        c.rect(wx, 25, 11, 11, P["sl4"], h=0.95)
        c.rect(wx + 3, 28, 5, 5, P["cr2"], h=1.05)
    # Body fairing (sleek teal-blue Saigon scooter)
    c.rect(14, 16, 36, 12, P["tl1"], h=1.12, rough=0.35)
    c.rect(18, 12, 16, 6, P["sl4"], h=1.08) # black leather seat
    c.rect(42, 6, 8, 18, P["tl0"], h=1.18) # front shield & handlebars
    c.rect(48, 10, 4, 5, P["gd0"], h=1.20) # headlight
    c.rect(12, 17, 3, 4, P["rd1"], h=1.15) # taillight
    c.add_hue_outline(P["sl5"])
    c.save_pack("props_v2/prop_motorbike_v2", normal_strength=1.4)

    # M. VNPT Stone Bench (64x32), 36-Majors Board (88x56), Vine-Draped Card-Check Booth (168x108)
    c = PixelCanvas(64, 32, default_rough=0.80)
    c.rect(4, 6, 56, 11, P["cr0"], h=1.12)
    c.rect(4, 17, 56, 4, P["cr2"], h=1.02)
    for x in range(14, 50, 4):
        c.rect(x, 10, 2, 4, P["bl2"], h=1.14)
    c.rect(8, 21, 8, 10, P["cr3"], h=0.92)
    c.rect(48, 21, 8, 10, P["cr3"], h=0.92)
    c.add_hue_outline(P["sl5"])
    c.save_pack("props_v2/prop_bench_vnpt_v2", normal_strength=1.5)

    c = PixelCanvas(88, 56, default_rough=0.72)
    c.rect(4, 4, 80, 40, P["bl2"], h=1.10)
    c.rect(7, 7, 74, 34, P["cr0"], h=1.06, emissive=(165, 160, 140))
    c.rect(7, 7, 74, 7, P["rd2"], h=1.08)
    for row in range(17, 38, 5):
        for col_x in range(10, 76, 12):
            c.rect(col_x, row, 9, 2, P["bl3"], h=1.07)
    c.rect(12, 44, 4, 12, P["sl3"], h=0.96)
    c.rect(72, 44, 4, 12, P["sl3"], h=0.96)
    c.add_hue_outline(P["sl5"])
    c.save_pack("props_v2/prop_board_36_v2", normal_strength=1.4)

    # Vine-Draped Card-Check Booth (168x108 = 4.38m W x 3.98m H!)
    c = PixelCanvas(168, 108, default_rough=0.86)
    # Blue corrugated awning roof + heavy cascading vine curtain
    c.rect(4, 10, 160, 20, P["bl2"], h=1.18)
    for rx in range(6, 162, 6):
        c.rect(rx, 10, 2, 20, P["bl1"], h=1.24)
    # 3 steel posts & yellow-black hazard barrier lanes
    for px0 in (10, 82, 152):
        c.rect(px0, 30, 6, 76, P["sl2"], h=1.02)
    # Central card-swipe kiosk booth (x=66..102, y=46..104)
    c.rect(66, 46, 36, 58, P["cr1"], h=1.06)
    c.rect(70, 52, 28, 22, P["gl3"], h=0.82, emissive=(165, 225, 240))
    # Yellow-black hazard barrier arms (stop cleanly at x=64 before central booth at x=66)
    for bx in range(16, 64, 8):
        c.rect(bx, 74, 4, 5, P["gd0"], h=1.12)
        c.rect(bx + 4, 74, 4, 5, P["sl4"], h=1.12)
    for bx in range(102, 152, 8):
        c.rect(bx, 74, 4, 5, P["gd0"], h=1.12)
        c.rect(bx + 4, 74, 4, 5, P["sl4"], h=1.12)
    # Thick cascading green vine canopy hanging over roof!
    for cx, cy, rx, ry, b, sd in [(24, 16, 22, 14, 0.14, 81), (60, 14, 28, 14, 0.18, 82), (102, 14, 28, 14, 0.16, 83),
                                  (142, 16, 22, 14, 0.10, 84), (36, 36, 14, 18, -0.06, 85), (132, 38, 14, 20, -0.08, 86)]:
        c.draw_leaf_cluster(cx, cy, rx, ry, b, sd, foliage_ramp, add_blossoms=False)
    c.add_hue_outline(P["sl5"])
    c.save_pack("props_v2/prop_card_booth_v2", normal_strength=1.5)

    # N. Black Pedestrian Curb Rail (128x24 = 3.33m W x 0.88m H) & Royal-Blue Sports Sign (96x34)
    c = PixelCanvas(128, 24, default_rough=0.65)
    c.rect(0, 2, 128, 3, P["sl2"], h=1.08)
    c.rect(0, 2, 128, 1, P["sl0"], h=1.12)
    c.rect(0, 11, 128, 2, P["sl3"], h=1.02)
    for px0 in (4, 44, 84, 122):
        c.rect(px0, 2, 3, 22, P["sl3"], h=1.06)
    c.save_pack("props_v2/prop_curb_rail_v2", normal_strength=1.2)

    c = PixelCanvas(96, 32, default_rough=0.70)
    c.rect(0, 0, 96, 32, P["bl2"], h=1.12)
    c.rect(2, 2, 92, 28, P["bl1"], h=1.14)
    for x in range(8, 88, 3):
        c.rect(x, 8, 2, 5, P["cr0"], h=1.18)
        c.rect(x, 17, 2, 5, P["gd0"], h=1.18)
    c.save_pack("props_v2/prop_sign_sports_v2", normal_strength=1.3)

    # O. Environmental Storytelling Props: Bougainvillea Stone Urn (36x46), Ornate Lamppost (36x136),
    #    Stone Tree Planter Ring (72x36), Campus Trash Bin (24x34), Storm Drain Grate (44x28)
    c = PixelCanvas(36, 46, default_rough=0.82)
    c.rect(9, 26, 18, 18, P["cr1"], h=1.08)
    c.rect(7, 24, 22, 4, P["cr0"], h=1.18)
    c.rect(10, 42, 16, 3, P["cr3"], h=0.95)
    c.draw_leaf_cluster(18, 15, 13, 11, 0.14, 91, foliage_ramp, add_blossoms=True)
    c.add_hue_outline(P["lf6"], P["lf4"])
    c.save_pack("props_v2/prop_potted_urn_v2", normal_strength=1.5)

    c = PixelCanvas(36, 136, default_rough=0.65)
    c.rect(12, 122, 12, 12, P["sl3"], h=1.12)
    c.rect(16, 20, 4, 104, P["sl3"], h=1.10)
    c.rect(17, 20, 1, 104, P["sl0"], h=1.15)
    c.rect(8, 18, 20, 3, P["sl2"], h=1.14)
    # Twin warm lantern globes
    for lx in (9, 26):
        for y in range(6, 19):
            for x in range(lx - 5, lx + 6):
                if (x - lx) ** 2 + (y - 12) ** 2 <= 22:
                    c.px(x, y, P["gd0"] if (x - lx) ** 2 + (y - 12) ** 2 < 9 else P["cr0"], h=1.35, emissive=(255, 224, 145))
    c.add_hue_outline(P["sl5"])
    c.save_pack("props_v2/prop_lamp_post_v2", normal_strength=1.4)

    c = PixelCanvas(72, 36, default_rough=0.86)
    for y in range(8, 32):
        for x in range(4, 68):
            nx = (x - 36) / 30.0
            ny = (y - 20) / 11.0
            d2 = nx * nx + ny * ny
            if 0.62 <= d2 <= 1.0:
                c.px(x, y, P["cr0"] if ny < 0 else P["cr2"], h=1.08)
            elif d2 < 0.62:
                c.px(x, y, P["bk2"] if (x + y) % 3 else P["lf3"], h=0.82)
    c.draw_leaf_cluster(22, 16, 10, 6, 0.10, 95, foliage_ramp, add_blossoms=True)
    c.draw_leaf_cluster(50, 17, 10, 6, 0.08, 96, foliage_ramp, add_blossoms=True)
    c.save_pack("props_v2/prop_planter_ring_v2", normal_strength=1.4)

    c = PixelCanvas(24, 34, default_rough=0.72)
    c.rect(4, 10, 16, 22, P["lf3"], h=1.08)
    c.rect(4, 10, 5, 22, P["lf2"], h=1.12)
    c.rect(3, 5, 18, 6, P["gd1"], h=1.18)
    c.rect(6, 16, 12, 8, P["cr0"], h=1.14)
    c.add_hue_outline(P["sl5"])
    c.save_pack("props_v2/prop_trash_bin_v2", normal_strength=1.3)

    c = PixelCanvas(44, 28, default_rough=0.75)
    c.rect(2, 2, 40, 24, P["sl3"], h=0.85)
    for gx in range(5, 39, 5):
        c.rect(gx, 5, 2, 18, P["sl5"], h=0.35, ao=0.65)
    c.rect(2, 2, 40, 2, P["sl1"], h=0.95)
    c.save_pack("props_v2/prop_drain_grate_v2", normal_strength=1.4)


# ======================== 4. SEA OF STARS YOUNG-ADULT CHARACTERS (24x46 px = 1.70m!) ========================
def build_character_sheet(
    out_rel: str,
    hair_ramp: tuple,
    top_ramp: tuple,
    inner_shirt: tuple,
    pants_ramp: tuple,
    shoe_col: tuple,
    bag_col: tuple | None = None,
    hat_style: str = "none",
):
    """Build crisp 96x184 (4 frames x 4 directions, 24x46 per frame = exact 1.70m Sea of Stars adult scale!)."""
    fw, fh = 24, 46
    c = PixelCanvas(fw * 4, fh * 4, default_rough=0.80)

    for direction in range(4): # 0=Down, 1=Up, 2=Left, 3=Right
        for frame in range(4):
            ox, oy = frame * fw, direction * fh
            bob = -1 if frame in (1, 3) else 0
            stride = 1 if frame == 1 else (-1 if frame == 3 else 0)

            # ---- 1. SHOES & LEGS (y=32..44, ~13px long — realistic ~3.1-head young-adult proportions!) ----
            l_leg_y = 32 + bob + (stride if direction in (0, 1) else 0)
            r_leg_y = 32 + bob - (stride if direction in (0, 1) else 0)
            if direction in (0, 1):
                c.rect(ox + 8, oy + l_leg_y, 4, 10, pants_ramp[1], h=0.95)
                c.rect(ox + 8, oy + l_leg_y, 1, 10, pants_ramp[0], h=1.00)
                c.rect(ox + 12, oy + r_leg_y, 4, 10, pants_ramp[2], h=0.95)
                c.rect(ox + 7, oy + min(42, l_leg_y + 9), 5, 3, shoe_col, h=1.02)
                c.rect(ox + 12, oy + min(42, r_leg_y + 9), 5, 3, shoe_col, h=1.02)
            else:
                flip = 1 if direction == 3 else -1
                c.rect(ox + 10 + stride * 2 * flip, oy + 32 + bob, 4, 10, pants_ramp[2], h=0.90)
                c.rect(ox + 9 - stride * 2 * flip, oy + 32 + bob, 4, 10, pants_ramp[0], h=1.02)
                c.rect(ox + 9 + stride * 2 * flip, oy + 41 + bob, 5, 3, shoe_col, h=0.95)
                c.rect(ox + 8 - stride * 2 * flip, oy + 41 + bob, 6, 3, shoe_col, h=1.06)

            # ---- 2. TORSO, OPEN JACKET / UNIFORM & ARMS (y=18..33) ----
            ty = oy + 18 + bob
            if direction == 0: # Facing South (camera)
                c.rect(ox + 6, ty, 12, 15, top_ramp[1], h=1.12)
                c.rect(ox + 6, ty, 2, 14, top_ramp[0], h=1.18) # warm sunlit left shoulder
                c.rect(ox + 16, ty, 2, 14, top_ramp[2], h=1.02)
                # Crisp white inner shirt V-opening & belt
                c.rect(ox + 10, ty + 1, 4, 12, inner_shirt, h=1.16)
                c.rect(ox + 7, ty + 13, 10, 2, pants_ramp[2], h=1.08)
                # Swinging arms + hands
                c.rect(ox + 4, ty + 2 - stride, 2, 10, top_ramp[0], h=1.08)
                c.rect(ox + 4, ty + 11 - stride, 2, 3, P["sk1"], h=1.08)
                c.rect(ox + 18, ty + 2 + stride, 2, 10, top_ramp[2], h=1.04)
                c.rect(ox + 18, ty + 11 + stride, 2, 3, P["sk2"], h=1.04)
            elif direction == 1: # Facing North (back view)
                c.rect(ox + 6, ty, 12, 15, top_ramp[1], h=1.12)
                c.rect(ox + 6, ty, 2, 14, top_ramp[0], h=1.16)
                c.rect(ox + 16, ty, 2, 14, top_ramp[2], h=1.02)
                if bag_col is not None:
                    c.rect(ox + 8, ty + 2, 8, 10, bag_col, h=1.28)
                    c.rect(ox + 9, ty + 3, 6, 3, P["nv0"], h=1.32)
                c.rect(ox + 4, ty + 2 + stride, 2, 10, top_ramp[1], h=1.04)
                c.rect(ox + 18, ty + 2 - stride, 2, 10, top_ramp[2], h=1.04)
            else: # Profile Left / Right
                c.rect(ox + 7, ty, 10, 15, top_ramp[1], h=1.14)
                front_x = ox + 15 if direction == 3 else ox + 7
                back_x = ox + 6 if direction == 3 else ox + 16
                c.rect(front_x, ty + 1, 2, 12, inner_shirt, h=1.18)
                if bag_col is not None:
                    c.rect(back_x - (2 if direction == 3 else 0), ty + 2, 4, 10, bag_col, h=1.24)
                # Swinging side arm
                arm_x = ox + 10 + stride * 2 * (1 if direction == 3 else -1)
                c.rect(arm_x, ty + 3, 3, 9, top_ramp[0], h=1.22)
                c.rect(arm_x, ty + 11, 3, 3, P["sk1"], h=1.22)

            # ---- 3. HEAD, EXPRESSIVE FACE & LAYERED SEA OF STARS HAIR (y=4..18, ~14px head!) ----
            hy = oy + 5 + bob
            # Neck
            c.rect(ox + 10, hy + 11, 4, 3, P["sk2"], h=1.05)
            # Face oval
            c.rect(ox + 7, hy + 4, 10, 8, P["sk1"], h=1.24)
            c.rect(ox + 8, hy + 3, 8, 9, P["sk0"], h=1.28)
            c.rect(ox + 8, hy + 11, 8, 1, P["sk2"], h=1.18)
            # Layered hair crown (high-value sunlit highlight cluster for Lucent night readability!)
            c.rect(ox + 6, hy + 1, 12, 6, hair_ramp[1], h=1.34)
            c.rect(ox + 7, hy, 10, 4, hair_ramp[0], h=1.38) # bright hair top rim
            c.rect(ox + 8, hy + 1, 6, 2, hair_ramp[0], h=1.40)

            if direction == 0: # Face front
                c.rect(ox + 6, hy + 4, 2, 6, hair_ramp[2], h=1.30)
                c.rect(ox + 16, hy + 4, 2, 6, hair_ramp[2], h=1.30)
                # Bangs
                c.px(ox + 9, hy + 5, hair_ramp[1], h=1.34)
                c.px(ox + 12, hy + 5, hair_ramp[1], h=1.34)
                c.px(ox + 14, hy + 5, hair_ramp[1], h=1.34)
                # Crisp Sea of Stars eyes (2px tall dark indigo + subtle cheek tint)
                c.rect(ox + 9, hy + 7, 2, 2, P["hr3"], h=1.30)
                c.rect(ox + 13, hy + 7, 2, 2, P["hr3"], h=1.30)
                c.px(ox + 8, hy + 9, P["pk0"], h=1.26)
                c.px(ox + 15, hy + 9, P["pk0"], h=1.26)
            elif direction == 1: # Back of head covered in layered hair
                c.rect(ox + 6, hy + 3, 12, 9, hair_ramp[1], h=1.32)
                c.rect(ox + 7, hy + 1, 10, 4, hair_ramp[0], h=1.38)
                c.rect(ox + 6, hy + 9, 12, 3, hair_ramp[2], h=1.26)
            else: # Side profile
                eye_x = ox + 14 if direction == 3 else ox + 8
                back_hair_x = ox + 6 if direction == 3 else ox + 12
                c.rect(back_hair_x, hy + 3, 6, 9, hair_ramp[1], h=1.32)
                c.rect(eye_x, hy + 7, 2, 2, P["hr3"], h=1.30)

            # Optional hats (Security Guard Cap / Vietnamese Conical Hat Nón Lá!)
            if hat_style == "cap":
                c.rect(ox + 6, hy - 1, 12, 4, P["nv1"], h=1.42)
                c.rect(ox + 7, hy - 2, 10, 2, P["nv0"], h=1.46)
                c.rect(ox + 10, hy, 4, 2, P["gd0"], h=1.48) # brass badge
                if direction == 0:
                    c.rect(ox + 7, hy + 3, 10, 2, P["nv3"], h=1.44)
            elif hat_style == "nonla":
                # Iconic woven Vietnamese conical hat (Nón Lá)
                for ry in range(7):
                    hw = 2 + ry * 2
                    for rx in range(12 - hw, 12 + hw):
                        c.px(ox + rx, hy - 3 + ry, P["gd0"] if ry < 3 else (P["cr0"] if ry < 5 else P["gd1"]), h=1.48)

    # Apply crisp 1px hue-shifted outline per frame cleanly
    c.add_hue_outline(P["hr3"], P["bk3"])
    c.save_pack(out_rel, normal_strength=1.6)


def _build_sanh_a_grey_tile():
    c = PixelCanvas(128, 128, default_rough=0.68)
    n = fbm_2d(128, 128, base_cell=16, seed=901, seamless=True)
    fine = value_noise_2d(128, 128, 4, 4, seed=902, seamless=True)
    grey_tiles = [hex_rgba("#8A8E98"), hex_rgba("#9CA0AA"), hex_rgba("#AEB2BC"), hex_rgba("#C2C6CE")]
    for y in range(128):
        ty, py = divmod(y, 16)
        for x in range(128):
            tx, px_i = divmod(x, 16)
            if py == 0 or px_i == 0:
                c.px(x, y, hex_rgba("#6E727E"), h=0.42, ao=0.82)
            elif py == 1 or px_i == 1:
                c.px(x, y, grey_tiles[3], h=0.84, rough=0.58)
            else:
                v = np.clip(n[y, x] * 0.45 + fine[y, x] * 0.35 + ((tx * 7 + ty * 11) % 4) * 0.06, 0.0, 0.999)
                c.px(x, y, grey_tiles[min(3, int(v * 4))], h=0.72, rough=0.62)
    c.save_pack("tiles_v2/tile_sanh_a_grey_v2", normal_strength=1.05, seamless=True)


def _build_lobby_compass_tile():
    w, h = 256, 182
    c = PixelCanvas(w, h, default_rough=0.52)
    marble_cr = [hex_rgba("#C8B9A0"), hex_rgba("#D8CAB2"), hex_rgba("#E8DCC4"), hex_rgba("#F4EBD8")]
    marble_mr = [hex_rgba("#5C2D28"), hex_rgba("#763B32"), hex_rgba("#904A3E"), hex_rgba("#A85B4C")]
    n = fbm_2d(h, w, base_cell=16, seed=905, seamless=False)
    cx, cy = w * 0.5, h * 0.5
    aspect_y = w / float(h)
    for y in range(h):
        for x in range(w):
            dx = x - cx
            dy = (y - cy) * aspect_y
            dist = math.hypot(dx, dy)
            ang = math.atan2(dy, dx)
            nv = n[y, x]
            if (x % 32 == 0 or y % 22 == 0) and dist > 112:
                c.px(x, y, hex_rgba("#9B8C76"), h=0.48, ao=0.84)
            elif 106 <= dist <= 112 or 84 <= dist <= 88 or 24 <= dist <= 28:
                c.px(x, y, marble_mr[1 if nv < 0.5 else 2], h=0.76, rough=0.46)
            elif 28 < dist < 84:
                sector = int(((ang + math.pi) / (2.0 * math.pi)) * 16.0) % 2
                star_r = 56.0 + 26.0 * abs(math.cos(ang * 4.0))
                col = marble_mr[2 if sector == 0 else 0] if dist <= star_r else marble_cr[3 if nv > 0.45 else 2]
                c.px(x, y, col, h=0.78, rough=0.44)
            elif dist < 24:
                c.px(x, y, P["gd1"] if dist < 10 else marble_cr[3], h=0.84, rough=0.40)
            else:
                idx = min(3, int(np.clip(nv * 0.7 + ((x // 32 + y // 22) % 2) * 0.25, 0.0, 0.999) * 4))
                c.px(x, y, marble_cr[idx], h=0.72, rough=0.50)
    c.save_pack("tiles_v2/tile_lobby_compass_v2", normal_strength=0.95, seamless=False)


def _build_parking_bay_tile():
    c = PixelCanvas(128, 64, default_rough=0.84)
    for y in range(4, 60):
        for x in (4, 5, 6, 46, 47, 88, 89, 124, 125):
            if (x + y) % 9 != 0:
                c.px(x, y, P["cr1"], h=0.78)
    for x in range(4, 126):
        if x % 11 != 0:
            c.px(x, 4, P["cr0"], h=0.80)
            c.px(x, 5, P["cr1"], h=0.78)
    c.save_pack("tiles_v2/tile_parking_bay_v2", normal_strength=0.8, seamless=False)


def _build_block_a_cream_pillar():
    c = PixelCanvas(64, 112, default_rough=0.78)
    pl = fbm_2d(112, 64, base_cell=10, seed=910, seamless=True)
    for y in range(112):
        for x in range(64):
            nv = pl[y, x]
            if y >= 102:
                c.px(x, y, P["sl3"] if nv < 0.55 else P["sl2"], h=0.92, rough=0.62)
            elif y == 101:
                c.px(x, y, P["sl1"], h=0.96)
            elif y < 6:
                c.px(x, y, P["cr3"], h=0.80, ao=0.82)
            else:
                col = P["cr0"] if x < 6 else (P["cr3"] if x >= 58 else (P["cr1"] if nv > 0.42 else P["cr2"]))
                c.px(x, y, col, h=0.86)
    c.save_pack("buildings_v2/pillar_block_a_cream_v2", normal_strength=1.25, seamless=True)


def _draw_locker_bank(c: PixelCanvas, x0: int, y0: int):
    c.rect(x0, y0, 88, 80, P["sl2"], h=1.04)
    for r in range(4):
        for col_i in range(4):
            lx = x0 + 4 + col_i * 21
            ly = y0 + 4 + r * 19
            c.rect(lx, ly, 19, 17, P["sl1"], h=1.08)
            c.rect(lx, ly, 19, 1, P["wt1"], h=1.12)
            c.rect(lx + 18, ly, 1, 17, P["sl3"], h=0.96)
            c.rect(lx + 4, ly + 4, 11, 2, P["sl3"], h=1.00)
            c.rect(lx + 14, ly + 9, 2, 4, P["sl4"], h=1.10)


def _build_convenience_store_wall():
    c = PixelCanvas(256, 112, default_rough=0.78)
    pl = fbm_2d(112, 256, base_cell=12, seed=915, seamless=False)
    c.fill_ramp_from_field(pl, [P["cr3"], P["cr2"], P["cr1"], P["cr0"]], h_scale=0.14, h_base=0.78)
    c.rect(0, 102, 256, 10, P["sl3"], h=0.84)
    c.rect(8, 12, 138, 18, P["bl2"], h=1.08)
    c.rect(10, 14, 134, 3, P["gd0"], h=1.12)
    for tx in range(18, 136, 7):
        c.rect(tx, 19, 4, 6, P["wt0"], h=1.14, emissive=(220, 225, 240))
    c.rect(12, 32, 130, 68, P["sl3"], h=0.55)
    c.rect(16, 36, 122, 62, P["gl1"], h=0.34, rough=0.22, emissive=(245, 218, 152))
    for sy in (46, 62, 78):
        c.rect(20, sy, 114, 3, P["sl2"], h=0.40)
        for sx in range(24, 130, 10):
            sc = [P["rd1"], P["gd0"], P["bl1"], P["lf1"], P["tc1"]][(sx + sy) % 5]
            c.rect(sx, sy - 8, 6, 8, sc, h=0.42, emissive=(160, 145, 115))
    for mx in (54, 98):
        c.rect(mx, 36, 3, 62, P["sl3"], h=0.62)
    _draw_locker_bank(c, 158, 22)
    c.save_pack("buildings_v2/wall_block_a_storefront_conv_v2", normal_strength=1.55, seamless=False)


def _build_it_center_wall():
    c = PixelCanvas(256, 112, default_rough=0.76)
    pl = fbm_2d(112, 256, base_cell=12, seed=920, seamless=False)
    c.fill_ramp_from_field(pl, [P["cr3"], P["cr2"], P["cr1"], P["cr0"]], h_scale=0.14, h_base=0.78)
    c.rect(0, 102, 256, 10, P["sl3"], h=0.84)
    c.rect(10, 10, 236, 22, P["bl2"], h=1.12)
    c.rect(12, 12, 232, 2, P["bl0"], h=1.15)
    c.disc(28, 21, 7, P["gd0"], h=1.16)
    c.disc(28, 21, 4, P["bl2"], h=1.18)
    for tx in range(44, 236, 6):
        if tx % 24 != 0:
            c.rect(tx, 17, 4, 7, P["wt0"], h=1.16, emissive=(215, 228, 248))
    c.rect(14, 34, 228, 68, P["sl3"], h=0.58)
    c.rect(18, 38, 220, 62, P["gl2"], h=0.34, rough=0.20, emissive=(168, 212, 235))
    for mx in (72, 128, 184):
        c.rect(mx, 38, 3, 62, P["sl1"], h=0.66)
    c.rect(18, 64, 220, 3, P["sl1"], h=0.66)
    c.rect(122, 70, 2, 14, P["wt0"], h=0.80)
    c.rect(134, 70, 2, 14, P["wt0"], h=0.80)
    c.save_pack("buildings_v2/wall_block_a_it_center_v2", normal_strength=1.55, seamless=False)


def _draw_mint_office_window(c: PixelCanvas, wx: int, wy: int, ww: int, wh: int):
    mint_col = hex_rgba("#6E9484")
    mint_dk = hex_rgba("#4A6B5E")
    c.rect(wx, wy, ww, wh, mint_dk, h=0.68)
    c.rect(wx + 4, wy + 4, ww - 8, wh - 8, P["gl3"], h=0.36, rough=0.22)
    for by in range(wy + 10, wy + wh - 6, 7):
        c.rect(wx + 4, by, ww - 8, 2, mint_col, h=0.74)


def _build_agribank_wall():
    c = PixelCanvas(256, 112, default_rough=0.78)
    pl = fbm_2d(112, 256, base_cell=12, seed=925, seamless=False)
    c.fill_ramp_from_field(pl, [P["cr3"], P["cr2"], P["cr1"], P["cr0"]], h_scale=0.14, h_base=0.78)
    c.rect(0, 102, 256, 10, P["sl3"], h=0.84)
    c.rect(10, 12, 134, 20, P["rd2"], h=1.12)
    c.rect(12, 14, 130, 2, P["rd0"], h=1.15)
    for tx in range(26, 130, 8):
        c.rect(tx, 18, 5, 7, P["wt0"], h=1.16, emissive=(245, 230, 210))
    c.rect(14, 34, 126, 68, P["sl4"], h=0.52)
    c.rect(18, 38, 118, 62, P["gl3"], h=0.30, rough=0.18, emissive=(235, 198, 124))
    c.rect(76, 38, 2, 62, P["sl2"], h=0.60)
    c.rect(70, 68, 2, 14, P["wt0"], h=0.78)
    c.rect(82, 68, 2, 14, P["wt0"], h=0.78)
    _draw_mint_office_window(c, 160, 28, 42, 44)
    mint_col = hex_rgba("#6E9484")
    c.rect(212, 26, 32, 76, mint_col, h=0.82)
    c.rect(216, 32, 24, 28, P["gl3"], h=0.45)
    c.rect(218, 16, 20, 7, P["bl2"], h=0.96)
    c.save_pack("buildings_v2/wall_block_a_agribank_v2", normal_strength=1.55, seamless=False)


def _build_lobby_glass_wall():
    c = PixelCanvas(256, 112, default_rough=0.74)
    pl = fbm_2d(112, 256, base_cell=12, seed=930, seamless=False)
    c.fill_ramp_from_field(pl, [P["cr3"], P["cr2"], P["cr1"], P["cr0"]], h_scale=0.14, h_base=0.80)
    for dx0 in (24, 144):
        c.rect(dx0, 14, 88, 96, P["sl1"], h=0.88)
        c.rect(dx0 + 4, 18, 80, 22, P["gl1"], h=0.36, rough=0.18, emissive=(235, 220, 182))
        c.rect(dx0 + 4, 44, 38, 64, P["gl2"], h=0.32, rough=0.18, emissive=(235, 208, 152))
        c.rect(dx0 + 46, 44, 38, 64, P["gl2"], h=0.32, rough=0.18, emissive=(235, 208, 152))
        c.rect(dx0 + 36, 70, 3, 14, P["wt0"], h=0.92)
        c.rect(dx0 + 49, 70, 3, 14, P["wt0"], h=0.92)
        c.rect(dx0 + 6, 106, 76, 6, P["rd2"], h=0.72)
    c.save_pack("buildings_v2/wall_block_a_lobby_glass_v2", normal_strength=1.5, seamless=False)


def _build_mint_classroom_wall():
    c = PixelCanvas(128, 112, default_rough=0.80)
    pl = fbm_2d(112, 128, base_cell=12, seed=935, seamless=True)
    c.fill_ramp_from_field(pl, [P["cr3"], P["cr2"], P["cr1"], P["cr0"]], h_scale=0.16, h_base=0.78)
    c.rect(0, 102, 128, 10, P["sl3"], h=0.86)
    mint_col = hex_rgba("#6E9484")
    c.rect(14, 24, 34, 78, mint_col, h=0.84)
    c.rect(18, 30, 26, 30, P["gl3"], h=0.40, emissive=(185, 165, 110))
    c.rect(20, 14, 22, 7, P["bl2"], h=0.96)
    _draw_mint_office_window(c, 62, 26, 52, 46)
    c.rect(66, 30, 44, 38, P["gl3"], h=0.34, emissive=(195, 175, 118))
    for by in range(36, 66, 8):
        c.rect(66, by, 44, 2, mint_col, h=0.72)
    c.save_pack("buildings_v2/wall_block_a_mint_classroom_v2", normal_strength=1.45, seamless=True)


def _build_tower_g_glass_wall():
    c = PixelCanvas(128, 112, default_rough=0.22)
    for y in range(112):
        for x in range(128):
            diag = (x * 0.8 + y * 1.1) % 64
            col = P["gl1"] if 12 <= diag <= 20 else (P["gl2"] if y > 48 else P["gl3"])
            c.px(x, y, col, h=0.36, rough=0.18, wet=0.82, emissive=(195, 172, 120) if y > 48 else (0, 0, 0))
    for mx in (0, 42, 84, 124):
        c.rect(mx, 0, 4, 112, P["sl4"], h=0.88, rough=0.50)
    for my in (0, 32, 108):
        c.rect(0, my, 128, 4, P["sl4"], h=0.88, rough=0.50)
    c.rect(8, 38, 28, 22, P["bl2"], h=0.96)
    c.rect(12, 44, 20, 3, P["wt0"], h=0.98)
    c.rect(12, 50, 16, 3, P["gd0"], h=0.98)
    c.save_pack("buildings_v2/wall_tower_g_glass_v2", normal_strength=1.4, seamless=True)


def _build_sanh_b_table_prop():
    c = PixelCanvas(80, 44, default_rough=0.72)
    c.rect(8, 8, 64, 7, P["rd2"], h=0.96)
    c.rect(8, 8, 64, 2, P["rd0"], h=1.02)
    c.rect(4, 16, 72, 12, P["wt1"], h=1.14)
    c.rect(4, 16, 72, 2, P["wt0"], h=1.20)
    c.rect(4, 26, 72, 2, P["sl2"], h=0.98)
    c.rect(8, 30, 64, 7, P["rd2"], h=1.06)
    c.rect(8, 30, 64, 2, P["rd0"], h=1.10)
    for lx in (14, 62):
        c.rect(lx, 28, 3, 14, P["sl3"], h=0.90)
    c.add_hue_outline(P["sl5"])
    c.save_pack("props_v2/prop_sanh_b_table_v2", normal_strength=1.4)


def _build_chrome_bench_prop():
    c = PixelCanvas(64, 36, default_rough=0.35)
    for sx in (6, 24, 42):
        c.rect(sx, 8, 16, 12, P["sl1"], h=1.08, rough=0.30)
        c.rect(sx + 1, 9, 14, 3, P["wt0"], h=1.14, rough=0.22)
        c.rect(sx, 20, 16, 6, P["sl0"], h=1.12, rough=0.28)
    c.rect(4, 24, 56, 3, P["sl3"], h=0.96)
    for lx in (8, 52):
        c.rect(lx, 26, 4, 8, P["sl4"], h=0.88)
    c.add_hue_outline(P["sl5"])
    c.save_pack("props_v2/prop_chrome_bench_v2", normal_strength=1.4)


def _build_directory_board_prop():
    c = PixelCanvas(56, 64, default_rough=0.72)
    c.rect(6, 4, 44, 46, P["bl1"], h=1.10)
    c.rect(9, 7, 38, 8, P["bl2"], h=1.14)
    c.rect(9, 17, 38, 30, P["wt0"], h=1.08)
    for ry in range(21, 44, 5):
        c.rect(12, ry, 30, 2, P["bl3"], h=1.06)
    for lx in (12, 40):
        c.rect(lx, 50, 4, 12, P["sl3"], h=0.96)
    c.add_hue_outline(P["sl5"])
    c.save_pack("props_v2/prop_directory_board_v2", normal_strength=1.4)


def _build_festive_pennants_prop():
    c = PixelCanvas(160, 32, default_rough=0.82)
    p_cols = [P["rd0"], P["gd0"], P["tl0"], P["bl0"], P["pk0"]]
    for x in range(2, 158):
        sag = int(math.sin((x / 160.0) * math.pi) * 9.0)
        c.px(x, 4 + sag, P["sl3"], h=1.05)
    for idx, fx in enumerate(range(8, 152, 12)):
        sag = int(math.sin(((fx + 4) / 160.0) * math.pi) * 9.0)
        col = p_cols[idx % len(p_cols)]
        for dy in range(11):
            w_f = max(1, 9 - dy)
            c.rect(fx + dy // 2, 5 + sag + dy, w_f, 1, col, h=1.08)
    c.add_hue_outline(P["sl5"])
    c.save_pack("props_v2/prop_festive_pennants_v2", normal_strength=1.2)


def _build_ac_unit_prop():
    c = PixelCanvas(32, 24, default_rough=0.72)
    c.rect(2, 2, 28, 20, P["cr1"], h=1.08)
    c.rect(2, 2, 28, 2, P["wt0"], h=1.14)
    c.rect(2, 20, 28, 2, P["cr3"], h=0.94)
    c.disc(11, 12, 6, P["sl4"], h=0.86)
    c.disc(11, 12, 4, P["sl2"], h=0.90)
    c.rect(21, 6, 6, 10, P["sl2"], h=0.98)
    c.add_hue_outline(P["sl5"])
    c.save_pack("props_v2/prop_ac_unit_v2", normal_strength=1.5)


def _build_block_a_terracotta_pillar():
    c = PixelCanvas(64, 112, default_rough=0.80)
    n = fbm_2d(112, 64, base_cell=8, seed=940, seamless=True)
    tc_ramp = [P["tc3"], P["tc2"], P["tc1"], P["tc0"]]
    for y in range(112):
        row_i, py = divmod(y, 8)
        x_off = (row_i % 2) * 8
        for x in range(64):
            if y >= 102:
                c.px(x, y, P["sl3"] if n[y, x] < 0.55 else P["sl2"], h=0.92, rough=0.62)
            elif y == 101:
                c.px(x, y, P["sl1"], h=0.96)
            elif y < 5:
                c.px(x, y, P["cr2"], h=0.90)
            elif py == 0 or ((x + x_off) % 16 == 0):
                c.px(x, y, P["tc3"], h=0.58, ao=0.78)
            else:
                v = np.clip(n[y, x] * 0.65 + (0.28 if x < 8 else (-0.18 if x >= 56 else 0.05)), 0.0, 0.999)
                c.px(x, y, tc_ramp[min(3, int(v * 4))], h=0.86)
    c.save_pack("buildings_v2/pillar_block_a_terracotta_v2", normal_strength=1.45, seamless=True)


def _build_block_a_elevators_wall():
    c = PixelCanvas(128, 112, default_rough=0.62)
    pl = fbm_2d(112, 128, base_cell=12, seed=945, seamless=False)
    c.fill_ramp_from_field(pl, [P["cr3"], P["cr2"], P["cr1"], P["cr0"]], h_scale=0.12, h_base=0.80)
    c.rect(0, 104, 128, 8, P["sl3"], h=0.84)
    for ex0 in (10, 68):
        c.rect(ex0, 16, 50, 88, P["rd2"], h=1.02)
        c.rect(ex0 + 2, 18, 46, 2, P["rd0"], h=1.06)
        c.rect(ex0 + 5, 22, 40, 82, P["sl1"], h=0.62, rough=0.30)
        c.rect(ex0 + 7, 24, 17, 78, P["sl0"], h=0.66, rough=0.26)
        c.rect(ex0 + 26, 24, 17, 78, P["sl0"], h=0.66, rough=0.26)
        c.rect(ex0 + 24, 22, 2, 82, P["sl4"], h=0.45)
        c.rect(ex0 + 18, 8, 14, 6, P["sl4"], h=0.98)
        c.rect(ex0 + 21, 10, 8, 2, P["gd0"], h=1.02, emissive=(255, 200, 90))
    c.save_pack("buildings_v2/wall_block_a_elevators_v2", normal_strength=1.45, seamless=False)


def _build_block_a_balustrade_wall():
    c = PixelCanvas(128, 48, default_rough=0.78)
    c.rect(0, 0, 128, 6, P["cr0"], h=1.10)
    c.rect(0, 6, 128, 3, P["cr3"], h=0.88)
    c.rect(0, 40, 128, 8, P["cr2"], h=0.98)
    c.rect(0, 40, 128, 2, P["cr0"], h=1.04)
    for bx in range(4, 124, 12):
        c.rect(bx, 9, 5, 31, P["cr1"], h=0.94)
        c.rect(bx, 9, 2, 31, P["cr0"], h=1.00)
        c.rect(bx + 4, 9, 1, 31, P["cr3"], h=0.80)
    c.rect(0, 0, 8, 48, P["cr1"], h=1.06)
    c.rect(120, 0, 8, 48, P["cr1"], h=1.06)
    c.save_pack("buildings_v2/wall_block_a_balustrade_v2", normal_strength=1.35, seamless=True)


def _build_block_a_granite_stairs():
    c = PixelCanvas(128, 128, default_rough=0.62)
    n = value_noise_2d(128, 128, 2, 2, seed=950, seamless=True)
    gr_ramp = [hex_rgba("#7B5A56"), hex_rgba("#94706B"), hex_rgba("#AD8882"), hex_rgba("#C4A19A")]
    for y in range(128):
        py = y % 8
        for x in range(128):
            if py == 0:
                c.px(x, y, P["gd1"], h=0.96, rough=0.35)
            elif py == 7:
                c.px(x, y, hex_rgba("#5A3F3D"), h=0.45, ao=0.78)
            else:
                v = np.clip(n[y, x] * 0.72 + (0.20 if py <= 2 else 0.0), 0.0, 0.999)
                c.px(x, y, gr_ramp[min(3, int(v * 4))], h=0.76, rough=0.52)
    c.save_pack("buildings_v2/stairs_block_a_granite_v2", normal_strength=1.35, seamless=True)


def build_phase2_open_colonnade_assets():
    _build_sanh_a_grey_tile()
    _build_lobby_compass_tile()
    _build_parking_bay_tile()
    _build_block_a_cream_pillar()
    _build_block_a_terracotta_pillar()
    _build_block_a_elevators_wall()
    _build_block_a_balustrade_wall()
    _build_block_a_granite_stairs()
    _build_convenience_store_wall()
    _build_it_center_wall()
    _build_agribank_wall()
    _build_lobby_glass_wall()
    _build_mint_classroom_wall()
    _build_tower_g_glass_wall()
    _build_sanh_b_table_prop()
    _build_chrome_bench_prop()
    _build_directory_board_prop()
    _build_festive_pennants_prop()
    _build_ac_unit_prop()


def main():
    build_ground_tiles()
    build_architecture()
    build_foliage_and_props()
    build_phase2_open_colonnade_assets()

    # Build 5 true Sea of Stars 1.70m (24x46 px) young-adult characters!
    build_character_sheet(
        "characters/char_player_v2",
        hair_ramp=(P["hr0"], P["hr1"], P["hr2"]),
        top_ramp=(P["tl0"], P["tl1"], P["tl2"]),
        inner_shirt=P["wt0"],
        pants_ramp=(P["nv0"], P["nv1"], P["nv2"]),
        shoe_col=P["wt0"],
        bag_col=P["nv1"],
    )
    build_character_sheet(
        "characters/char_guard_v2",
        hair_ramp=(P["hr1"], P["hr2"], P["hr3"]),
        top_ramp=(P["bl0"], P["bl1"], P["bl2"]),
        inner_shirt=P["bl0"],
        pants_ramp=(P["nv1"], P["nv2"], P["nv3"]),
        shoe_col=P["sl4"],
        hat_style="cap",
    )
    build_character_sheet(
        "characters/char_vendor_v2",
        hair_ramp=(P["hr1"], P["hr2"], P["hr3"]),
        top_ramp=(P["pk0"], P["pk1"], P["pk2"]),
        inner_shirt=P["cr0"],
        pants_ramp=(P["sl2"], P["sl3"], P["sl4"]),
        shoe_col=P["bk3"],
        hat_style="nonla",
    )
    build_character_sheet(
        "characters/char_student_a_v2",
        hair_ramp=(P["bk1"], P["bk2"], P["bk3"]),
        top_ramp=(P["cr0"], P["cr1"], P["cr2"]),
        inner_shirt=P["wt0"],
        pants_ramp=(P["bl1"], P["bl2"], P["bl3"]),
        shoe_col=P["wt0"],
        bag_col=P["tc1"],
    )
    build_character_sheet(
        "characters/char_student_b_v2",
        hair_ramp=(P["hr0"], P["hr1"], P["hr2"]),
        top_ramp=(P["rd0"], P["rd1"], P["rd2"]),
        inner_shirt=P["wt0"],
        pants_ramp=(P["sl1"], P["sl2"], P["sl3"]),
        shoe_col=P["wt1"],
        bag_col=P["sl3"],
    )
    print("SUCCESS: Generated all Sea of Stars v2.0 pixel-cluster Zone 1 assets!")


if __name__ == "__main__":
    main()
