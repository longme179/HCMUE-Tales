extends CharacterBody3D
class_name PlayerController3D
## HCMUE Tales v2.0 — Strict 1:1 Real-World Metric Character Controller
##   - Real Height: 1.70 m (Collider 1.70m, Visual Sprite 24x46 px @ 38.4x27.15 px/m = exact 1.70m!)
##   - Real Speeds: Walk 1.40 m/s (~5.0 km/h), Jog 3.40 m/s (~12.2 km/h)
##   - Sea of Stars Traversal: Hop/Mantle (Space) over low curbs, planters & +0.45m plinths!

signal interacted_with(interactable: Interactable3D)

const PLAYER_HEIGHT_M := 1.70
const PLAYER_WIDTH_M := 0.625 # 24 px / 38.4 px/m = exact 0.625m (0-mixel!)
const WALK_SPEED := 1.40
const JOG_SPEED := 3.40
const RUN_SPEED := 3.40 # Alias for harness/legacy compatibility
const GRAVITY := 18.0
const HOP_VELOCITY := 4.45 # ~0.55m smooth Sea of Stars curb/planter hop!

var movement_locked: bool = false
var current_speed_mps: float = 0.0
var is_jogging: bool = false
var distance_walked_m: float = 0.0
var stopwatch_elapsed_s: float = 0.0
var stopwatch_running: bool = false

var _grounded_y: float = 0.0

var _facing: int = 0 # 0=Down, 1=Up, 2=Left, 3=Right
var _anim_timer: float = 0.0
var _anim_frame: int = 0
var _step_sfx_cd: float = 0.0
var _sprite_mat: ShaderMaterial
var _sprite_node: MeshInstance3D
var _silhouette_mat: ShaderMaterial
var _silhouette_node: MeshInstance3D
var _interact_area: Area3D
var _prev_xz: Vector2 = Vector2.ZERO


func _ready() -> void:
	collision_layer = 1
	collision_mask = 1
	floor_max_angle = deg_to_rad(50.0)
	floor_snap_length = 0.35

	# Exact 1.70m real-world student capsule collider
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.24
	cap.height = PLAYER_HEIGHT_M
	cs.shape = cap
	cs.position = Vector3(0.0, PLAYER_HEIGHT_M * 0.5, 0.0)
	add_child(cs)

	# Hand-crafted 24x46 px Sea of Stars-scale student sprite (exact 1.70m tall in 3D!)
	var char_base := "res://assets/sprites/characters/char_player_v2"
	if not ResourceLoader.exists(char_base + "_albedo.png"):
		char_base = "res://assets/sprites/characters/char_player"

	_sprite_node = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(PLAYER_WIDTH_M, PLAYER_HEIGHT_M)
	_sprite_node.mesh = q
	_sprite_node.position = Vector3(0.0, PLAYER_HEIGHT_M * 0.5, 0.0)
	_sprite_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_sprite_mat = PixelMaterialFactory.make_material(char_base, Vector2(0.25, 0.25), 0.0, 1.5, false, 4.25, true, 0.0, Color.WHITE)
	_sprite_node.material_override = _sprite_mat
	add_child(_sprite_node)

	# Clean behind-wall pixel silhouette overlay (ONLY visible when occluded behind a Floor-0 wall/tree!)
	var sil_shader := load("res://shaders/player_occluded_silhouette.gdshader") as Shader
	if sil_shader:
		_silhouette_node = MeshInstance3D.new()
		_silhouette_node.mesh = q
		_silhouette_node.position = _sprite_node.position
		_silhouette_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_silhouette_mat = ShaderMaterial.new()
		_silhouette_mat.shader = sil_shader
		var player_albedo := PixelMaterialFactory.load_tex_nearest(char_base + "_albedo.png")
		if player_albedo:
			_silhouette_mat.set_shader_parameter("albedo_tex", player_albedo)
		_silhouette_mat.set_shader_parameter("uv_scale", Vector2(0.25, 0.25))
		_silhouette_node.material_override = _silhouette_mat
		add_child(_silhouette_node)

	# Forward interaction detector (1.35m reach — natural real-world arm/conversation distance)
	_interact_area = Area3D.new()
	_interact_area.collision_layer = 0
	_interact_area.collision_mask = 2
	_interact_area.monitoring = true
	var ics := CollisionShape3D.new()
	var isph := SphereShape3D.new()
	isph.radius = 1.35
	ics.shape = isph
	ics.position = Vector3(0.0, 0.9, 0.65)
	_interact_area.add_child(ics)
	add_child(_interact_area)

	_prev_xz = Vector2(global_position.x, global_position.z)
	_grounded_y = global_position.y
	_update_sprite_uv()
	RenderingServer.global_shader_parameter_set("player_world_pos", global_position)


