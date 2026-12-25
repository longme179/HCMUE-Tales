# HCMUE Tales Agent Workflow

## 1. Engineering and Codebase Management (`pstack` — Primary)
All engineering, architecture, debugging, code review, and verification follow `pstack`.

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

## 2. Visual Art, Shader, and Level Design (`Claude-Code-Game-Studios` — Local Tooling)
For art direction, environment composition, shader look-dev, and architectural polish (replacing generic Godot box looks), consult the local gitignored studio reference at `tools/external/Claude-Code-Game-Studios/`:
- Art and visual craft agents: `.claude/agents/art-director.md`, `technical-artist.md`, `godot-shader-specialist.md`, `level-designer.md`, `world-builder.md`.
- Art and design skills: `.claude/skills/art-bible`, `asset-spec`, `asset-audit`, `team-level`, `team-polish`, `design-review`.
- Keep `pstack` in charge of code structure, diff discipline, and verification gates.

## 3. Pixel-Art VFX Remixing (`pixelfx` — Local Workbench)
Use `tools/external/pixelfx/` (`skills/pixelfx`, `tools/list.mjs`, `tools/render.mjs`, `tools/sheets.mjs`) to browse, recolor, and remix pixel-art VFX into the Sea of Stars palette. Export clean 0-mixel PNG sprite sheets into `game/assets/sprites/vfx/` and verify them with `tools/pixel_pipeline/audit_assets.py`.
