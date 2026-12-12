extends "res://scripts/interactables/interactable.gd"

var screen_mat: StandardMaterial3D

func setup() -> void:
	var body := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.56, 0.40, 0.32)
	body.mesh = bm
	body.position.y = 0.22
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.12, 0.13, 0.15)
	m.roughness = 0.65
	body.material_override = m
	add_child(body)

	var screen := MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(0.46, 0.30, 0.02)
	screen.mesh = sm
	screen.position = Vector3(0, 0.23, 0.165)
	screen_mat = StandardMaterial3D.new()
	screen_mat.albedo_color = Color(0.15, 0.38, 0.25)
	screen_mat.emission_enabled = true
	screen_mat.emission = Color(0.12, 0.35, 0.22)
	screen_mat.emission_energy_multiplier = 1.4
	screen.material_override = screen_mat
	add_child(screen)

	GameState.power_changed.connect(_on_power)
	make_interact_area(Vector3(0.85, 0.7, 0.7), Vector3(0, 0.25, 0))

func _on_power(is_on: bool) -> void:
	screen_mat.emission_energy_multiplier = 1.4 if is_on else 0.0

func get_prompt(_player: Node = null) -> String:
	if not GameState.power_on:
		return "Монитор CCTV (Нет электричества — включите щиток!)"
	return "[E] Смотреть камеры видеонаблюдения (CCTV)"

func interact(_player: Node) -> void:
	if not GameState.power_on:
		AudioManager.play_sfx("flashlight_click", -5.0)
		return
	AudioManager.play_sfx("flashlight_click", -1.0)
	GameState.open_cctv(true)