extends "res://scripts/interactables/interactable.gd"

var visual: Node3D

func setup() -> void:
	visual = Node3D.new()
	add_child(visual)

	var body := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.045; cm.bottom_radius = 0.045; cm.height = 0.14
	body.mesh = cm
	body.rotation.z = PI * 0.5
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.14, 0.18, 0.24)
	m.metallic = 0.6
	body.material_override = m
	visual.add_child(body)

	var led := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.025
	led.mesh = sm
	led.position.y = 0.06
	var lm := StandardMaterial3D.new()
	lm.albedo_color = Color(0.3, 1.0, 0.45)
	lm.emission_enabled = true
	lm.emission = Color(0.3, 1.0, 0.45)
	lm.emission_energy_multiplier = 2.0
	led.material_override = lm
	visual.add_child(led)

	make_interact_area(Vector3(0.45, 0.45, 0.45))

func get_prompt(_player: Node = null) -> String:
	return "[E] Взять батарейку (+40%)"

func interact(player: Node) -> void:
	if player.has_method("add_battery"):
		player.add_battery(40.0)
	queue_free()

func _process(delta: float) -> void:
	if visual:
		visual.rotation.y += delta * 1.6