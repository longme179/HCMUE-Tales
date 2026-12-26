extends Node
class_name BuildingOcclusionController

const SIDE_FADE_M := 2.20
const WALL_TOUCH_MARGIN_M := 0.28
const REAR_FADE_M := 2.20
const FADE_SPEED := 5.0
const FADE_SHADER_PATH := "res://shaders/pixel_lit_3d_fade.gdshader"
const FRONT_FACADE_MARGIN_M := 0.15
const PLAYER_TORSO_Y_M := 0.85
const MIN_OCCLUSION_DEPTH_M := 2.5
const MAX_OCCLUSION_DEPTH_M := 44.0
const CAMERA_VIEWPORT_DEPTH_MARGIN_M := 4.0
const STAIR_CLIMB_MIN_Y_M := 0.65
const STAIR_ZONE_SOUTH_M := 8.5
const FLOOR_STEP_TOLERANCE_M := 0.45
const STAIR_FADE_TOP_MARGIN_M := 0.25
const STAIR_FADE_BASE_OFFSET_M := 0.70

var _fade_shader: Shader
var _buildings: Array[Dictionary] = []


func _ready() -> void:
	_fade_shader = load(FADE_SHADER_PATH) as Shader


func register_building(
	id: String,
	x_min: float,
	x_max: float,
	z_min: float,
	z_max: float,
	total_height_m: float,
	floor_elevations: Array[float],
	floor_meshes: Dictionary,
	floor_caps: Dictionary,
	roof_meshes: Array,
	labels: Array = []
) -> void:
	var orig_mats: Dictionary = {}
	var all_meshes: Array = []
	for arr in floor_meshes.values():
		all_meshes.append_array(arr)
	for arr in floor_caps.values():
		all_meshes.append_array(arr)
	all_meshes.append_array(roof_meshes)

	for m in all_meshes:
		if is_instance_valid(m) and m is MeshInstance3D:
			var mi := m as MeshInstance3D
			orig_mats[mi.get_instance_id()] = mi.material_override

	_buildings.append({
		"id": id,
		"x_min": x_min,
		"x_max": x_max,
		"z_min": z_min,
		"z_max": z_max,
		"total_h": total_height_m,
		"elevations": floor_elevations,
		"floor_meshes": floor_meshes,
		"floor_caps": floor_caps,
		"roof_meshes": roof_meshes,
		"labels": labels,
		"orig_mats": orig_mats,
		"fade_mats": {},
		"shadow_proxies": {},
		"upper_opacity": 1.0,
		"target_opacity": 1.0,
		"cur_floor": 0,
		"last_state": "FULL",
	})


func update_occlusion(player_pos: Vector3, delta: float = 0.016, snap: bool = false) -> void:
	if _fade_shader == null:
		_fade_shader = load(FADE_SHADER_PATH) as Shader

	for b in _buildings:
		var eval := _evaluate_target(b, player_pos)
		var target_op: float = eval["opacity"]
		var cur_floor: int = eval["cur_floor"]
		b["target_opacity"] = target_op
		b["cur_floor"] = cur_floor

		var prev_op: float = b["upper_opacity"]
		var new_op: float = target_op if snap else move_toward(prev_op, target_op, FADE_SPEED * maxf(delta, 0.001))
		b["upper_opacity"] = new_op

		var state_key := _state_for(new_op, cur_floor)
		var needs_apply := (absf(new_op - prev_op) > 0.001) or (String(b["last_state"]) != state_key) or snap
		if not needs_apply:
			continue
		b["last_state"] = state_key
		_apply_building_opacity(b, new_op, cur_floor)


