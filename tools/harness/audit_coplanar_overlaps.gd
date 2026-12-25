extends SceneTree

const SCENE_PATH := "res://scenes/world/CampusWorld.tscn"
const MIN_GAP_M := 0.015

var _step: int = 0
var _inst: Node = null


func _process(_delta: float) -> bool:
	_step += 1
	if _step == 1:
		var ps := load(SCENE_PATH) as PackedScene
		if ps == null:
			push_error("Failed to load " + SCENE_PATH)
			quit(1)
			return true
		_inst = ps.instantiate()
		root.add_child(_inst)
		return false
	if _step < 3:
		return false
	_run_audit(_inst)
	return true


func _run_audit(inst: Node) -> void:
	var h_planes: Array[Dictionary] = []
	var v_quads: Array[Dictionary] = []
	_collect(inst, h_planes, v_quads)

	var h_conflicts: Array[Dictionary] = []
	for i in range(h_planes.size()):
		var a := h_planes[i]
		for j in range(i + 1, h_planes.size()):
			var b := h_planes[j]
			if absf(float(a["y"]) - float(b["y"])) >= MIN_GAP_M:
				continue
			var ox := minf(float(a["x1"]), float(b["x1"])) - maxf(float(a["x0"]), float(b["x0"]))
			var oz := minf(float(a["z1"]), float(b["z1"])) - maxf(float(a["z0"]), float(b["z0"]))
			if ox > 0.05 and oz > 0.05:
				h_conflicts.append({
					"a": a["path"], "a_tex": a["tex"], "a_y": a["y"], "a_xz": [a["x0"], a["x1"], a["z0"], a["z1"]],
					"b": b["path"], "b_tex": b["tex"], "b_y": b["y"], "b_xz": [b["x0"], b["x1"], b["z0"], b["z1"]],
					"dy": absf(float(a["y"]) - float(b["y"])),
					"overlap_xz": [snappedf(ox, 0.01), snappedf(oz, 0.01)],
				})

	var v_conflicts: Array[Dictionary] = []
	for i in range(v_quads.size()):
		var a := v_quads[i]
		for j in range(i + 1, v_quads.size()):
			var b := v_quads[j]
			if absf(float(a["z"]) - float(b["z"])) >= MIN_GAP_M:
				continue
			var ox := minf(float(a["x1"]), float(b["x1"])) - maxf(float(a["x0"]), float(b["x0"]))
			var oy := minf(float(a["y1"]), float(b["y1"])) - maxf(float(a["y0"]), float(b["y0"]))
			if ox > 0.05 and oy > 0.05:
				v_conflicts.append({
					"a": a["path"], "a_tex": a["tex"], "a_z": a["z"],
					"b": b["path"], "b_tex": b["tex"], "b_z": b["z"],
					"dz": absf(float(a["z"]) - float(b["z"])),
					"overlap_xy": [snappedf(ox, 0.01), snappedf(oy, 0.01)],
				})

	print("COPLANAR_AUDIT: horizontal_planes=%d vertical_quads=%d" % [h_planes.size(), v_quads.size()])
	print("H_CONFLICTS=%d" % h_conflicts.size())
	for c in h_conflicts:
		print("  H_OVERLAP dy=%.4f ox=%.2f oz=%.2f | A(%s y=%.3f xz=%s) <-> B(%s y=%.3f xz=%s)" % [
			c["dy"], c["overlap_xz"][0], c["overlap_xz"][1],
			c["a_tex"], c["a_y"], str(c["a_xz"]),
			c["b_tex"], c["b_y"], str(c["b_xz"])
		])
	print("V_CONFLICTS=%d" % v_conflicts.size())
	for c in v_conflicts:
		print("  V_OVERLAP dz=%.4f ox=%.2f oy=%.2f | A(%s z=%.3f) <-> B(%s z=%.3f)" % [
			c["dz"], c["overlap_xy"][0], c["overlap_xy"][1],
			c["a_tex"], c["a_z"], c["b_tex"], c["b_z"]
		])
	quit(0 if (h_conflicts.is_empty() and v_conflicts.is_empty()) else 1)


func _collect(node: Node, h_planes: Array[Dictionary], v_quads: Array[Dictionary]) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		var tex_name := mi.name
		var mat := mi.material_override as ShaderMaterial
		if mat:
			var t = mat.get_shader_parameter("albedo_tex")
			if t is Texture2D:
				tex_name = (t as Texture2D).resource_path.get_file()
		var gt := mi.global_transform
		if mi.mesh is QuadMesh:
			if _is_static_z_aligned_quad(gt, tex_name):
				var qm := mi.mesh as QuadMesh
				var hx := qm.size.x * 0.5
				var hy := qm.size.y * 0.5
				v_quads.append({
					"path": str(mi.get_path()),
					"tex": tex_name,
					"z": gt.origin.z,
					"x0": gt.origin.x - hx,
					"x1": gt.origin.x + hx,
					"y0": gt.origin.y - hy,
					"y1": gt.origin.y + hy,
				})
		elif mi.mesh is PlaneMesh:
			if _is_horizontal_plane(gt):
				var pm := mi.mesh as PlaneMesh
				var hx := pm.size.x * 0.5
				var hz := pm.size.y * 0.5
				var c0 := gt * Vector3(-hx, 0.0, -hz)
				var c1 := gt * Vector3(hx, 0.0, -hz)
				var c2 := gt * Vector3(-hx, 0.0, hz)
				var c3 := gt * Vector3(hx, 0.0, hz)
				var xs := [c0.x, c1.x, c2.x, c3.x]
				var zs := [c0.z, c1.z, c2.z, c3.z]
				h_planes.append({
					"path": str(mi.get_path()),
					"tex": tex_name,
					"y": gt.origin.y,
					"x0": minf(minf(xs[0], xs[1]), minf(xs[2], xs[3])),
					"x1": maxf(maxf(xs[0], xs[1]), maxf(xs[2], xs[3])),
					"z0": minf(minf(zs[0], zs[1]), minf(zs[2], zs[3])),
					"z1": maxf(maxf(zs[0], zs[1]), maxf(zs[2], zs[3])),
				})
	for c in node.get_children():
		_collect(c, h_planes, v_quads)


func _is_static_z_aligned_quad(gt: Transform3D, tex_name: String) -> bool:
	return absf(gt.basis.z.normalized().z) > 0.99 and not tex_name.begins_with("char_")


func _is_horizontal_plane(gt: Transform3D) -> bool:
	return absf(gt.basis.y.normalized().y) > 0.99
