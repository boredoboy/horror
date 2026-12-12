extends Node

var astar := AStar3D.new()

func build_graph() -> void:
	astar.clear()
	var pts := {
		0: Vector3(-2.5, 0.0, 4.5),
		1: Vector3(-0.7, 0.0, 1.8),
		2: Vector3(-1.5, 0.0, -3.5),
		3: Vector3(1.8, 0.0, -1.8),
		4: Vector3(4.8, 0.0, -1.8),
		5: Vector3(4.8, 0.0, 4.0),
		6: Vector3(-6.5, 0.1, 3.2),
		7: Vector3(-6.5, 3.55, -3.2),
		8: Vector3(-2.2, 3.55, -3.5),
		9: Vector3(0.6, 3.55, -2.7),
		10: Vector3(4.5, 3.55, -3.5),
		11: Vector3(4.5, 3.55, 0.0),
		12: Vector3(4.5, 3.55, 3.5),
		13: Vector3(0.6, 3.55, 3.0),
		14: Vector3(-2.2, 3.55, 3.0),
	}
	for id in pts:
		astar.add_point(id, pts[id])

	var links := [
		[0, 1], [0, 6], [1, 2], [2, 3], [3, 4], [4, 5],
		[6, 7], [7, 8], [8, 9], [8, 14], [9, 10], [10, 11],
		[11, 12], [12, 13], [13, 14]
	]
	for l in links:
		astar.connect_points(l[0], l[1], true)

func get_path_between(from_pos: Vector3, to_pos: Vector3) -> PackedVector3Array:
	var id_a := astar.get_closest_point(from_pos)
	var id_b := astar.get_closest_point(to_pos)
	return astar.get_point_path(id_a, id_b)