func _evaluate_target(b: Dictionary, player_pos: Vector3) -> Dictionary:
	var x_min: float = b["x_min"]
	var x_max: float = b["x_max"]
	var z_min: float = b["z_min"]
	var z_max: float = b["z_max"]
	var total_h: float = b["total_h"]
	var elevs: Array[float] = b["elevations"]

	var cur_floor := 0
	for i in range(elevs.size()):
		if player_pos.y + FLOOR_STEP_TOLERANCE_M >= elevs[i]:
			cur_floor = i

	var stair_eval := _evaluate_stair_climb_target(x_min, x_max, z_max, elevs, cur_floor, player_pos)
	if not stair_eval.is_empty():
		return stair_eval

	if player_pos.z > z_max + FRONT_FACADE_MARGIN_M:
		return {"opacity": 1.0, "cur_floor": 0}

	var occ_depth := clampf(total_h - (player_pos.y + PLAYER_TORSO_Y_M) + CAMERA_VIEWPORT_DEPTH_MARGIN_M, MIN_OCCLUSION_DEPTH_M, MAX_OCCLUSION_DEPTH_M)
	var bz_north := z_min - occ_depth

	var dx := 0.0
	if player_pos.x < x_min - WALL_TOUCH_MARGIN_M:
		dx = (x_min - WALL_TOUCH_MARGIN_M) - player_pos.x
	elif player_pos.x > x_max + WALL_TOUCH_MARGIN_M:
		dx = player_pos.x - (x_max + WALL_TOUCH_MARGIN_M)

	var dz_north := 0.0
	if player_pos.z < bz_north:
		dz_north = bz_north - player_pos.z

	if dx <= 0.001 and dz_north <= 0.001:
		return {"opacity": 0.0, "cur_floor": cur_floor}

	var norm_dx := dx / SIDE_FADE_M
	var norm_dz := dz_north / REAR_FADE_M
	var norm_dist := sqrt(norm_dx * norm_dx + norm_dz * norm_dz)
	if norm_dist >= 1.0:
		return {"opacity": 1.0, "cur_floor": cur_floor}

	return {"opacity": clampf(norm_dist, 0.0, 1.0), "cur_floor": cur_floor}


func _evaluate_stair_climb_target(
	x_min: float,
	x_max: float,
	z_max: float,
	elevs: Array[float],
	cur_floor: int,
	player_pos: Vector3
) -> Dictionary:
	if elevs.size() <= 1 or player_pos.y <= STAIR_CLIMB_MIN_Y_M:
		return {}
	if player_pos.x < x_min or player_pos.x > x_max:
		return {}
	if player_pos.z <= z_max + FRONT_FACADE_MARGIN_M or player_pos.z > z_max + STAIR_ZONE_SOUTH_M:
		return {}
	var f1_h := elevs[1]
	var climb_t := clampf((f1_h - STAIR_FADE_TOP_MARGIN_M - player_pos.y) / maxf(0.5, f1_h - STAIR_FADE_BASE_OFFSET_M), 0.0, 1.0)
	return {"opacity": climb_t, "cur_floor": maxi(1, cur_floor)}


func _state_for(op: float, cur_floor: int) -> String:
	if op >= 0.995:
		return "FULL"
	if op <= 0.005:
		return "OCC_%d" % cur_floor
	return "FADE_%d" % cur_floor


func _apply_building_opacity(b: Dictionary, upper_op: float, cur_floor: int) -> void:
	var fmeshes: Dictionary = b["floor_meshes"]
	var fcaps: Dictionary = b["floor_caps"]
	var rmeshes: Array = b["roof_meshes"]
	var lbls: Array = b["labels"]

	for f_key in fmeshes.keys():
		var fi := int(f_key)
		var op := 1.0 if fi <= cur_floor else upper_op
		_apply_mesh_group(b, fmeshes[f_key], op)

	for c_key in fcaps.keys():
		var ci := int(c_key)
		var op := 1.0 if ci < cur_floor else upper_op
		_apply_mesh_group(b, fcaps[c_key], op)

	_apply_mesh_group(b, rmeshes, upper_op)

	for l in lbls:
		if is_instance_valid(l) and l is Label3D:
			var lbl := l as Label3D
			lbl.visible = upper_op > 0.05
			var mod := lbl.modulate
			mod.a = upper_op
			lbl.modulate = mod


