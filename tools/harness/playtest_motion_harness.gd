extends SceneTree
## HCMUE Tales v2.3 — Automated Live-Motion Playtest & Building Occlusion Harness
## Captures the REAL final blitted 1280x720 screen (AFTER pixel_blit.gdshader + subpixel_offset!)
## during real PlayerController3D movement, stair climbing, and multi-floor building occlusion.
## Run:
##   godot --path game --windowed --resolution 1280x720 --position 20,20 --script ../tools/harness/playtest_motion_harness.gd

const OUT_DIR := "/home/kimhoanglong/agent-collab/hcmue-tale/tools/harness/out/playtest"
const SCENE_PATH := "res://scenes/world/CampusWorld.tscn"

var _scene: Node = null
var _player: CharacterBody3D = null
var _cam_rig: Node = null
var _occlusion: Node = null
var _phase: int = 0
var _frame_in_phase: int = 0
var _phase_time: float = 0.0
var _results: Dictionary = {
	"blit_rect": [0, 0, 1280, 720],
	"motion_east": [],
	"motion_north": [],
	"stair_climb": {},
	"occlusion_checks": [],
	"errors": [],
}

var _occ_tests := [
	{"id": "occ_01_block_a_front", "label": "Front of Block A & Split Portico (FULL)", "pos": Vector3(76.5, 0.0, -9.5), "cam_override": Vector3(76.5, 5.5, -16.5), "bldg": "bldg_block_a", "expect": "FULL"},
	{"id": "occ_02_block_a_behind_f0", "label": "Behind Block A West Wing (OCC_0: Floor 0 Only)", "pos": Vector3(46.0, 0.0, -45.0), "bldg": "bldg_block_a", "expect": "OCC_0"},
	{"id": "occ_03_block_a_behind_f0_center", "label": "Behind Block A Center (OCC_0: Floor 0 Only)", "pos": Vector3(76.5, 0.0, -45.5), "bldg": "bldg_block_a", "expect": "OCC_0"},
	{"id": "occ_04_block_a_lau1_stairs", "label": "Block A Floor 1 Portico Deck (OCC_1: Floor 0-1 Only)", "pos": Vector3(76.5, 4.15, -17.5), "bldg": "bldg_block_a", "expect": "OCC_1"},
	{"id": "occ_05_block_a_lau1_inside", "label": "Block A Floor 1 Sanh A Interior (OCC_1)", "pos": Vector3(76.5, 4.15, -24.5), "bldg": "bldg_block_a", "expect": "OCC_1"},
	{"id": "occ_06_bookshop_behind", "label": "Behind Gate 2 Bookshop (OCC_0 + Player Silhouette)", "pos": Vector3(5.0, 0.0, -14.2), "bldg": "bldg_gate2_bookshop", "expect": "OCC_0"},
	{"id": "occ_07_block_b_behind", "label": "Behind 7F Block B (OCC_0)", "pos": Vector3(80.0, 0.0, -104.5), "bldg": "bldg_block_b", "expect": "OCC_0"},
	{"id": "occ_08_gate2_walk_blit", "label": "Gate 2 Live Walk Blitted Screen (Zero Scanlines)", "pos": Vector3(13.81, 0.0, 2.0), "bldg": "bldg_block_a", "expect": "FULL"},
]
var _occ_idx: int = 0


