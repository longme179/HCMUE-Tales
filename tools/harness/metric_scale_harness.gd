extends SceneTree
## HCMUE Tales — Automated 1:1 Metric Scale, Travel-Time & 0-Mixel Projection Harness
## Run headless:
##   godot --headless --path game --script ../tools/harness/metric_scale_harness.gd -- --scene res://scenes/world/Zone12Campus.tscn

const CONTRACT_PATH := "/home/kimhoanglong/agent-collab/hcmue-tale/tools/harness/world_contract.json"
const OUTPUT_PATH := "/home/kimhoanglong/agent-collab/hcmue-tale/tools/harness/out/metric_report.json"
const SQRT2 := 1.41421356237

var _scene_path: String = "res://scenes/world/Zone12Campus.tscn"
var _loaded: bool = false
var _frame_count: int = 0
var _scene_inst: Node = null


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	for i in range(args.size()):
		if args[i] == "--scene" and i + 1 < args.size():
			_scene_path = args[i + 1]


func _process(_delta: float) -> bool:
	if not _loaded:
		_loaded = true
		var ps := load(_scene_path) as PackedScene
		if ps == null:
			push_error("Harness failed to load scene: " + _scene_path)
			_write_json({"passed": false, "error": "Failed to load scene " + _scene_path})
			return true
		_scene_inst = ps.instantiate()
		root.add_child(_scene_inst)
		return false

	_frame_count += 1
	if _frame_count < 4:
		return false

	var report := _run_all_checks()
	_write_json(report)
	var status_str := "PASS" if report.get("passed", false) else "FAIL"
	print("METRIC_HARNESS_RESULT=%s passed=%d/%d scene=%s" % [
		status_str,
		int(report.get("passed_count", 0)),
		int(report.get("total_count", 0)),
		_scene_path
	])
	return true


func _read_contract() -> Dictionary:
	var txt := FileAccess.get_file_as_string(CONTRACT_PATH)
	var parsed = JSON.parse_string(txt)
	if parsed is Dictionary:
		return parsed
	return {}


func _add_check(checks: Array, id: String, ok: bool, actual, expected, detail: String) -> void:
	checks.append({
		"id": id,
		"passed": ok,
		"actual": actual,
		"expected": expected,
		"detail": detail,
	})


func _find_first_by_type(node: Node, type_name: String) -> Node:
	if node.get_class() == type_name:
		return node
	for c in node.get_children():
		var found := _find_first_by_type(c, type_name)
		if found != null:
			return found
	return null


func _find_first_player(node: Node) -> CharacterBody3D:
	if node is CharacterBody3D:
		return node as CharacterBody3D
	for c in node.get_children():
		var found := _find_first_player(c)
		if found != null:
			return found
	return null


func _collect_meshes(node: Node, out: Array) -> void:
	if node is MeshInstance3D:
		out.append(node)
	for c in node.get_children():
		_collect_meshes(c, out)


