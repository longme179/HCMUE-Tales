extends CanvasLayer
class_name DialogueAndHUD
## Crisp 640x360 Pixel-Perfect UI Overlay (1:1 Bitmap Vietnamese Font — ZERO mixels!)
## Provides:
## - Top Saigon Campus HUD (Zone, 24h Clock, Empathy/DRL, Locale badge)
## - Deltarune Dialogue Box with 64x64 hand-crafted portrait, typewriter & character voice blips
## - Pause / Freshman Dossier Menu with live VI <-> EN hot-swap, Quick Save & F2 Showcase toggle.

signal dialogue_started()
signal dialogue_finished()
signal menu_toggled(is_open: bool)

const FONT_PATH := "res://assets/fonts/hcmue_pixel_vi.fnt"

var _font: FontFile
var _hud_zone_lbl: Label
var _hud_stats_lbl: Label
var _hud_hint_lbl: Label

var _dlg_panel: PanelContainer
var _dlg_portrait: TextureRect
var _dlg_speaker: Label
var _dlg_text: RichTextLabel
var _dlg_continue_mark: Label

var _menu_panel: PanelContainer
var _menu_title: Label
var _menu_items_vbox: VBoxContainer
var _menu_buttons: Array[Label] = []
var _menu_cursor: int = 0
var _menu_open: bool = false

# Dialogue state
var _dlg_active: bool = false
var _dlg_keys: Array[String] = []
var _dlg_index: int = 0
var _dlg_speaker_key: String = ""
var _dlg_voice: String = "narrator"
var _dlg_char_progress: float = 0.0
var _dlg_last_visible: int = 0
var _dlg_finished_line: bool = false
var _dlg_pending_interactable: Interactable3D = null


func _ready() -> void:
	_font = load(FONT_PATH) as FontFile
	layer = 10
	_build_ui()
	LocaleManager.locale_changed.connect(_on_locale_changed)
	GameState.empathy_changed.connect(func(_v): _refresh_hud())
	GameState.time_changed.connect(func(_h): _refresh_hud())
	_refresh_hud()
	_refresh_menu_labels()


func _make_box_style(bg: Color, border: Color, bw: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb


func _style_label(lbl: Label, col: Color = Color.WHITE) -> void:
	if _font:
		lbl.add_theme_font_override("font", _font)
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", col)
	lbl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# ---- 1. TOP CAMPUS HUD BAR ----
	var top_bar := PanelContainer.new()
	top_bar.position = Vector2(8, 6)
	top_bar.size = Vector2(624, 28)
	top_bar.add_theme_stylebox_override("panel", _make_box_style(Color(0.05, 0.07, 0.13, 0.86), Color(0.92, 0.78, 0.42, 1.0), 1))
	root.add_child(top_bar)

	var top_hb := HBoxContainer.new()
	top_bar.add_child(top_hb)

	_hud_zone_lbl = Label.new()
	_hud_zone_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_label(_hud_zone_lbl, Color(1.0, 0.96, 0.84))
	top_hb.add_child(_hud_zone_lbl)

	_hud_stats_lbl = Label.new()
	_style_label(_hud_stats_lbl, Color(0.55, 0.92, 0.86))
	top_hb.add_child(_hud_stats_lbl)

	# Bottom compact controls strip (hidden while dialogue is open)
	var hint_bar := PanelContainer.new()
	hint_bar.name = "HintBar"
	hint_bar.position = Vector2(8, 336)
	hint_bar.size = Vector2(624, 20)
	hint_bar.add_theme_stylebox_override("panel", _make_box_style(Color(0.05, 0.07, 0.13, 0.78), Color(0.32, 0.42, 0.58, 0.9), 1))
	hint_bar.get_theme_stylebox("panel").content_margin_top = 2
	hint_bar.get_theme_stylebox("panel").content_margin_bottom = 2
	root.add_child(hint_bar)

	_hud_hint_lbl = Label.new()
	_hud_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(_hud_hint_lbl, Color(0.78, 0.84, 0.94))
	hint_bar.add_child(_hud_hint_lbl)

	# ---- 2. DELTARUNE DIALOGUE BOX ----
	_dlg_panel = PanelContainer.new()
	_dlg_panel.position = Vector2(32, 250)
	_dlg_panel.size = Vector2(576, 98)
	_dlg_panel.visible = false
	_dlg_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.04, 0.05, 0.10, 0.96), Color(1.0, 1.0, 1.0, 1.0), 2))
	root.add_child(_dlg_panel)

	var dlg_hb := HBoxContainer.new()
	dlg_hb.add_theme_constant_override("separation", 10)
	_dlg_panel.add_child(dlg_hb)

	_dlg_portrait = TextureRect.new()
	_dlg_portrait.custom_minimum_size = Vector2(64, 64)
	_dlg_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_dlg_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	dlg_hb.add_child(_dlg_portrait)

	var dlg_vb := VBoxContainer.new()
	dlg_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dlg_vb.add_theme_constant_override("separation", 2)
	dlg_hb.add_child(dlg_vb)

	_dlg_speaker = Label.new()
	_style_label(_dlg_speaker, Color(1.0, 0.84, 0.36))
	dlg_vb.add_child(_dlg_speaker)

	_dlg_text = RichTextLabel.new()
	_dlg_text.bbcode_enabled = true
	_dlg_text.fit_content = false
	_dlg_text.scroll_active = false
	_dlg_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dlg_text.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if _font:
		_dlg_text.add_theme_font_override("normal_font", _font)
	_dlg_text.add_theme_font_size_override("normal_font_size", 14)
	_dlg_text.add_theme_color_override("default_color", Color.WHITE)
	dlg_vb.add_child(_dlg_text)

	_dlg_continue_mark = Label.new()
	_dlg_continue_mark.text = "▼"
	_dlg_continue_mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_style_label(_dlg_continue_mark, Color(1.0, 0.84, 0.36))
	dlg_vb.add_child(_dlg_continue_mark)

	# ---- 3. FRESHMAN DOSSIER MENU ----
	_menu_panel = PanelContainer.new()
	_menu_panel.position = Vector2(160, 74)
	_menu_panel.size = Vector2(320, 168)
	_menu_panel.visible = false
	_menu_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.04, 0.05, 0.11, 0.96), Color(1.0, 0.86, 0.44, 1.0), 2))
	root.add_child(_menu_panel)

	var mvb := VBoxContainer.new()
	mvb.add_theme_constant_override("separation", 5)
	_menu_panel.add_child(mvb)

	_menu_title = Label.new()
	_menu_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(_menu_title, Color(1.0, 0.84, 0.36))
	mvb.add_child(_menu_title)

	_menu_items_vbox = VBoxContainer.new()
	_menu_items_vbox.add_theme_constant_override("separation", 4)
	mvb.add_child(_menu_items_vbox)

	for i in range(4):
		var ml := Label.new()
		_style_label(ml, Color.WHITE)
		_menu_items_vbox.add_child(ml)
		_menu_buttons.append(ml)


