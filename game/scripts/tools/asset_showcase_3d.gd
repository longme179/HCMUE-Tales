extends Node
## Interactive 2.5D-in-3D Pixel Art & Shader Showcase (AssetShowcase3D.tscn).
## Lets the user visually inspect EVERY crafted M1 asset under the live Sea of Stars Vulkan pipeline:
##   - Keys 1/2/3/4: Switch Final / Albedo / Normal / Emissive channels
##   - Key 5: Toggle 2x Close-Up Zoom (effective x6 pixel zoom at 1080p!)
##   - Keys [ / ]: Adjust 24h Saigon Sun Time | Space: Auto-Orbit Sun
##   - Mouse cursor: Glides a warm dynamic OmniLight3D torch across Normal Maps!
##   - Key L: Hot-swap VI <-> EN | Key F2: Return to playable HCMUE Campus

@onready var world_viewport: SubViewport = $WorldViewport
@onready var world_root: Node3D = $WorldViewport/World3D
@onready var camera_rig: PixelCameraRig = $WorldViewport/World3D/PixelCameraRig
@onready var atmosphere: CampusAtmosphereController = $WorldViewport/World3D/CampusAtmosphere
@onready var world_blit: TextureRect = $WorldBlitRect
@onready var ui_viewport: SubViewport = $UIViewport
@onready var ui_blit: TextureRect = $UIBlitRect

var _mouse_torch: OmniLight3D
var _status_lbl: Label
var _title_lbl: Label
var _help_lbl: Label
var _debug_mode: int = 0
var _zoomed: bool = false
var _anim_chars: Array[ShaderMaterial] = []
var _anim_t: float = 0.0
var _focus_pos: Vector3 = Vector3(10.0, 0.0, 0.0)


func _ready() -> void:
	world_blit.texture = world_viewport.get_texture()
	ui_blit.texture = ui_viewport.get_texture()
	_resize_integer_layout()
	get_viewport().size_changed.connect(_resize_integer_layout)

	_build_showcase_gallery()
	_build_overlay_ui()

	camera_rig.snap_immediately(_focus_pos)
	LocaleManager.locale_changed.connect(func(_l): _refresh_labels())
	GameState.time_changed.connect(func(_h): _refresh_labels())
	_refresh_labels()


func _resize_integer_layout() -> void:
	var win := get_viewport().get_visible_rect().size
	var scale_i := maxi(1, mini(int(floor(win.x / 640.0)), int(floor(win.y / 360.0))))
	var target_sz := Vector2(640 * scale_i, 360 * scale_i)
	var top_left := ((win - target_sz) * 0.5).floor()
	for rect in [world_blit, ui_blit]:
		rect.position = top_left
		rect.size = target_sz


