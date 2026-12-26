#!/usr/bin/env python3
import json
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path("/home/kimhoanglong/agent-collab/hcmue-tale")
PFX_REC = ROOT / "tools/external/pixelfx/records"
OUT_DIR = ROOT / "game/assets/sprites/vfx"


def load_frames(sheet_png: Path, meta_json: Path) -> tuple[list[Image.Image], dict]:
    meta = json.loads(meta_json.read_text())
    pfx = meta["meta"]["pixelfx"]
    fsz = pfx["frameSize"]
    fw, fh = (int(fsz[0]), int(fsz[1])) if isinstance(fsz, list) else (int(fsz["w"]), int(fsz["h"]))
    cols = int(pfx["columns"])
    count = int(pfx["frames"])
    im = Image.open(sheet_png).convert("RGBA")
    frames = []
    for i in range(count):
        r, c = divmod(i, cols)
        frames.append(im.crop((c * fw, r * fh, (c + 1) * fw, (r + 1) * fh)))
    return frames, pfx


def binarize_alpha(im: Image.Image, threshold: int = 96) -> Image.Image:
    arr = np.asarray(im, dtype=np.uint8).copy()
    mask = arr[:, :, 3] >= threshold
    corner = arr[0, 0]
    if corner[3] >= threshold:
        diff = np.abs(arr[:, :, :3].astype(np.int16) - corner[:3].astype(np.int16)).sum(axis=-1)
        bg = diff <= 18
        if float(bg.mean()) > 0.50:
            mask &= ~bg
    arr[mask, 3] = 255
    arr[~mask] = 0
    return Image.fromarray(arr, mode="RGBA")


def build_clean_sheet(
    name: str,
    src_rel: str,
    target_frames: int,
    cols: int,
    crop_box: tuple[int, int, int, int] | None,
    alpha_threshold: int,
    fps: float,
    loop: bool,
) -> dict:
    base = PFX_REC / src_rel
    stem = base.name
    frames, _ = load_frames(base / f"{stem}.png", base / f"{stem}.json")
    idxs = np.linspace(0, len(frames) - 1, target_frames, endpoint=False).astype(int)
    picked = []
    for idx in idxs:
        f = frames[int(idx)]
        if crop_box is not None:
            f = f.crop(crop_box)
        picked.append(binarize_alpha(f, threshold=alpha_threshold))

    fw, fh = picked[0].size
    if fw % 2 == 1:
        fw += 1
    if fh % 2 == 1:
        fh += 1
    rows = (len(picked) + cols - 1) // cols
    sheet = Image.new("RGBA", (cols * fw, rows * fh), (0, 0, 0, 0))
    for i, f in enumerate(picked):
        r, c = divmod(i, cols)
        sheet.paste(f, (c * fw, r * fh))

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    transparent_ratio = float((np.asarray(sheet)[:, :, 3] == 0).mean())
    if transparent_ratio < 0.40:
        raise RuntimeError(f"VFX sheet '{name}' has opaque background (transparent={transparent_ratio:.1%})")
    out_png = OUT_DIR / f"vfx_{name}_albedo.png"
    sheet.save(out_png)
    norm = Image.new("RGBA", sheet.size, (128, 128, 255, 255))
    norm.save(OUT_DIR / f"vfx_{name}_normal.png")
    return {
        "name": name,
        "path": f"res://assets/sprites/vfx/vfx_{name}_albedo.png",
        "cols": cols,
        "rows": rows,
        "frame_count": len(picked),
        "frame_w": fw,
        "frame_h": fh,
        "fps": fps,
        "loop": loop,
    }


def build_leaf_particle_strip() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    sheet = Image.new("RGBA", (64, 16), (0, 0, 0, 0))
    palettes = [
        ((58, 128, 62, 255), (102, 178, 78, 255), (36, 82, 48, 255)),
        ((92, 160, 66, 255), (154, 212, 92, 255), (52, 102, 46, 255)),
        ((196, 146, 56, 255), (238, 198, 92, 255), (132, 86, 36, 255)),
        ((178, 102, 58, 255), (222, 148, 84, 255), (114, 58, 38, 255)),
    ]
    shapes = [
        [(6, 3), (7, 3), (5, 4), (6, 4), (7, 4), (8, 4), (4, 5), (5, 5), (6, 5), (7, 5), (8, 5), (9, 5),
         (5, 6), (6, 6), (7, 6), (8, 6), (9, 6), (6, 7), (7, 7), (8, 7), (9, 7), (7, 8), (8, 8), (10, 9), (11, 10)],
        [(9, 3), (10, 3), (8, 4), (9, 4), (10, 4), (11, 4), (7, 5), (8, 5), (9, 5), (10, 5), (11, 5),
         (6, 6), (7, 6), (8, 6), (9, 6), (10, 6), (5, 7), (6, 7), (7, 7), (8, 7), (4, 8), (5, 8), (3, 9)],
        [(5, 5), (6, 5), (7, 5), (8, 5), (4, 6), (5, 6), (6, 6), (7, 6), (8, 6), (9, 6), (10, 6),
         (4, 7), (5, 7), (6, 7), (7, 7), (8, 7), (9, 7), (10, 7), (5, 8), (6, 8), (7, 8), (8, 8), (11, 7), (12, 8)],
        [(7, 3), (8, 3), (6, 4), (7, 4), (8, 4), (9, 4), (6, 5), (7, 5), (8, 5), (9, 5),
         (5, 6), (6, 6), (7, 6), (8, 6), (9, 6), (6, 7), (7, 7), (8, 7), (7, 8), (8, 8), (7, 9), (8, 10)],
    ]
    px = sheet.load()
    for idx, (mid, hi, sh) in enumerate(palettes):
        ox = idx * 16
        pts = shapes[idx]
        min_y = min(y for _, y in pts)
        max_y = max(y for _, y in pts)
        for x, y in pts:
            col = hi if y <= min_y + 1 else (sh if y >= max_y - 1 else mid)
            px[ox + x, y] = col
    sheet.save(OUT_DIR / "vfx_leaf_particle_albedo.png")
    Image.new("RGBA", sheet.size, (128, 128, 255, 255)).save(OUT_DIR / "vfx_leaf_particle_normal.png")


def main() -> None:
    manifest = {}
    specs = [
        ("butterfly", "critters/butterfly", 24, 6, (16, 12, 112, 76), 84, 12.0, True),
        ("step_dust", "impacts/blunt-hit", 12, 4, (24, 24, 104, 72), 110, 16.0, False),
        ("lamp_motes", "holy/halo", 16, 4, (4, 8, 52, 64), 92, 10.0, True),
    ]
    for args in specs:
        entry = build_clean_sheet(*args)
        manifest[entry["name"]] = entry
        print(f"EXPORTED vfx_{entry['name']}_albedo.png ({entry['cols']}x{entry['rows']} @ {entry['frame_w']}x{entry['frame_h']})")

    build_leaf_particle_strip()
    print("EXPORTED vfx_leaf_particle_albedo.png (4x1 @ 16x16)")
    (OUT_DIR / "vfx_manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print("SUCCESS: Exported all Sea of Stars 0-mixel VFX sheets and leaf particle strip!")


if __name__ == "__main__":
    main()
