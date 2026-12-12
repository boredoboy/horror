extends Node

var material_cache: Dictionary = {}

func get_pbr_material(tex_id: String, fallback_color: Color, uv_scale: Vector2 = Vector2.ONE, roughness: float = 0.85) -> StandardMaterial3D:
	var key := "%s_%s_%s" % [tex_id, str(fallback_color), str(uv_scale)]
	if material_cache.has(key):
		return material_cache[key]

	var mat := StandardMaterial3D.new()
	mat.albedo_color = fallback_color
	mat.roughness = roughness
	mat.uv1_scale = Vector3(uv_scale.x, uv_scale.y, 1.0)

	var base_dir := "res://assets/textures/%s" % tex_id
	var diff_path := "%s/diffuse.jpg" % base_dir
	var norm_path := "%s/normal.jpg" % base_dir
	var rough_path := "%s/roughness.jpg" % base_dir

	if ResourceLoader.exists(diff_path):
		mat.albedo_texture = load(diff_path)
		mat.albedo_color = Color.WHITE
	if ResourceLoader.exists(norm_path):
		mat.normal_enabled = true
		mat.normal_texture = load(norm_path)
	if ResourceLoader.exists(rough_path):
		mat.roughness_texture = load(rough_path)

	material_cache[key] = mat
	return mat

func instantiate_model_fit(model_id: String, target_size: Vector3, parent: Node3D, pos: Vector3, rot_y_deg: float = 0.0, add_collision: bool = true, hang_from_top: bool = false) -> Node3D:
	var gltf_path := "res://assets/models/%s/%s.gltf" % [model_id, model_id]
	var container := Node3D.new()
	container.name = model_id
	container.position = pos
	container.rotation_degrees.y = rot_y_deg
	parent.add_child(container)

	if ResourceLoader.exists(gltf_path):
		var packed := load(gltf_path) as PackedScene
		if packed:
			var inst := packed.instantiate()
			container.add_child(inst)
			var aabb := _compute_aabb(inst)
			if aabb.size.length() > 0.01:
				var sx := target_size.x / maxf(aabb.size.x, 0.01)
				var sy := target_size.y / maxf(aabb.size.y, 0.01)
				var sz := target_size.z / maxf(aabb.size.z, 0.01)
				var uni := minf(sx, minf(sy, sz))
				inst.scale = Vector3(uni, uni, uni)
				var center_x := (aabb.position.x + aabb.size.x * 0.5) * uni
				var center_z := (aabb.position.z + aabb.size.z * 0.5) * uni
				var y_anchor := ((aabb.position.y + aabb.size.y) * uni) if hang_from_top else (aabb.position.y * uni)
				inst.position = Vector3(-center_x, -y_anchor, -center_z)
			if add_collision:
				_add_box_collider(container, target_size, hang_from_top)
			return container

	var box := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = target_size
	box.mesh = bm
	box.position.y = (-target_size.y * 0.5) if hang_from_top else (target_size.y * 0.5)
	box.material_override = get_pbr_material("dark_paneled_wood", Color(0.24, 0.15, 0.1))
	container.add_child(box)
	if add_collision:
		_add_box_collider(container, target_size, hang_from_top)
	return container

func _add_box_collider(parent: Node3D, size: Vector3, hang_from_top: bool) -> void:
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	cs.position.y = (-size.y * 0.5) if hang_from_top else (size.y * 0.5)
	sb.add_child(cs)
	parent.add_child(sb)

func _compute_aabb(node: Node3D) -> AABB:
	var combined := AABB()
	var has_any := false
	for child in node.get_children():
		if child is MeshInstance3D and child.mesh:
			var a: AABB = child.transform * child.mesh.get_aabb()
			combined = a if not has_any else combined.merge(a)
			has_any = true
		if child is Node3D and child.get_child_count() > 0:
			var sub := _compute_aabb(child)
			if sub.size.length() > 0.001:
				var a2: AABB = child.transform * sub
				combined = a2 if not has_any else combined.merge(a2)
				has_any = true
	return combined