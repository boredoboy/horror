extends Node

const WindowUnitScript := preload("res://scripts/interactables/window_unit.gd")
const DoorScript := preload("res://scripts/interactables/door.gd")

const FLOOR_H := 3.4
const SLAB_THICK := 0.24
const ROOM_W := 16.0  # X: -8..+8
const ROOM_D := 14.0  # Z: -7..+7

var house_lights: Array[Light3D] = []

func build_house(parent: Node3D) -> void:
	var house := Node3D.new()
	house.name = "TwoStoryHouse"
	parent.add_child(house)

	var floor_mat := AssetLibrary.get_pbr_material("wooden_floor_02", Color(0.24, 0.16, 0.11), Vector2(5, 5), 0.85)
	var wall_mat := AssetLibrary.get_pbr_material("rough_plaster_brick_04", Color(0.24, 0.24, 0.26), Vector2(4, 2), 0.92)
	var trim_mat := AssetLibrary.get_pbr_material("dark_paneled_wood", Color(0.18, 0.12, 0.09), Vector2(2, 2), 0.8)
	var roof_mat := AssetLibrary.get_pbr_material("roof_tiles", Color(0.15, 0.11, 0.10), Vector2(6, 4), 0.9)

	# 1. Пол 1-го этажа (Y = 0)
	_make_box(house, Vector3(ROOM_W, 0.2, ROOM_D), Vector3(0, -0.1, 0), floor_mat)

	# 2. Перекрытие 2-го этажа (Y = 3.4) с проёмом под лестницу (X:-7.8..-5.2, Z:-3.2..+3.2)
	_make_box(house, Vector3(13.2, SLAB_THICK, ROOM_D), Vector3(1.4, FLOOR_H, 0), floor_mat)
	_make_box(house, Vector3(2.8, SLAB_THICK, 3.8), Vector3(-6.6, FLOOR_H, -5.1), floor_mat)
	_make_box(house, Vector3(2.8, SLAB_THICK, 3.8), Vector3(-6.6, FLOOR_H, 5.1), floor_mat)

	# 3. Потолок 2-го этажа и скатная крыша
	_make_box(house, Vector3(ROOM_W + 0.6, 0.24, ROOM_D + 0.6), Vector3(0, FLOOR_H * 2 + 0.12, 0), trim_mat)
	_build_roof(house, roof_mat)

	# 4. Лестница с 1-го этажа на 2-й
	_build_staircase(house, trim_mat)

	# 5. Наружные стены с 8 окнами (по 4 на каждом этаже)
	_build_window_wall(house, "z", -1, -1.5, 2.6, 0.9, 2.5, 0.0, wall_mat, trim_mat, "1 эт. Гостиная (Север)", "north")
	_build_window_wall(house, "x",  1, -1.8, 2.6, 0.9, 2.5, 0.0, wall_mat, trim_mat, "1 эт. Столовая (Восток)", "east")
	_build_window_wall(house, "z",  1,  4.8, 2.6, 0.9, 2.5, 0.0, wall_mat, trim_mat, "1 эт. Кухня (Юг)", "south")
	_build_window_wall(house, "x", -1,  5.0, 2.4, 0.9, 2.5, 0.0, wall_mat, trim_mat, "1 эт. Холл (Запад)", "west")

	var y2 := FLOOR_H + SLAB_THICK * 0.5
	_build_window_wall(house, "z", -1, -2.2, 2.6, 0.9, 2.5, y2, wall_mat, trim_mat, "2 эт. Коридор (Север)", "north")
	_build_window_wall(house, "x",  1, -3.4, 2.6, 0.9, 2.5, y2, wall_mat, trim_mat, "2 эт. Спальня (Восток)", "east")
	_build_window_wall(house, "x",  1,  3.5, 2.6, 0.9, 2.5, y2, wall_mat, trim_mat, "2 эт. Кабинет (Восток)", "east")
	_build_window_wall(house, "z",  1,  4.2, 2.6, 0.9, 2.5, y2, wall_mat, trim_mat, "2 эт. Кабинет (Юг)", "south")

	# 6. Внутренние перегородки и двери 1-го этажа
	_make_box(house, Vector3(0.22, FLOOR_H, 4.5), Vector3(1.8, FLOOR_H * 0.5, -4.75), wall_mat)
	_spawn_door(house, Vector3(1.8, 0.0, -2.5), 0.0, 1.35, "Дверь в столовую", trim_mat)
	_make_box(house, Vector3(0.22, FLOOR_H, 8.15), Vector3(1.8, FLOOR_H * 0.5, 2.92), wall_mat)
	_make_box(house, Vector3(0.22, 1.0, 1.35), Vector3(1.8, 2.9, -1.82), wall_mat)

	_make_box(house, Vector3(3.8, FLOOR_H, 0.22), Vector3(-3.3, FLOOR_H * 0.5, 1.8), wall_mat)
	_spawn_door(house, Vector3(-1.4, 0.0, 1.8), 90.0, 1.35, "Дверь в гостиную", trim_mat)
	_make_box(house, Vector3(1.85, FLOOR_H, 0.22), Vector3(0.88, FLOOR_H * 0.5, 1.8), wall_mat)
	_make_box(house, Vector3(1.35, 1.0, 0.22), Vector3(-0.72, 2.9, 1.8), wall_mat)

	# Заколоченная входная дверь дома + наличники
	_make_box(house, Vector3(1.4, 2.4, 0.14), Vector3(-2.5, 1.2, 6.86), trim_mat)
	_make_box(house, Vector3(1.6, 0.14, 0.12), Vector3(-2.5, 1.5, 6.78), roof_mat)
	_make_box(house, Vector3(1.6, 0.14, 0.12), Vector3(-2.5, 0.9, 6.78), roof_mat)

	# 7. Внутренние перегородки и двери 2-го этажа
	var h2 := FLOOR_H
	_make_box(house, Vector3(0.22, h2, 3.6), Vector3(0.6, y2 + h2 * 0.5, -5.2), wall_mat)
	_spawn_door(house, Vector3(0.6, y2, -3.4), 0.0, 1.35, "Дверь в спальню", trim_mat)
	_make_box(house, Vector3(0.22, 1.0, 1.35), Vector3(0.6, y2 + 2.9, -2.72), wall_mat)
	_make_box(house, Vector3(0.22, h2, 4.4), Vector3(0.6, y2 + h2 * 0.5, 0.15), wall_mat)
	_spawn_door(house, Vector3(0.6, y2, 2.35), 0.0, 1.35, "Дверь в кабинет", trim_mat)
	_make_box(house, Vector3(0.22, 1.0, 1.35), Vector3(0.6, y2 + 2.9, 3.02), wall_mat)
	_make_box(house, Vector3(0.22, h2, 3.3), Vector3(0.6, y2 + h2 * 0.5, 5.35), wall_mat)

	_make_box(house, Vector3(3.2, h2, 0.22), Vector3(2.2, y2 + h2 * 0.5, 0.0), wall_mat)
	_spawn_door(house, Vector3(3.8, y2, 0.0), 90.0, 1.35, "Смежная дверь", trim_mat)
	_make_box(house, Vector3(1.35, 1.0, 0.22), Vector3(4.47, y2 + 2.9, 0.0), wall_mat)
	_make_box(house, Vector3(2.85, h2, 0.22), Vector3(6.57, y2 + h2 * 0.5, 0.0), wall_mat)

	# 8. Люстры (реальные модели Poly Haven!) и лампочки по этажам
	var chand_pts := [
		["lantern_chandelier_01", Vector3(-2.0, 3.28, 4.2)],
		["Chandelier_03", Vector3(-1.5, 3.28, -2.5)],
		["lantern_chandelier_01", Vector3(4.8, 3.28, 0.5)],
		["lantern_chandelier_01", Vector3(-2.2, y2 + 3.4, -1.5)],
		["Chandelier_03", Vector3(4.4, y2 + 3.4, -3.5)],
		["lantern_chandelier_01", Vector3(4.4, y2 + 3.4, 3.5)],
	]
	for cp in chand_pts:
		var c_pos: Vector3 = cp[1]
		AssetLibrary.instantiate_model_fit(cp[0], Vector3(0.85, 0.72, 0.85), house, c_pos, 0.0, false, true)
		_add_house_light(house, c_pos - Vector3(0, 0.55, 0), Color(1.0, 0.82, 0.58), 1.3)

	GameState.power_changed.connect(_on_power_changed)

