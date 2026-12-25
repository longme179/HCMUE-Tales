#!/usr/bin/env python3
"""
HCMUE Tales — Sea of Stars Quantitative Visual Benchmark & Side-by-Side Contact Sheet Generator.
Evaluates captured native 640x360 Vulkan frames against our empirically measured Sea of Stars gates
(luminance, blowout clipping, saturation, texture cluster richness, warmth split, zero edge void).
"""
from __future__ import annotations
import json
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path("/home/kimhoanglong/agent-collab/hcmue-tale")
CONTRACT_PATH = ROOT / "tools/harness/world_contract.json"
CAPTURES_MANIFEST = ROOT / "tools/harness/out/captures/manifest.json"
SOS_NAT_DIR = ROOT / "research/raw/sea_of_stars/frames_640x360"
OUT_REPORT = ROOT / "tools/harness/out/visual_report.json"
OUT_SHEET = ROOT / "tools/harness/out/comparison_sheet.png"


def compute_metrics(img_rgb: np.ndarray) -> dict[str, float]:
    arr = img_rgb.astype(np.float32) / 255.0
    lum = 0.2126 * arr[..., 0] + 0.7152 * arr[..., 1] + 0.0722 * arr[..., 2]
    mx = arr.max(axis=-1)
    mn = arr.min(axis=-1)
    sat = np.divide(mx - mn, np.maximum(mx, 1e-6))

    gx = np.abs(arr[:, 1:, :] - arr[:, :-1, :]).mean(axis=-1)
    gy = np.abs(arr[1:, :, :] - arr[:-1, :, :]).mean(axis=-1)
    grad = 0.5 * (gx[:-1, :] + gy[:, :-1])

    flat_ratio = float((grad < 0.015).mean())
    mid_edge = float(((grad >= 0.03) & (grad < 0.18)).mean())
    hard_edge = float((grad >= 0.18).mean())
    mid_to_hard = mid_edge / max(1e-5, hard_edge)

    blown_pct = float(((img_rgb[..., 0] >= 250) & (img_rgb[..., 1] >= 245) & (img_rgb[..., 2] >= 220)).mean() * 100.0)

    p20, p80 = np.percentile(lum, 20), np.percentile(lum, 80)
    sh = arr[lum <= p20]
    hi = arr[lum >= p80]
    sh_warm = float((sh[:, 0] - sh[:, 2]).mean()) if len(sh) else 0.0
    hi_warm = float((hi[:, 0] - hi[:, 2]).mean()) if len(hi) else 0.0
    warmth_split = hi_warm - sh_warm

    # Edge void detection: columns/rows along outer border with zero variance (abrupt world cutoff!)
    h, w, _ = img_rgb.shape
    edge_void_px = 0
    for strip in (img_rgb[:, :16, :], img_rgb[:, w - 16:, :], img_rgb[:16, :, :], img_rgb[h - 16:, :, :]):
        # Detect pixels nearly identical to the strip's mode border pixel (solid void color)
        corner_col = strip[0, 0].astype(np.float32)
        dist = np.abs(strip.astype(np.float32) - corner_col).mean(axis=-1)
        # Only flag if an entire border strip is >= 70% solid monotone color
        if float((dist < 2.0).mean()) > 0.70:
            edge_void_px += int((dist < 2.0).sum())
    edge_void_pct = float(edge_void_px / (h * w) * 100.0)

    return {
        "lum_mean": round(float(lum.mean()), 4),
        "lum_p05": round(float(np.percentile(lum, 5)), 4),
        "lum_p95": round(float(np.percentile(lum, 95)), 4),
        "sat_mean": round(float(sat.mean()), 4),
        "blown_pct": round(blown_pct, 4),
        "flat_ratio": round(flat_ratio, 4),
        "mid_edge": round(mid_edge, 4),
        "hard_edge": round(hard_edge, 4),
        "mid_to_hard": round(mid_to_hard, 3),
        "sh_warm": round(sh_warm, 4),
        "hi_warm": round(hi_warm, 4),
        "warmth_split": round(warmth_split, 4),
        "edge_void_pct": round(edge_void_pct, 3),
    }