func _build_showcase_gallery() -> void:
	# Neutral paved display gallery floor
	PixelMaterialFactory.make_ground_patch(world_root, Vector3(10.0, 0.0, 0.0), Vector2(36.0, 22.0), "res://assets/sprites/tiles/tile_sidewalk", 2.0)

	# Row 1 (Back, Z = -6.0): Architectural Facades & Roofs
	PixelMaterialFactory.make_building_block(world_root, Vector3(-2.5, 0.0, -6.5), Vector3(4.2, 3.2, 2.5), "res://assets/sprites/buildings/wall_nha_a_ground", "res://assets/sprites/buildings/roof_mansard_slate", Vector2(1, 1), Vector2(2, 1), false)
	PixelMaterialFactory.make_building_block(world_root, Vector3(3.0, 0.0, -6.5), Vector3(4.2, 4.2, 2.5), "res://assets/sprites/buildings/wall_nha_a_upper", "res://assets/sprites/buildings/roof_mansard_slate", Vector2(1, 1), Vector2(2, 1), false)
	PixelMaterialFactory.make_building_block(world_root, Vector3(8.5, 0.0, -6.5), Vector3(4.2, 4.2, 2.5), "res://assets/sprites/buildings/wall_nha_b_facade", "res://assets/sprites/buildings/roof_mansard_slate", Vector2(1, 1), Vector2(2, 1), false)
	PixelMaterialFactory.make_building_block(world_root, Vector3(14.0, 0.0, -6.5), Vector3(4.2, 4.2, 2.5), "res://assets/sprites/buildings/wall_nha_c_glass", "res://assets/sprites/buildings/roof_mansard_slate", Vector2(1, 1), Vector2(2, 1), false)
	var st := PixelMaterialFactory.make_ground_patch(world_root, Vector3(19.5, 0.04, -6.2), Vector2(4.0, 3.0), "res://assets/sprites/buildings/stairs_a_grand", 4.0)
	st.material_override.set_shader_parameter("uv_scale", Vector2(1, 1))

	# Row 2 (Mid-Back, Z = -1.5): All 6 Ground Tiles + Rainwater Puddle
	var tile_paths := [
		"res://assets/sprites/tiles/tile_parking_paver",
		"res://assets/sprites/tiles/tile_courtyard_redgrey",
		"res://assets/sprites/tiles/tile_sanhb_marble",
		"res://assets/sprites/tiles/tile_asphalt_adv",
		"res://assets/sprites/tiles/tile_grass_planter",
	]
	for i in range(tile_paths.size()):
		PixelMaterialFactory.make_ground_patch(world_root, Vector3(-2.5 + i * 3.5, 0.04, -1.8), Vector2(2.8, 2.8), tile_paths[i], 2.0)
	PixelMaterialFactory.make_puddle(world_root, Vector3(15.5, 0.03, -1.8), Vector2(3.4, 2.4), true)

	# Row 3 (Center, Z = 1.6): Signature HCMUE Props & Trees
	var props := [
		["res://assets/sprites/props/prop_tree_shade", 48, 64, 0.05],
		["res://assets/sprites/props/prop_palm_royal", 32, 64, 0.06],
		["res://assets/sprites/props/prop_love_hcmue", 48, 24, 0.0],
		["res://assets/sprites/props/prop_pepsi_vending", 24, 36, 0.0],
		["res://assets/sprites/props/prop_table_sanhb", 32, 24, 0.0],
		["res://assets/sprites/props/prop_bench_vnpt", 32, 20, 0.0],
		["res://assets/sprites/props/prop_kebab_cart", 40, 40, 0.0],
		["res://assets/sprites/props/prop_umbrella_red", 40, 40, 0.02],
		["res://assets/sprites/props/prop_card_booth", 48, 48, 0.04],
		["res://assets/sprites/props/prop_lockers_12", 32, 32, 0.0],
		["res://assets/sprites/props/prop_campus_cat", 24, 16, 0.0],
		["res://assets/sprites/props/prop_gate_iron", 48, 36, 0.0],
	]
	for i in range(props.size()):
		var p: Array = props[i]
		PixelMaterialFactory.make_upright_prop(world_root, Vector3(-4.0 + i * 2.55, 0.0, 1.8), p[0], p[1], p[2], p[3])

	# Row 4 (Front, Z = 5.2): Animated 24x38 Characters (with Normal Maps!)
	var chars := [
		"res://assets/sprites/characters/char_player",
		"res://assets/sprites/characters/char_partner",
		"res://assets/sprites/characters/char_guard",
		"res://assets/sprites/characters/char_kebab",
	]
	for i in range(chars.size()):
		var ch := PixelMaterialFactory.make_upright_prop(world_root, Vector3(3.0 + i * 3.8, 0.0, 5.2), chars[i], 24, 38)
		var mat := ch.material_override as ShaderMaterial
		mat.set_shader_parameter("uv_scale", Vector2(0.25, 0.25))
		_anim_chars.append(mat)

	# Mouse-following dynamic warm torch light for Normal Map inspection!
	_mouse_torch = OmniLight3D.new()
	_mouse_torch.light_color = Color(1.0, 0.80, 0.45)
	_mouse_torch.light_energy = 4.2
	_mouse_torch.omni_range = 10.0
	_mouse_torch.position = Vector3(10.0, 2.6, 2.0)
	world_root.add_child(_mouse_torch)