func _on_power_changed(is_on: bool) -> void:
	for l in house_lights:
		if is_instance_valid(l):
			l.visible = is_on

func _add_house_light(parent: Node3D, pos: Vector3, col: Color, energy: float) -> void:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = col
	l.light_energy = energy
	l.omni_range = 10.5
	l.omni_attenuation = 1.45
	parent.add_child(l)
	house_lights.append(l)

func _build_staircase(parent: Node3D, mat: Material) -> void:
	var steps := 16
	var total_z := 6.4
	var total_h := FLOOR_H + SLAB_THICK * 0.5
	var step_d := total_z / steps
	var step_h := total_h / steps

	for i in range(steps):
		var z := 3.2 - (i + 0.5) * step_d
		var y := (i + 0.5) * step_h
		_make_box(parent, Vector3(2.3, step_h, step_d), Vector3(-6.5, y, z), mat, false)

	var ramp_sb := StaticBody3D.new()
	var ramp_cs := CollisionShape3D.new()
	var ramp_box := BoxShape3D.new()
	var slope_len := sqrt(total_z * total_z + total_h * total_h)
	ramp_box.size = Vector3(2.35, 0.14, slope_len)
	ramp_cs.shape = ramp_box
	ramp_sb.position = Vector3(-6.5, total_h * 0.5 - 0.06, 0.0)
	ramp_sb.rotation.x = atan2(total_h, total_z)
	ramp_sb.add_child(ramp_cs)
	parent.add_child(ramp_sb)

	_make_box(parent, Vector3(0.12, 0.95, 6.4), Vector3(-5.25, total_h + 0.48, 0.0), mat)

