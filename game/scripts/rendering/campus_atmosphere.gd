extends Node3D
class_name CampusAtmosphereController
## Sea of Stars v2.2 24-Hour Saigon Sun Cycle Controller
## Empirically calibrated for Brisk Morning (08:30: lum ~0.38, sat ~0.46),
## Golden-Hour Sunset (17:00: rich amber key vs deep cool navy-indigo shadow, lum ~0.31),
## and Lucent Night (19:30: deep midnight indigo lum ~0.10 + cozy warm amber lamp pools!).

@export var sun_light_path: NodePath
@export var world_env_path: NodePath
@export var blit_rect_path: NodePath
@export var night_lights_group: String = "campus_night_lights"
@export var auto_cycle: bool = false
@export var cycle_hours_per_sec: float = 0.6

var _sun: DirectionalLight3D
var _env: WorldEnvironment
var _blit_mat: ShaderMaterial

# [hour, pitch_deg, yaw_deg, sun_color, sun_energy, ambient_color, ambient_energy, grade_tint, godray, cloud_shadow]
const KEYS := [
	[0.0,  -46.0,  22.0, Color(0.32, 0.46, 0.88), 0.07, Color(0.08, 0.12, 0.30), 0.09, Color(0.86, 0.90, 1.00), 0.00, 0.00],
	[6.0,  -28.0,  56.0, Color(1.00, 0.80, 0.50), 0.98, Color(0.28, 0.38, 0.70), 0.28, Color(1.03, 0.98, 0.90), 0.08, 0.15],
	[8.5,  -42.0,  36.0, Color(1.00, 0.88, 0.60), 1.30, Color(0.30, 0.42, 0.76), 0.36, Color(1.03, 0.99, 0.91), 0.05, 0.14],
	[12.0, -64.0,  16.0, Color(1.00, 0.92, 0.70), 1.34, Color(0.30, 0.44, 0.78), 0.38, Color(1.01, 1.00, 0.94), 0.03, 0.13],
	[17.0, -26.0, -48.0, Color(1.00, 0.60, 0.22), 1.24, Color(0.18, 0.24, 0.58), 0.22, Color(1.06, 0.94, 0.82), 0.10, 0.13],
	[18.5, -22.0, -62.0, Color(0.68, 0.42, 0.76), 0.28, Color(0.12, 0.16, 0.40), 0.14, Color(0.92, 0.89, 1.00), 0.02, 0.03],
	[19.5, -44.0, -28.0, Color(0.32, 0.46, 0.88), 0.08, Color(0.08, 0.12, 0.30), 0.09, Color(0.86, 0.90, 1.00), 0.00, 0.00],
	[24.0, -46.0,  22.0, Color(0.32, 0.46, 0.88), 0.07, Color(0.08, 0.12, 0.30), 0.09, Color(0.86, 0.90, 1.00), 0.00, 0.00],
]


func _ready() -> void:
	_sun = get_node_or_null(sun_light_path) as DirectionalLight3D
	_env = get_node_or_null(world_env_path) as WorldEnvironment
	var rect := get_node_or_null(blit_rect_path) as CanvasItem
	if rect and rect.material is ShaderMaterial:
		_blit_mat = rect.material as ShaderMaterial
	_configure_environment()
	GameState.time_changed.connect(apply_hour)
	apply_hour(GameState.time_hour)


func _configure_environment() -> void:
	if _sun:
		_sun.shadow_enabled = true
		_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		_sun.directional_shadow_max_distance = 110.0
		_sun.shadow_bias = 0.03
		_sun.shadow_normal_bias = 0.85
		_sun.shadow_blur = 0.75
	if _env and _env.environment:
		var e := _env.environment
		e.background_mode = Environment.BG_COLOR
		e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		e.tonemap_exposure = 0.92
		e.tonemap_white = 2.4
		e.glow_enabled = true
		e.glow_normalized = false
		e.glow_intensity = 0.26
		e.glow_strength = 0.68
		e.glow_bloom = 0.05
		e.glow_hdr_threshold = 1.48
		e.glow_hdr_scale = 1.4
		e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT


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
	t = t * t * (3.0 - 2.0 * t)

	var pitch := lerpf(float(k0[1]), float(k1[1]), t)
	var yaw := lerpf(float(k0[2]), float(k1[2]), t)
	var sun_col := (k0[3] as Color).lerp(k1[3] as Color, t)
	var sun_e := lerpf(float(k0[4]), float(k1[4]), t)
	var amb_col := (k0[5] as Color).lerp(k1[5] as Color, t)
	var amb_e := lerpf(float(k0[6]), float(k1[6]), t)
	var grade := (k0[7] as Color).lerp(k1[7] as Color, t)
	var godray := lerpf(float(k0[8]), float(k1[8]), t)
	var cloud_s := lerpf(float(k0[9]), float(k1[9]), t)

	if _sun:
		_sun.rotation_degrees = Vector3(pitch, yaw, 0.0)
		_sun.light_color = sun_col
		_sun.light_energy = sun_e

	if _env and _env.environment:
		_env.environment.ambient_light_color = amb_col
		_env.environment.ambient_light_energy = amb_e
		_env.environment.background_color = amb_col.darkened(0.30)

	if _blit_mat:
		_blit_mat.set_shader_parameter("grade_tint", Vector3(grade.r, grade.g, grade.b))
		_blit_mat.set_shader_parameter("godray_strength", godray)

	var nf := 0.0
	if h >= 17.5:
		nf = clampf((h - 17.5) / 1.5, 0.0, 1.0)
	elif h <= 6.2:
		nf = clampf((6.2 - h) / 1.2, 0.0, 1.0)

	var lamp_factor := nf
	if h >= 16.5 and h < 17.5:
		lamp_factor = lerpf(0.0, 0.42, (h - 16.5))

	RenderingServer.global_shader_parameter_set("night_factor", nf)
	RenderingServer.global_shader_parameter_set("cloud_shadow_strength", cloud_s)

	for n in get_tree().get_nodes_in_group(night_lights_group):
		if n is OmniLight3D:
			var base_e := float(n.get_meta("base_energy", 1.6))
			n.light_energy = minf(base_e, 1.65) * lamp_factor
			n.visible = lamp_factor > 0.02
