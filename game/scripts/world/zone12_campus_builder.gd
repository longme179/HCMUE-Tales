extends Node
## Main Controller for HCMUE Zone 1 & 2 (280 An Dương Vương — Sea of Stars 2.5D-in-3D Pipeline).
## Assembles our researched HCMUE campus layout:
##   - An Duong Vuong Street + Gate 1 (ceremonial) & Gate 2 (daily spawn + Security Guard)
##   - Block A (6-story neoclassical + 4-runner grand stairs + I ❤️ HCMUE + 36 Majors board + Royal Palms)
##   - West Spine Road + VNPT Stone Bench Park + Vine-Draped Card Check Booth
##   - Open-Air Central Parking Yard + Pixel-Snapped Rainwater Puddles
##   - Hall B Raised Plinth + Maroon Study Tables + Glowing Pepsi Vending + Save Star + Minh (Partner 1)
##   - Block C Curved Blue-Glass Tower + Canteen (Kebab Cart + Chef Mascot + 12-Door Lockers + Red Umbrellas + Campus Cat)

@onready var world_viewport: SubViewport = $WorldViewport
@onready var world_root: Node3D = $WorldViewport/World3D
@onready var camera_rig: PixelCameraRig = $WorldViewport/World3D/PixelCameraRig
@onready var atmosphere: CampusAtmosphereController = $WorldViewport/World3D/CampusAtmosphere
@onready var ui_viewport: SubViewport = $UIViewport
@onready var hud: DialogueAndHUD = $UIViewport/DialogueAndHUD
@onready var world_blit: TextureRect = $WorldBlitRect
@onready var ui_blit: TextureRect = $UIBlitRect

var _player: PlayerController3D
var _save_star_mat: ShaderMaterial
var _save_star_timer: float = 0.0


func _ready() -> void:
	RenderingServer.global_shader_parameter_set("pixel_debug_mode", 0)
	_setup_screen_blits()
	_build_campus_world()
	_spawn_player_and_npcs()

	# Wire UI & Camera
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
	# Exact integer scaling (x1, x2, x3, x4...) centered on screen -> 0% mixel distortion!
	var win := get_viewport().get_visible_rect().size
	var scale_i := maxi(1, mini(int(floor(win.x / 640.0)), int(floor(win.y / 360.0))))
	var target_sz := Vector2(640 * scale_i, 360 * scale_i)
	var top_left := ((win - target_sz) * 0.5).floor()
	for rect in [world_blit, ui_blit]:
		rect.position = top_left
		rect.size = target_sz


func _process(delta: float) -> void:
	# Animate golden Save Point Star (4 frames)
	if _save_star_mat:
		_save_star_timer += delta * 5.0
		var f := int(floor(_save_star_timer)) % 4
		_save_star_mat.set_shader_parameter("uv_offset", Vector2(float(f) * 0.25, 0.0))


func _unhandled_input(event: InputEvent) -> void:
	# Route UI/Dialogue/Menu input first so offscreen UIViewport always receives keys cleanly!
	if hud.handle_input_event(event):
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("confirm") and _player and not _player.movement_locked:
		if _player.try_interact():
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("toggle_lang"):
		LocaleManager.toggle_locale()
		AudioManager.play_sfx("ui_move")
	elif event.is_action_pressed("toggle_showcase"):
		get_tree().change_scene_to_file("res://scenes/tools/AssetShowcase3D.tscn")
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_BRACKETLEFT:
			GameState.set_time_hour(GameState.time_hour - 1.0)
		elif event.keycode == KEY_BRACKETRIGHT:
			GameState.set_time_hour(GameState.time_hour + 1.0)