func start_dialogue(interactable: Interactable3D) -> void:
	if _dlg_active or interactable.dialogue_keys.is_empty():
		return
	_dlg_pending_interactable = interactable
	_dlg_keys.clear()
	for k in interactable.dialogue_keys:
		_dlg_keys.append(k)
	_dlg_index = 0
	_dlg_speaker_key = interactable.speaker_key
	_dlg_voice = interactable.voice_profile
	if interactable.portrait_path != "" and ResourceLoader.exists(interactable.portrait_path):
		_dlg_portrait.texture = load(interactable.portrait_path) as Texture2D
		_dlg_portrait.visible = true
	else:
		_dlg_portrait.visible = false

	_dlg_active = true
	_dlg_panel.visible = true
	dialogue_started.emit()
	_show_current_line()


func show_system_notice(msg_key: String) -> void:
	if _dlg_active:
		return
	_dlg_pending_interactable = null
	_dlg_keys = [msg_key]
	_dlg_index = 0
	_dlg_speaker_key = "SPEAKER_NARRATOR"
	_dlg_voice = "narrator"
	_dlg_portrait.visible = false
	_dlg_active = true
	_dlg_panel.visible = true
	dialogue_started.emit()
	_show_current_line()


func _show_current_line() -> void:
	var spk := tr(_dlg_speaker_key) if _dlg_speaker_key != "" else ""
	_dlg_speaker.text = spk
	_dlg_speaker.visible = spk != ""
	_dlg_text.text = tr(_dlg_keys[_dlg_index])
	_dlg_text.visible_characters = 0
	_dlg_char_progress = 0.0
	_dlg_last_visible = 0
	_dlg_finished_line = false
	_dlg_continue_mark.visible = false


func _process(delta: float) -> void:
	if _dlg_active and not _dlg_finished_line:
		var total := _dlg_text.get_total_character_count()
		_dlg_char_progress += delta * 42.0
		var vis := mini(total, int(floor(_dlg_char_progress)))
		if vis > _dlg_last_visible:
			_dlg_text.visible_characters = vis
			if vis % 2 == 1:
				AudioManager.play_voice_blip(_dlg_voice)
			_dlg_last_visible = vis
		if vis >= total:
			_dlg_finished_line = true
			_dlg_continue_mark.visible = true


