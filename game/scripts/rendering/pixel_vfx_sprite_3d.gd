extends MeshInstance3D
class_name PixelVfxSprite3D

const VFX_MANIFEST_PATH := "res://assets/sprites/vfx/vfx_manifest.json"
static var _manifest_cache: Dictionary = {}

var _cols: int = 1
var _rows: int = 1
var _frame_count: int = 1
var _fps: float = 10.0
var _loop: bool = true
var _night_only: bool = false
var _elapsed: float = 0.0
var _mat: ShaderMaterial = null


static func _get_manifest() -> Dictionary:
	if _manifest_cache.is_empty() and FileAccess.file_exists(VFX_MANIFEST_PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(VFX_MANIFEST_PATH))
		if parsed is Dictionary:
			_manifest_cache = parsed
	return _manifest_cache


static func spawn(
	parent: Node3D,
	vfx_name: String,
	base_pos: Vector3,
	scale_mult: float = 1.0,
	night_only: bool = false,
	phase_offset_s: float = 0.0
) -> PixelVfxSprite3D:
	var man := _get_manifest()
	if not man.has(vfx_name):
		return null
	var spec: Dictionary = man[vfx_name]
	var node := PixelVfxSprite3D.new()
	node._cols = maxi(1, int(spec.get("cols", 1)))
	node._rows = maxi(1, int(spec.get("rows", 1)))
	node._frame_count = maxi(1, int(spec.get("frame_count", 1)))
	node._fps = float(spec.get("fps", 10.0))
	node._loop = bool(spec.get("loop", true))
	node._night_only = night_only
	node._elapsed = phase_offset_s

	var fw := float(spec.get("frame_w", 64.0))
	var fh := float(spec.get("frame_h", 64.0))
	var w_m := (fw / PixelMaterialFactory.PX_PER_M_X) * scale_mult
	var h_m := (fh / PixelMaterialFactory.PX_PER_M_YZ) * scale_mult

	var q := QuadMesh.new()
	q.size = Vector2(w_m, h_m)
	node.mesh = q
	node.position = base_pos + Vector3(0.0, h_m * 0.5, 0.0)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var base_path := "res://assets/sprites/vfx/vfx_" + vfx_name
	var uv_s := Vector2(1.0 / float(node._cols), 1.0 / float(node._rows))
	var vfx_emissive := 0.95 if night_only else 1.25
	var vfx_tint := Color(1.0, 0.90, 0.68) if night_only else Color.WHITE
	node._mat = PixelMaterialFactory.make_material(base_path, uv_s, 0.0, vfx_emissive, false, 4.25, true, 0.0, vfx_tint)
	node.material_override = node._mat
	parent.add_child(node)
	node._apply_frame(0)
	return node


func _process(delta: float) -> void:
	if _night_only:
		var h := fposmod(GameState.time_hour, 24.0)
		visible = (h >= 16.8 or h <= 6.2)
		if not visible:
			return
	_elapsed += delta
	var raw_idx := int(floor(_elapsed * _fps))
	if not _loop and raw_idx >= _frame_count:
		queue_free()
		return
	_apply_frame(raw_idx % _frame_count)


func _apply_frame(idx: int) -> void:
	if _mat == null:
		return
	var c := idx % _cols
	var r := int(floor(float(idx) / float(_cols)))
	_mat.set_shader_parameter("uv_offset", Vector2(float(c) / float(_cols), float(r) / float(_rows)))