func _build_overlay_ui() -> void:
	var font := load("res://assets/fonts/hcmue_pixel_vi.fnt") as FontFile
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_viewport.add_child(root)

	# Top Title + Live Mode Bar
	var top := PanelContainer.new()
	top.position = Vector2(8, 6)
	top.size = Vector2(624, 38)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.07, 0.14, 0.88)
	sb.border_color = Color(0.95, 0.78, 0.40)
	sb.set_border_width_all(1)
	sb.set_content_margin_all(4)
	top.add_theme_stylebox_override("panel", sb)
	root.add_child(top)

	var vb := VBoxContainer.new()
	top.add_child(vb)

	_title_lbl = Label.new()
	if font: _title_lbl.add_theme_font_override("font", font)
	_title_lbl.add_theme_font_size_override("font_size", 14)
	_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42))
	vb.add_child(_title_lbl)

	_status_lbl = Label.new()
	if font: _status_lbl.add_theme_font_override("font", font)
	_status_lbl.add_theme_font_size_override("font_size", 14)
	_status_lbl.add_theme_color_override("font_color", Color(0.62, 0.94, 0.90))
	vb.add_child(_status_lbl)

	# Portrait Showcase Strip (bottom-left, exact 1:1 64x64 pixel portraits!)
	var phb := HBoxContainer.new()
	phb.position = Vector2(10, 268)
	phb.add_theme_constant_override("separation", 6)
	root.add_child(phb)
	for ppath in [
		"res://assets/sprites/portraits/portrait_player.png",
		"res://assets/sprites/portraits/portrait_partner.png",
		"res://assets/sprites/portraits/portrait_guard.png",
		"res://assets/sprites/portraits/portrait_kebab.png",
		"res://assets/sprites/portraits/portrait_cat.png",
	]:
		var tr_rect := TextureRect.new()
		tr_rect.texture = load(ppath) as Texture2D
		tr_rect.custom_minimum_size = Vector2(64, 64)
		tr_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		phb.add_child(tr_rect)

	# Bottom Help Strip
	var bot := PanelContainer.new()
	bot.position = Vector2(8, 336)
	bot.size = Vector2(624, 20)
	bot.add_theme_stylebox_override("panel", sb)
	root.add_child(bot)
	_help_lbl = Label.new()
	if font: _help_lbl.add_theme_font_override("font", font)
	_help_lbl.add_theme_font_size_override("font_size", 14)
	_help_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bot.add_child(_help_lbl)


func _process(delta: float) -> void:
	# Pan showcase camera with WASD/Arrows
	var inp := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	)
	if inp.length() > 0.05:
		_focus_pos += Vector3(inp.x, 0.0, inp.y) * delta * 8.0
		_focus_pos.x = clampf(_focus_pos.x, -4.0, 22.0)
		_focus_pos.z = clampf(_focus_pos.z, -6.0, 6.0)
		camera_rig.snap_immediately(_focus_pos)

	# Move dynamic torch with mouse position across gallery!
	var mp := get_viewport().get_mouse_position()
	var vs := get_viewport().get_visible_rect().size
	if vs.x > 0 and vs.y > 0:
		var nx := (mp.x / vs.x) * 2.0 - 1.0
		var nz := (mp.y / vs.y) * 2.0 - 1.0
		_mouse_torch.position = _focus_pos + Vector3(nx * 14.0, 2.4, nz * 9.0)

	# Cycle character walk frames & directions for live animation inspection
	_anim_t += delta * 5.0
	var f := int(floor(_anim_t)) % 4
	var d := (int(floor(_anim_t / 8.0))) % 4
	for mat in _anim_chars:
		mat.set_shader_parameter("uv_offset", Vector2(float(f) * 0.25, float(d) * 0.25))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_showcase"):
		RenderingServer.global_shader_parameter_set("pixel_debug_mode", 0)
		get_tree().change_scene_to_file("res://scenes/world/Zone12Campus.tscn")
	elif event.is_action_pressed("toggle_lang"):
		LocaleManager.toggle_locale()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1: _set_debug_mode(0)
			KEY_2: _set_debug_mode(1)
			KEY_3: _set_debug_mode(2)
			KEY_4: _set_debug_mode(3)
			KEY_5:
				_zoomed = not _zoomed
				camera_rig.set_zoom(0.5 if _zoomed else 1.0)
				_refresh_labels()
			KEY_SPACE:
				atmosphere.auto_cycle = not atmosphere.auto_cycle
				_refresh_labels()
			KEY_BRACKETLEFT:
				GameState.set_time_hour(GameState.time_hour - 1.0)
			KEY_BRACKETRIGHT:
				GameState.set_time_hour(GameState.time_hour + 1.0)


func _set_debug_mode(m: int) -> void:
	_debug_mode = m
	RenderingServer.global_shader_parameter_set("pixel_debug_mode", m)
	_refresh_labels()


func _refresh_labels() -> void:
	if _title_lbl == null:
		return
	var mode_names := ["FINAL (Sea of Stars)", "ALBEDO (Raw 1:1)", "NORMAL MAP", "EMISSIVE"]
	_title_lbl.text = tr("UI_SHOWCASE_TITLE")
	_status_lbl.text = "Mode: %s  |  Zoom: %s  |  Sun: %s (%s)  |  [%s]" % [
		mode_names[_debug_mode],
		"x2 Close-Up" if _zoomed else "1:1 (640x360)",
		GameState.format_time_hhmm(),
		"Orbit ON" if atmosphere.auto_cycle else "Manual",
		LocaleManager.current_locale.to_upper()
	]
	_help_lbl.text = tr("UI_SHOWCASE_HELP")
