extends Node3D
class_name CampusAtmosphereController
## Drives the 24-hour Saigon Sun Cycle (Sea of Stars dynamic lighting, shadows, sky tint & night lamps).

@export var sun_light_path: NodePath
@export var world_env_path: NodePath
@export var blit_rect_path: NodePath
@export var night_lights_group: String = "campus_night_lights"
@export var auto_cycle: bool = false
@export var cycle_hours_per_sec: float = 0.6

var _sun: DirectionalLight3D
var _env: WorldEnvironment
var _blit_mat: ShaderMaterial

# Keyframes: [hour, sun_pitch_deg, sun_yaw_deg, sun_color, sun_energy, ambient_color, ambient_energy, grade_tint, godray]
const KEYS := [
	[0.0,  -45.0,  20.0, Color(0.50, 0.65, 0.96), 0.45, Color(0.12, 0.16, 0.32), 0.55, Color(0.84, 0.89, 1.00), 0.00],
	[6.5,  -24.0,  62.0, Color(1.00, 0.86, 0.68), 1.35, Color(0.36, 0.48, 0.68), 0.72, Color(1.02, 0.98, 0.94), 0.10],
	[11.5, -68.0,  18.0, Color(1.00, 0.98, 0.92), 1.85, Color(0.34, 0.48, 0.70), 0.82, Color(1.00, 1.00, 0.99), 0.04],
	[16.75,-22.0, -58.0, Color(1.00, 0.64, 0.36), 1.65, Color(0.34, 0.28, 0.54), 0.72, Color(1.05, 0.96, 0.90), 0.14],
	[18.5, -18.0, -72.0, Color(0.75, 0.48, 0.72), 0.70, Color(0.20, 0.20, 0.42), 0.62, Color(0.92, 0.88, 1.00), 0.04],
	[20.5, -45.0, -25.0, Color(0.52, 0.68, 0.98), 0.48, Color(0.13, 0.17, 0.34), 0.55, Color(0.84, 0.90, 1.00), 0.00],
	[24.0, -45.0,  20.0, Color(0.50, 0.65, 0.96), 0.45, Color(0.12, 0.16, 0.32), 0.55, Color(0.84, 0.89, 1.00), 0.00],
]


func _ready() -> void:
	_sun = get_node_or_null(sun_light_path) as DirectionalLight3D
	_env = get_node_or_null(world_env_path) as WorldEnvironment
	var rect := get_node_or_null(blit_rect_path) as CanvasItem
	if rect and rect.material is ShaderMaterial:
		_blit_mat = rect.material as ShaderMaterial
	GameState.time_changed.connect(apply_hour)
	apply_hour(GameState.time_hour)


func _process(delta: float) -> void:
	if auto_cycle:
		GameState.set_time_hour(GameState.time_hour + cycle_hours_per_sec * delta)


func apply_hour(hour: float) -> void:
	var h := fposmod(hour, 24.0)
	var k0: Array = KEYS[0]
	var k1: Array = KEYS[1]
	for i in range(KEYS.size() - 1):
		if h >= float(KEYS[i][0]) and h <= float(KEYS[i + 1][0]):
			k0 = KEYS[i]
			k1 = KEYS[i + 1]
			break
	var span := maxf(0.001, float(k1[0]) - float(k0[0]))
	var t := clampf((h - float(k0[0])) / span, 0.0, 1.0)
	t = t * t * (3.0 - 2.0 * t) # smoothstep

	var pitch := lerpf(float(k0[1]), float(k1[1]), t)
	var yaw := lerpf(float(k0[2]), float(k1[2]), t)
	var sun_col := (k0[3] as Color).lerp(k1[3] as Color, t)
	var sun_e := lerpf(float(k0[4]), float(k1[4]), t)
	var amb_col := (k0[5] as Color).lerp(k1[5] as Color, t)
	var amb_e := lerpf(float(k0[6]), float(k1[6]), t)
	var grade := (k0[7] as Color).lerp(k1[7] as Color, t)
	var godray := lerpf(float(k0[8]), float(k1[8]), t)

	if _sun:
		_sun.rotation_degrees = Vector3(pitch, yaw, 0.0)
		_sun.light_color = sun_col
		_sun.light_energy = sun_e

	if _env and _env.environment:
		_env.environment.ambient_light_color = amb_col
		_env.environment.ambient_light_energy = amb_e
		_env.environment.background_color = amb_col.darkened(0.35)

	if _blit_mat:
		_blit_mat.set_shader_parameter("grade_tint", Vector3(grade.r, grade.g, grade.b))
		_blit_mat.set_shader_parameter("godray_strength", godray)

	# Smoothly turn on warm campus lamps at twilight/night (after 17:30 or before 06:15)
	var night_factor := 0.0
	if h >= 17.0:
		night_factor = clampf((h - 17.0) / 1.5, 0.0, 1.0)
	elif h <= 6.5:
		night_factor = clampf((6.5 - h) / 1.0, 0.0, 1.0)

	for n in get_tree().get_nodes_in_group(night_lights_group):
		if n is OmniLight3D:
			var base_e := float(n.get_meta("base_energy", 2.2))
			n.light_energy = base_e * (0.25 + 0.75 * night_factor)
