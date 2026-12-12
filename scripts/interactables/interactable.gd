extends Node3D
class_name Interactable

@export var prompt_text: String = "[E] Взаимодействовать"

func get_prompt(_player: Node = null) -> String:
	return prompt_text

func interact(_player: Node) -> void:
	pass

func make_interact_area(size: Vector3, offset: Vector3 = Vector3.ZERO) -> Area3D:
	var area := Area3D.new()
	area.collision_layer = 4
	area.collision_mask = 0
	area.position = offset
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	area.add_child(cs)
	add_child(area)
	return area