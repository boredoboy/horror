extends "res://scripts/interactables/interactable.gd"

var label_name: String = "Укрытие"
var hide_anchor: Marker3D
var eye_offset_y: float = 1.48
var look_yaw: float = 0.0
var yaw_range: float = 0.75

func setup(p_label: String, anchor_offset: Vector3, p_eye_y: float, p_yaw: float, p_yaw_rng: float) -> void:
	label_name = p_label
	eye_offset_y = p_eye_y
	look_yaw = p_yaw
	yaw_range = p_yaw_rng

	hide_anchor = Marker3D.new()
	hide_anchor.position = anchor_offset
	add_child(hide_anchor)

	make_interact_area(Vector3(1.9, 1.8, 1.9), Vector3(0, 0.9, 0))

func get_prompt(_player: Node = null) -> String:
	return "[E] " + label_name

func interact(player: Node) -> void:
	if player.has_method("enter_hiding"):
		player.enter_hiding(self)