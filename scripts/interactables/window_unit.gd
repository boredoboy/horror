extends "res://scripts/interactables/interactable.gd"

var label_name: String = "Окно"
var side_tag: String = "north"
var win_width: float = 2.6
var win_height: float = 1.6
var floor_y: float = 0.0

var curtain_closed: bool = false
var is_boarded: bool = false
var curtain_anim: float = 0.0
var occupied_by: Node = null

var curt_l: MeshInstance3D
var curt_r: MeshInstance3D
var boards_grp: Node3D
var blocker_body: StaticBody3D
var blocker_col: CollisionShape3D
var outside_marker: Marker3D
var far_marker: Marker3D

func setup(p_label: String, p_side: String, w: float, h: float, y_base: float, trim_mat: Material) -> void:
	label_name = p_label
	side_tag = p_side
	win_width = w
	win_height = h
	floor_y = y_base

	_add_part(Vector3(w + 0.18, 0.08, 0.34), Vector3(0, -h * 0.5, 0), trim_mat)
	_add_part(Vector3(0.06, h, 0.08), Vector3(0, 0, 0), trim_mat)
	_add_part(Vector3(w, 0.06, 0.08), Vector3(0, 0.1, 0), trim_mat)

	var glass := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(w, h)
	glass.mesh = pm
	glass.rotation.x = PI * 0.5
	var sm := ShaderMaterial.new()
	sm.shader = preload("res://shaders/window_rain.gdshader")
	glass.material_override = sm
	add_child(glass)

	var c_mat := StandardMaterial3D.new()
	c_mat.albedo_color = Color(0.36, 0.1, 0.12)
	c_mat.roughness = 0.92
	c_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var c_mesh := QuadMesh.new()
	c_mesh.size = Vector2(w * 0.52, h + 0.25)
	curt_l = MeshInstance3D.new()
	curt_l.mesh = c_mesh
	curt_l.material_override = c_mat
	curt_l.position = Vector3(-w * 0.5 + 0.15, 0.05, 0.18)
	curt_l.scale.x = 0.22
	add_child(curt_l)

	curt_r = MeshInstance3D.new()
	curt_r.mesh = c_mesh
	curt_r.material_override = c_mat
	curt_r.position = Vector3(w * 0.5 - 0.15, 0.05, 0.18)
	curt_r.scale.x = 0.22
	add_child(curt_r)

	# Группа заколоченных досок (скрыта до нажатия [R])
	boards_grp = Node3D.new()
	boards_grp.visible = false
	var plank_mat := AssetLibrary.get_pbr_material("brown_planks_03", Color(0.28, 0.19, 0.11))
	for cfg in [[0.32, 0.07], [-0.32, -0.09]]:
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(w + 0.24, 0.22, 0.07)
		b.mesh = bm
		b.material_override = plank_mat
		b.position = Vector3(0, cfg[0], 0.14)
		b.rotation.z = cfg[1]
		boards_grp.add_child(b)
	add_child(boards_grp)

	blocker_body = StaticBody3D.new()
	blocker_body.collision_layer = 1
	blocker_col = CollisionShape3D.new()
	var bsh := BoxShape3D.new()
	bsh.size = Vector3(w + 0.1, h + 0.1, 0.06)
	blocker_col.shape = bsh
	blocker_col.disabled = true
	blocker_body.position = Vector3(0, 0, 0.19)
	blocker_body.add_child(blocker_col)
	add_child(blocker_body)

	outside_marker = Marker3D.new()
	outside_marker.position = Vector3(0, -1.7, -1.05)
	add_child(outside_marker)

	far_marker = Marker3D.new()
	far_marker.position = Vector3(randf_range(-2.5, 2.5), -1.7, -15.5)
	add_child(far_marker)

	make_interact_area(Vector3(w, h, 0.55), Vector3(0, 0, 0.16))

func _add_part(size: Vector3, pos: Vector3, mat: Material) -> void:
	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	m.mesh = bm
	m.material_override = mat
	m.position = pos
	add_child(m)

func get_prompt(player: Node = null) -> String:
	if is_boarded:
		return "%s [ЗАКОЛОЧЕНО НАГЛУХО]" % label_name
	var s := ("[E] Открыть шторы: " if curtain_closed else "[E] Закрыть шторы: ") + label_name
	if player and player.boards > 0:
		s += "\n[R] Заколотить доской (есть: %d)" % player.boards
	return s

func interact(_player: Node) -> void:
	if is_boarded:
		return
	set_curtain(not curtain_closed)

func board_up(player: Node) -> void:
	if is_boarded or player.boards <= 0:
		return
	player.boards -= 1
	is_boarded = true
	boards_grp.visible = true
	blocker_col.disabled = false
	AudioManager.play_sfx_3d("hammer_board", global_position, 0.0)
	GameState.trigger_warning("Окно заколочено (%s)!" % label_name)

func set_curtain(closed: bool, silent: bool = false) -> void:
	curtain_closed = closed
	blocker_col.disabled = not (curtain_closed or is_boarded)
	if not silent:
		AudioManager.play_sfx_3d("curtain_slide", global_position, -2.0)

func get_outside_stand_pos() -> Vector3:
	var p := outside_marker.global_position
	p.y = floor_y
	return p

func get_far_pos() -> Vector3:
	var p := far_marker.global_position
	p.y = 0.0
	return p

func is_second_floor() -> bool:
	return floor_y > 2.0

func _process(delta: float) -> void:
	var target := 1.0 if curtain_closed else 0.0
	curtain_anim = lerpf(curtain_anim, target, minf(1.0, delta * 9.0))
	var sx := 0.22 + curtain_anim * 0.80
	var off := (win_width * 0.5 - 0.15) - curtain_anim * (win_width * 0.23)
	curt_l.scale.x = sx
	curt_r.scale.x = sx
	curt_l.position.x = -off
	curt_r.position.x = off