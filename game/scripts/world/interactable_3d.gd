extends Area3D
class_name Interactable3D
## Reusable world interactable (NPC, Campus Sign, Prop, Save Point) carrying i18n dialogue keys.

@export var speaker_key: String = "SPEAKER_NARRATOR"
@export var voice_profile: String = "narrator"
@export var portrait_path: String = ""
@export var dialogue_keys: PackedStringArray = PackedStringArray()
@export var empathy_reward: int = 0
@export var reward_once_flag: String = ""
@export var is_save_point: bool = false


func setup(p_speaker: String, p_voice: String, p_portrait: String, p_keys: Array[String], p_radius: float = 1.45, p_empathy: int = 0, p_flag: String = "", p_save: bool = false) -> void:
	speaker_key = p_speaker
	voice_profile = p_voice
	portrait_path = p_portrait
	dialogue_keys = PackedStringArray(p_keys)
	empathy_reward = p_empathy
	reward_once_flag = p_flag
	is_save_point = p_save
	collision_layer = 2
	collision_mask = 0
	monitoring = false
	monitorable = true

	var cs := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = p_radius
	cs.shape = sphere
	cs.position = Vector3(0.0, 0.8, 0.0)
	add_child(cs)
