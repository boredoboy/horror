extends "res://scripts/interactables/interactable.gd"

func setup() -> void:
	var plank := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(1.1, 0.05, 0.2)
	plank.mesh = pm
	plank.material_override = AssetLibrary.get_pbr_material("brown_planks_03", Color(0.32, 0.21, 0.12))
	plank.rotation_degrees.y = randf_range(-25.0, 25.0)
	add_child(plank)

	var marker := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.028
	marker.mesh = sm
	marker.position.y = 0.06
	var mm := StandardMaterial3D.new()
	mm.albedo_color = Color(0.95, 0.78, 0.28)
	mm.emission_enabled = true
	mm.emission = Color(0.95, 0.78, 0.28)
	mm.emission_energy_multiplier = 1.6
	marker.material_override = mm
	add_child(marker)

	make_interact_area(Vector3(1.1, 0.4, 0.5))

func get_prompt(_player: Node = null) -> String:
	return "[E] Взять доску (для заколачивания окон)"

func interact(player: Node) -> void:
	if player.has_method("add_board"):
		player.add_board()
	queue_free()