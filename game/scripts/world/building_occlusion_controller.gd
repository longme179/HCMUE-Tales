extends Node
class_name BuildingOcclusionController
## Clean Per-Floor Building Visibility & Occlusion Controller (ZERO scanlines, ZERO Bayer dither!).
## When the player walks BEHIND (North of) a building in the -45 deg camera occlusion zone:
##   - All floors strictly ABOVE the player's current floor level + Roof become invisible
##     using GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY (preserves full 1:1 3D shadows!).
##   - ONLY the floor slab and walls of the player's CURRENT floor level (plus lower supporting floors)
##     remain 100% fully visible!

var _buildings: Array[Dictionary] = []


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
		"last_state": "",
	})


func update_occlusion(player_pos: Vector3) -> void:
	for b in _buildings:
		var x_min: float = b["x_min"]
		var x_max: float = b["x_max"]
		var z_min: float = b["z_min"]
		var z_max: float = b["z_max"]
		var total_h: float = b["total_h"]

		# Camera looks from (+Z, +Y) toward (-Z, 0) at -45 deg.
		# Player is occluded when horizontally inside building span and North of building's South face
		# within the building's vertical projection distance (z_min - total_h).
		var in_x := player_pos.x >= x_min - 2.8 and player_pos.x <= x_max + 2.8
		var in_z := player_pos.z <= z_max - 0.35 and player_pos.z >= z_min - (total_h + 3.0)
		var occluded := in_x and in_z

		var elevs: Array[float] = b["elevations"]
		var cur_floor := 0
		if occluded:
			for i in range(elevs.size()):
				if player_pos.y + 0.45 >= elevs[i]:
					cur_floor = i

		var state_key := ("OCC_%d" % cur_floor) if occluded else "FULL"
		if String(b["last_state"]) == state_key:
			continue
		b["last_state"] = state_key

		var fmeshes: Dictionary = b["floor_meshes"]
		var fcaps: Dictionary = b["floor_caps"]
		var rmeshes: Array = b["roof_meshes"]
		var lbls: Array = b["labels"]

		if not occluded:
			# Full building visible (normal front-facing view!)
			for f_key in fmeshes.keys():
				_set_meshes_visible(fmeshes[f_key], true)
			for c_key in fcaps.keys():
				_set_meshes_visible(fcaps[c_key], true)
			_set_meshes_visible(rmeshes, true)
			for l in lbls:
				if is_instance_valid(l):
					(l as Node3D).visible = true
		else:
			# Occluded: hide all upper floors (> cur_floor), ceiling cap of cur_floor, and roof!
			# Keep ONLY floors & walls up to and including cur_floor 100% fully visible!
			for f_key in fmeshes.keys():
				var fi := int(f_key)
				_set_meshes_visible(fmeshes[f_key], fi <= cur_floor)
			for c_key in fcaps.keys():
				var ci := int(c_key)
				_set_meshes_visible(fcaps[c_key], ci < cur_floor)
			_set_meshes_visible(rmeshes, false)
			for l in lbls:
				if is_instance_valid(l):
					(l as Node3D).visible = false


func is_building_occluded(id: String) -> bool:
	for b in _buildings:
		if String(b["id"]) == id:
			return String(b["last_state"]).begins_with("OCC_")
	return false


func get_building_state(id: String) -> String:
	for b in _buildings:
		if String(b["id"]) == id:
			return String(b["last_state"])
	return "UNKNOWN"


func _set_meshes_visible(meshes: Array, show_mesh: bool) -> void:
	# Toggle real visibility (NOT SHADOWS_ONLY) so hidden upper floors & roofs do not dump
	# huge dark-navy shadows over the player and cutaway current-floor interior!
	for m in meshes:
		if is_instance_valid(m) and m is Node3D:
			(m as Node3D).visible = show_mesh
