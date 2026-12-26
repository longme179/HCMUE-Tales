extends SceneTree

enum Phase {
	BOOT,
	SETTLE_EAST,
	WALK_EAST,
	SETTLE_NORTH,
	WALK_NORTH,
	STAIR_CLIMB,
	OCCLUSION_SWEEP,
}

const OUT_DIR := "/home/kimhoanglong/agent-collab/hcmue-tale/tools/harness/out/playtest"
const SCENE_PATH := "res://scenes/world/CampusWorld.tscn"
const JUMP_TEST_HOP_VELOCITY := 4.45
const DEFAULT_SETTLE_FRAMES := 10
const JUMP_APEX_SETTLE_FRAMES := 14

var _scene: Node = null
var _player: CharacterBody3D = null
var _cam_rig: Node = null
var _occlusion: Node = null
var _phase: Phase = Phase.BOOT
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
	{"id": "occ_01_courtyard_corner_clean", "label": "Courtyard Corner + Calm Road (FULL)", "pos": Vector3(17.5, 0.0, -13.5), "bldg": "bldg_block_a", "expect": "FULL", "op_min": 0.99, "op_max": 1.01, "expect_shadow_proxies": false},
	{"id": "occ_02_block_a_side_100pct", "label": "Sidewalk Outer Edge 2.2m (FULL op=1.00)", "pos": Vector3(14.92, 0.0, -28.0), "bldg": "bldg_block_a", "expect": "FULL", "op_min": 0.99, "op_max": 1.01, "expect_shadow_proxies": false},
	{"id": "occ_03_block_a_side_50pct", "label": "Sidewalk Mid 1.1m (FADE op=0.50 + Shadow)", "pos": Vector3(16.02, 0.0, -28.0), "bldg": "bldg_block_a", "expect": "FADE_0", "op_min": 0.45, "op_max": 0.55, "expect_shadow_proxies": true},
	{"id": "occ_04_block_a_east_colonnade", "label": "Block A Ground Terracotta Colonnade + IT Center (OCC_0)", "pos": Vector3(95.0, 0.0, -21.5), "bldg": "bldg_block_a", "expect": "OCC_0", "op_min": 0.0, "op_max": 0.01, "expect_shadow_proxies": true, "jump_test": true},
	{"id": "occ_05_block_a_lau1_compass_lobby", "label": "Block A Lau 1 Compass Lobby + 4 Columns (OCC_1)", "pos": Vector3(76.5, 4.18, -25.2), "bldg": "bldg_block_a", "expect": "OCC_1", "op_min": 0.0, "op_max": 0.01, "expect_shadow_proxies": true, "jump_test": true},
	{"id": "occ_06_block_a_lau1_portico", "label": "Block A Lau 1 Portico + 6 Columns + Pennants (OCC_1)", "pos": Vector3(76.5, 4.18, -17.8), "bldg": "bldg_block_a", "expect": "OCC_1", "op_min": 0.0, "op_max": 0.01, "expect_shadow_proxies": true},
	{"id": "occ_07_block_b_open_sanh_b", "label": "Inside Block B Open Pilotis Sanh B (OCC_0)", "pos": Vector3(62.0, 0.0, -82.0), "bldg": "bldg_block_b", "expect": "OCC_0", "op_min": 0.0, "op_max": 0.01, "expect_shadow_proxies": true},
	{"id": "occ_08_z54_card_booth", "label": "Card Booth Z=-51m (FULL op=1.00, Zero Seam)", "pos": Vector3(13.65, 0.0, -51.0), "bldg": "bldg_block_a", "expect": "FULL", "op_min": 0.99, "op_max": 1.01, "expect_shadow_proxies": false},
	{"id": "occ_09_block_a_lau1_west_veranda", "label": "Block A Lau 1 West Veranda + Rail + Urn (OCC_1)", "pos": Vector3(67.8, 4.18, -17.4), "bldg": "bldg_block_a", "expect": "OCC_1", "op_min": 0.0, "op_max": 0.01, "expect_shadow_proxies": true},
	{"id": "occ_10_block_a_ground_west_stairs", "label": "Block A Ground West of Grand Stairs (OCC_0 + Jump)", "pos": Vector3(65.5, 0.0, -17.6), "bldg": "bldg_block_a", "expect": "OCC_0", "op_min": 0.0, "op_max": 0.01, "expect_shadow_proxies": true, "jump_test": true},
	{"id": "occ_11_zone2_sanh_b_plinth", "label": "Zone 2 Sanh B +0.45m Plinth + Save Star + Minh (FULL)", "pos": Vector3(79.8, 0.45, -65.2), "bldg": "bldg_block_b", "expect": "FULL", "op_min": 0.99, "op_max": 1.01, "expect_shadow_proxies": false},
	{"id": "occ_12_zone2_block_c_canteen", "label": "Zone 2 Block C Open Canteen Hall (OCC_0 + Jump)", "pos": Vector3(131.5, 0.0, -50.5), "bldg": "bldg_block_c", "expect": "OCC_0", "op_min": 0.0, "op_max": 0.01, "expect_shadow_proxies": true, "jump_test": true},
	{"id": "occ_13_zone2_canteen_patio", "label": "Zone 2 San Nha C Red Umbrellas + Kebab + Cat (FULL)", "pos": Vector3(141.2, 0.0, -35.8), "bldg": "bldg_block_c", "expect": "FULL", "op_min": 0.99, "op_max": 1.01, "expect_shadow_proxies": false},
	{"id": "occ_14_zone2_block_c_tower", "label": "Zone 2 Block C Blue Glass Tower + Curved SW Bay (FULL)", "pos": Vector3(98.5, 0.0, -52.0), "bldg": "bldg_block_c", "expect": "FULL", "op_min": 0.99, "op_max": 1.01, "expect_shadow_proxies": false},
]
var _occ_idx: int = 0


