extends Node

signal power_changed(is_on: bool)
signal note_collected(title: String, body: String, total_found: int)
signal game_ended(won: bool, reason: String)
signal warning_triggered(text: String)
signal subtitle_triggered(text: String)
signal cctv_toggled(active: bool)
signal floodlight_triggered(side_tag: String)
signal settings_changed()

var difficulty: String = "normal"
var is_running: bool = false
var is_paused: bool = false
var is_game_over: bool = false

var mouse_sensitivity: float = 0.0024
var shadows_enabled: bool = false

var elapsed_seconds: float = 0.0
var night_duration: float = 240.0

var power_on: bool = true
var notes_found: int = 0
var total_notes: int = 5

var player_ref: Node3D = null
var windows: Array = []
var nav_graph: Node = null
var cctv_feeds: Array = []
var floodlight_cooldown: float = 0.0

func _enter_tree() -> void:
	_ensure_input_map()

func _ensure_input_map() -> void:
	var bindings := {
		"move_forward": [KEY_W, KEY_UP],
		"move_backward": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"sprint": [KEY_SHIFT],
		"crouch": [KEY_C, KEY_CTRL],
		"jump": [KEY_SPACE],
		"interact": [KEY_E],
		"board_window": [KEY_R],
		"flashlight": [KEY_F],
		"cctv_flash": [KEY_Q, KEY_SPACE],
		"cam_1": [KEY_1],
		"cam_2": [KEY_2],
		"cam_3": [KEY_3],
		"cam_4": [KEY_4],
		"pause": [KEY_ESCAPE],
		"toggle_mute": [KEY_M],
		"toggle_fullscreen": [KEY_F11],
	}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		if InputMap.action_get_events(action).is_empty():
			for kc in bindings[action]:
				var ev := InputEventKey.new()
				ev.physical_keycode = kc
				ev.keycode = kc
				InputMap.action_add_event(action, ev)

func reset_session(diff: String) -> void:
	difficulty = diff
	is_running = true
	is_paused = false
	is_game_over = false
	elapsed_seconds = 0.0
	night_duration = 240.0 if diff == "normal" else 270.0
	power_on = true
	notes_found = 0
	floodlight_cooldown = 0.0
	windows.clear()
	cctv_feeds.clear()
	get_tree().paused = false

func set_power(state: bool) -> void:
	if power_on == state:
		return
	power_on = state
	emit_signal("power_changed", power_on)
	if not power_on:
		AudioManager.play_sfx("power_down", -3.0)
		trigger_warning("СВЕТ ПОГАС! Почините электрощиток в холле 1-го этажа!")
	else:
		AudioManager.play_sfx("breaker_switch", 0.0)
		trigger_warning("Электричество восстановлено.")

func open_cctv(active: bool) -> void:
	if player_ref:
		player_ref.in_cctv = active
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if active else Input.MOUSE_MODE_CAPTURED
	emit_signal("cctv_toggled", active)

func fire_cctv_floodlight(cam_idx: int) -> bool:
	if floodlight_cooldown > 0.0 or not power_on:
		return false
	if cam_idx < 0 or cam_idx >= cctv_feeds.size():
		return false
	floodlight_cooldown = 18.0
	var feed: Dictionary = cctv_feeds[cam_idx]
	feed["flash_timer"] = 2.6
	feed["light"].light_energy = 7.5
	AudioManager.play_sfx("breaker_switch", 2.0)
	emit_signal("floodlight_triggered", feed["side_tag"])
	return true

func add_note(title: String, body: String) -> void:
	notes_found += 1
	emit_signal("note_collected", title, body, notes_found)

func trigger_warning(msg: String) -> void:
	emit_signal("warning_triggered", msg)

func trigger_subtitle(msg: String) -> void:
	emit_signal("subtitle_triggered", msg)

func notify_settings_changed() -> void:
	emit_signal("settings_changed")

func get_time_string() -> String:
	var progress: float = clampf(elapsed_seconds / night_duration, 0.0, 1.0)
	var total_mins: int = int(progress * 360.0)
	var hrs: int = total_mins / 60
	var mins: int = total_mins % 60
	return "%02d:%02d" % [hrs, mins]

func finish_game(won: bool, reason: String) -> void:
	if is_game_over:
		return
	is_game_over = true
	is_running = false
	emit_signal("cctv_toggled", false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if won:
		AudioManager.play_sfx("clock_chime", 0.0)
	emit_signal("game_ended", won, reason)