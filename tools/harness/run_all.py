#!/usr/bin/env python3
"""
HCMUE Tales — Master Verification Harness Runner (4 Gates):
  Gate 1: 0-Mixel Pixel Asset Auditor (audit_assets.py)
  Gate 2: 1:1 Real-World Scale, Travel-Time & Texel Projection Harness (metric_scale_harness.gd)
  Gate 3: RTX Vulkan Forward+ Native 640x360 Viewpoint Capture (capture_views.gd)
  Gate 4: Sea of Stars Quantitative Visual Benchmark + Side-by-Side Contact Sheet (visual_benchmark.py)

Usage:
  python3 tools/harness/run_all.py --scene res://scenes/world/Zone12Campus.tscn
"""
from __future__ import annotations
import argparse
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path("/home/kimhoanglong/agent-collab/hcmue-tale")
OUT_DIR = ROOT / "tools/harness/out"


def run_step(label: str, cmd: list[str], timeout: int = 90) -> tuple[int, str]:
    print(f"\n=== [{label}] ===")
    print("CMD:", " ".join(cmd))
    proc = subprocess.run(cmd, cwd=str(ROOT), capture_output=True, text=True, timeout=timeout)
    out = (proc.stdout or "") + ("\n" + proc.stderr if proc.stderr else "")
    for line in out.strip().splitlines()[-15:]:
        print(" ", line)
    return proc.returncode, out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--scene", default="res://scenes/world/Zone12Campus.tscn")
    args = ap.parse_args()
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    # Gate 1: Asset 0-Mixel Audit
    rc_audit, _ = run_step("GATE 1: Pixel Asset 0-Mixel Audit", [
        sys.executable, "tools/pixel_pipeline/audit_assets.py"
    ])

    # Gate 2: Headless 1:1 Metric Scale & Travel-Time Harness
    rc_metric, _ = run_step("GATE 2: 1:1 Metric Scale & Travel-Time Harness", [
        "godot", "--headless", "--path", "game",
        "--script", "../tools/harness/metric_scale_harness.gd",
        "--", "--scene", args.scene,
    ])
    metric_path = OUT_DIR / "metric_report.json"
    metric_rep = json.loads(metric_path.read_text()) if metric_path.exists() else {"passed": False}

    # Gate 3: Vulkan Forward+ Native 640x360 Viewpoint Capture
    rc_cap, _ = run_step("GATE 3: Vulkan Forward+ Native 640x360 Capture", [
        "godot", "--path", "game", "--windowed", "--resolution", "640x360", "--position", "20,20",
        "--script", "../tools/harness/capture_views.gd",
        "--", "--scene", args.scene,
    ])

    # Gate 4: Sea of Stars Quantitative Visual Benchmark
    rc_vis, _ = run_step("GATE 4: Sea of Stars Visual Benchmark", [
        sys.executable, "tools/harness/visual_benchmark.py"
    ])
    vis_path = OUT_DIR / "visual_report.json"
    vis_rep = json.loads(vis_path.read_text()) if vis_path.exists() else {"passed": False}

    gate_summary = {
        "scene": args.scene,
        "gate_1_asset_audit": rc_audit == 0,
        "gate_2_metric_scale": bool(metric_rep.get("passed", False)),
        "gate_3_vulkan_capture": rc_cap == 0,
        "gate_4_visual_benchmark": bool(vis_rep.get("passed", False)),
        "metric_passed": f"{metric_rep.get('passed_count', 0)}/{metric_rep.get('total_count', 0)}",
        "visual_passed": f"{vis_rep.get('passed_count', 0)}/{vis_rep.get('total_count', 0)}",
        "comparison_sheet": vis_rep.get("comparison_sheet", ""),
    }
    all_ok = all([
        gate_summary["gate_1_asset_audit"],
        gate_summary["gate_2_metric_scale"],
        gate_summary["gate_3_vulkan_capture"],
        gate_summary["gate_4_visual_benchmark"],
    ])
    gate_summary["all_passed"] = all_ok
    (OUT_DIR / "scorecard.json").write_text(json.dumps(gate_summary, indent=2), encoding="utf-8")

    # Emit readable Markdown scorecard
    md = [
        f"# HCMUE Tales Harness Scorecard (`{args.scene}`)",
        "",
        f"- **Overall:** `{'PASS' if all_ok else 'FAIL'}`",
        f"- **Gate 1 (0-Mixel Asset Audit):** `{'PASS' if gate_summary['gate_1_asset_audit'] else 'FAIL'}`",
        f"- **Gate 2 (1:1 Metric Scale & Travel-Time):** `{'PASS' if gate_summary['gate_2_metric_scale'] else 'FAIL'}` ({gate_summary['metric_passed']})",
        f"- **Gate 3 (Vulkan Forward+ Capture):** `{'PASS' if gate_summary['gate_3_vulkan_capture'] else 'FAIL'}`",
        f"- **Gate 4 (Sea of Stars Visual Benchmark):** `{'PASS' if gate_summary['gate_4_visual_benchmark'] else 'FAIL'}` ({gate_summary['visual_passed']})",
        "",
        "## Gate 2 — Metric Scale & Travel-Time Checks",
        "| Check | Status | Actual | Expected | Detail |",
        "| :--- | :---: | :---: | :---: | :--- |",
    ]
    for c in metric_rep.get("checks", []):
        st = "PASS" if c["passed"] else "**FAIL**"
        md.append(f"| `{c['id']}` | {st} | `{c['actual']}` | `{c['expected']}` | {c['detail']} |")

    md += [
        "",
        "## Gate 4 — Sea of Stars Visual Benchmark Views",
        "| View | Lighting | Status | lum_mean | blown% | flat | mid_edge | mid/hard | warmth_split | Failed Metrics |",
        "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |",
    ]
    for v in vis_rep.get("views", []):
        m = v["metrics"]
        fails = [c["metric"] for c in v["checks"] if not c["passed"]]
        st = "PASS" if v["passed"] else "**FAIL**"
        md.append(
            f"| `{v['id']}` | {v['lighting']} | {st} | {m['lum_mean']:.3f} | {m['blown_pct']:.2f}% | "
            f"{m['flat_ratio']:.3f} | {m['mid_edge']:.3f} | {m['mid_to_hard']:.2f} | {m['warmth_split']:+.3f} | "
            f"{', '.join(fails) if fails else '—'} |"
        )
    (OUT_DIR / "scorecard.md").write_text("\n".join(md) + "\n", encoding="utf-8")

    print("\n================ HARNESS SCORECARD ================")
    print(json.dumps(gate_summary, indent=2))
    return 0 if all_ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