func _process(delta: float) -> bool:
	_phase_time += delta
	match _phase:
		Phase.BOOT:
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
			_phase = Phase.SETTLE_EAST
			_frame_in_phase = 0
			_phase_time = 0.0
			return false

		Phase.SETTLE_EAST:
			_frame_in_phase += 1
			if _frame_in_phase == 1:
				_teleport(Vector3(14.0, 0.0, 2.1))
			if _frame_in_phase >= 10:
				var blit := _scene.get_node("WorldBlitRect") as TextureRect
				if blit:
					_results["blit_rect"] = [int(blit.position.x), int(blit.position.y), int(blit.size.x), int(blit.size.y)]
				Input.action_press("move_right")
				_phase = Phase.WALK_EAST
				_frame_in_phase = 0
				_phase_time = 0.0
			return false

		Phase.WALK_EAST:
			_frame_in_phase += 1
			if _frame_in_phase >= 3 and _frame_in_phase <= 16:
				var idx := _frame_in_phase - 3
				var path := "%s/east/f_%02d.png" % [OUT_DIR, idx]
				_capture_screen(path)
				_results["motion_east"].append(_frame_meta(idx, path))
			if _frame_in_phase >= 17:
				Input.action_release("move_right")
				_teleport(Vector3(13.81, 0.0, -3.5))
				_phase = Phase.SETTLE_NORTH
				_frame_in_phase = 0
			return false

		Phase.SETTLE_NORTH:
			_frame_in_phase += 1
			if _frame_in_phase >= 8:
				Input.action_press("move_up")
				_phase = Phase.WALK_NORTH
				_frame_in_phase = 0
			return false

		Phase.WALK_NORTH:
			_frame_in_phase += 1
			if _frame_in_phase >= 3 and _frame_in_phase <= 16:
				var idx := _frame_in_phase - 3
				var path := "%s/north/f_%02d.png" % [OUT_DIR, idx]
				_capture_screen(path)
				_results["motion_north"].append(_frame_meta(idx, path))
			if _frame_in_phase >= 17:
				Input.action_release("move_up")
				_teleport(Vector3(76.5, 0.0, -7.4))
				_phase = Phase.STAIR_CLIMB
				_frame_in_phase = 0
				_phase_time = 0.0
			return false

		Phase.STAIR_CLIMB:
			_frame_in_phase += 1
			if _frame_in_phase == 4:
				Input.action_press("move_up")
				Input.action_press("cancel")
			if _phase_time >= 8.5 or (_player.global_position.z <= -24.5 and _player.global_position.y >= 4.05):
				Input.action_release("move_up")
				Input.action_release("cancel")
				var stayed_on_lau1 := _player.global_position.y >= 4.05 and _player.global_position.z <= -24.0
				_results["stair_climb"] = {
					"frames": _frame_in_phase,
					"elapsed_s": snappedf(_phase_time, 0.01),
					"final_pos": [_player.global_position.x, _player.global_position.y, _player.global_position.z],
					"block_a_state": String(_occlusion.call("get_building_state", "bldg_block_a")),
					"reached_lau1": stayed_on_lau1,
				}
				print("STAIR_CLIMB: elapsed=%.2fs frames=%d pos=%s state=%s stayed_lau1=%s" % [
					_phase_time, _frame_in_phase, str(_player.global_position), _results["stair_climb"]["block_a_state"], str(stayed_on_lau1)
				])
				_phase = Phase.OCCLUSION_SWEEP
				_occ_idx = 0
				_frame_in_phase = 0
				_phase_time = 0.0
			return false

		Phase.OCCLUSION_SWEEP:
			if _occ_idx >= _occ_tests.size():
				_finish()
				return true

			var t: Dictionary = _occ_tests[_occ_idx]
			if _frame_in_phase == 0:
				_teleport(t["pos"] as Vector3)
				_cam_rig.set("target_path", _cam_rig.get_path_to(_player))
				if bool(t.get("jump_test", false)):
					_player.velocity.y = JUMP_TEST_HOP_VELOCITY
			_frame_in_phase += 1
			var settle_frames := JUMP_APEX_SETTLE_FRAMES if bool(t.get("jump_test", false)) else DEFAULT_SETTLE_FRAMES
			if _frame_in_phase >= settle_frames:
				var actual := String(_occlusion.call("get_building_state", String(t["bldg"])))
				var actual_op := float(_occlusion.call("get_building_opacity", String(t["bldg"])))
				var active_proxies := int(_occlusion.call("get_active_shadow_proxy_count", String(t["bldg"])))
				var expected := String(t["expect"])
				var op_min := float(t.get("op_min", 0.0))
				var op_max := float(t.get("op_max", 1.0))
				var expect_proxies := bool(t.get("expect_shadow_proxies", false))
				var proxies_ok := (active_proxies > 0) if expect_proxies else (active_proxies == 0)
				var path := "%s/occ/%s.png" % [OUT_DIR, String(t["id"])]
				_capture_screen(path)
				var passed := (actual == expected) and (actual_op >= op_min) and (actual_op <= op_max) and proxies_ok
				_results["occlusion_checks"].append({
					"id": String(t["id"]),
					"label": String(t["label"]),
					"bldg": String(t["bldg"]),
					"expected": expected,
					"actual": actual,
					"opacity": snappedf(actual_op, 0.01),
					"shadow_proxies": active_proxies,
					"passed": passed,
					"path": path,
					"player_pos": [_player.global_position.x, _player.global_position.y, _player.global_position.z],
				})
				print("OCCLUSION %s: bldg=%s expected=%s actual=%s op=%.2f proxies=%d -> %s" % [
					String(t["id"]), String(t["bldg"]), expected, actual, actual_op, active_proxies, "PASS" if passed else "FAIL"
				])
				_occ_idx += 1
				_frame_in_phase = 0
			return false

	return false


func _teleport(pos: Vector3) -> void:
	_player.velocity = Vector3.ZERO
	_player.global_position = pos
	if _player.has_method("sync_grounded_y"):
		_player.call("sync_grounded_y")
	_occlusion.call("update_occlusion", pos, 0.016, true)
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
