extends Node3D
class_name PixelCameraRig
## Sea of Stars 2.5D-in-3D Orthographic Camera Rig with Texel Snapping + Sub-Pixel Smoothing.
## Guarantees 0% pixel shimmering while moving smoothly at 60-120fps.

const BASE_PIXEL_HEIGHT := 360.0
const BASE_ORTHO_SIZE := 22.5 # 22.5 world tiles vertically = 360px at 16px/tile (40 tiles = 640px wide)

@export var target_path: NodePath
@export var follow_smooth: float = 8.5
@export var zoom_multiplier: float = 1.0 # Set 0.5 in AssetShowcase3D for close-up x6 pixel zoom!
@export var blit_rect_path: NodePath

@onready var camera: Camera3D = $Camera3D

var _smooth_focus: Vector3 = Vector3.ZERO
var _initialized: bool = false
var _blit_mat: ShaderMaterial = null


func _ready() -> void:
	if camera:
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = BASE_ORTHO_SIZE * zoom_multiplier
		camera.rotation_degrees = Vector3(-45.0, 0.0, 0.0)
	if blit_rect_path != NodePath():
		var rect := get_node_or_null(blit_rect_path) as CanvasItem
		if rect and rect.material is ShaderMaterial:
			_blit_mat = rect.material as ShaderMaterial


func set_zoom(mult: float) -> void:
	zoom_multiplier = clampf(mult, 0.25, 2.0)
	if camera:
		camera.size = BASE_ORTHO_SIZE * zoom_multiplier


func snap_immediately(pos: Vector3) -> void:
	_smooth_focus = pos
	_initialized = true
	_update_snapped_camera()


func _process(delta: float) -> void:
	var target_node := get_node_or_null(target_path) as Node3D
	if target_node:
		if not _initialized:
			_smooth_focus = target_node.global_position
			_initialized = true
		else:
			_smooth_focus = _smooth_focus.lerp(target_node.global_position, 1.0 - exp(-follow_smooth * delta))
	_update_snapped_camera()


func _update_snapped_camera() -> void:
	if camera == null:
		return
	var cur_size := BASE_ORTHO_SIZE * zoom_multiplier
	camera.size = cur_size

	# World-space camera anchor positioned along the +45 deg back-up vector from focus point
	var cam_offset := Vector3(0.0, 28.0, 28.0)
	var desired_world := _smooth_focus + cam_offset

	# Convert desired position into camera basis (right, up, forward) to snap strictly to 1 texel!
	var basis := camera.global_transform.basis
	var texel_size := cur_size / BASE_PIXEL_HEIGHT
	var proj_x := desired_world.dot(basis.x)
	var proj_y := desired_world.dot(basis.y)
	var proj_z := desired_world.dot(basis.z)

	var snapped_x: float = floorf(proj_x / texel_size) * texel_size
	var snapped_y: float = floorf(proj_y / texel_size) * texel_size

	# Remainder in [0..1) source pixels forwarded to pixel_blit.gdshader for silky scrolling!
	var sub_px := Vector2(
		(proj_x - snapped_x) / texel_size,
		-(proj_y - snapped_y) / texel_size
	)

	camera.global_position = basis.x * snapped_x + basis.y * snapped_y + basis.z * proj_z

	if _blit_mat:
		_blit_mat.set_shader_parameter("subpixel_offset", sub_px)
