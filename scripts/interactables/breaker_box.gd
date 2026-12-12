extends "res://scripts/interactables/interactable.gd"

var led_mat: StandardMaterial3D

func setup() -> void:
	var led := MeshInstance3D.new()
	var lm := SphereMesh.new()
	lm.radius = 0.038
	led.mesh = lm
	led.position = Vector3(0.16, 0.22, 0.06)
	led_mat = StandardMaterial3D.new()
	led_mat.emission_enabled = true
	led_mat.emission_energy_multiplier = 2.6
	led.material_override = led_mat
	add_child(led)

	GameState.power_changed.connect(_update_led)
	_update_led(GameState.power_on)

	make_interact_area(Vector3(0.85, 1.15, 0.55), Vector3(0, 0, 0.1))

func _update_led(is_on: bool) -> void:
	var c := Color(0.2, 1.0, 0.35) if is_on else Color(1.0, 0.15, 0.15)
	led_mat.albedo_color = c
	led_mat.emission = c

func get_prompt(_player: Node = null) -> String:
	if GameState.power_on:
		return "Электрощиток (Свет в норме)"
	return "[E] Включить электрощиток"

func interact(_player: Node) -> void:
	if not GameState.power_on:
		GameState.set_power(true)