func sync_grounded_y() -> void:
	_grounded_y = global_position.y


func get_occlusion_pos() -> Vector3:
	return Vector3(global_position.x, _grounded_y, global_position.z)


func reset_stopwatch() -> void:
	distance_walked_m = 0.0
	stopwatch_elapsed_s = 0.0
	stopwatch_running = true


func _physics_process(delta: float) -> void:
	if movement_locked:
		velocity.x = 0.0
		velocity.z = 0.0
		if not is_on_floor():
			velocity.y -= GRAVITY * delta
		move_and_slide()
		current_speed_mps = 0.0
		_anim_frame = 0
		_update_sprite_uv()
		return

	var inp := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	)

	if inp.length() > 0.05:
		inp = inp.normalized()
		is_jogging = Input.is_action_pressed("cancel")
		var spd := JOG_SPEED if is_jogging else WALK_SPEED
		velocity.x = inp.x * spd
		velocity.z = inp.y * spd

		if absf(inp.x) > absf(inp.y):
			_facing = 3 if inp.x > 0.0 else 2
		else:
			_facing = 0 if inp.y > 0.0 else 1

		var probe := Vector3.ZERO
		match _facing:
			0: probe = Vector3(0.0, 0.0, 0.75)
			1: probe = Vector3(0.0, 0.0, -0.75)
			2: probe = Vector3(-0.75, 0.0, 0.0)
			3: probe = Vector3(0.75, 0.0, 0.0)
		_interact_area.position = probe

		# Animate stride synced to real-world cadence (1.8 steps/s walk, 3.0 steps/s jog)
		_anim_timer += delta * (9.5 if is_jogging else 5.8)
		if _anim_timer >= 1.0:
			_anim_timer = 0.0
			_anim_frame = (_anim_frame + 1) % 4
		_step_sfx_cd -= delta
		if _step_sfx_cd <= 0.0 and is_on_floor() and _anim_frame in [1, 3]:
			AudioManager.play_sfx("step", 0.10)
			_step_sfx_cd = 0.24 if is_jogging else 0.44
	else:
		velocity.x = 0.0
		velocity.z = 0.0
		is_jogging = false
		_anim_frame = 0
		_anim_timer = 0.0

	if is_on_floor():
		if Input.is_action_just_pressed("hop"):
			velocity.y = HOP_VELOCITY
			AudioManager.play_sfx("ui_move", 0.08)
			var parent_3d := get_parent() as Node3D
			if parent_3d:
				PixelVfxSprite3D.spawn(parent_3d, "step_dust", global_position + Vector3(0.0, 0.02, 0.08), 0.42, false, 0.0)
	else:
		velocity.y -= GRAVITY * delta

	move_and_slide()

	# Safety floor clamp so player never falls below campus ground plane
	if global_position.y < 0.0:
		global_position.y = 0.0
		velocity.y = 0.0
		_grounded_y = 0.0

	if is_on_floor():
		_grounded_y = global_position.y

	var cur_xz := Vector2(global_position.x, global_position.z)
	var step_d := cur_xz.distance_to(_prev_xz)
	current_speed_mps = step_d / maxf(0.0001, delta)
	if stopwatch_running and step_d > 0.0005:
		distance_walked_m += step_d
		stopwatch_elapsed_s += delta
	elif stopwatch_running and distance_walked_m > 0.0:
		stopwatch_elapsed_s += delta
	_prev_xz = cur_xz

	GameState.player_world_pos = global_position
	RenderingServer.global_shader_parameter_set("player_world_pos", global_position)
	_update_sprite_uv()


func try_interact() -> bool:
	if movement_locked:
		return false
	var nearest := _find_nearest_interactable()
	if nearest:
		interacted_with.emit(nearest)
		return true
	return false


func _find_nearest_interactable() -> Interactable3D:
	var best: Interactable3D = null
	var best_d := 9999.0
	for a in _interact_area.get_overlapping_areas():
		if a is Interactable3D:
			var d := global_position.distance_to(a.global_position)
			if d < best_d:
				best_d = d
				best = a
	return best


func _update_sprite_uv() -> void:
	var uv_off := Vector2(float(_anim_frame) * 0.25, float(_facing) * 0.25)
	if _sprite_mat:
		_sprite_mat.set_shader_parameter("uv_offset", uv_off)
	if _silhouette_mat:
		_silhouette_mat.set_shader_parameter("uv_offset", uv_off)