func _add_night_lamp(pos: Vector3, col: Color, energy: float, rng: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = col
	l.light_energy = energy
	l.omni_range = rng
	l.shadow_enabled = false
	l.set_meta("base_energy", energy)
	l.add_to_group("campus_night_lights")
	world_root.add_child(l)
	return l


func _add_interactable(pos: Vector3, spk: String, voice: String, portrait: String, keys: Array[String], radius: float = 1.5, emp: int = 0, flag: String = "", is_save: bool = false) -> void:
	var inter := Interactable3D.new()
	inter.position = pos
	inter.setup(spk, voice, portrait, keys, radius, emp, flag, is_save)
	world_root.add_child(inter)


func _build_campus_world() -> void:
	# Coordinate convention in 3D world:
	# X: West (-X) -> East (+X) along An Duong Vuong [0..56 tiles]
	# Z: North (-Z, deeper into campus) -> South (+Z, An Duong Vuong street) [-36..+14 tiles]
	# 1 tile = 1.0 world unit (~2.5-3m compressed gameplay scale for crisp Undertale/Sea of Stars pacing!)

	# ---- 1. GROUND LAYERS ----
	# An Duong Vuong Street (South: Z = 10..18)
	PixelMaterialFactory.make_ground_patch(world_root, Vector3(28, 0.0, 14.0), Vector2(68, 8.0), "res://assets/sprites/tiles/tile_asphalt_adv", 2.0)
	# Sidewalk along 280 ADV (Z = 7..10)
	PixelMaterialFactory.make_ground_patch(world_root, Vector3(28, 0.01, 8.5), Vector2(68, 3.0), "res://assets/sprites/tiles/tile_sidewalk", 2.0)
	# Main Open-Air Parking Yard & West Road (Z = -24..7, X = 0..40)
	PixelMaterialFactory.make_ground_patch(world_root, Vector3(20, 0.0, -8.5), Vector2(44, 31.0), "res://assets/sprites/tiles/tile_parking_paver", 2.0)
	# Central Red-Grey Courtyard & Sân Nhà C (Z = -18..7, X = 36..56)
	PixelMaterialFactory.make_ground_patch(world_root, Vector3(46, 0.01, -5.5), Vector2(22, 25.0), "res://assets/sprites/tiles/tile_courtyard_redgrey", 2.0)
	# Grass strips flanking front apron of Nhà A & West Pocket Park
	PixelMaterialFactory.make_ground_patch(world_root, Vector3(13, 0.02, 5.2), Vector2(7, 3.2), "res://assets/sprites/tiles/tile_grass_planter", 2.0)
	PixelMaterialFactory.make_ground_patch(world_root, Vector3(36, 0.02, 5.2), Vector2(9, 3.2), "res://assets/sprites/tiles/tile_grass_planter", 2.0)
	PixelMaterialFactory.make_ground_patch(world_root, Vector3(4.5, 0.02, 1.5), Vector2(5, 6.0), "res://assets/sprites/tiles/tile_grass_planter", 2.0)

	# Shimmering Saigon Rainwater Puddles in the Open-Air Parking Lot!
	PixelMaterialFactory.make_puddle(world_root, Vector3(18.5, 0.0, -7.2), Vector2(3.8, 2.4), true)
	PixelMaterialFactory.make_puddle(world_root, Vector3(27.5, 0.0, -9.0), Vector2(4.4, 2.8), true)
	_add_interactable(Vector3(18.5, 0.0, -7.2), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_PARKING_PUDDLE_1", "OBJ_PARKING_PUDDLE_2"], 2.0)

	# ---- 2. GATES ALONG 280 AN DƯƠNG VƯƠNG ----
	# Gate 1 (Ceremonial Main Gate — closed on normal days)
	PixelMaterialFactory.make_upright_prop(world_root, Vector3(24.0, 0.0, 7.2), "res://assets/sprites/props/prop_gate_iron", 48, 36)
	_add_interactable(Vector3(24.0, 0.0, 7.6), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_GATE1_1", "OBJ_GATE1_2"], 1.8)
	_add_night_lamp(Vector3(24.0, 2.6, 7.5), Color(1.0, 0.85, 0.55), 2.5, 8.0)

	# Gate 2 (West Daily Gate — open pillars framing entrance at X = 6.5)
	PixelMaterialFactory.make_upright_prop(world_root, Vector3(3.2, 0.0, 7.2), "res://assets/sprites/props/prop_gate_iron", 48, 36)
	_add_night_lamp(Vector3(6.8, 2.5, 7.2), Color(1.0, 0.86, 0.58), 2.2, 7.5)

	# ---- 3. TÒA NHÀ A (NEOCLASSICAL 6-STORY FRONT BUILDING — 2-TIER 3D MASSING!) ----
	# Ground Terracotta Colonnade + Upper White Neoclassical Stories + Dark Mansard Slate Roof
	PixelMaterialFactory.make_building_block(
		world_root, Vector3(24.0, 0.0, 0.8), Vector3(24.0, 3.4, 5.2),
		"res://assets/sprites/buildings/wall_nha_a_ground", "res://assets/sprites/buildings/roof_mansard_slate",
		Vector2(6.0, 1.0), Vector2(12.0, 3.0), true
	)
	PixelMaterialFactory.make_building_block(
		world_root, Vector3(24.0, 3.4, 0.8), Vector3(24.4, 5.2, 5.4),
		"res://assets/sprites/buildings/wall_nha_a_upper", "res://assets/sprites/buildings/roof_mansard_slate",
		Vector2(6.0, 1.5), Vector2(12.0, 3.0), false
	)
	# Grand Front Stairs with 4 Terracotta-Red Runner Bands!
	var stairs := PixelMaterialFactory.make_ground_patch(world_root, Vector3(24.0, 0.04, 4.9), Vector2(5.2, 3.2), "res://assets/sprites/buildings/stairs_a_grand", 5.2)
	stairs.material_override.set_shader_parameter("uv_scale", Vector2(1.0, 1.0))
	_add_interactable(Vector3(24.0, 0.0, 5.4), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_STAIRS_A_1", "OBJ_STAIRS_A_2"], 1.9)

	# "I ♥ HCMUE" Front Sign + 36 Majors Board
	PixelMaterialFactory.make_upright_prop(world_root, Vector3(29.8, 0.0, 5.4), "res://assets/sprites/props/prop_love_hcmue", 48, 24)
	_add_interactable(Vector3(29.8, 0.0, 5.6), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_LOVE_SIGN_1", "OBJ_LOVE_SIGN_2"], 1.6)
	_add_interactable(Vector3(19.5, 0.0, 4.2), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_BOARD_36_1", "OBJ_BOARD_36_2"], 1.7)
	_add_night_lamp(Vector3(24.0, 2.2, 4.2), Color(1.0, 0.82, 0.52), 2.4, 9.0)

	# ---- 4. WEST POCKET PARK & VINE-DRAPED CARD-CHECK BOOTH ----
	PixelMaterialFactory.make_upright_prop(world_root, Vector3(4.5, 0.0, 1.2), "res://assets/sprites/props/prop_bench_vnpt", 32, 20)
	_add_interactable(Vector3(4.5, 0.0, 1.6), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_BENCH_VNPT_1", "OBJ_BENCH_VNPT_2"], 1.5)

	PixelMaterialFactory.make_upright_prop(world_root, Vector3(10.5, 0.0, -5.5), "res://assets/sprites/props/prop_card_booth", 48, 48, 0.04)
	_add_interactable(Vector3(10.5, 0.0, -4.6), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_CARD_BOOTH_1", "OBJ_CARD_BOOTH_2"], 1.8)
	_add_night_lamp(Vector3(10.5, 2.4, -5.0), Color(0.85, 0.96, 1.0), 1.8, 7.0)

	# ---- 5. SẢNH B RAISED PLINTH (+0.45m) & TÒA NHÀ B (NORTH-CENTER) ----
	# Raised glossy cream marble deck of Sảnh B
	PixelMaterialFactory.make_ground_patch(world_root, Vector3(23.0, 0.04, -15.5), Vector2(20.0, 6.0), "res://assets/sprites/tiles/tile_sanhb_marble", 2.0)
	# Block B White Open-Corridor Multi-Story Building behind Sảnh B
	PixelMaterialFactory.make_building_block(
		world_root, Vector3(23.0, 0.0, -21.5), Vector3(22.0, 9.0, 6.2),
		"res://assets/sprites/buildings/wall_nha_b_facade", "res://assets/sprites/buildings/roof_mansard_slate",
		Vector2(5.5, 2.0), Vector2(11.0, 3.0), true
	)
	# Maroon Self-Study Tables across Sảnh B
	for tx in [16.5, 20.5, 27.5]:
		PixelMaterialFactory.make_upright_prop(world_root, Vector3(tx, 0.04, -15.2), "res://assets/sprites/props/prop_table_sanhb", 32, 24)
	_add_interactable(Vector3(16.5, 0.04, -15.0), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_SANHB_TABLES_1", "OBJ_SANHB_TABLES_2"], 1.7)

	# Glowing Pepsi Vending Machine (Left of Sảnh B Stairs)
	PixelMaterialFactory.make_upright_prop(world_root, Vector3(23.8, 0.04, -17.6), "res://assets/sprites/props/prop_pepsi_vending", 24, 36)
	_add_interactable(Vector3(23.8, 0.04, -17.0), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_PEPSI_1", "OBJ_PEPSI_2"], 1.5)
	_add_night_lamp(Vector3(23.8, 1.8, -16.8), Color(0.38, 0.82, 1.0), 2.8, 7.5)

	# Animated Golden Save Point Star at Sảnh B Plinth!
	var star := PixelMaterialFactory.make_upright_prop(world_root, Vector3(23.0, 0.25, -13.4), "res://assets/sprites/props/prop_save_star", 16, 16, 0.0, false)
	_save_star_mat = star.material_override as ShaderMaterial
	_save_star_mat.set_shader_parameter("uv_scale", Vector2(0.25, 1.0))
	_save_star_mat.set_shader_parameter("emissive_energy", 3.2)
	_add_interactable(Vector3(23.0, 0.04, -13.4), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_SAVE_SANHB_1", "OBJ_SAVE_SANHB_2"], 1.4, 0, "", true)
	_add_night_lamp(Vector3(23.0, 1.4, -13.4), Color(1.0, 0.88, 0.42), 2.2, 6.0)

	# ---- 6. TÒA NHÀ C (CURVED BLUE-GLASS TOWER) & CĂN TIN SƯ PHẠM (EAST) ----
	PixelMaterialFactory.make_building_block(
		world_root, Vector3(44.5, 0.0, -14.5), Vector3(13.0, 3.2, 6.0),
		"res://assets/sprites/buildings/wall_nha_a_ground", "res://assets/sprites/buildings/roof_mansard_slate",
		Vector2(3.5, 1.0), Vector2(6.0, 3.0), true
	)
	PixelMaterialFactory.make_building_block(
		world_root, Vector3(44.5, 3.2, -14.5), Vector3(13.4, 10.0, 6.2),
		"res://assets/sprites/buildings/wall_nha_c_glass", "res://assets/sprites/buildings/roof_mansard_slate",
		Vector2(3.0, 2.5), Vector2(6.0, 3.0), false
	)
	# Elevated Skybridge connecting Block B <-> Block C!
	PixelMaterialFactory.make_building_block(
		world_root, Vector3(36.0, 4.4, -17.0), Vector3(5.2, 2.0, 2.4),
		"res://assets/sprites/buildings/wall_nha_b_facade", "res://assets/sprites/buildings/roof_mansard_slate",
		Vector2(1.5, 0.6), Vector2(2.5, 1.0), false
	)

	# Canteen Props: Döner Kebab Cart + Chef Mascot, 12-Door Lockers, 3 Red Market Umbrellas!
	PixelMaterialFactory.make_upright_prop(world_root, Vector3(41.0, 0.0, -10.2), "res://assets/sprites/props/prop_kebab_cart", 40, 40)
	_add_night_lamp(Vector3(41.0, 2.2, -9.6), Color(1.0, 0.78, 0.40), 3.0, 8.5)

	PixelMaterialFactory.make_upright_prop(world_root, Vector3(46.5, 0.0, -10.5), "res://assets/sprites/props/prop_lockers_12", 32, 32)
	_add_interactable(Vector3(46.5, 0.0, -9.8), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_LOCKERS_1", "OBJ_LOCKERS_2"], 1.5)

	for upos in [Vector3(41.5, 0.0, -4.8), Vector3(46.5, 0.0, -4.8), Vector3(44.0, 0.0, -1.2)]:
		PixelMaterialFactory.make_upright_prop(world_root, upos, "res://assets/sprites/props/prop_umbrella_red", 40, 40, 0.02)

	# Sleeping Campus Cat beside Sân Nhà C!
	PixelMaterialFactory.make_upright_prop(world_root, Vector3(39.2, 0.0, -1.6), "res://assets/sprites/props/prop_campus_cat", 24, 16)
	_add_interactable(Vector3(39.2, 0.0, -1.6), "SPEAKER_CAT", "cat", "res://assets/sprites/portraits/portrait_cat.png", ["NPC_CAT_1", "NPC_CAT_2"], 1.4, 1, "pet_campus_cat")

	# ---- 7. ROYAL PALMS (CÂY CAU VUA) & LUSH COURTYARD SHADE TREES (WIND SWAY + 3D SHADOWS!) ----
	for px in [14.0, 18.5, 29.5, 34.0]:
		PixelMaterialFactory.make_upright_prop(world_root, Vector3(px, 0.0, -3.2), "res://assets/sprites/props/prop_palm_royal", 32, 64, 0.06)

	for tpos in [
		Vector3(11.5, 0.0, 6.2), Vector3(36.5, 0.0, 6.2), Vector3(2.2, 0.0, -2.5),
		Vector3(2.2, 0.0, -11.0), Vector3(13.0, 0.0, -11.2), Vector3(33.5, 0.0, -11.5),
		Vector3(51.5, 0.0, -7.5), Vector3(51.5, 0.0, 2.0)
	]:
		PixelMaterialFactory.make_upright_prop(world_root, tpos, "res://assets/sprites/props/prop_tree_shade", 48, 64, 0.05)


func _spawn_player_and_npcs() -> void:
	# Spawn Freshman Player at Gate 2 entrance!
	_player = PlayerController3D.new()
	_player.position = Vector3(7.2, 0.0, 5.2)
	world_root.add_child(_player)

	# NPC 1: Gate 2 Security Guard
	_spawn_npc(
		Vector3(5.2, 0.0, 6.0), "res://assets/sprites/characters/char_guard", 0,
		"SPEAKER_GUARD", "guard", "res://assets/sprites/portraits/portrait_guard.png",
		["NPC_GUARD_1", "NPC_GUARD_2"]
	)

	# NPC 2: Minh (Partner 1 — Waiting in front of Hall B!)
	_spawn_npc(
		Vector3(25.2, 0.04, -14.2), "res://assets/sprites/characters/char_partner", 0,
		"SPEAKER_PARTNER", "partner", "res://assets/sprites/portraits/portrait_partner.png",
		["NPC_PARTNER_1", "NPC_PARTNER_2", "NPC_PARTNER_3"]
	)

	# NPC 3: Kebab Stall Auntie at Block C Canteen
	_spawn_npc(
		Vector3(43.2, 0.0, -9.8), "res://assets/sprites/characters/char_kebab", 0,
		"SPEAKER_KEBAB", "kebab", "res://assets/sprites/portraits/portrait_kebab.png",
		["NPC_KEBAB_1", "NPC_KEBAB_2"]
	)


func _spawn_npc(pos: Vector3, char_base: String, facing: int, spk: String, voice: String, portrait: String, keys: Array[String]) -> void:
	var npc := PixelMaterialFactory.make_upright_prop(world_root, pos, char_base, 24, 38)
	var mat := npc.material_override as ShaderMaterial
	mat.set_shader_parameter("uv_scale", Vector2(0.25, 0.25))
	mat.set_shader_parameter("uv_offset", Vector2(0.0, float(facing) * 0.25))
	_add_interactable(pos, spk, voice, portrait, keys, 1.6)
