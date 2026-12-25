extends SceneTree
## HCMUE Tales — Deterministic RTX Vulkan Forward+ Screenshot Capture Harness
## Captures exact native 640x360 world SubViewport images (immune to OS window tiling)
## across all standardized viewpoints & times of day defined in world_contract.json.
## Run:
##   godot --path game --windowed --resolution 640x360 --position 20,20 --script ../tools/harness/capture_views.gd -- --scene res://scenes/world/Zone12Campus.tscn

const CONTRACT_PATH := "/home/kimhoanglong/agent-collab/hcmue-tale/tools/harness/world_contract.json"
const OUT_DIR := "/home/kimhoanglong/agent-collab/hcmue-tale/tools/harness/out/captures"

var _scene_path: String = "res://scenes/world/Zone12Campus.tscn"
var _scene_inst: Node = null
var _world_vp: SubViewport = null
var _cam_rig: Node = null
var _views: Array = []
var _view_idx: int = -1
var _settle_frames: int = 0
var _manifest: Array = []
var _started: bool = false


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	for i in range(args.size()):
		if args[i] == "--scene" and i + 1 < args.size():
			_scene_path = args[i + 1]


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		DirAccess.make_dir_recursive_absolute(OUT_DIR)
		var txt := FileAccess.get_file_as_string(CONTRACT_PATH)
		var contract = JSON.parse_string(txt)
		if contract is Dictionary:
			_views = contract.get("capture_views", [])

		var ps := load(_scene_path) as PackedScene
		if ps == null:
			push_error("Capture harness failed to load: " + _scene_path)
			return true
		_scene_inst = ps.instantiate()
		root.add_child(_scene_inst)

		_world_vp = _find_world_viewport(_scene_inst)
		_cam_rig = _find_camera_rig(_scene_inst)
		# Disable automatic player follow during deterministic viewpoint capture
		if _cam_rig and _cam_rig.get("target_path") != null:
			_cam_rig.set("target_path", NodePath())

		_advance_view()
		return false

	_settle_frames += 1
	if _settle_frames < 8:
		return false

	# Capture exact native 640x360 from WorldViewport (or fallback root viewport)
	var v: Dictionary = _views[_view_idx]
	var vid := String(v.get("id", "view_%02d" % _view_idx))
	var img: Image = null
	if _world_vp:
		img = _world_vp.get_texture().get_image()
	else:
		img = root.get_viewport().get_texture().get_image()

	if img and not img.is_empty():
		var w := img.get_width()
		var h := img.get_height()
		# Crop exact 640x360 center if SubViewport uses 642x362 (+1px subpixel pad)
		if w == 642 and h == 362:
			img = img.get_region(Rect2i(1, 1, 640, 360))
		elif w != 640 or h != 360:
			img.resize(640, 360, Image.INTERPOLATE_NEAREST)

		var out_native := "%s/%s_640x360.png" % [OUT_DIR, vid]
		img.save_png(out_native)

		var img_3x := img.duplicate() as Image
		img_3x.resize(1920, 1080, Image.INTERPOLATE_NEAREST)
		var out_3x := "%s/%s_1080p.png" % [OUT_DIR, vid]
		img_3x.save_png(out_3x)

		_manifest.append({
			"id": vid,
			"label": String(v.get("label", vid)),
			"hour": float(v.get("hour", 8.5)),
			"lighting": String(v.get("lighting", "day")),
			"sos_ref": String(v.get("sos_ref", "")),
			"native_path": out_native,
			"preview_3x_path": out_3x,
		})
		print("CAPTURED %s -> %s" % [vid, out_native])

	if not _advance_view():
		var f := FileAccess.open(OUT_DIR + "/manifest.json", FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify({"scene": _scene_path, "captures": _manifest}, "  "))
			f.close()
		return true
	return false


func _advance_view() -> bool:
	_view_idx += 1
	if _view_idx >= _views.size():
		return false
	var v: Dictionary = _views[_view_idx]
	var hr := float(v.get("hour", 8.5))
	var gs := root.get_node_or_null("/root/GameState")
	if gs and gs.has_method("set_time_hour"):
		gs.call("set_time_hour", hr)

	# Snap camera to view focus (or keep spawn view for legacy M1 scenes that don't span 180m)
	var focus_arr: Array = v.get("focus", [13.81, 0.0, -1.5])
	var focus := Vector3(float(focus_arr[0]), float(focus_arr[1]), float(focus_arr[2]))
	var is_v2_world := get_nodes_in_group("harness_building").size() > 0
	if not is_v2_world:
		# Legacy M1 fallback viewpoints so we still capture real M1 campus views for red-test verification
		var m1_views := [
			Vector3(7.2, 0.0, 5.2),
			Vector3(24.0, 0.0, 4.5),
			Vector3(24.0, 0.0, -13.5),
			Vector3(43.0, 0.0, -7.0),
			Vector3(24.0, 0.0, 4.5),
			Vector3(7.2, 0.0, 5.2),
		]
		focus = m1_views[_view_idx % m1_views.size()]

	if _cam_rig and _cam_rig.has_method("snap_immediately"):
		_cam_rig.call("snap_immediately", focus)
	_settle_frames = 0
	return true


func _find_world_viewport(node: Node) -> SubViewport:
	if node is SubViewport and node.name == "WorldViewport":
		return node as SubViewport
	for c in node.get_children():
		var f := _find_world_viewport(c)
		if f:
			return f
	return null


func _find_camera_rig(node: Node) -> Node:
	if node.has_method("snap_immediately"):
		return node
	for c in node.get_children():
		var f := _find_camera_rig(c)
		if f:
			return f
	return null
