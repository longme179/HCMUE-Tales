#!/usr/bin/env python3
import json
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

OUT_DIR = Path("/home/kimhoanglong/agent-collab/hcmue-tale/tools/harness/out")
PT_DIR = OUT_DIR / "playtest"
REPORT_PATH = PT_DIR / "playtest_report.json"

PX_PER_M_X = 38.4
PX_PER_M_YZ = 27.15290039756
GROUND_REGION_START_RATIO = 0.55
MAX_BLIT_ROW_ALT = 1.5
MAX_FFT_PEAK_RATIO = 12.0
MAX_DIAG_STRIPE = 4.5


def load_active_rgb(path: str, blit_rect: list) -> np.ndarray:
    im = np.asarray(Image.open(path).convert("RGB"), dtype=np.float32)
    bx, by, bw, bh = blit_rect
    h, w, _ = im.shape
    x0 = max(0, min(w - 1, bx))
    y0 = max(0, min(h - 1, by))
    x1 = max(x0 + 1, min(w, bx + bw))
    y1 = max(y0 + 1, min(h, by + bh))
    return im[y0:y1, x0:x1]


def _shift_bilinear(img: np.ndarray, dx: float, dy: float) -> np.ndarray:
    h, w, _ = img.shape
    ys = np.clip(np.arange(h, dtype=np.float32) + dy, 0.0, h - 1.001)
    xs = np.clip(np.arange(w, dtype=np.float32) + dx, 0.0, w - 1.001)
    y0 = np.floor(ys).astype(np.int32)
    x0 = np.floor(xs).astype(np.int32)
    wy = (ys - y0)[:, None, None]
    wx = (xs - x0)[None, :, None]
    c00 = img[y0[:, None], x0[None, :]]
    c10 = img[y0[:, None], x0[None, :] + 1]
    c01 = img[y0[:, None] + 1, x0[None, :]]
    c11 = img[y0[:, None] + 1, x0[None, :] + 1]
    return (c00 * (1.0 - wx) + c10 * wx) * (1.0 - wy) + (c01 * (1.0 - wx) + c11 * wx) * wy


