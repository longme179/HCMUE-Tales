extends CharacterBody3D
class_name PlayerController3D
## 2.5D-in-3D Sea of Stars Character Controller with Deltarune controls (WASD/Arrows, Shift/X Run, Z/Enter Interact).

signal interacted_with(interactable: Interactable3D)

const WALK_SPEED := 5.2
const RUN_SPEED := 8.6
const SQRT2 := 1.41421356

var movement_locked: bool = false
var _facing: int = 0 # 0=Down, 1=Up, 2=Left, 3=Right
var _anim_timer: float = 0.0
var _anim_frame: int = 0
var _step_sfx_cd: float = 0.0
var _sprite_mat: ShaderMaterial
var _interact_area: Area3D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 1

	# Capsule collider for smooth sliding around campus corners & stairs
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42
	cap.height = 1.4
	cs.shape = cap
	cs.position = Vector3(0.0, 0.7, 0.0)
	add_child(cs)

	# Hand-crafted 24x38 px upright Sprite Quad with paired Normal Map!
	var mesh_node := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(24.0 / 16.0, (38.0 / 16.0) * SQRT2)
	mesh_node.mesh = q
	mesh_node.position = Vector3(0.0, q.size.y * 0.5, 0.0)
	mesh_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_sprite_mat = PixelMaterialFactory.make_material("res://assets/sprites/characters/char_player", Vector2(0.25, 0.25))
	mesh_node.material_override = _sprite_mat
	add_child(mesh_node)

	# Forward interaction detector
	_interact_area = Area3D.new()
	_interact_area.collision_layer = 0
	_interact_area.collision_mask = 2
	_interact_area.monitoring = true
	var ics := CollisionShape3D.new()
	var isph := SphereShape3D.new()
	isph.radius = 1.25
	ics.shape = isph
	ics.position = Vector3(0.0, 0.8, 0.7)
	_interact_area.add_child(ics)
	add_child(_interact_area)

	_update_sprite_uv()


func _physics_process(delta: float) -> void:
	if movement_locked:
		velocity = Vector3.ZERO
		_anim_frame = 0
		_update_sprite_uv()
		return

	var inp := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	)

	if inp.length() > 0.05:
		inp = inp.normalized()
		var running := Input.is_action_pressed("cancel")
		var spd := RUN_SPEED if running else WALK_SPEED
		velocity = Vector3(inp.x * spd, 0.0, inp.y * spd)

		# Update facing direction
		if absf(inp.x) > absf(inp.y):
			_facing = 3 if inp.x > 0.0 else 2
		else:
			_facing = 0 if inp.y > 0.0 else 1

		# Place interaction probe in front of facing direction
		var probe := Vector3.ZERO
		match _facing:
			0: probe = Vector3(0.0, 0.0, 0.85)
			1: probe = Vector3(0.0, 0.0, -0.85)
			2: probe = Vector3(-0.85, 0.0, 0.0)
			3: probe = Vector3(0.85, 0.0, 0.0)
		_interact_area.position = probe

		# Animate 4-frame stride
		_anim_timer += delta * (10.0 if running else 6.8)
		if _anim_timer >= 1.0:
			_anim_timer = 0.0
			_anim_frame = (_anim_frame + 1) % 4
		_step_sfx_cd -= delta
		if _step_sfx_cd <= 0.0 and _anim_frame in [1, 3]:
			AudioManager.play_sfx("step", 0.12)
			_step_sfx_cd = 0.24 if running else 0.34
	else:
		velocity = Vector3.ZERO
		_anim_frame = 0
		_anim_timer = 0.0

	move_and_slide()
	GameState.player_world_pos = global_position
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
	if _sprite_mat:
		_sprite_mat.set_shader_parameter("uv_offset", Vector2(float(_anim_frame) * 0.25, float(_facing) * 0.25))