def evaluate_view(metrics: dict[str, float], gate: dict[str, float]) -> list[dict]:
    checks = []

    def chk(name: str, ok: bool, actual, expected):
        checks.append({"metric": name, "passed": ok, "actual": actual, "expected": expected})

    chk("lum_mean", gate["lum_mean_min"] <= metrics["lum_mean"] <= gate["lum_mean_max"],
        metrics["lum_mean"], [gate["lum_mean_min"], gate["lum_mean_max"]])
    chk("lum_p05", gate["lum_p05_min"] <= metrics["lum_p05"] <= gate["lum_p05_max"],
        metrics["lum_p05"], [gate["lum_p05_min"], gate["lum_p05_max"]])
    chk("blown_pct", metrics["blown_pct"] <= gate["blown_pct_max"],
        metrics["blown_pct"], f"<= {gate['blown_pct_max']}%")
    chk("sat_mean", gate["sat_mean_min"] <= metrics["sat_mean"] <= gate["sat_mean_max"],
        metrics["sat_mean"], [gate["sat_mean_min"], gate["sat_mean_max"]])
    chk("flat_ratio", metrics["flat_ratio"] <= gate["flat_ratio_max"],
        metrics["flat_ratio"], f"<= {gate['flat_ratio_max']}")
    chk("mid_edge", metrics["mid_edge"] >= gate["mid_edge_min"],
        metrics["mid_edge"], f">= {gate['mid_edge_min']}")
    chk("mid_to_hard", metrics["mid_to_hard"] >= gate["mid_to_hard_min"],
        metrics["mid_to_hard"], f">= {gate['mid_to_hard_min']}")
    chk("warmth_split", metrics["warmth_split"] >= gate["warmth_split_min"],
        metrics["warmth_split"], f">= {gate['warmth_split_min']}")
    chk("edge_void_pct", metrics["edge_void_pct"] <= gate["edge_void_pct_max"],
        metrics["edge_void_pct"], f"<= {gate['edge_void_pct_max']}%")
    return checks


def main() -> int:
    contract = json.loads(CONTRACT_PATH.read_text(encoding="utf-8"))
    manifest = json.loads(CAPTURES_MANIFEST.read_text(encoding="utf-8"))
    gates = contract["visual_gates"]

    results = []
    sheet_rows = []
    total_checks = 0
    passed_checks = 0

    for cap in manifest.get("captures", []):
        p = Path(cap["native_path"])
        im = Image.open(p).convert("RGB")
        arr = np.array(im)
        lighting = cap.get("lighting", "day")
        gate = gates.get(lighting, gates["day"])
        metrics = compute_metrics(arr)
        checks = evaluate_view(metrics, gate)
        view_pass = all(c["passed"] for c in checks)
        total_checks += len(checks)
        passed_checks += sum(1 for c in checks if c["passed"])

        sos_ref_name = cap.get("sos_ref", "")
        sos_ref_path = SOS_NAT_DIR / sos_ref_name if sos_ref_name else None
        sos_metrics = None
        sos_img = None
        if sos_ref_path and sos_ref_path.exists():
            sos_img = Image.open(sos_ref_path).convert("RGB")
            sos_arr = np.array(sos_img)
            # Exclude tiny YouTube chapter pill at bottom of brisk clips
            if sos_ref_name.startswith("brisk_"):
                sos_metrics = compute_metrics(sos_arr[:310])
            else:
                sos_metrics = compute_metrics(sos_arr)

        results.append({
            "id": cap["id"],
            "label": cap["label"],
            "lighting": lighting,
            "passed": view_pass,
            "metrics": metrics,
            "sos_ref": sos_ref_name,
            "sos_metrics": sos_metrics,
            "checks": checks,
        })
        sheet_rows.append((cap, im, view_pass, metrics, checks, sos_img, sos_ref_name, sos_metrics))

    # Build Side-by-Side Comparison Sheet (Left: HCMUE Tales 640x360 | Right: Sea of Stars Ref 640x360)
    if sheet_rows:
        row_h = 360 + 44
        sheet = Image.new("RGB", (640 * 2 + 24, row_h * len(sheet_rows) + 16), (18, 20, 28))
        draw = ImageDraw.Draw(sheet)
        for idx, (cap, im, vpass, met, chks, sos_img, sos_name, sos_met) in enumerate(sheet_rows):
            y0 = 8 + idx * row_h
            badge = "PASS" if vpass else "FAIL"
            badge_col = (80, 230, 120) if vpass else (255, 95, 95)
            fails = [c["metric"] for c in chks if not c["passed"]]
            hdr_left = f"[{badge}] {cap['label']} | lum={met['lum_mean']:.2f} blow={met['blown_pct']:.2f}% flat={met['flat_ratio']:.2f} mid={met['mid_edge']:.2f}"
            if fails:
                hdr_left += f" | FAIL: {','.join(fails[:4])}"
            draw.text((8, y0 + 4), hdr_left, fill=badge_col)
            sheet.paste(im, (8, y0 + 26))

            if sos_img is not None:
                hdr_right = f"Sea of Stars REF: {sos_name}"
                if sos_met:
                    hdr_right += f" | lum={sos_met['lum_mean']:.2f} blow={sos_met['blown_pct']:.2f}% flat={sos_met['flat_ratio']:.2f} mid={sos_met['mid_edge']:.2f}"
                draw.text((656, y0 + 4), hdr_right, fill=(245, 220, 145))
                sheet.paste(sos_img, (656, y0 + 26))
        sheet.save(OUT_SHEET)

    report = {
        "scene": manifest.get("scene", ""),
        "passed": passed_checks == total_checks and total_checks > 0,
        "passed_count": passed_checks,
        "total_count": total_checks,
        "comparison_sheet": str(OUT_SHEET),
        "views": results,
    }
    OUT_REPORT.write_text(json.dumps(report, indent=2), encoding="utf-8")
    status = "PASS" if report["passed"] else "FAIL"
    print(f"VISUAL_HARNESS_RESULT={status} passed={passed_checks}/{total_checks} sheet={OUT_SHEET}")
    return 0 if report["passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