def analyze_sequence_shimmer(name: str, frames_meta: list, blit_rect: list) -> dict:
    imgs = [load_active_rgb(m["path"], blit_rect) for m in frames_meta]
    h, w, _ = imgs[0].shape
    scale_x = w / 640.0
    scale_y = h / 360.0
    is_fractional = (w % 640 != 0) or (h % 360 != 0)

    pair_mads = []
    pair_flicker_pcts = []
    worst_diff_vis = None
    worst_mad = -1.0

    pad = int(round(12 * scale_x))
    mask = np.ones((h, w), dtype=bool)
    mask[:pad, :] = False
    mask[-pad:, :] = False
    mask[:, :pad] = False
    mask[:, -pad:] = False
    cy, cx = h // 2, w // 2
    py_r = int(round(48 * scale_y))
    px_r = int(round(36 * scale_x))
    mask[cy - py_r:cy + py_r, cx - px_r:cx + px_r] = False

    for i in range(len(imgs) - 1):
        a = imgs[i]
        b = imgs[i + 1]
        c0 = frames_meta[i]["cam_pos"]
        c1 = frames_meta[i + 1]["cam_pos"]
        s0 = frames_meta[i]["subpixel_offset"]
        s1 = frames_meta[i + 1]["subpixel_offset"]

        dx_virt = -(((c1[0] - c0[0]) * PX_PER_M_X) + (s1[0] - s0[0]))
        dz_cam = c1[2] - c0[2]
        dy_virt = (-(dz_cam) * PX_PER_M_YZ) - (s1[1] - s0[1])

        exact_dx = dx_virt * scale_x
        exact_dy = dy_virt * scale_y
        est_dx = int(round(exact_dx))
        est_dy = int(round(exact_dy))

        best_mad = 1e9
        best_diff = None
        for sdy in range(est_dy - 6, est_dy + 7):
            for sdx in range(est_dx - 6, est_dx + 7):
                y0_a = max(pad, pad - sdy)
                y1_a = min(h - pad, h - pad - sdy)
                x0_a = max(pad, pad - sdx)
                x1_a = min(w - pad, w - pad - sdx)
                if y1_a <= y0_a + 10 or x1_a <= x0_a + 10:
                    continue
                sub_a = a[y0_a:y1_a, x0_a:x1_a]
                sub_b = b[y0_a + sdy:y1_a + sdy, x0_a + sdx:x1_a + sdx]
                sub_m = mask[y0_a:y1_a, x0_a:x1_a]
                diff = np.abs(sub_a - sub_b).mean(axis=2)
                mad = float(diff[sub_m].mean())
                if mad < best_mad:
                    best_mad = mad
                    best_diff = (diff, sub_m, y0_a, y1_a, x0_a, x1_a)

        if is_fractional:
            shifted_b = _shift_bilinear(b, exact_dx, exact_dy)
            y0_a, y1_a = pad, h - pad
            x0_a, x1_a = pad, w - pad
            diff_f = np.abs(a[y0_a:y1_a, x0_a:x1_a] - shifted_b[y0_a:y1_a, x0_a:x1_a]).mean(axis=2)
            sub_m = mask[y0_a:y1_a, x0_a:x1_a]
            mad_f = float(diff_f[sub_m].mean())
            if mad_f < best_mad:
                best_mad = mad_f
                best_diff = (diff_f, sub_m, y0_a, y1_a, x0_a, x1_a)

        diff_map, sub_m, y0_a, y1_a, x0_a, x1_a = best_diff
        flicker_pct = float((diff_map[sub_m] > 18.0).mean() * 100.0)
        pair_mads.append(best_mad)
        pair_flicker_pcts.append(flicker_pct)

        if best_mad > worst_mad:
            worst_mad = best_mad
            vis = np.zeros((h, w, 3), dtype=np.uint8)
            amp = np.clip(diff_map * 6.0, 0, 255).astype(np.uint8)
            vis[y0_a:y1_a, x0_a:x1_a, 0] = amp
            vis[y0_a:y1_a, x0_a:x1_a, 1] = np.clip(diff_map * 2.5, 0, 255).astype(np.uint8)
            vis[y0_a:y1_a, x0_a:x1_a, 2] = 28
            worst_diff_vis = vis

    avg_mad = float(np.mean(pair_mads)) if pair_mads else 999.0
    max_mad = float(np.max(pair_mads)) if pair_mads else 999.0
    avg_flicker = float(np.mean(pair_flicker_pcts)) if pair_flicker_pcts else 100.0
    max_flicker = float(np.max(pair_flicker_pcts)) if pair_flicker_pcts else 100.0

    return {
        "sequence": name,
        "active_size": f"{w}x{h}",
        "pairs": len(pair_mads),
        "avg_mad_255": round(avg_mad, 3),
        "max_mad_255": round(max_mad, 3),
        "avg_flicker_pct": round(avg_flicker, 3),
        "max_flicker_pct": round(max_flicker, 3),
        "passed": avg_mad < 2.5 and avg_flicker < 3.0,
        "worst_vis": worst_diff_vis,
    }