func _build_roof(parent: Node3D, mat: Material) -> void:
	var y_top := FLOOR_H * 2.0 + 1.35
	var left_slope := _make_box(parent, Vector3(9.4, 0.22, ROOM_D + 1.2), Vector3(-4.2, y_top, 0), mat)
	left_slope.rotation_degrees.z = 16.0
	var right_slope := _make_box(parent, Vector3(9.4, 0.22, ROOM_D + 1.2), Vector3(4.2, y_top, 0), mat)
	right_slope.rotation_degrees.z = -16.0

func _build_window_wall(parent: Node3D, axis: String, sign_dir: int, win_c: float, win_w: float, win_b: float, win_t: float, y_base: float, wall_mat: Material, trim_mat: Material, label: String, side_tag: String) -> void:
	var thick := 0.26
	var is_z := (axis == "z")
	var span := ROOM_W if is_z else ROOM_D
	var half_span := span * 0.5
	var wall_pos := sign_dir * (ROOM_D * 0.5 if is_z else ROOM_W * 0.5)
	var h := FLOOR_H

	var win_half := win_w * 0.5
	var left_len := (win_c - win_half) - (-half_span)
	var left_c := -half_span + left_len * 0.5
	var right_len := half_span - (win_c + win_half)
	var right_c := (win_c + win_half) + right_len * 0.5

	var place := func(seg_len: float, seg_c: float, seg_h: float, seg_y: float):
		if seg_len <= 0.01 or seg_h <= 0.01:
			return
		if is_z:
			_make_box(parent, Vector3(seg_len, seg_h, thick), Vector3(seg_c, y_base + seg_y, wall_pos), wall_mat)
		else:
			_make_box(parent, Vector3(thick, seg_h, seg_len), Vector3(wall_pos, y_base + seg_y, seg_c), wall_mat)

	place.call(left_len, left_c, h, h * 0.5)
	place.call(right_len, right_c, h, h * 0.5)
	place.call(win_w, win_c, win_b, win_b * 0.5)
	place.call(win_w, win_c, h - win_t, win_t + (h - win_t) * 0.5)

	var w_unit := Node3D.new()
	w_unit.set_script(WindowUnitScript)
	var win_h := win_t - win_b
	var mid_y := y_base + win_b + win_h * 0.5
	if is_z:
		w_unit.position = Vector3(win_c, mid_y, wall_pos)
		if sign_dir > 0:
			w_unit.rotation.y = PI
	else:
		w_unit.position = Vector3(wall_pos, mid_y, win_c)
		w_unit.rotation.y = -PI * 0.5 if sign_dir > 0 else PI * 0.5

	parent.add_child(w_unit)
	w_unit.setup(label, side_tag, win_w, win_h, y_base, trim_mat)
	GameState.windows.append(w_unit)

func _spawn_door(parent: Node3D, hinge_pos: Vector3, rot_y_deg: float, width: float, label: String, mat: Material) -> void:
	var d := Node3D.new()
	d.set_script(DoorScript)
	d.position = hinge_pos
	d.rotation_degrees.y = rot_y_deg
	parent.add_child(d)
	d.setup(label, width, 2.4, mat)

func _make_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, with_col: bool = true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	if with_col:
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		sb.add_child(cs)
		mi.add_child(sb)
	return mi