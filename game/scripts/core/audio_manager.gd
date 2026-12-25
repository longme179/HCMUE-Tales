extends Node
## AudioManager:
## - Synthesizes crisp Deltarune-style Character Voice Blips & UI/World SFX procedurally (AudioStreamWAV)
## - Provides drop-in BGM slot player for res://assets/audio/bgm/<track>.ogg or .mp3 with smooth crossfade.

const SAMPLE_RATE := 22050
const BGM_DIR := "res://assets/audio/bgm/"

# Speaker voice blip recipes: [base_freq_hz, duration_sec, waveform]
const VOICE_PROFILES := {
	"narrator": [240.0, 0.032, "square"],
	"player":   [310.0, 0.036, "triangle"],
	"guard":    [155.0, 0.045, "square"],
	"partner":  [215.0, 0.040, "saw"],
	"kebab":    [370.0, 0.036, "sine"],
	"cat":      [620.0, 0.070, "sine"],
}

var _sfx_players: Array[AudioStreamPlayer] = []
var _bgm_a: AudioStreamPlayer
var _bgm_b: AudioStreamPlayer
var _active_bgm_is_a: bool = true
var _current_bgm_track: String = ""
var _cached_sfx: Dictionary = {}


func _ready() -> void:
	for i in range(6):
		var p := AudioStreamPlayer.new()
		p.volume_db = -10.0
		add_child(p)
		_sfx_players.append(p)
	_bgm_a = AudioStreamPlayer.new()
	_bgm_b = AudioStreamPlayer.new()
	add_child(_bgm_a)
	add_child(_bgm_b)
	_build_core_sfx()


func _build_core_sfx() -> void:
	_cached_sfx["ui_move"] = _synth_tone(520.0, 0.035, "square", 0.18, 480.0)
	_cached_sfx["ui_confirm"] = _synth_tone(660.0, 0.075, "square", 0.20, 880.0)
	_cached_sfx["ui_cancel"] = _synth_tone(320.0, 0.070, "square", 0.18, 220.0)
	_cached_sfx["save"] = _synth_chime([523.25, 659.25, 783.99, 1046.5], 0.065)
	_cached_sfx["step"] = _synth_tone(120.0, 0.025, "triangle", 0.10, 75.0)
	for key in VOICE_PROFILES.keys():
		var cfg: Array = VOICE_PROFILES[key]
		_cached_sfx["voice_" + key] = _synth_tone(cfg[0], cfg[1], cfg[2], 0.16, cfg[0] * 0.96)


func play_sfx(sfx_name: String, pitch_jitter: float = 0.0) -> void:
	if not _cached_sfx.has(sfx_name):
		return
	for p in _sfx_players:
		if not p.playing:
			p.stream = _cached_sfx[sfx_name]
			p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
			p.play()
			return


func play_voice_blip(speaker_key: String) -> void:
	var key := "voice_" + speaker_key
	if not _cached_sfx.has(key):
		key = "voice_narrator"
	play_sfx(key, 0.06)


func play_bgm_slot(track_id: String, fade_sec: float = 1.0) -> void:
	if track_id == _current_bgm_track:
		return
	var found_path := ""
	for ext: String in [".ogg", ".mp3", ".wav"]:
		var candidate: String = BGM_DIR + track_id + ext
		if ResourceLoader.exists(candidate):
			found_path = candidate
			break
	_current_bgm_track = track_id
	if found_path == "":
		# Drop-in slot is empty — stay gracefully silent until user drops a track in res://assets/audio/bgm/
		return
	var stream := load(found_path) as AudioStream
	if stream == null:
		return
	var incoming := _bgm_b if _active_bgm_is_a else _bgm_a
	var outgoing := _bgm_a if _active_bgm_is_a else _bgm_b
	_active_bgm_is_a = not _active_bgm_is_a
	incoming.stream = stream
	incoming.volume_db = -36.0
	incoming.play()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(incoming, "volume_db", -6.0, fade_sec)
	if outgoing.playing:
		tw.tween_property(outgoing, "volume_db", -40.0, fade_sec).finished.connect(outgoing.stop)


func _synth_tone(freq_start: float, duration: float, wave: String, amp: float, freq_end: float) -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / float(max(1, n - 1))
		var freq := lerpf(freq_start, freq_end, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var env := minf(1.0, float(i) / 40.0) * (1.0 - t)
		var s := 0.0
		match wave:
			"square":
				s = 1.0 if sin(phase) >= 0.0 else -1.0
			"saw":
				s = fmod(phase / PI, 2.0) - 1.0
			"triangle":
				s = asin(sin(phase)) * (2.0 / PI)
			_:
				s = sin(phase)
		var sample := int(clampf(s * amp * env, -1.0, 1.0) * 32767.0)
		data[i * 2] = sample & 0xFF
		data[i * 2 + 1] = (sample >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav


func _synth_chime(notes: Array, step_dur: float) -> AudioStreamWAV:
	var step_n := int(SAMPLE_RATE * step_dur)
	var total := step_n * notes.size()
	var data := PackedByteArray()
	data.resize(total * 2)
	var phase := 0.0
	for idx in range(notes.size()):
		var freq: float = notes[idx]
		for i in range(step_n):
			var gi := idx * step_n + i
			var t := float(i) / float(max(1, step_n - 1))
			phase += TAU * freq / float(SAMPLE_RATE)
			var env := (1.0 - t * 0.7) * 0.22
			var s := (1.0 if sin(phase) >= 0.0 else -1.0) * 0.5 + sin(phase) * 0.5
			var sample := int(clampf(s * env, -1.0, 1.0) * 32767.0)
			data[gi * 2] = sample & 0xFF
			data[gi * 2 + 1] = (sample >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav
