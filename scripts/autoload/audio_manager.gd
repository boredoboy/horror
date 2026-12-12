extends Node

var muted: bool = false
var streams: Dictionary = {}
var rain_player: AudioStreamPlayer
var heartbeat_player: AudioStreamPlayer
var last_heartbeat_ms: int = 0

const SFX_NAMES := [
	"rain_loop", "thunder", "footstep_wood", "door_creak", "curtain_slide",
	"glass_tap", "glass_break", "hammer_board", "flashlight_click", "pickup",
	"heartbeat", "sting_spotted", "jumpscare", "breaker_switch", "power_down", "clock_chime"
]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_streams()

	rain_player = AudioStreamPlayer.new()
	rain_player.volume_db = -14.0
	add_child(rain_player)
	if streams.has("rain_loop"):
		var s := streams["rain_loop"]
		if s is AudioStreamWAV:
			s.loop_mode = AudioStreamWAV.LOOP_FORWARD
			s.loop_end = maxi(1, int(s.get_length() * s.mix_rate) - 1)
		rain_player.stream = s
		rain_player.play()

	heartbeat_player = AudioStreamPlayer.new()
	add_child(heartbeat_player)

func _load_streams() -> void:
	for s_name in SFX_NAMES:
		var path_wav := "res://assets/audio/%s.wav" % s_name
		var path_ogg := "res://assets/audio/%s.ogg" % s_name
		if ResourceLoader.exists(path_ogg):
			streams[s_name] = load(path_ogg)
		elif ResourceLoader.exists(path_wav):
			streams[s_name] = load(path_wav)
		else:
			streams[s_name] = _fallback_beep(440.0 if s_name != "jumpscare" else 130.0, 0.15)

func _fallback_beep(freq: float, dur: float) -> AudioStreamWAV:
	var sr := 22050
	var count := int(sr * dur)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in range(count):
		var t := float(i) / sr
		var env := exp(-t * 14.0)
		var sample := int(clampf(sin(TAU * freq * t) * env * 0.4, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	var wav := AudioStreamWAV.new()
	wav.data = data
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sr
	return wav

func toggle_mute() -> bool:
	muted = not muted
	AudioServer.set_bus_mute(0, muted)
	return muted

func play_sfx(sfx_name: String, volume_db: float = -2.0, pitch_var: float = 0.06) -> void:
	if muted or not streams.has(sfx_name):
		return
	var p := AudioStreamPlayer.new()
	p.stream = streams[sfx_name]
	p.volume_db = volume_db
	p.pitch_scale = randf_range(1.0 - pitch_var, 1.0 + pitch_var)
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

func play_sfx_3d(sfx_name: String, world_pos: Vector3, volume_db: float = 0.0, max_dist: float = 24.0) -> void:
	if muted or not streams.has(sfx_name):
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = streams[sfx_name]
	p.volume_db = volume_db
	p.max_distance = max_dist
	p.pitch_scale = randf_range(0.94, 1.06)
	get_tree().current_scene.add_child(p)
	p.global_position = world_pos
	p.finished.connect(p.queue_free)
	p.play()

func update_heartbeat(intensity: float) -> void:
	if muted or intensity < 0.1 or not streams.has("heartbeat"):
		return
	var now := Time.get_ticks_msec()
	var interval := int(lerpf(980.0, 320.0, clampf(intensity, 0.0, 1.0)))
	if now - last_heartbeat_ms >= interval:
		last_heartbeat_ms = now
		heartbeat_player.stream = streams["heartbeat"]
		heartbeat_player.volume_db = lerpf(-18.0, 1.0, intensity)
		heartbeat_player.play()