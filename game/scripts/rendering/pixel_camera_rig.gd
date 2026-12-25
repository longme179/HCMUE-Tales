extends Node3D
class_name PixelCameraRig
## Sea of Stars v2.3 1:1 Metric Orthographic Camera Rig (Zero Beat-Frequency / Zero Scanlines!)
## CRITICAL FIX:
##   WorldViewport is 642x362 (+1px subpixel border on all 4 sides around 640x360).
##   Because Godot maps Camera3D.size across the FULL 362px SubViewport height,
##   setting camera.size = BASE_ORTHO_SIZE * (362.0 / 360.0) guarantees the visible
##   central 640x360 region covers EXACTLY 9.375000m (38.400000 px/m X, 27.152900 px/m Y/Z)
##   with ZERO 362-vs-360 beat-frequency scanlines or pixel shimmer during movement!

const BASE_PIXEL_HEIGHT := 360.0
const PADDED_PIXEL_HEIGHT := 362.0
const BASE_ORTHO_SIZE := 9.375 # Exact 360px active height -> 38.4 px/m X, 16.67m x 13.26m viewport!

@export var target_path: NodePath
@export var follow_smooth: float = 9.0
@export var zoom_multiplier: float = 1.0
@export var blit_rect_path: NodePath
@export var clamp_bounds_enabled: bool = true
@export var bounds_min_xz: Vector2 = Vector2(-4.0, -276.0)
@export var bounds_max_xz: Vector2 = Vector2(182.0, 9.5)

@onready var camera: Camera3D = $Camera3D

var _smooth_focus: Vector3 = Vector3.ZERO
var _initialized: bool = false
var _blit_mat: ShaderMaterial = null
var _blit_scale: int = 2


func set_blit_scale(scale_i: int) -> void:
	_blit_scale = maxi(1, scale_i)
	if _initialized:
		_update_snapped_camera()


func _ready() -> void:
	if camera:
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = _effective_padded_ortho_size()
		camera.rotation_degrees = Vector3(-45.0, 0.0, 0.0)
		camera.near = 1.0
		camera.far = 220.0
	if blit_rect_path != NodePath():
		var rect := get_node_or_null(blit_rect_path) as CanvasItem
		if rect and rect.material is ShaderMaterial:
			_blit_mat = rect.material as ShaderMaterial


func _effective_padded_ortho_size() -> float:
	var vp := get_viewport()
	var vp_h := PADDED_PIXEL_HEIGHT
	if vp and vp.get_visible_rect().size.y > 0.0:
		vp_h = vp.get_visible_rect().size.y
	return BASE_ORTHO_SIZE * (vp_h / BASE_PIXEL_HEIGHT) * zoom_multiplier


func set_zoom(mult: float) -> void:
	zoom_multiplier = clampf(mult, 0.25, 4.0)
	if camera:
		camera.size = _effective_padded_ortho_size()


func snap_immediately(pos: Vector3) -> void:
	_smooth_focus = _clamp_focus(pos)
	_initialized = true
	_update_snapped_camera()


func _clamp_focus(pos: Vector3) -> Vector3:
	if not clamp_bounds_enabled:
		return pos
	return Vector3(
		clampf(pos.x, bounds_min_xz.x, bounds_max_xz.x),
		pos.y,
		clampf(pos.z, bounds_min_xz.y, bounds_max_xz.y)
	)


func _process(delta: float) -> void:
	var target_node := get_node_or_null(target_path) as Node3D
	if target_node:
		var goal := _clamp_focus(target_node.global_position)
		if not _initialized:
			_smooth_focus = goal
			_initialized = true
		else:
			_smooth_focus = _smooth_focus.lerp(goal, 1.0 - exp(-follow_smooth * delta))
	_update_snapped_camera()


func _update_snapped_camera() -> void:
	if camera == null:
		return
	var padded_size := _effective_padded_ortho_size()
	camera.size = padded_size

	var cam_offset := Vector3(0.0, 56.0, 56.0)
	var desired_world := _smooth_focus + cam_offset

	var basis := camera.global_transform.basis
	# Exact 1-texel size in meters (identical for both 360px active and 362px padded viewport!)
	var texel_size := (BASE_ORTHO_SIZE * zoom_multiplier) / BASE_PIXEL_HEIGHT
	var proj_x := desired_world.dot(basis.x)
	var proj_y := desired_world.dot(basis.y)
	var proj_z := desired_world.dot(basis.z)

	var snapped_x: float = floorf(proj_x / texel_size) * texel_size
	var snapped_y: float = floorf(proj_y / texel_size) * texel_size
	# Stabilize camera depth in 4-texel steps so DirectionalLight3D shadow frustum does not crawl
	var depth_step := texel_size * 4.0
	var snapped_z: float = floorf(proj_z / depth_step) * depth_step

	var fx := (proj_x - snapped_x) / texel_size
	var fy := (proj_y - snapped_y) / texel_size

	# Quantize sub-pixel blit offset to exact physical screen pixel increments (0.0 at 1x, 1/s at >=2x).
	# Mathematically prevents floor() boundary jitter, horizontal scanlines, and tearing at ALL scales!
	var sub_px := Vector2.ZERO
	if _blit_scale >= 2:
		var s := float(_blit_scale)
		sub_px = Vector2(
			floorf(fx * s) / s,
			-floorf(fy * s) / s
		)

	camera.global_position = basis.x * snapped_x + basis.y * snapped_y + basis.z * snapped_z

	if _blit_mat:
		_blit_mat.set_shader_parameter("subpixel_offset", sub_px)
