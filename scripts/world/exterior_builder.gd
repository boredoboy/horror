extends Node

var rain_particles: GPUParticles3D

func build_exterior(parent: Node3D) -> void:
	var ext := Node3D.new()
	ext.name = "Exterior"
	parent.add_child(ext)

	# Ночная земля вокруг дома с реальной текстурой forest_ground_04
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(110, 110)
	ground.mesh = pm
	ground.position.y = -0.02
	ground.material_override = AssetLibrary.get_pbr_material("forest_ground_04", Color(0.06, 0.08, 0.06), Vector2(18, 18), 1.0)
	ext.add_child(ground)

	# 42 мрачных дерева по периметру
	var trunk_mat := StandardMaterial3D.new()
	trunk_mat.albedo_color = Color(0.11, 0.08, 0.06)
	trunk_mat.roughness = 1.0
	var crown_mat := StandardMaterial3D.new()
	crown_mat.albedo_color = Color(0.04, 0.08, 0.05)
	crown_mat.roughness = 0.95

	for i in range(42):
		var angle := (float(i) / 42.0) * TAU + randf_range(-0.1, 0.1)
		var dist := randf_range(11.5, 28.0)
		var tx := cos(angle) * dist
		var tz := sin(angle) * dist
		var h := randf_range(5.5, 10.5)

		var tree := Node3D.new()
		tree.position = Vector3(tx, 0, tz)
		ext.add_child(tree)

		var trunk := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.14; cm.bottom_radius = 0.28; cm.height = h
		trunk.mesh = cm
		trunk.position.y = h * 0.5
		trunk.material_override = trunk_mat
		tree.add_child(trunk)

		for c in range(3):
			var cone := MeshInstance3D.new()
			var c_mesh := CylinderMesh.new()
			c_mesh.top_radius = 0.05; c_mesh.bottom_radius = 1.7 - c * 0.35; c_mesh.height = 2.6
			cone.mesh = c_mesh
			cone.position.y = h * 0.5 + c * 1.4
			cone.material_override = crown_mat
			tree.add_child(cone)

	# 4 уличные камеры CCTV + реальные модели security_light + прожекторы
	var cam_configs := [
		["CAM 01 — Северный двор", "north", Vector3(-5.8, 5.4, -7.45), Vector3(-1.5, 1.3, -9.8)],
		["CAM 02 — Восточный сад", "east", Vector3(8.45, 5.4, -5.8), Vector3(9.6, 1.6, 0.4)],
		["CAM 03 — Южное крыльцо", "south", Vector3(6.8, 5.4, 7.45), Vector3(1.5, 1.4, 9.2)],
		["CAM 04 — Западная сторона", "west", Vector3(-8.45, 5.4, 6.2), Vector3(-9.6, 1.4, 2.2)],
	]
	for cfg in cam_configs:
		_add_cctv_station(ext, cfg[0], cfg[1], cfg[2], cfg[3])

	_create_rain(ext)

func _add_cctv_station(parent: Node3D, cam_name: String, side_tag: String, cam_pos: Vector3, look_target: Vector3) -> void:
	AssetLibrary.instantiate_model_fit("security_light", Vector3(0.45, 0.35, 0.45), parent, cam_pos, 0.0, false)

	var vp := SubViewport.new()
	vp.size = Vector2i(512, 320)
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	parent.add_child(vp)

	var cam := Camera3D.new()
	cam.fov = 82.0
	cam.far = 45.0
	vp.add_child(cam)
	cam.global_position = cam_pos
	cam.look_at(look_target, Vector3.UP)

	# Инфракрасная слабая подсветка камеры (только для обзора двора)
	var ir := SpotLight3D.new()
	ir.light_color = Color(0.55, 0.72, 0.65)
	ir.light_energy = 0.9
	ir.spot_range = 20.0
	ir.spot_angle = 52.0
	cam.add_child(ir)

	# Мощный прожектор-вспышка отпугивания
	var flood := SpotLight3D.new()
	flood.light_color = Color(0.95, 0.98, 1.0)
	flood.light_energy = 0.0
	flood.spot_range = 28.0
	flood.spot_angle = 62.0
	cam.add_child(flood)

	GameState.cctv_feeds.append({
		"name": cam_name,
		"side_tag": side_tag,
		"viewport": vp,
		"light": flood,
		"flash_timer": 0.0
	})

func _create_rain(parent: Node3D) -> void:
	var gp := GPUParticles3D.new()
	gp.amount = 1400
	gp.lifetime = 1.3
	gp.visibility_aabb = AABB(Vector3(-24, -2, -24), Vector3(48, 18, 48))

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(22, 0.5, 22)
	pm.direction = Vector3(0.08, -1, 0.05)
	pm.spread = 3.0
	pm.initial_velocity_min = 14.0
	pm.initial_velocity_max = 18.0
	gp.process_material = pm

	var drop := BoxMesh.new()
	drop.size = Vector3(0.025, 0.55, 0.025)
	var d_mat := StandardMaterial3D.new()
	d_mat.albedo_color = Color(0.55, 0.68, 0.85, 0.38)
	d_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	d_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	drop.material = d_mat
	gp.draw_pass_1 = drop

	gp.position = Vector3(0, 12.5, 0)
	parent.add_child(gp)
	rain_particles = gp