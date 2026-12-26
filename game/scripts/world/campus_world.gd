extends Node

const DEFAULT_MORNING_HOUR := 8.5
const SAVE_STAR_FPS := 5.0
const NPC_BOB_FREQ := 2.4
const NPC_BOB_AMP_M := 0.018
const ZONE_BANDS := [
	[4.5, "280 An Dương Vương (Cổng 1–2)"],
	[42.0, "Vùng 1 — Sân trước & Nhà A"],
	[104.0, "Vùng 2 — Bãi xe / Nhà B / Nhà C"],
	[156.0, "Vùng 3–4 — Nhà G / GĐ D / 221 NVC"],
	[234.0, "Vùng 5 — Tòa H / Sân M / Dãy K"],
]

@onready var world_viewport: SubViewport = $WorldViewport
@onready var world_root: Node3D = $WorldViewport/World3D
@onready var camera_rig: PixelCameraRig = $WorldViewport/World3D/PixelCameraRig
@onready var atmosphere: CampusAtmosphereController = $WorldViewport/World3D/CampusAtmosphere
@onready var ui_viewport: SubViewport = $UIViewport
@onready var hud: DialogueAndHUD = $UIViewport/DialogueAndHUD
@onready var world_blit: TextureRect = $WorldBlitRect
@onready var ui_blit: TextureRect = $UIBlitRect

var _player: PlayerController3D
var _occlusion: BuildingOcclusionController
var _npc_nodes: Array[Dictionary] = []
var _npc_time: float = 0.0
var _save_star_mat: ShaderMaterial = null
var _save_star_timer: float = 0.0


func _ready() -> void:
	RenderingServer.global_shader_parameter_set("pixel_debug_mode", 0)
	_setup_screen_blits()

	_occlusion = BuildingOcclusionController.new()
	_occlusion.name = "BuildingOcclusionController"
	add_child(_occlusion)

	CampusGreyboxBuilder.build_full_campus_greybox(world_root, _occlusion)
	Zone1ArtBuilder.build_zone1(world_root, _occlusion)
	var z2_refs := Zone2CentralBuilder.build_zone2(world_root, _occlusion)
	_save_star_mat = z2_refs.get("save_star_mat", null) as ShaderMaterial
	_spawn_player_and_npcs()
	_occlusion.update_occlusion(_player.get_occlusion_pos(), 0.016, true)

	GameState.set_time_hour(DEFAULT_MORNING_HOUR)
	atmosphere.apply_hour(DEFAULT_MORNING_HOUR)

	hud.dialogue_started.connect(func(): _player.movement_locked = true)
	hud.dialogue_finished.connect(func(): _player.movement_locked = false)
	hud.menu_toggled.connect(func(is_open: bool): _player.movement_locked = is_open)
	_player.interacted_with.connect(func(inter: Interactable3D): hud.start_dialogue(inter))

	camera_rig.target_path = camera_rig.get_path_to(_player)
	camera_rig.snap_immediately(_player.global_position)
	AudioManager.play_bgm_slot("lw_campus_morning")


func _setup_screen_blits() -> void:
	world_blit.texture = world_viewport.get_texture()
	ui_blit.texture = ui_viewport.get_texture()
	_resize_integer_layout()
	get_viewport().size_changed.connect(_resize_integer_layout)


func _resize_integer_layout() -> void:
	var win := get_viewport().get_visible_rect().size
	var scale_i := maxi(1, mini(int(floor(win.x / 640.0)), int(floor(win.y / 360.0))))
	var int_sz := Vector2(640 * scale_i, 360 * scale_i)
	var fit_scale := minf(win.x / 640.0, win.y / 360.0)
	var use_integer := (float(scale_i) / maxf(0.01, fit_scale)) >= 0.92 or fit_scale < 1.05
	var target_sz := int_sz if use_integer else (Vector2(640.0, 360.0) * fit_scale).floor()
	var top_left := ((win - target_sz) * 0.5).floor()
	for rect in [world_blit, ui_blit]:
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_SCALE
		rect.position = top_left
		rect.size = target_sz
	if world_blit.material is ShaderMaterial:
		(world_blit.material as ShaderMaterial).set_shader_parameter("is_integer_scale", use_integer)
	if camera_rig and camera_rig.has_method("set_blit_scale"):
		camera_rig.set_blit_scale(scale_i if use_integer else maxi(2, int(round(fit_scale))), use_integer)