def analyze_scanlines(img_path: str, blit_rect: list) -> dict:
    rgb = load_active_rgb(img_path, blit_rect)
    luma = 0.299 * rgb[:, :, 0] + 0.587 * rgb[:, :, 1] + 0.114 * rgb[:, :, 2]
    h, w = luma.shape
    scale_i = max(1, int(round(h / 360.0)))

    if scale_i > 1 and h == 360 * scale_i and w == 640 * scale_i:
        native = luma.reshape(360, scale_i, 640, scale_i).mean(axis=(1, 3))
        g_full = luma[int(h * GROUND_REGION_START_RATIO):, :]
        rm = g_full.mean(axis=1)
        m_len = min(len(rm[0::2]), len(rm[1::2]))
        blit_row_alt = float(np.abs(rm[0::2][:m_len] - rm[1::2][:m_len]).mean())
    else:
        native = luma
        blit_row_alt = 0.0

    ground = native[int(native.shape[0] * GROUND_REGION_START_RATIO):, :]
    g_row_means = ground.mean(axis=1)
    hp_y = np.abs(g_row_means[1:-1] - 0.5 * (g_row_means[:-2] + g_row_means[2:]))
    native_row_stripe = float(hp_y.mean())

    g_prof = g_row_means - g_row_means.mean()
    fft_mag = np.abs(np.fft.rfft(g_prof))
    hf = fft_mag[8:]
    fft_peak_ratio = float(hf.max() / (np.median(hf) + 1e-5)) if len(hf) > 4 else 0.0

    diag_prof = []
    gh, gw = ground.shape
    for offset in range(-gh + 40, gw - 40, 2):
        d = np.diagonal(ground, offset=offset)
        if len(d) >= 40:
            diag_prof.append(float(d.mean()))
    diag_arr = np.array(diag_prof, dtype=np.float32)
    diag_stripe = float(np.abs(diag_arr[1:-1] - 0.5 * (diag_arr[:-2] + diag_arr[2:])).mean()) if len(diag_arr) > 4 else 0.0

    passed = (
        blit_row_alt < MAX_BLIT_ROW_ALT
        and fft_peak_ratio < MAX_FFT_PEAK_RATIO
        and diag_stripe < MAX_DIAG_STRIPE
    )
    return {
        "file": Path(img_path).name,
        "active_size": f"{w}x{h}",
        "blit_row_alt_255": round(blit_row_alt, 3),
        "native_row_stripe_255": round(native_row_stripe, 3),
        "ground_fft_peak_ratio": round(fft_peak_ratio, 2),
        "diag_stripe_255": round(diag_stripe, 3),
        "passed": passed,
    }


