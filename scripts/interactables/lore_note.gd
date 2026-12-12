extends "res://scripts/interactables/interactable.gd"

var note_title: String = ""
var note_body: String = ""

func setup(p_title: String, p_body: String) -> void:
	note_title = p_title
	note_body = p_body

	var paper := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(0.24, 0.015, 0.32)
	paper.mesh = pm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.86, 0.82, 0.72)
	m.roughness = 0.9
	paper.material_override = m
	paper.rotation_degrees.y = randf_range(-25.0, 25.0)
	add_child(paper)

	make_interact_area(Vector3(0.5, 0.4, 0.5))

func get_prompt(_player: Node = null) -> String:
	return "[E] Прочитать записку"

func interact(_player: Node) -> void:
	AudioManager.play_sfx("curtain_slide", -6.0)
	GameState.add_note(note_title, note_body)
	queue_free()