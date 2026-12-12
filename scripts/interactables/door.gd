extends "res://scripts/interactables/interactable.gd"

var label_name: String = "Дверь"
var is_open: bool = false
var target_angle: float = 0.0
var pivot: Node3D

func setup(p_label: String, width: float, height: float, mat: Material) -> void:
	label_name = p_label
	pivot = Node3D.new()
	add_child(pivot)

	var leaf := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.08, height, width)
	leaf.mesh = bm
	leaf.material_override = mat
	leaf.position = Vector3(0, height * 0.5, width * 0.5)
	pivot.add_child(leaf)

	# Филёнка и декоративные панели на двери
	for py in [0.65, 1.65]:
		var panel := MeshInstance3D.new()
		var pm := BoxMesh.new()
		pm.size = Vector3(0.11, 0.72, width * 0.68)
		panel.mesh = pm
		panel.material_override = mat
		panel.position = Vector3(0, py, width * 0.5)
		pivot.add_child(panel)

	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.08, height, width)
	cs.shape = sh
	sb.add_child(cs)
	leaf.add_child(sb)

	var handle := MeshInstance3D.new()
	var hm := SphereMesh.new()
	hm.radius = 0.055
	handle.mesh = hm
	handle.position = Vector3(0, 1.05, width - 0.14)
	var h_mat := StandardMaterial3D.new()
	h_mat.albedo_color = Color(0.75, 0.62, 0.35)
	h_mat.metallic = 0.85
	handle.material_override = h_mat
	pivot.add_child(handle)

	make_interact_area(Vector3(0.95, height, width), Vector3(0, height * 0.5, width * 0.5))

func get_prompt(_player: Node = null) -> String:
	return ("[E] Закрыть: " if is_open else "[E] Открыть: ") + label_name

func interact(_player: Node) -> void:
	is_open = not is_open
	target_angle = deg_to_rad(88.0) if is_open else 0.0
	AudioManager.play_sfx_3d("door_creak", global_position, -3.0)

func _process(delta: float) -> void:
	if pivot:
		pivot.rotation.y = lerpf(pivot.rotation.y, target_angle, minf(1.0, delta * 8.0))