func _apply_mesh_group(b: Dictionary, meshes: Array, op: float) -> void:
	var orig_mats: Dictionary = b["orig_mats"]
	var fade_mats: Dictionary = b["fade_mats"]
	var proxies: Dictionary = b["shadow_proxies"]

	for m in meshes:
		if not is_instance_valid(m) or not (m is Node3D):
			continue
		if not (m is MeshInstance3D):
			(m as Node3D).visible = op > 0.005
			continue

		var mi := m as MeshInstance3D
		var iid := mi.get_instance_id()
		var orig: Material = orig_mats.get(iid, mi.material_override)

		if op >= 0.995:
			mi.visible = true
			mi.material_override = orig
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			var existing_proxy: MeshInstance3D = proxies.get(iid, null)
			if existing_proxy != null and is_instance_valid(existing_proxy):
				existing_proxy.visible = false
			continue

		var proxy := _ensure_shadow_proxy(mi, orig, proxies)
		if proxy != null:
			proxy.visible = true

		if op <= 0.005:
			mi.visible = false
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			continue

		mi.visible = true
		var fmat: ShaderMaterial = fade_mats.get(iid, null)
		if fmat == null and orig is ShaderMaterial and _fade_shader != null:
			fmat = _make_fade_material(orig as ShaderMaterial)
			fade_mats[iid] = fmat
		if fmat != null:
			fmat.set_shader_parameter("building_opacity", op)
			mi.material_override = fmat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _ensure_shadow_proxy(mi: MeshInstance3D, orig_mat: Material, proxies: Dictionary) -> MeshInstance3D:
	var iid := mi.get_instance_id()
	var existing: MeshInstance3D = proxies.get(iid, null)
	if existing != null and is_instance_valid(existing):
		return existing
	var parent := mi.get_parent()
	if parent == null or mi.mesh == null:
		return null
	var proxy := MeshInstance3D.new()
	proxy.mesh = mi.mesh
	proxy.transform = mi.transform
	proxy.material_override = orig_mat
	proxy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	proxy.visible = false
	parent.add_child(proxy)
	proxies[iid] = proxy
	return proxy


func _make_fade_material(src: ShaderMaterial) -> ShaderMaterial:
	var dst := ShaderMaterial.new()
	dst.shader = _fade_shader
	for pname in [
		"albedo_tex", "normal_tex", "orm_tex", "emissive_tex",
		"use_normal_map", "use_orm_map", "use_emissive_map",
		"normal_strength", "emissive_energy", "alpha_scissor",
		"uv_scale", "uv_offset", "tint_color",
		"shadow_tint", "shadow_floor", "rim_strength", "light_banding",
		"ground_ao_height", "ground_ao_strength", "receive_cloud_shadows",
	]:
		var val = src.get_shader_parameter(pname)
		if val != null:
			dst.set_shader_parameter(pname, val)
	dst.set_shader_parameter("building_opacity", 1.0)
	return dst


func is_building_occluded(id: String) -> bool:
	for b in _buildings:
		if String(b["id"]) == id:
			return float(b["upper_opacity"]) <= 0.005
	return false


func get_building_opacity(id: String) -> float:
	for b in _buildings:
		if String(b["id"]) == id:
			return float(b["upper_opacity"])
	return 1.0


func get_active_shadow_proxy_count(id: String) -> int:
	for b in _buildings:
		if String(b["id"]) == id:
			var n := 0
			var proxies: Dictionary = b["shadow_proxies"]
			for p in proxies.values():
				if is_instance_valid(p) and (p as MeshInstance3D).visible and (p as MeshInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
					n += 1
			return n
	return 0


func get_building_state(id: String) -> String:
	for b in _buildings:
		if String(b["id"]) == id:
			return String(b["last_state"])
	return "UNKNOWN"