func _process(delta: float) -> bool:
	_phase_time += delta
	match _phase:
		0:
			# Request borderless 1280x720 so tiling WMs keep exact 2x integer layout
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
			DisplayServer.window_set_size(Vector2i(1280, 720))
			DirAccess.make_dir_recursive_absolute(OUT_DIR + "/east")
			DirAccess.make_dir_recursive_absolute(OUT_DIR + "/north")
			DirAccess.make_dir_recursive_absolute(OUT_DIR + "/occ")
			var ps := load(SCENE_PATH) as PackedScene
			if ps == null:
				_results["errors"].append("Failed to load " + SCENE_PATH)
				_finish()
				return true
			_scene = ps.instantiate()
			root.add_child(_scene)
			_player = _find_by_class(_scene, "CharacterBody3D") as CharacterBody3D
			_cam_rig = _scene.get_node_or_null("WorldViewport/World3D/PixelCameraRig")
			_occlusion = _scene.get_node_or_null("BuildingOcclusionController")
			if _player == null or _cam_rig == null or _occlusion == null:
				_results["errors"].append("Missing core nodes: player=%s cam=%s occ=%s" % [str(_player), str(_cam_rig), str(_occlusion)])
				_finish()
				return true
			_phase = 1
			_frame_in_phase = 0
			_phase_time = 0.0
			return false

		1:
			# Settle 10 frames at Gate 2 start before walking East
			_frame_in_phase += 1
			if _frame_in_phase == 1:
				_teleport(Vector3(14.0, 0.0, 2.1))
			if _frame_in_phase >= 10:
				var blit := _scene.get_node("WorldBlitRect") as TextureRect
				if blit:
					_results["blit_rect"] = [int(blit.position.x), int(blit.position.y), int(blit.size.x), int(blit.size.y)]
				Input.action_press("move_right")
				_phase = 2
				_frame_in_phase = 0
				_phase_time = 0.0
			return false

		2:
			# Phase 2: Walk East along 280 ADV sidewalk & asphalt (14 frames, capture every frame!)
			_frame_in_phase += 1
			if _frame_in_phase >= 3 and _frame_in_phase <= 16:
				var idx := _frame_in_phase - 3
				var path := "%s/east/f_%02d.png" % [OUT_DIR, idx]
				_capture_screen(path)
				_results["motion_east"].append(_frame_meta(idx, path))
			if _frame_in_phase >= 17:
				Input.action_release("move_right")
				_teleport(Vector3(13.81, 0.0, -3.5))
				_phase = 3
				_frame_in_phase = 0
			return false

		3:
			# Settle 8 frames before walking North into courtyard/West Spine
			_frame_in_phase += 1
			if _frame_in_phase >= 8:
				Input.action_press("move_up")
				_phase = 4
				_frame_in_phase = 0
			return false

		4:
			# Phase 4: Walk North into courtyard / Block A drive (14 frames)
			_frame_in_phase += 1
			if _frame_in_phase >= 3 and _frame_in_phase <= 16:
				var idx := _frame_in_phase - 3
				var path := "%s/north/f_%02d.png" % [OUT_DIR, idx]
				_capture_screen(path)
				_results["motion_north"].append(_frame_meta(idx, path))
			if _frame_in_phase >= 17:
				Input.action_release("move_up")
				# Setup Phase 5: Physical stair climb from base of Block A Grand Stairs!
				_teleport(Vector3(75.5, 0.0, -9.2))
				_phase = 5
				_frame_in_phase = 0
				_phase_time = 0.0
			return false

		5:
			# Phase 5: Physically jog up Block A Grand Central Stairs to Floor 1 (+4.15m) using real elapsed seconds!
			_frame_in_phase += 1
			if _frame_in_phase == 4:
				Input.action_press("move_up")
				Input.action_press("cancel")
			if _phase_time >= 7.5 or _player.global_position.y >= 4.05:
				Input.action_release("move_up")
				Input.action_release("cancel")
				_results["stair_climb"] = {
					"frames": _frame_in_phase,
					"elapsed_s": snappedf(_phase_time, 0.01),
					"final_pos": [_player.global_position.x, _player.global_position.y, _player.global_position.z],
					"block_a_state": String(_occlusion.call("get_building_state", "bldg_block_a")),
					"reached_lau1": _player.global_position.y >= 4.0,
				}
				print("STAIR_CLIMB: elapsed=%.2fs frames=%d pos=%s state=%s" % [
					_phase_time, _frame_in_phase, str(_player.global_position), _results["stair_climb"]["block_a_state"]
				])
				_phase = 6
				_occ_idx = 0
				_frame_in_phase = 0
				_phase_time = 0.0
			return false

		6:
			# Phase 6: Deterministic building occlusion captures across all 8 test spots
			if _occ_idx >= _occ_tests.size():
				_finish()
				return true

			var t: Dictionary = _occ_tests[_occ_idx]
			if _frame_in_phase == 0:
				_teleport(t["pos"] as Vector3)
				if t.has("cam_override"):
					_cam_rig.set("target_path", NodePath())
					_cam_rig.call("snap_immediately", t["cam_override"] as Vector3)
				else:
					_cam_rig.set("target_path", _cam_rig.get_path_to(_player))
				if String(t["id"]) == "occ_08_gate2_walk_blit":
					Input.action_press("move_right")
			_frame_in_phase += 1
			if _frame_in_phase >= 10:
				if String(t["id"]) == "occ_08_gate2_walk_blit":
					Input.action_release("move_right")
				var actual := String(_occlusion.call("get_building_state", String(t["bldg"])))
				var expected := String(t["expect"])
				var path := "%s/occ/%s.png" % [OUT_DIR, String(t["id"])]
				_capture_screen(path)
				var passed := (actual == expected)
				_results["occlusion_checks"].append({
					"id": String(t["id"]),
					"label": String(t["label"]),
					"bldg": String(t["bldg"]),
					"expected": expected,
					"actual": actual,
					"passed": passed,
					"path": path,
					"player_pos": [_player.global_position.x, _player.global_position.y, _player.global_position.z],
				})
				print("OCCLUSION %s: bldg=%s expected=%s actual=%s -> %s" % [
					String(t["id"]), String(t["bldg"]), expected, actual, "PASS" if passed else "FAIL"
				])
				_occ_idx += 1
				_frame_in_phase = 0
			return false

	return false


func _teleport(pos: Vector3) -> void:
	_player.velocity = Vector3.ZERO
	_player.global_position = pos
	_occlusion.call("update_occlusion", pos)
	_cam_rig.call("snap_immediately", pos)


func _frame_meta(idx: int, path: String) -> Dictionary:
	var cam := _cam_rig.get_node("Camera3D") as Camera3D
	var blit := _scene.get_node("WorldBlitRect") as TextureRect
	var sub_px := Vector2.ZERO
	if blit and blit.material is ShaderMaterial:
		sub_px = (blit.material as ShaderMaterial).get_shader_parameter("subpixel_offset")
	return {
		"idx": idx,
		"path": path,
		"player_pos": [_player.global_position.x, _player.global_position.y, _player.global_position.z],
		"cam_pos": [cam.global_position.x, cam.global_position.y, cam.global_position.z],
		"subpixel_offset": [sub_px.x, sub_px.y],
	}


func _capture_screen(path: String) -> void:
	var img := root.get_viewport().get_texture().get_image()
	if img and not img.is_empty():
		img.save_png(path)


func _finish() -> void:
	var f := FileAccess.open(OUT_DIR + "/playtest_report.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(_results, "  "))
		f.close()
	print("PLAYTEST_HARNESS_DONE -> " + OUT_DIR + "/playtest_report.json")


func _find_by_class(node: Node, cls_name: String) -> Node:
	if node.get_class() == cls_name:
		return node
	for c in node.get_children():
		var res := _find_by_class(c, cls_name)
		if res:
			return res
	return null
