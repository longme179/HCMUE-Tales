#!/usr/bin/env python3
"""
Hand-crafted 1:1 Crisp Pixel Bitmap Font Generator for HCMUE Tales (640x360, 0% Mixel).
Outputs Godot 4 native BMFont text format (.fnt + .png) with:
  - Full printable ASCII (32..126)
  - All 134 Vietnamese accented uppercase & lowercase characters (stacked diacritics hand-aligned!)
  - Extra RPG symbols: ♥ — – … “ ” • ↔ → ← ↑ ↓ ★
Every pixel has strict binary alpha (0 or 255) — zero anti-aliasing, zero mixels.
"""
from pathlib import Path
from PIL import Image

OUT_DIR = Path("/home/kimhoanglong/agent-collab/hcmue-tale/game/assets/fonts")
OUT_DIR.mkdir(parents=True, exist_ok=True)

# Base glyph bitmaps (each string row is 1px tall; '#' = opaque white pixel).
# Designed on a crisp 5..7px wide x 7..8px cap/x-height grid (x-height = 5px, cap = 7px, descender = +2px).
BASE_GLYPHS: dict[str, list[str]] = {
    " ": ["   "],
    "!": ["#", "#", "#", "#", "#", ".", "#"],
    '"': ["#.#", "#.#"],
    "#": [".#.#.", "#####", ".#.#.", "#####", ".#.#."],
    "$": ["..#..", ".####", "#.#..", ".###.", "..#.#", "####.", "..#.."],
    "%": ["##..#", "##.#.", "..#..", ".#.##", "#..##"],
    "&": [".##..", "#..#.", ".##..", "#.#.#", "#..#.", ".##.#"],
    "'": ["#", "#"],
    "(": [".#", "#.", "#.", "#.", "#.", "#.", ".#"],
    ")": ["#.", ".#", ".#", ".#", ".#", ".#", "#."],
    "*": ["#.#", ".#.", "###", ".#.", "#.#"],
    "+": ["..#..", "..#..", "#####", "..#..", "..#.."],
    ",": ["..", "..", "..", "..", "..", ".#", ".#", "#."],
    "-": ["....", "....", "....", "####"],
    ".": ["..", "..", "..", "..", "..", "..", "#."],
    "/": ["...#", "..#.", "..#.", ".#..", ".#..", "#...", "#..."],
    "0": [".###.", "#..##", "#.#.#", "#.#.#", "##..#", "#...#", ".###."],
    "1": [".#.", "##.", ".#.", ".#.", ".#.", ".#.", "###"],
    "2": [".###.", "#...#", "....#", "..##.", ".#...", "#....", "#####"],
    "3": [".###.", "#...#", "....#", "..##.", "....#", "#...#", ".###."],
    "4": ["...#.", "..##.", ".#.#.", "#..#.", "#####", "...#.", "...#."],
    "5": ["#####", "#....", "####.", "....#", "....#", "#...#", ".###."],
    "6": [".###.", "#....", "####.", "#...#", "#...#", "#...#", ".###."],
    "7": ["#####", "....#", "...#.", "..#..", ".#...", ".#...", ".#..."],
    "8": [".###.", "#...#", "#...#", ".###.", "#...#", "#...#", ".###."],
    "9": [".###.", "#...#", "#...#", ".####", "....#", "...#.", ".##.."],
    ":": [".", ".", "#", ".", ".", "#", "."],
    ";": ["..", "..", ".#", "..", "..", ".#", ".#", "#."],
    "<": ["..#", ".#.", "#..", ".#.", "..#"],
    "=": ["....", "....", "####", "....", "####"],
    ">": ["#..", ".#.", "..#", ".#.", "#.."],
    "?": [".###.", "#...#", "....#", "..##.", "..#..", ".....", "..#.."],
    "@": [".###.", "#...#", "#.###", "#.#.#", "#.###", "#....", ".###."],
    "A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
    "B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
    "C": [".###.", "#...#", "#....", "#....", "#....", "#...#", ".###."],
    "D": ["####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####."],
    "E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
    "F": ["#####", "#....", "#....", "####.", "#....", "#....", "#...."],
    "G": [".###.", "#...#", "#....", "#.###", "#...#", "#...#", ".###."],
    "H": ["#...#", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
    "I": ["###", ".#.", ".#.", ".#.", ".#.", ".#.", "###"],
    "J": ["..###", "...#.", "...#.", "...#.", "#..#.", "#..#.", ".##.."],
    "K": ["#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#"],
    "L": ["#....", "#....", "#....", "#....", "#....", "#....", "#####"],
    "M": ["#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#"],
    "N": ["#...#", "##..#", "#.#.#", "#..##", "#...#", "#...#", "#...#"],
    "O": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
    "P": ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
    "Q": [".###.", "#...#", "#...#", "#...#", "#.#.#", "#..#.", ".##.#"],
    "R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
    "S": [".####", "#....", "#....", ".###.", "....#", "....#", "####."],
    "T": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
    "U": ["#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
    "V": ["#...#", "#...#", "#...#", "#...#", "#...#", ".#.#.", "..#.."],
    "W": ["#...#", "#...#", "#...#", "#.#.#", "#.#.#", "##.##", "#...#"],
    "X": ["#...#", "#...#", ".#.#.", "..#..", ".#.#.", "#...#", "#...#"],
    "Y": ["#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.."],
    "Z": ["#####", "....#", "...#.", "..#..", ".#...", "#....", "#####"],
    "[": ["###", "#..", "#..", "#..", "#..", "#..", "###"],
    "\\": ["#...", ".#..", ".#..", "..#.", "..#.", "...#", "...#"],
    "]": ["###", "..#", "..#", "..#", "..#", "..#", "###"],
    "^": ["..#..", ".#.#.", "#...#"],
    "_": [".....", ".....", ".....", ".....", ".....", ".....", "#####"],
    "`": ["#.", ".#"],
    # Lowercase (placed with y_offset so x-height sits at rows 2..6 of the 7px cap box!)
    "a": [".....", ".....", ".###.", "....#", ".####", "#...#", ".####"],
    "b": ["#....", "#....", "####.", "#...#", "#...#", "#...#", "####."],
    "c": [".....", ".....", ".###.", "#...#", "#....", "#...#", ".###."],
    "d": ["....#", "....#", ".####", "#...#", "#...#", "#...#", ".####"],
    "e": [".....", ".....", ".###.", "#...#", "#####", "#....", ".###."],
    "f": ["..##.", ".#...", "####.", ".#...", ".#...", ".#...", ".#..."],
    "g": [".....", ".....", ".####", "#...#", "#...#", ".####", "....#", ".###."],
    "h": ["#....", "#....", "####.", "#...#", "#...#", "#...#", "#...#"],
    "i": [".#.", "...", "##.", ".#.", ".#.", ".#.", "###"],
    "j": ["..#.", "....", ".##.", "..#.", "..#.", "..#.", "#.#.", ".#.."],
    "k": ["#...", "#...", "#..#", "#.#.", "##..", "#.#.", "#..#"],
    "l": ["##.", ".#.", ".#.", ".#.", ".#.", ".#.", "###"],
    "m": [".....", ".....", "##.#.", "#.#.#", "#.#.#", "#.#.#", "#...#"],
    "n": [".....", ".....", "####.", "#...#", "#...#", "#...#", "#...#"],
    "o": [".....", ".....", ".###.", "#...#", "#...#", "#...#", ".###."],
    "p": [".....", ".....", "####.", "#...#", "#...#", "####.", "#....", "#...."],
    "q": [".....", ".....", ".####", "#...#", "#...#", ".####", "....#", "....#"],
    "r": [".....", ".....", "#.##.", "##..#", "#....", "#....", "#...."],
    "s": [".....", ".....", ".####", "#....", ".###.", "....#", "####."],
    "t": [".#...", ".#...", "####.", ".#...", ".#...", ".#..#", "..##."],
    "u": [".....", ".....", "#...#", "#...#", "#...#", "#...#", ".####"],
    "v": [".....", ".....", "#...#", "#...#", "#...#", ".#.#.", "..#.."],
    "w": [".....", ".....", "#...#", "#...#", "#.#.#", "#.#.#", ".#.#."],
    "x": [".....", ".....", "#...#", ".#.#.", "..#..", ".#.#.", "#...#"],
    "y": [".....", ".....", "#...#", "#...#", "#...#", ".####", "....#", ".###."],
    "z": [".....", ".....", "#####", "...#.", "..#..", ".#...", "#####"],
    "{": ["..#", ".#.", ".#.", "#..", ".#.", ".#.", "..#"],
    "|": ["#", "#", "#", "#", "#", "#", "#"],
    "}": ["#..", ".#.", ".#.", "..#", ".#.", ".#.", "#.."],
    "~": [".##.#", "#..##"],
    # Vietnamese special base letters (Đ, đ, Ơ, ơ, Ư, ư)
    "Đ": [".####.", ".#...#", ".#...#", "#####.", ".#...#", ".#...#", ".####."],
    "đ": ["....#.", "...###", ".####.", "#...#.", "#...#.", "#...#.", ".####."],
    "Ơ": [".###.#", "#...#.", "#...#.", "#...#.", "#...#.", "#...#.", ".###.."],
    "ơ": ["......", ".....#", ".###.#", "#...#.", "#...#.", "#...#.", ".###.."],
    "Ư": ["#...##", "#...#.", "#...#.", "#...#.", "#...#.", "#...#.", ".###.."],
    "ư": ["......", ".....#", "#...##", "#...#.", "#...#.", "#...#.", ".####."],
    # Extra RPG & punctuation symbols
    "♥": [".##.##.", "#######", "#######", ".#####.", "..###..", "...#..."],
    "—": ["......", "......", "......", "######"],
    "–": [".....", ".....", ".....", "#####"],
    "…": [".....", ".....", ".....", ".....", ".....", ".....", "#.#.#"],
    "“": [".#.#", "#.#.", "#.#."],
    "”": [".#.#", ".#.#", "#.#."],
    "•": ["...", "...", ".#.", "###", ".#."],
    "↔": ["..#...#..", ".#.....#.", "#########", ".#.....#.", "..#...#.."],
    "→": ["...#.", "....#", "#####", "....#", "...#."],
    "←": [".#...", "#....", "#####", "#....", ".#..."],
    "↑": ["..#..", ".###.", "#.#.#", "..#..", "..#.."],
    "↓": ["..#..", "..#..", "#.#.#", ".###.", "..#.."],
    "★": ["..#..", "..#..", "#####", ".###.", "#...#"],
}

# Diacritic stamps (width x height bitmaps)
DIACRITICS = {
    "acute":    ["..#", ".#."],            # sắc (´)
    "grave":    ["#..", ".#."],            # huyền (`)
    "hook":     [".#.", "..#", ".#."],     # hỏi (̉)
    "tilde":    [".##.#", "#..##"],        # ngã (~)
    "dot":      ["#"],                     # nặng (.)
    "circum":   [".#.", "#.#"],            # mũ (^)
    "breve":    ["#.#", ".#."],            # trăng (˘)
}

# Complete Vietnamese accented composition table: char -> (base_char, vowel_mod, tone)
VN_TABLE: dict[str, tuple[str, str | None, str | None]] = {
    # A / a
    "Á": ("A", None, "acute"), "À": ("A", None, "grave"), "Ả": ("A", None, "hook"), "Ã": ("A", None, "tilde"), "Ạ": ("A", None, "dot"),
    "á": ("a", None, "acute"), "à": ("a", None, "grave"), "ả": ("a", None, "hook"), "ã": ("a", None, "tilde"), "ạ": ("a", None, "dot"),
    "Ă": ("A", "breve", None), "Ắ": ("A", "breve", "acute"), "Ằ": ("A", "breve", "grave"), "Ẳ": ("A", "breve", "hook"), "Ẵ": ("A", "breve", "tilde"), "Ặ": ("A", "breve", "dot"),
    "ă": ("a", "breve", None), "ắ": ("a", "breve", "acute"), "ằ": ("a", "breve", "grave"), "ẳ": ("a", "breve", "hook"), "ẵ": ("a", "breve", "tilde"), "ặ": ("a", "breve", "dot"),
    "Â": ("A", "circum", None), "Ấ": ("A", "circum", "acute"), "Ầ": ("A", "circum", "grave"), "Ẩ": ("A", "circum", "hook"), "Ẫ": ("A", "circum", "tilde"), "Ậ": ("A", "circum", "dot"),
    "â": ("a", "circum", None), "ấ": ("a", "circum", "acute"), "ầ": ("a", "circum", "grave"), "ẩ": ("a", "circum", "hook"), "ẫ": ("a", "circum", "tilde"), "ậ": ("a", "circum", "dot"),
    # E / e
    "É": ("E", None, "acute"), "È": ("E", None, "grave"), "Ẻ": ("E", None, "hook"), "Ẽ": ("E", None, "tilde"), "Ẹ": ("E", None, "dot"),
    "é": ("e", None, "acute"), "è": ("e", None, "grave"), "ẻ": ("e", None, "hook"), "ẽ": ("e", None, "tilde"), "ẹ": ("e", None, "dot"),
    "Ê": ("E", "circum", None), "Ế": ("E", "circum", "acute"), "Ề": ("E", "circum", "grave"), "Ể": ("E", "circum", "hook"), "Ễ": ("E", "circum", "tilde"), "Ệ": ("E", "circum", "dot"),
    "ê": ("e", "circum", None), "ế": ("e", "circum", "acute"), "ề": ("e", "circum", "grave"), "ể": ("e", "circum", "hook"), "ễ": ("e", "circum", "tilde"), "ệ": ("e", "circum", "dot"),
    # I / i (note: lowercase accented i drops its dot!)
    "Í": ("I", None, "acute"), "Ì": ("I", None, "grave"), "Ỉ": ("I", None, "hook"), "Ĩ": ("I", None, "tilde"), "Ị": ("I", None, "dot"),
    "í": ("i", None, "acute"), "ì": ("i", None, "grave"), "ỉ": ("i", None, "hook"), "ĩ": ("i", None, "tilde"), "ị": ("i", None, "dot"),
    # O / o
    "Ó": ("O", None, "acute"), "Ò": ("O", None, "grave"), "Ỏ": ("O", None, "hook"), "Õ": ("O", None, "tilde"), "Ọ": ("O", None, "dot"),
    "ó": ("o", None, "acute"), "ò": ("o", None, "grave"), "ỏ": ("o", None, "hook"), "õ": ("o", None, "tilde"), "ọ": ("o", None, "dot"),
    "Ô": ("O", "circum", None), "Ố": ("O", "circum", "acute"), "Ồ": ("O", "circum", "grave"), "Ổ": ("O", "circum", "hook"), "Ỗ": ("O", "circum", "tilde"), "Ộ": ("O", "circum", "dot"),
    "ô": ("o", "circum", None), "ố": ("o", "circum", "acute"), "ồ": ("o", "circum", "grave"), "ổ": ("o", "circum", "hook"), "ỗ": ("o", "circum", "tilde"), "ộ": ("o", "circum", "dot"),
    "Ớ": ("Ơ", None, "acute"), "Ờ": ("Ơ", None, "grave"), "Ở": ("Ơ", None, "hook"), "Ỡ": ("Ơ", None, "tilde"), "Ợ": ("Ơ", None, "dot"),
    "ớ": ("ơ", None, "acute"), "ờ": ("ơ", None, "grave"), "ở": ("ơ", None, "hook"), "ỡ": ("ơ", None, "tilde"), "ợ": ("ơ", None, "dot"),
    # U / u
    "Ú": ("U", None, "acute"), "Ù": ("U", None, "grave"), "Ủ": ("U", None, "hook"), "Ũ": ("U", None, "tilde"), "Ụ": ("U", None, "dot"),
    "ú": ("u", None, "acute"), "ù": ("u", None, "grave"), "ủ": ("u", None, "hook"), "ũ": ("u", None, "tilde"), "ụ": ("u", None, "dot"),
    "Ứ": ("Ư", None, "acute"), "Ừ": ("Ư", None, "grave"), "Ử": ("Ư", None, "hook"), "Ữ": ("Ư", None, "tilde"), "Ự": ("Ư", None, "dot"),
    "ứ": ("ư", None, "acute"), "ừ": ("ư", None, "grave"), "ử": ("ư", None, "hook"), "ữ": ("ư", None, "tilde"), "ự": ("ư", None, "dot"),
    # Y / y
    "Ý": ("Y", None, "acute"), "Ỳ": ("Y", None, "grave"), "Ỷ": ("Y", None, "hook"), "Ỹ": ("Y", None, "tilde"), "Ỵ": ("Y", None, "dot"),
    "ý": ("y", None, "acute"), "ỳ": ("y", None, "grave"), "ỷ": ("y", None, "hook"), "ỹ": ("y", None, "tilde"), "ỵ": ("y", None, "dot"),
}

# Canvas cell for each glyph: 12px wide x 15px tall
# Vertical layout inside 15px cell (y = 0..14):
#   y = 0..3 : Uppercase stacked diacritics (vowel_mod + tone)
#   y = 4..10: 7px Cap height (baseline at y = 11)
#   y = 6..10: 5px Lowercase x-height (lowercase diacritics sit neatly at y = 1..5!)
#   y = 11..13: Descenders (g, j, p, q, y) & dot-below (nặng at y = 12!)
CELL_W = 12
CELL_H = 15
CAP_TOP = 4
BASE_LINE = 11


def stamp(grid: list[list[int]], bmp: list[str], x0: int, y0: int):
    for dy, row in enumerate(bmp):
        yy = y0 + dy
        if 0 <= yy < CELL_H:
            for dx, ch in enumerate(row):
                xx = x0 + dx
                if ch == "#" and 0 <= xx < CELL_W:
                    grid[yy][xx] = 1


def render_char(ch: str) -> tuple[list[list[int]], int]:
    grid = [[0] * CELL_W for _ in range(CELL_H)]
    if ch in BASE_GLYPHS:
        bmp = BASE_GLYPHS[ch]
        bw = max(len(r) for r in bmp)
        stamp(grid, bmp, 1, CAP_TOP)
        return grid, bw

    base_ch, vmod, tone = VN_TABLE[ch]
    bmp = list(BASE_GLYPHS[base_ch])
    # Drop dot on lowercase 'i' when accented above
    if base_ch == "i" and tone and tone != "dot":
        bmp[0] = "..."
    bw = max(len(r) for r in bmp)
    bx = 1
    stamp(grid, bmp, bx, CAP_TOP)

    is_lower = base_ch.islower()
    # Visual top of the base letter body
    body_top = (CAP_TOP + 2) if is_lower else CAP_TOP
    cx = bx + bw // 2

    if vmod and tone and tone != "dot":
        # Stacked Vietnamese diacritic! Place vowel_mod tightly above body, tone slightly offset right/above
        vbmp = DIACRITICS[vmod]
        tbmp = DIACRITICS[tone]
        vw, vh = len(vbmp[0]), len(vbmp)
        tw, th = len(tbmp[0]), len(tbmp)
        vy = max(1, body_top - vh - (1 if is_lower else 0))
        vx = max(0, cx - vw // 2)
        stamp(grid, vbmp, vx, vy)
        # Place tone right-adjacent or directly above depending on space
        if tone in ("acute", "grave"):
            tx = min(CELL_W - tw, vx + vw - (1 if tone == "acute" else 0) if tone == "acute" else max(0, vx - 1))
            ty = max(0, vy - 1)
        elif tone == "hook":
            tx = min(CELL_W - tw, vx + vw - 1)
            ty = max(0, vy - 2)
        else:  # tilde
            tx = max(0, cx - tw // 2)
            ty = max(0, vy - th)
        stamp(grid, tbmp, tx, ty)
    else:
        if vmod:
            vbmp = DIACRITICS[vmod]
            vw, vh = len(vbmp[0]), len(vbmp)
            vy = max(0, body_top - vh - (1 if is_lower else 1))
            stamp(grid, vbmp, max(0, cx - vw // 2), vy)
        if tone == "dot":
            # Nặng dot centered cleanly under baseline
            dot_y = 12 if base_ch not in ("y",) else 13
            stamp(grid, DIACRITICS["dot"], cx, dot_y)
        elif tone:
            tbmp = DIACRITICS[tone]
            tw, th = len(tbmp[0]), len(tbmp)
            ty = max(0, body_top - th - (1 if is_lower else 1))
            stamp(grid, tbmp, max(0, cx - tw // 2), ty)

    return grid, bw


def main():
    all_chars = list(BASE_GLYPHS.keys()) + list(VN_TABLE.keys())
    cols = 16
    rows = (len(all_chars) + cols - 1) // cols
    atlas_w = cols * CELL_W
    atlas_h = rows * CELL_H
    img = Image.new("RGBA", (atlas_w, atlas_h), (0, 0, 0, 0))
    px = img.load()

    fnt_lines = [
        'info face="HCMUEPixelVI" size=14 bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=1,1 outline=0',
        f"common lineHeight={CELL_H} base={BASE_LINE} scaleW={atlas_w} scaleH={atlas_h} pages=1 packed=0 alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4",
        'page id=0 file="hcmue_pixel_vi.png"',
        f"chars count={len(all_chars)}",
    ]

    for idx, ch in enumerate(all_chars):
        grid, bw = render_char(ch)
        col = idx % cols
        row = idx // cols
        ox = col * CELL_W
        oy = row * CELL_H
        # Trim empty columns left/right for crisp proportional spacing
        min_x, max_x = CELL_W, -1
        for y in range(CELL_H):
            for x in range(CELL_W):
                if grid[y][x]:
                    min_x = min(min_x, x)
                    max_x = max(max_x, x)
                    px[ox + x, oy + y] = (255, 255, 255, 255)
        if ch == " ":
            gx, gw, xoff, xadv = ox, 0, 0, 4
        elif max_x < min_x:
            gx, gw, xoff, xadv = ox, 1, 0, 4
        else:
            gx = ox + min_x
            gw = max_x - min_x + 1
            xoff = 0
            xadv = max(bw, gw) + 1
        fnt_lines.append(
            f"char id={ord(ch):<5d} x={gx:<4d} y={oy:<4d} width={gw:<3d} height={CELL_H:<3d} xoffset={xoff:<2d} yoffset=0 xadvance={xadv:<3d} page=0 chnl=15"
        )

    png_path = OUT_DIR / "hcmue_pixel_vi.png"
    fnt_path = OUT_DIR / "hcmue_pixel_vi.fnt"
    img.save(png_path)
    fnt_path.write_text("\n".join(fnt_lines) + "\n", encoding="utf-8")
    print(f"Built 1:1 Crisp Vietnamese Bitmap Font: {len(all_chars)} glyphs -> {png_path.name} ({atlas_w}x{atlas_h}px) + {fnt_path.name}")


if __name__ == "__main__":
    main()
