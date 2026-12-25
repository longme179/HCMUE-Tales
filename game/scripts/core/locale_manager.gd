extends Node
## Global i18n Manager using Godot 4 TranslationServer (Gettext .po).
## Supports instant hot-swap between locales (vi <-> en) and persists user preference.

signal locale_changed(new_locale: String)

const SETTINGS_PATH := "user://settings.json"
const SUPPORTED_LOCALES := ["vi", "en"]

var current_locale: String = "vi"


func _ready() -> void:
	_load_settings()
	set_locale(current_locale)


func set_locale(locale_code: String) -> void:
	if locale_code not in SUPPORTED_LOCALES:
		locale_code = "vi"
	current_locale = locale_code
	TranslationServer.set_locale(current_locale)
	_save_settings()
	locale_changed.emit(current_locale)


func toggle_locale() -> void:
	var idx := SUPPORTED_LOCALES.find(current_locale)
	var next_locale: String = SUPPORTED_LOCALES[(idx + 1) % SUPPORTED_LOCALES.size()]
	set_locale(next_locale)


func _load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var txt := FileAccess.get_file_as_string(SETTINGS_PATH)
	var parsed: Variant = JSON.parse_string(txt)
	if parsed is Dictionary and parsed.has("locale"):
		current_locale = str(parsed["locale"])


func _save_settings() -> void:
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"locale": current_locale}, "\t"))
