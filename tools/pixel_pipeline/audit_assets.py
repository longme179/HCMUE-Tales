#!/usr/bin/env python3
"""
Automated 0-Mixel & Normal-Map Quality Auditor for HCMUE Tales.
Checks EVERY PNG under game/assets/:
  1. Strict binary alpha (0 or 255 — zero fuzzy anti-aliased edge pixels!).
  2. Strict pixel-grid dimensions (tiles divisible by 16; characters 96x152; portraits 64x64).
  3. Normal map unit-vector & +Z camera-facing validation.
  4. Paired material completeness (every non-portrait albedo has matching _normal.png).
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path("/home/kimhoanglong/agent-collab/hcmue-tale/game/assets")
errors: list[str] = []
checked = 0

for png in sorted(ROOT.rglob("*.png")):
    checked += 1
    rel = png.relative_to(ROOT).as_posix()
    img = Image.open(png).convert("RGBA")
    arr = np.asarray(img)
    h, w, _ = arr.shape

    # 1. Strict binary alpha check (0 or 255)
    alpha = arr[:, :, 3]
    bad_alpha = np.count_nonzero((alpha > 0) & (alpha < 255))
    if bad_alpha > 0:
        errors.append(f"[ALPHA-BLUR] {rel}: {bad_alpha} semi-transparent pixels (anti-aliasing forbidden!)")

    # 2. Grid dimension checks
    if rel.startswith("sprites/tiles/") and (w % 16 != 0 or h % 16 != 0):
        errors.append(f"[GRID] {rel}: {w}x{h} not divisible by 16")
    if rel.startswith("sprites/characters/"):
        if "_v2_" in rel:
            if (w, h) != (96, 184):
                errors.append(f"[GRID] {rel}: v2 character sheet must be 96x184 (4x4 of 24x46 = 1.70m), got {w}x{h}")
        elif (w, h) != (96, 152):
            errors.append(f"[GRID] {rel}: legacy character sheet must be 96x152 (4x4 of 24x38), got {w}x{h}")
    if rel.startswith("sprites/portraits/") and (w, h) != (64, 64):
        errors.append(f"[GRID] {rel}: portrait must be 64x64, got {w}x{h}")

    # 3. Normal map validation
    if rel.endswith("_normal.png"):
        opaque = alpha == 255
        if np.any(opaque):
            rgb = arr[opaque, :3].astype(np.float32) / 255.0 * 2.0 - 1.0
            lens = np.linalg.norm(rgb, axis=1)
            if np.min(lens) < 0.85 or np.max(lens) > 1.15:
                errors.append(f"[NORMAL-LEN] {rel}: vector length out of range [{np.min(lens):.2f}, {np.max(lens):.2f}]")
            if np.min(rgb[:, 2]) < 0.0:
                errors.append(f"[NORMAL-Z] {rel}: negative Z normal facing away from camera")

    # 4. Paired normal check for world albedos
    if rel.endswith("_albedo.png") and not rel.startswith("sprites/portraits/"):
        norm_p = png.with_name(png.name.replace("_albedo.png", "_normal.png"))
        if not norm_p.exists():
            errors.append(f"[MISSING-NORMAL] {rel}: missing {norm_p.name}")

print(f"Audited {checked} PNG assets under {ROOT}")
if errors:
    print(f"FAILED with {len(errors)} error(s):")
    for e in errors:
        print("  ", e)
    sys.exit(1)
print("PASSED: 100% 0-mixel binary alpha, grid-aligned dimensions, and valid Normal Maps!")