func _process(delta: float) -> void:
	_npc_time += delta
	if _save_star_mat:
		_save_star_timer += delta * SAVE_STAR_FPS
		var frame_idx := int(floor(_save_star_timer)) % Zone2CentralBuilder.SAVE_STAR_FRAMES
		_save_star_mat.set_shader_parameter("uv_offset", Vector2(float(frame_idx) / float(Zone2CentralBuilder.SAVE_STAR_FRAMES), 0.0))
	for entry in _npc_nodes:
		var mi: MeshInstance3D = entry["mesh"]
		if is_instance_valid(mi):
			var base_y: float = entry["base_y"]
			var phase: float = entry["phase"]
			mi.position.y = base_y + sin(_npc_time * NPC_BOB_FREQ + phase) * NPC_BOB_AMP_M
	if _player:
		if _occlusion:
			_occlusion.update_occlusion(_player.get_occlusion_pos(), delta, false)
		hud.update_metric_overlay(_player, _zone_label_for_pos(_player.global_position))


func _zone_label_for_pos(p: Vector3) -> String:
	var north_m := -p.z
	for band in ZONE_BANDS:
		if north_m < float(band[0]):
			return String(band[1])
	return "Vùng 6 — THTH (Dãy Cổ Pháp / J / I)"


func _unhandled_input(event: InputEvent) -> void:
	if hud.handle_input_event(event):
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("confirm") and _player and not _player.movement_locked:
		if _player.try_interact():
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("toggle_metrics"):
		hud.toggle_metric_overlay()
		AudioManager.play_sfx("ui_move")
	elif event.is_action_pressed("reset_stopwatch") and _player:
		_player.reset_stopwatch()
		AudioManager.play_sfx("ui_confirm")
	elif event.is_action_pressed("toggle_lang"):
		LocaleManager.toggle_locale()
		AudioManager.play_sfx("ui_move")
	elif event.is_action_pressed("toggle_showcase"):
		get_tree().change_scene_to_file("res://scenes/tools/AssetShowcase3D.tscn")
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F11 or (event.keycode == KEY_ENTER and event.alt_pressed):
			var mode := DisplayServer.window_get_mode()
			DisplayServer.window_set_mode(
				DisplayServer.WINDOW_MODE_WINDOWED if mode == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN
			)
		elif event.keycode == KEY_BRACKETLEFT:
			GameState.set_time_hour(GameState.time_hour - 1.0)
		elif event.keycode == KEY_BRACKETRIGHT:
			GameState.set_time_hour(GameState.time_hour + 1.0)


