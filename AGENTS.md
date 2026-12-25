# HCMUE Tales Agent Workflow (pstack)

All work in this repository follows the `pstack` workflow.

1. Read `~/.gemini/config/plugins/pstack/docs/harness/antigravity.md` once per session before invoking any `pstack` skill.
2. Load `~/.gemini/config/plugins/pstack/skills/poteto-mode/SKILL.md` and match each task to its playbook (`bug-fix`, `feature`, `investigation`, `refactoring`, `visual-parity`).
3. Name the data shape first. Run the `architect` skill before cross-boundary changes.
4. For bugs, reproduce on the real Godot Vulkan renderer and trace to the root cause before editing. Encode recurring checks into `tools/harness/`.
5. Run `no-comments` (`comment-sicko`) on modified files before final review.
6. Before declaring done, pass every automated verification gate:
   - `python3 tools/harness/run_all.py --scene res://scenes/world/CampusWorld.tscn` (Gates 1, 2, 2B coplanar overlap audit, 3, 4)
   - `godot --path game --windowed --resolution 1280x720 --position 20,20 --script ../tools/harness/playtest_motion_harness.gd && python3 tools/harness/analyze_motion.py`
   - Headless smoke tests on `CampusWorld.tscn` and `AssetShowcase3D.tscn`
7. Keep responses unslopped (`unslop` skill) and never commit credentials or raw gitignored references.