func _run_all_checks() -> Dictionary:
	var contract := _read_contract()
	var checks: Array = []

	var cam_spec: Dictionary = contract.get("camera", {})
	var player_spec: Dictionary = contract.get("player", {})
	var lm_spec: Dictionary = contract.get("landmarks", {})

	# ---- 1. CAMERA PROJECTION & PIXEL-PER-METER LOCK ----
	var cam := _find_first_by_type(_scene_inst, "Camera3D") as Camera3D
	var native_h := float(cam_spec.get("native_height", 360.0))
	var px_per_m_x := 0.0
	var px_per_m_yz := 0.0

	if cam == null:
		_add_check(checks, "camera_exists", false, null, "Camera3D", "No Camera3D found in scene")
	else:
		var is_ortho := cam.projection == Camera3D.PROJECTION_ORTHOGONAL
		_add_check(checks, "camera_orthogonal", is_ortho, cam.projection, Camera3D.PROJECTION_ORTHOGONAL,
			"Orthographic projection required for 0-perspective Sea of Stars view")

		var pitch := cam.rotation_degrees.x
		var exp_pitch := float(cam_spec.get("pitch_deg", -45.0))
		var tol_pitch := float(cam_spec.get("pitch_tol_deg", 0.5))
		_add_check(checks, "camera_pitch_45", absf(pitch - exp_pitch) <= tol_pitch,
			snappedf(pitch, 0.01), exp_pitch,
			"Camera pitch must be -45 deg (±0.5 deg) matching Brisk 1:1 roof-to-facade ratio")

		var exp_size := float(cam_spec.get("ortho_size_m", 9.375))
		var tol_size := float(cam_spec.get("ortho_size_tol_m", 0.05))
		# Account for +1px subpixel border padding (642x362 SubViewport -> active 360px ortho size)
		var vp_h := native_h
		var cam_vp := cam.get_viewport()
		if cam_vp and cam_vp.get_visible_rect().size.y > 0.0:
			vp_h = cam_vp.get_visible_rect().size.y
		var active_ortho_size := cam.size * (native_h / vp_h)
		_add_check(checks, "camera_ortho_size", absf(active_ortho_size - exp_size) <= tol_size,
			snappedf(active_ortho_size, 0.001), exp_size,
			"Active 360px ortho size locks 38.4 px/m X so 1.70m student = 46px (raw padded=%.4f on %.0fpx)" % [cam.size, vp_h])

		px_per_m_x = vp_h / maxf(0.001, cam.size)
		px_per_m_yz = px_per_m_x * cos(deg_to_rad(absf(pitch)))

	# ---- 2. PLAYER 1:1 HEIGHT (1.70m -> 46px) & TRAVEL SPEED (1.40 / 3.40 m/s) ----
	var player := _find_first_player(_scene_inst)
	if player == null:
		_add_check(checks, "player_exists", false, null, "CharacterBody3D", "No Player CharacterBody3D found")
	else:
		# Measure collider capsule height
		var col_h := 0.0
		var vis_h := 0.0
		for c in player.get_children():
			if c is CollisionShape3D and c.shape is CapsuleShape3D:
				col_h = (c.shape as CapsuleShape3D).height
			elif c is MeshInstance3D and c.mesh is QuadMesh:
				vis_h = (c.mesh as QuadMesh).size.y

		var exp_h := float(player_spec.get("height_m", 1.70))
		var tol_h := float(player_spec.get("height_tol_m", 0.03))
		_add_check(checks, "player_collider_height_1_70m", absf(col_h - exp_h) <= tol_h,
			snappedf(col_h, 0.001), exp_h,
			"Player physics capsule height must equal 1.70m real-world height")
		_add_check(checks, "player_visual_height_1_70m", absf(vis_h - exp_h) <= tol_h,
			snappedf(vis_h, 0.001), exp_h,
			"Player 3D sprite quad height must equal 1.70m in true 1:1:1 metric space")

		var proj_px := vis_h * px_per_m_yz
		var min_px := float(player_spec.get("projected_height_px_min", 44.0))
		var max_px := float(player_spec.get("projected_height_px_max", 48.5))
		_add_check(checks, "player_projected_sos_height_px", proj_px >= min_px and proj_px <= max_px,
			snappedf(proj_px, 0.1), [min_px, max_px],
			"Projected player height on 640x360 must match Sea of Stars young-adult 44-48.5px")

		# Read walk & jog speeds (works with constants or exported properties)
		var walk_spd := _read_speed_var(player, ["WALK_SPEED", "walk_speed"])
		var jog_spd := _read_speed_var(player, ["JOG_SPEED", "RUN_SPEED", "jog_speed", "run_speed"])
		var exp_walk := float(player_spec.get("walk_speed_mps", 1.40))
		var exp_jog := float(player_spec.get("jog_speed_mps", 3.40))
		var spd_tol := float(player_spec.get("speed_tol_ratio", 0.015))

		_add_check(checks, "player_walk_speed_1_40_mps", absf(walk_spd - exp_walk) <= exp_walk * spd_tol,
			snappedf(walk_spd, 0.01), exp_walk,
			"Normal walking speed must equal real human walk speed 1.40 m/s (~5.0 km/h)")
		_add_check(checks, "player_jog_speed_3_40_mps", absf(jog_spd - exp_jog) <= exp_jog * spd_tol,
			snappedf(jog_spd, 0.01), exp_jog,
			"Jogging speed must equal real human campus jog speed 3.40 m/s (~12.2 km/h)")

		# Travel-time simulation checks from contract
		for t_raw in contract.get("travel_tests", []):
			var t: Dictionary = t_raw
			var dist := float(t.get("distance_m", 0.0))
			var mode := String(t.get("mode", "walk"))
			var spd := walk_spd if mode == "walk" else jog_spd
			var exp_s := float(t.get("expected_s", 1.0))
			var tol_r := float(t.get("tol_ratio", 0.015))
			# Discrete 60Hz kinematics integration check
			var dt := 1.0 / 60.0
			var covered := 0.0
			var elapsed := 0.0
			if spd > 0.01:
				while covered < dist and elapsed < 600.0:
					covered += spd * dt
					elapsed += dt
			var ok_t := spd > 0.01 and absf(elapsed - exp_s) <= exp_s * tol_r
			_add_check(checks, "travel_" + String(t.get("id", "unknown")), ok_t,
				snappedf(elapsed, 0.05), snappedf(exp_s, 0.05),
				"%s: %.2fm at %.2fm/s -> %.2fs (expected %.2fs ±%.1f%%)" % [
					String(t.get("label", "")), dist, spd, elapsed, exp_s, tol_r * 100.0
				])

	# ---- 3. 0-MIXEL TEXEL ASPECT RATIO CHECK ACROSS GROUND & UPRIGHT MESHES ----
	var meshes: Array = []
	_collect_meshes(_scene_inst, meshes)
	var max_aspect_err := 0.0
	var worst_mesh_desc := "none"
	var checked_texel_meshes := 0
	var max_allowed_err := float(cam_spec.get("max_texel_aspect_error", 0.02))

	if px_per_m_x > 0.1 and px_per_m_yz > 0.1:
		for m_raw in meshes:
			var mi := m_raw as MeshInstance3D
			var mat := mi.material_override as ShaderMaterial
			if mat == null:
				continue
			var tex := mat.get_shader_parameter("albedo_tex") as Texture2D
			if tex == null:
				continue
			var uv_scale_val = mat.get_shader_parameter("uv_scale")
			var uv_s: Vector2 = uv_scale_val if uv_scale_val is Vector2 else Vector2.ONE
			var tex_sz := Vector2(tex.get_width(), tex.get_height())
			if tex_sz.x <= 0 or tex_sz.y <= 0:
				continue

			var world_w := 0.0
			var world_h_or_d := 0.0
			var is_axis_aligned := false
			if mi.mesh is PlaneMesh:
				var pm := mi.mesh as PlaneMesh
				world_w = pm.size.x * absf(mi.global_transform.basis.x.length())
				world_h_or_d = pm.size.y * absf(mi.global_transform.basis.z.length())
				is_axis_aligned = true
			elif mi.mesh is QuadMesh:
				# Check front-facing upright quads (normal near +Z or -Z)
				var fwd_z := absf(mi.global_transform.basis.z.z)
				if fwd_z > 0.9:
					var qm := mi.mesh as QuadMesh
					world_w = qm.size.x * absf(mi.global_transform.basis.x.length())
					world_h_or_d = qm.size.y * absf(mi.global_transform.basis.y.length())
					is_axis_aligned = true

			if not is_axis_aligned or world_w <= 0.01 or world_h_or_d <= 0.01:
				continue

			# Screen pixels covered by mesh vs texels mapped across mesh
			var screen_px_u := world_w * px_per_m_x
			var screen_px_v := world_h_or_d * px_per_m_yz
			var texels_u := tex_sz.x * absf(uv_s.x)
			var texels_v := tex_sz.y * absf(uv_s.y)
			if texels_u <= 0.1 or texels_v <= 0.1:
				continue
			var ratio_u := screen_px_u / texels_u
			var ratio_v := screen_px_v / texels_v
			var aspect_err := absf(ratio_u / maxf(0.0001, ratio_v) - 1.0)
			checked_texel_meshes += 1
			if aspect_err > max_aspect_err:
				max_aspect_err = aspect_err
				worst_mesh_desc = "%s (mesh=%s tex=%s ratio_u=%.3f ratio_v=%.3f err=%.1f%%)" % [
					mi.name, mi.mesh.get_class(), tex.resource_path.get_file(), ratio_u, ratio_v, aspect_err * 100.0
				]

	_add_check(checks, "zero_mixel_texel_aspect", checked_texel_meshes > 0 and max_aspect_err <= max_allowed_err,
		snappedf(max_aspect_err * 100.0, 0.1), snappedf(max_allowed_err * 100.0, 0.1),
		"Worst screen-texel aspect distortion across %d meshes: %s" % [checked_texel_meshes, worst_mesh_desc])

	# ---- 4. 1:1 REAL-WORLD LANDMARKS & FULL 3.06 HA CAMPUS FOOTPRINT ----
	var landmarks_by_id: Dictionary = {}
	for n in get_nodes_in_group("harness_landmark"):
		var lid := String(n.get_meta("landmark_id", n.name))
		landmarks_by_id[lid] = n

	var buildings_by_id: Dictionary = {}
	var min_x := 1e9
	var max_x := -1e9
	var min_z := 1e9
	var max_z := -1e9
	for n in get_nodes_in_group("harness_building"):
		var bid := String(n.get_meta("building_id", n.name))
		buildings_by_id[bid] = n
		var bx_min := float(n.get_meta("bbox_x_min", 0.0))
		var bx_max := float(n.get_meta("bbox_x_max", 0.0))
		var bz_min := float(n.get_meta("bbox_z_min", 0.0))
		var bz_max := float(n.get_meta("bbox_z_max", 0.0))
		min_x = minf(min_x, bx_min)
		max_x = maxf(max_x, bx_max)
		min_z = minf(min_z, bz_min)
		max_z = maxf(max_z, bz_max)

	# Block A 118.2m x 24.3m x 25.5m check
	var ba_spec: Dictionary = lm_spec.get("bldg_block_a", {})
	if buildings_by_id.has("bldg_block_a"):
		var ba: Node = buildings_by_id["bldg_block_a"]
		var bw := float(ba.get_meta("width_m", 0.0))
		var bd := float(ba.get_meta("depth_m", 0.0))
		var bh := float(ba.get_meta("height_m", 0.0))
		_add_check(checks, "landmark_block_a_width_118_2m",
			absf(bw - float(ba_spec.get("width_m", 118.2))) <= float(ba_spec.get("width_tol_m", 1.5)),
			snappedf(bw, 0.1), float(ba_spec.get("width_m", 118.2)),
			"Block A must span exact 118.2m OSM width")
		_add_check(checks, "landmark_block_a_depth_24_3m",
			absf(bd - float(ba_spec.get("depth_m", 24.3))) <= float(ba_spec.get("depth_tol_m", 1.5)),
			snappedf(bd, 0.1), float(ba_spec.get("depth_m", 24.3)),
			"Block A must span exact 24.3m OSM depth")
		_add_check(checks, "landmark_block_a_height_25_5m",
			absf(bh - float(ba_spec.get("height_m", 25.5))) <= float(ba_spec.get("height_tol_m", 2.5)),
			snappedf(bh, 0.1), float(ba_spec.get("height_m", 25.5)),
			"Block A 6 floors + Mansard roof must reach ~25.5m true 1:1 height")
	else:
		_add_check(checks, "landmark_block_a_registered", false, "missing", "bldg_block_a (118.2m x 24.3m x 25.5m)",
			"Scene has no registered 1:1 bldg_block_a node in group 'harness_building'")

	# Gate 2 & Gate 1 width + exact 61.31m spacing check
	for gid in ["gate_2", "gate_1"]:
		var gspec: Dictionary = lm_spec.get(gid, {})
		if landmarks_by_id.has(gid):
			var gn: Node = landmarks_by_id[gid]
			var gw := float(gn.get_meta("clear_width_m", 0.0))
			var gh := float(gn.get_meta("pillar_height_m", 0.0))
			_add_check(checks, "landmark_%s_width" % gid,
				absf(gw - float(gspec.get("clear_width_m", 6.0))) <= float(gspec.get("width_tol_m", 0.6)),
				snappedf(gw, 0.1), float(gspec.get("clear_width_m", 6.0)),
				"%s clear opening width in real meters" % gid)
			_add_check(checks, "landmark_%s_pillar_height" % gid,
				absf(gh - float(gspec.get("pillar_height_m", 3.65))) <= float(gspec.get("height_tol_m", 0.4)),
				snappedf(gh, 0.1), float(gspec.get("pillar_height_m", 3.65)),
				"%s pillar height in real meters" % gid)
		else:
			_add_check(checks, "landmark_%s_registered" % gid, false, "missing", gspec,
				"Scene has no registered %s node in group 'harness_landmark'" % gid)

	if landmarks_by_id.has("gate_2") and landmarks_by_id.has("gate_1"):
		var p2 := (landmarks_by_id["gate_2"] as Node3D).global_position
		var p1 := (landmarks_by_id["gate_1"] as Node3D).global_position
		var dist_g := Vector2(p1.x - p2.x, p1.z - p2.z).length()
		_add_check(checks, "landmark_gate2_to_gate1_61_31m", absf(dist_g - 61.31) <= 1.0,
			snappedf(dist_g, 0.05), 61.31,
			"Exact real-world distance between Gate 2 and Gate 1 centers along 280 ADV")
	else:
		_add_check(checks, "landmark_gate2_to_gate1_61_31m", false, "missing", 61.31,
			"Cannot verify 61.31m spacing without registered gate_1 & gate_2 landmarks")

	# Full 3.06 ha campus 16-building greybox coverage check
	var cf_spec: Dictionary = lm_spec.get("campus_full", {})
	var req_bldgs := int(cf_spec.get("required_buildings", 16))
	var span_x := (max_x - min_x) if max_x > min_x else 0.0
	var span_z := (max_z - min_z) if max_z > min_z else 0.0
	_add_check(checks, "campus_all_16_buildings_present", buildings_by_id.size() >= req_bldgs,
		buildings_by_id.size(), req_bldgs,
		"Full 3.06 ha campus must instantiate all 16 OSM buildings at 1:1 scale")
	_add_check(checks, "campus_full_footprint_181x275m",
		span_x >= float(cf_spec.get("min_span_x_m", 170.0)) and span_z >= float(cf_spec.get("min_span_z_m", 265.0)),
		[snappedf(span_x, 0.1), snappedf(span_z, 0.1)],
		[float(cf_spec.get("min_span_x_m", 170.0)), float(cf_spec.get("min_span_z_m", 265.0))],
		"Full campus world bounding span must cover real 181.3m x 274.7m extent")

	var passed_count := 0
	for chk in checks:
		if bool(chk.get("passed", false)):
			passed_count += 1

	return {
		"scene": _scene_path,
		"passed": passed_count == checks.size(),
		"passed_count": passed_count,
		"total_count": checks.size(),
		"checks": checks,
	}


func _read_speed_var(player: Object, names: Array[String]) -> float:
	for n in names:
		var val = player.get(n)
		if val is float or val is int:
			return float(val)
	var scr := player.get_script() as Script
	if scr:
		var consts := scr.get_script_constant_map()
		for n in names:
			if consts.has(n):
				return float(consts[n])
	return 0.0


func _write_json(data: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(OUTPUT_PATH.get_base_dir())
	var f := FileAccess.open(OUTPUT_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "  "))
		f.close()