func handle_input_event(event: InputEvent) -> bool:
	if _dlg_active:
		if event.is_action_pressed("cancel") and not _dlg_finished_line:
			_dlg_text.visible_characters = -1
			_dlg_finished_line = true
			_dlg_continue_mark.visible = true
			return true
		elif event.is_action_pressed("confirm"):
			if not _dlg_finished_line:
				_dlg_text.visible_characters = -1
				_dlg_finished_line = true
				_dlg_continue_mark.visible = true
			else:
				_dlg_index += 1
				if _dlg_index < _dlg_keys.size():
					_show_current_line()
				else:
					_finish_dialogue()
			return true
		return false

	if event.is_action_pressed("menu"):
		_toggle_menu()
		return true

	if _menu_open:
		if event.is_action_pressed("move_up"):
			_menu_cursor = (_menu_cursor + _menu_buttons.size() - 1) % _menu_buttons.size()
			AudioManager.play_sfx("ui_move")
			_refresh_menu_labels()
			return true
		elif event.is_action_pressed("move_down"):
			_menu_cursor = (_menu_cursor + 1) % _menu_buttons.size()
			AudioManager.play_sfx("ui_move")
			_refresh_menu_labels()
			return true
		elif event.is_action_pressed("cancel"):
			_toggle_menu()
			return true
		elif event.is_action_pressed("confirm"):
			AudioManager.play_sfx("ui_confirm")
			_activate_menu_option()
			return true
	return false


func _finish_dialogue() -> void:
	_dlg_active = false
	_dlg_panel.visible = false
	if _dlg_pending_interactable:
		if _dlg_pending_interactable.empathy_reward != 0:
			GameState.add_empathy(_dlg_pending_interactable.empathy_reward, _dlg_pending_interactable.reward_once_flag)
		if _dlg_pending_interactable.is_save_point:
			GameState.save_slot(1)
		_dlg_pending_interactable = null
	dialogue_finished.emit()


func _toggle_menu() -> void:
	_menu_open = not _menu_open
	_menu_panel.visible = _menu_open
	AudioManager.play_sfx("ui_confirm" if _menu_open else "ui_cancel")
	_refresh_menu_labels()
	menu_toggled.emit(_menu_open)


func _activate_menu_option() -> void:
	match _menu_cursor:
		0: # Hot-swap language!
			LocaleManager.toggle_locale()
		1: # Quick Save
			_toggle_menu()
			GameState.save_slot(1)
			show_system_notice("UI_SAVED_NOTICE")
		2: # Jump to 3D Pixel Art Showcase
			_toggle_menu()
			get_tree().change_scene_to_file("res://scenes/tools/AssetShowcase3D.tscn")
		3: # Close
			_toggle_menu()


func _on_locale_changed(_loc: String) -> void:
	_refresh_hud()
	_refresh_menu_labels()
	if _dlg_active and _dlg_index < _dlg_keys.size():
		_dlg_speaker.text = tr(_dlg_speaker_key) if _dlg_speaker_key != "" else ""
		_dlg_text.text = tr(_dlg_keys[_dlg_index])


func _refresh_hud() -> void:
	if _hud_zone_lbl == null:
		return
	_hud_zone_lbl.text = tr("UI_ZONE_1_2")
	_hud_stats_lbl.text = "%s: %s  |  %s: %d  |  [%s]" % [
		tr("UI_TIME_LABEL"), GameState.format_time_hhmm(),
		tr("UI_EMPATHY_STAT"), GameState.empathy_points,
		LocaleManager.current_locale.to_upper()
	]
	_hud_hint_lbl.text = tr("UI_CONTROLS_HINT")


func _refresh_menu_labels() -> void:
	if _menu_title == null:
		return
	_menu_title.text = "%s — %s: %d" % [tr("UI_MENU_TITLE"), tr("UI_EMPATHY_STAT"), GameState.empathy_points]
	var texts := [
		tr("UI_MENU_LANGUAGE"),
		tr("UI_MENU_SAVE"),
		tr("UI_MENU_SHOWCASE"),
		tr("UI_MENU_CLOSE"),
	]
	for i in range(texts.size()):
		var prefix := "▶ " if i == _menu_cursor else "   "
		_menu_buttons[i].text = prefix + texts[i]
		_menu_buttons[i].add_theme_color_override("font_color", Color(1.0, 0.88, 0.38) if i == _menu_cursor else Color.WHITE)
