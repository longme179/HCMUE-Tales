extends Node
## Global GameState: holds player stats (Empathy/DRL), time-of-day hour, flags, and 3-slot JSON Save/Load.

signal empathy_changed(new_value: int)
signal time_changed(hour_24: float)

const SAVE_DIR := "user://saves/"

var player_name: String = "Tân Sinh Viên"
var empathy_points: int = 80
var current_zone_id: String = "zone_1_2_campus"
var time_hour: float = 16.75 # Golden hour Saigon default (shows off Sea of Stars lighting immediately!)
var player_world_pos: Vector3 = Vector3(11.0, 0.0, 10.0)
var flags: Dictionary = {}
var items: Array[String] = ["ITEM_STUDENT_CARD", "ITEM_RAINCOAT"]


func add_empathy(delta: int, once_flag: String = "") -> bool:
	if once_flag != "" and flags.get(once_flag, false):
		return false
	if once_flag != "":
		flags[once_flag] = true
	empathy_points = clampi(empathy_points + delta, 0, 100)
	empathy_changed.emit(empathy_points)
	return true


func set_time_hour(h: float) -> void:
	time_hour = fposmod(h, 24.0)
	time_changed.emit(time_hour)


func format_time_hhmm() -> String:
	var hh := int(floor(time_hour)) % 24
	var mm := int(floor((time_hour - floor(time_hour)) * 60.0)) % 60
	return "%02d:%02d" % [hh, mm]


func save_slot(slot_idx: int = 1) -> bool:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_DIR))
	var payload := {
		"version": 1,
		"player_name": player_name,
		"empathy_points": empathy_points,
		"current_zone_id": current_zone_id,
		"time_hour": time_hour,
		"player_pos": [player_world_pos.x, player_world_pos.y, player_world_pos.z],
		"flags": flags,
		"items": items,
		"locale": LocaleManager.current_locale,
	}
	var path := "%sslot_%d.json" % [SAVE_DIR, slot_idx]
	var f := FileAccess.open(path, FileAccess.WRITE)
	if not f:
		return false
	f.store_string(JSON.stringify(payload, "\t"))
	AudioManager.play_sfx("save")
	return true


func load_slot(slot_idx: int = 1) -> bool:
	var path := "%sslot_%d.json" % [SAVE_DIR, slot_idx]
	if not FileAccess.file_exists(path):
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (parsed is Dictionary):
		return false
	player_name = str(parsed.get("player_name", player_name))
	empathy_points = int(parsed.get("empathy_points", 80))
	time_hour = float(parsed.get("time_hour", 16.75))
	var p: Array = parsed.get("player_pos", [11.0, 0.0, 10.0])
	if p.size() == 3:
		player_world_pos = Vector3(float(p[0]), float(p[1]), float(p[2]))
	flags = parsed.get("flags", {})
	empathy_changed.emit(empathy_points)
	time_changed.emit(time_hour)
	return true