def make_contact_sheet(occ_checks: list, blit_rect: list, out_path: Path) -> None:
    tw, th = 640, 360
    cols = 2
    rows = max(1, (len(occ_checks) + cols - 1) // cols)
    pad = 16
    hdr = 34
    sheet = Image.new("RGB", (cols * tw + (cols + 1) * pad, rows * (th + hdr) + (rows + 1) * pad), (18, 22, 34))
    draw = ImageDraw.Draw(sheet)

    bx, by, bw, bh = blit_rect
    for idx, item in enumerate(occ_checks):
        r, c = divmod(idx, cols)
        x = pad + c * (tw + pad)
        y = pad + r * (th + hdr + pad)
        status = "PASS" if item["passed"] else "FAIL"
        col = (120, 240, 150) if item["passed"] else (255, 110, 110)
        op_str = f" op={item['opacity']:.2f}" if "opacity" in item else ""
        title = f"[{status}] {item['label']} ({item['actual']}{op_str})"
        draw.text((x + 6, y + 8), title, fill=col)
        raw = Image.open(item["path"]).convert("RGB")
        cropped = raw.crop((bx, by, min(raw.width, bx + bw), min(raw.height, by + bh)))
        im = cropped.resize((tw, th), Image.Resampling.NEAREST)
        sheet.paste(im, (x, y + hdr))

    sheet.save(out_path)


def main() -> int:
    if not REPORT_PATH.exists():
        print(f"ERROR: Missing {REPORT_PATH}")
        return 1

    rep = json.loads(REPORT_PATH.read_text())
    if rep.get("errors"):
        print("HARNESS ERRORS:", rep["errors"])
        return 1

    blit_rect = rep.get("blit_rect", [0, 0, 1280, 720])
    print(f"Active WorldBlitRect: pos=({blit_rect[0]},{blit_rect[1]}) size={blit_rect[2]}x{blit_rect[3]}")

    east = analyze_sequence_shimmer("walk_east_280_adv", rep["motion_east"], blit_rect)
    north = analyze_sequence_shimmer("walk_north_courtyard", rep["motion_north"], blit_rect)

    if east["worst_vis"] is not None and north["worst_vis"] is not None:
        vis = Image.new("RGB", (1280, 420), (16, 18, 28))
        e_im = Image.fromarray(east["worst_vis"]).resize((640, 360), Image.Resampling.NEAREST)
        n_im = Image.fromarray(north["worst_vis"]).resize((640, 360), Image.Resampling.NEAREST)
        vis.paste(e_im, (0, 60))
        vis.paste(n_im, (640, 60))
        d = ImageDraw.Draw(vis)
        d.text((16, 16), f"Walk East Worst Residual (6x) [{east['active_size']}] | avgMAD={east['avg_mad_255']} Flicker={east['avg_flicker_pct']}%", fill=(255, 220, 120))
        d.text((656, 16), f"Walk North Worst Residual (6x) [{north['active_size']}] | avgMAD={north['avg_mad_255']} Flicker={north['avg_flicker_pct']}%", fill=(255, 220, 120))
        vis.save(OUT_DIR / "playtest_shimmer_diff.png")

    occ_by_id = {c["id"]: c["path"] for c in rep["occlusion_checks"]}
    side_occ_path = occ_by_id.get("occ_02_block_a_side_100pct", rep["occlusion_checks"][1]["path"])
    flat_occ_path = occ_by_id.get("occ_08_z54_card_booth", rep["occlusion_checks"][-1]["path"])
    scan_checks = [
        analyze_scanlines(rep["motion_east"][len(rep["motion_east"]) // 2]["path"], blit_rect),
        analyze_scanlines(rep["motion_north"][len(rep["motion_north"]) // 2]["path"], blit_rect),
        analyze_scanlines(side_occ_path, blit_rect),
        analyze_scanlines(flat_occ_path, blit_rect),
    ]

    make_contact_sheet(rep["occlusion_checks"], blit_rect, OUT_DIR / "playtest_motion_sheet.png")

    stair = rep["stair_climb"]
    occ_all_pass = all(c["passed"] for c in rep["occlusion_checks"])
    shimmer_all_pass = east["passed"] and north["passed"]
    scan_all_pass = all(s["passed"] for s in scan_checks)
    stair_pass = bool(stair.get("reached_lau1", False))

    summary = {
        "shimmer": [
            {k: v for k, v in east.items() if k != "worst_vis"},
            {k: v for k, v in north.items() if k != "worst_vis"},
        ],
        "scanlines": scan_checks,
        "stair_climb": stair,
        "occlusion_checks": rep["occlusion_checks"],
        "overall_pass": shimmer_all_pass and scan_all_pass and occ_all_pass and stair_pass,
    }
    (OUT_DIR / "playtest_analysis.json").write_text(json.dumps(summary, indent=2))

    print("=== LIVE-MOTION PLAYTEST & OCCLUSION REPORT ===")
    for sh in summary["shimmer"]:
        print(f"  [SHIMMER] {sh['sequence']}: avg_MAD={sh['avg_mad_255']}/255 max_MAD={sh['max_mad_255']}/255 avg_flicker={sh['avg_flicker_pct']}% -> {'PASS' if sh['passed'] else 'FAIL'}")
    for sc in scan_checks:
        print(f"  [SCANLINE] {sc['file']}: blit_row_alt={sc['blit_row_alt_255']} native_row={sc['native_row_stripe_255']} fft_peak={sc['ground_fft_peak_ratio']} diag={sc['diag_stripe_255']} -> {'PASS' if sc['passed'] else 'FAIL'}")
    print(f"  [STAIR CLIMB] reached_lau1={stair_pass} final_pos={stair.get('final_pos')} state={stair.get('block_a_state')} frames={stair.get('frames')}")
    for oc in rep["occlusion_checks"]:
        print(f"  [OCCLUSION] {oc['id']}: {oc['bldg']} expected={oc['expected']} actual={oc['actual']} -> {'PASS' if oc['passed'] else 'FAIL'}")
    print(f"  Contact sheet: {OUT_DIR / 'playtest_motion_sheet.png'}")
    print(f"  Shimmer diff:  {OUT_DIR / 'playtest_shimmer_diff.png'}")
    print(f"OVERALL: {'PASS' if summary['overall_pass'] else 'FAIL'}")
    return 0 if summary["overall_pass"] else 1


if __name__ == "__main__":
    sys.exit(main())