func _spawn_player_and_npcs() -> void:
	_player = PlayerController3D.new()
	_player.position = Vector3(13.81, 0.0, 2.0)
	world_root.add_child(_player)

	var npc_spawns := [
		[Vector3(10.1, 0.02, 1.3), "res://assets/sprites/characters/char_guard_v2", 0, 1.74, "SPEAKER_GUARD", "guard", "res://assets/sprites/portraits/portrait_guard.png", ["NPC_GUARD_1", "NPC_GUARD_2"]],
		[Vector3(7.9, 0.02, 2.65), "res://assets/sprites/characters/char_vendor_v2", 0, 1.62, "SPEAKER_KEBAB", "kebab", "res://assets/sprites/portraits/portrait_kebab.png", ["NPC_KEBAB_1", "NPC_KEBAB_2"]],
		[Vector3(15.2, 0.02, -3.5), "res://assets/sprites/characters/char_student_a_v2", 2, 1.66, "SPEAKER_PARTNER", "partner", "res://assets/sprites/portraits/portrait_partner.png", ["NPC_PARTNER_1", "NPC_PARTNER_2", "NPC_PARTNER_3"]],
		[Vector3(26.5, 0.02, -13.2), "res://assets/sprites/characters/char_student_b_v2", 3, 1.72, "SPEAKER_NARRATOR", "narrator", "", ["OBJ_STAIRS_A_1", "OBJ_STAIRS_A_2"]],
		[Vector3(73.2, 0.02, -8.4), "res://assets/sprites/characters/char_student_a_v2", 0, 1.66, "SPEAKER_NARRATOR", "narrator", "", ["OBJ_STAIRS_A_1", "OBJ_STAIRS_A_2"]],
		[Vector3(10.8, 0.02, -26.2), "res://assets/sprites/characters/char_student_b_v2", 0, 1.72, "SPEAKER_NARRATOR", "narrator", "", ["OBJ_BENCH_VNPT_1", "OBJ_BENCH_VNPT_2"]],
		[Vector3(12.2, 0.02, -27.4), "res://assets/sprites/characters/char_student_a_v2", 2, 1.66, "SPEAKER_NARRATOR", "narrator", "", ["OBJ_CARD_BOOTH_1", "OBJ_CARD_BOOTH_2"]],
		[Vector3(41.5, 0.03, -12.6), "res://assets/sprites/characters/char_student_a_v2", 3, 1.66, "SPEAKER_NARRATOR", "narrator", "", ["OBJ_STAIRS_A_1", "OBJ_STAIRS_A_2"]],
		[Vector3(82.5, 0.03, -8.2), "res://assets/sprites/characters/char_student_b_v2", 2, 1.72, "SPEAKER_NARRATOR", "narrator", "", ["OBJ_LOVE_SIGN_1", "OBJ_LOVE_SIGN_2"]],
		[Vector3(98.5, 0.085, -22.5), "res://assets/sprites/characters/char_student_a_v2", 0, 1.66, "SPEAKER_NARRATOR", "narrator", "", ["OBJ_BOARD_36_1", "OBJ_BOARD_36_2"]],
		[Vector3(74.8, 4.18, -23.4), "res://assets/sprites/characters/char_student_b_v2", 0, 1.72, "SPEAKER_NARRATOR", "narrator", "", ["OBJ_STAIRS_A_1", "OBJ_STAIRS_A_2"]],
		[Vector3(84.2, 0.48, -65.3), "res://assets/sprites/characters/char_student_a_v2", 0, 1.68, "SPEAKER_PARTNER", "partner", "res://assets/sprites/portraits/portrait_partner.png", ["NPC_PARTNER_1", "NPC_PARTNER_2", "NPC_PARTNER_3"]],
		[Vector3(144.4, 0.035, -39.2), "res://assets/sprites/characters/char_vendor_v2", 0, 1.62, "SPEAKER_KEBAB", "kebab", "res://assets/sprites/portraits/portrait_kebab.png", ["NPC_KEBAB_1", "NPC_KEBAB_2"]],
		[Vector3(68.5, 0.085, -75.0), "res://assets/sprites/characters/char_student_b_v2", 3, 1.70, "SPEAKER_NARRATOR", "narrator", "", ["OBJ_SANHB_TABLES_1", "OBJ_SANHB_TABLES_2"]],
		[Vector3(96.0, 0.085, -80.5), "res://assets/sprites/characters/char_student_a_v2", 2, 1.66, "SPEAKER_NARRATOR", "narrator", "", ["OBJ_SANHB_TABLES_1", "OBJ_SANHB_TABLES_2"]],
		[Vector3(147.8, 0.035, -30.5), "res://assets/sprites/characters/char_student_b_v2", 0, 1.72, "SPEAKER_NARRATOR", "narrator", "", ["OBJ_LOCKERS_1", "OBJ_LOCKERS_2"]],
	]
	for spec in npc_spawns:
		var keys: Array[String] = []
		for k in spec[7]:
			keys.append(String(k))
		_spawn_npc(spec[0] as Vector3, String(spec[1]), int(spec[2]), float(spec[3]), String(spec[4]), String(spec[5]), String(spec[6]), keys)


func _spawn_npc(pos: Vector3, char_base: String, facing: int, height_m: float, spk: String, voice: String, portrait: String, keys: Array[String]) -> void:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	var scale_h := height_m / PlayerController3D.PLAYER_HEIGHT_M
	q.size = Vector2((24.0 / PixelMaterialFactory.PX_PER_M_X) * scale_h, height_m)
	mi.mesh = q
	mi.position = pos + Vector3(0.0, height_m * 0.5, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var mat := PixelMaterialFactory.make_material(char_base, Vector2(0.25, 0.25), 0.0, 1.5, false, 4.25, true, 0.0, Color.WHITE)
	mat.set_shader_parameter("uv_offset", Vector2(0.0, float(facing) * 0.25))
	mi.material_override = mat
	world_root.add_child(mi)
	_npc_nodes.append({"mesh": mi, "base_y": mi.position.y, "phase": pos.x * 0.37 + pos.z * 0.21})

	var inter := Interactable3D.new()
	inter.position = pos
	inter.setup(spk, voice, portrait, keys, 1.7)
	world_root.add_child(inter)
