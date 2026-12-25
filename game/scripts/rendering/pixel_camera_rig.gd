extends Node3D
class_name PixelCameraRig
## Sea of Stars v2.0 1:1 Metric Orthographic Camera Rig
## Locked to exact Sea of Stars Brisk/Moorlands proportions:
##   - Native 640x360 buffer (+1px pad -> 642x362)
##   - Orthographic -45.0 deg pitch (1:1 roof-to-facade ratio)
##   - BASE_ORTHO_SIZE = 9.375 m -> 38.400 px/m (X), 27.1529 px/m (Y/Z) -> 1.70m student = 46.2 px!
##   - Exact texel snapping + sub-pixel smoothing (0% pixel shimmering)

const BASE_PIXEL_HEIGHT := 360.0
const BASE_ORTHO_SIZE := 9.375 # Exact binary float 150/16 -> 38.4 px/m X, 16.67m x 13.26m viewport!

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


func _ready() -> void:
	if camera:
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = BASE_ORTHO_SIZE * zoom_multiplier
		camera.rotation_degrees = Vector3(-45.0, 0.0, 0.0)
		camera.near = 0.5
		camera.far = 260.0
	if blit_rect_path != NodePath():
		var rect := get_node_or_null(blit_rect_path) as CanvasItem
		if rect and rect.material is ShaderMaterial:
			_blit_mat = rect.material as ShaderMaterial


func set_zoom(mult: float) -> void:
	zoom_multiplier = clampf(mult, 0.25, 4.0)
	if camera:
		camera.size = BASE_ORTHO_SIZE * zoom_multiplier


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
	var cur_size := BASE_ORTHO_SIZE * zoom_multiplier
	camera.size = cur_size

	# Pull camera far enough back (+56m along +45 deg vector) so 40m-tall 11-story towers never clip near plane
	var cam_offset := Vector3(0.0, 56.0, 56.0)
	var desired_world := _smooth_focus + cam_offset

	var basis := camera.global_transform.basis
	var texel_size := cur_size / BASE_PIXEL_HEIGHT
	var proj_x := desired_world.dot(basis.x)
	var proj_y := desired_world.dot(basis.y)
	var proj_z := desired_world.dot(basis.z)

	var snapped_x: float = floorf(proj_x / texel_size) * texel_size
	var snapped_y: float = floorf(proj_y / texel_size) * texel_size

	var sub_px := Vector2(
		(proj_x - snapped_x) / texel_size,
		-(proj_y - snapped_y) / texel_size
	)

	camera.global_position = basis.x * snapped_x + basis.y * snapped_y + basis.z * proj_z

	if _blit_mat:
		_blit_mat.set_shader_parameter("subpixel_offset", sub_px)
