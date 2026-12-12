extends Node3D

enum State { ROAM, APPROACH, CLIMB, WATCH, HUNT_INSIDE, RETREAT }

var watcher_id: int = 0
var state: int = State.ROAM
var timer: float = 3.0
var target_win: Node = null
var flash_stun: float = 0.0
var curtain_stress: float = 0.0
var red_scan: bool = false
var tap_timer: float = 1.5
var hunt_path: PackedVector3Array = PackedVector3Array()
var hunt_idx: int = 0

var head_pivot: Node3D
var eye_l: MeshInstance3D
var eye_r: MeshInstance3D
var eye_glow: OmniLight3D
var arm_l: Node3D
var arm_r: Node3D
var eye_mat: StandardMaterial3D

func setup(p_id: int) -> void:
	watcher_id = p_id
	timer = 2.0 + p_id * 3.5
	_build_visual()
	visible = false
	GameState.floodlight_triggered.connect(_on_floodlight)

func _on_floodlight(side_tag: String) -> void:
	if target_win and target_win.side_tag == side_tag and state in [State.APPROACH, State.CLIMB, State.WATCH]:
		AudioManager.play_sfx("sting_spotted", -3.0)
		target_win.occupied_by = null
		state = State.RETREAT
		timer = 4.0
		GameState.trigger_warning("Уличный прожектор спугнул Наблюдателя!")

func _build_visual() -> void:
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.06, 0.07, 0.09)
	skin.roughness = 0.92

	var pale := StandardMaterial3D.new()
	pale.albedo_color = Color(0.46, 0.49, 0.54)
	pale.roughness = 0.8

	eye_mat = StandardMaterial3D.new()
	eye_mat.albedo_color = Color(1.0, 0.88, 0.52)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(1.0, 0.88, 0.52)
	eye_mat.emission_energy_multiplier = 3.2

	var torso := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.22; tm.bottom_radius = 0.15; tm.height = 1.4
	torso.mesh = tm
	torso.position.y = 1.15
	torso.material_override = skin
	add_child(torso)

	for sx in [-0.11, 0.11]:
		var leg := MeshInstance3D.new()
		var lm := CylinderMesh.new()
		lm.top_radius = 0.06; lm.bottom_radius = 0.045; lm.height = 0.9
		leg.mesh = lm
		leg.position = Vector3(sx, 0.45, 0)
		leg.material_override = skin
		add_child(leg)

	head_pivot = Node3D.new()
	head_pivot.position = Vector3(0, 1.92, 0.04)
	add_child(head_pivot)

	var skull := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.22
	skull.mesh = sm
	skull.scale = Vector3(0.84, 1.25, 0.92)
	skull.material_override = pale
	head_pivot.add_child(skull)

	var mouth := MeshInstance3D.new()
	var mm := BoxMesh.new()
	mm.size = Vector3(0.18, 0.09, 0.06)
	mouth.mesh = mm
	mouth.position = Vector3(0, -0.1, 0.18)
	var black := StandardMaterial3D.new()
	black.albedo_color = Color(0.02, 0.02, 0.03)
	mouth.material_override = black
	head_pivot.add_child(mouth)

	var eg := SphereMesh.new()
	eg.radius = 0.034
	eye_l = MeshInstance3D.new()
	eye_l.mesh = eg; eye_l.material_override = eye_mat; eye_l.position = Vector3(-0.075, 0.04, 0.19)
	head_pivot.add_child(eye_l)

	eye_r = MeshInstance3D.new()
	eye_r.mesh = eg; eye_r.material_override = eye_mat; eye_r.position = Vector3(0.075, 0.04, 0.19)
	head_pivot.add_child(eye_r)

	eye_glow = OmniLight3D.new()
	eye_glow.light_color = Color(1.0, 0.88, 0.52)
	eye_glow.light_energy = 0.5
	eye_glow.omni_range = 5.5
	eye_glow.position = Vector3(0, 0.04, 0.3)
	head_pivot.add_child(eye_glow)

	arm_l = _make_arm(-1, skin, pale)
	arm_r = _make_arm(1, skin, pale)
	add_child(arm_l)
	add_child(arm_r)

func _make_arm(side: int, skin: Material, pale: Material) -> Node3D:
	var p := Node3D.new()
	p.position = Vector3(side * 0.26, 1.72, 0.04)
	var cyl := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.045; cm.bottom_radius = 0.03; cm.height = 1.0
	cyl.mesh = cm
	cyl.position.y = -0.48
	cyl.material_override = skin
	p.add_child(cyl)
	for c in range(-1, 2):
		var claw := MeshInstance3D.new()
		var clm := CylinderMesh.new()
		clm.top_radius = 0.014; clm.bottom_radius = 0.002; clm.height = 0.22
		claw.mesh = clm
		claw.position = Vector3(c * 0.025, -1.04, 0.02)
		claw.material_override = pale
		p.add_child(claw)
	return p

func _safe_look_at(node: Node3D, target: Vector3) -> void:
	var d := target - node.global_position
	if Vector2(d.x, d.z).length_squared() > 0.0004:
		node.look_at(target, Vector3.UP)

func _set_eye_color(c: Color, energy: float) -> void:
	eye_mat.albedo_color = c
	eye_mat.emission = c
	eye_glow.light_color = c
	eye_glow.light_energy = energy

func _can_see_player(player: Node3D) -> bool:
	if player.hiding_spot and not player.flashlight_on:
		return false
	var from := head_pivot.global_position
	var to: Vector3 = player.get_eye_position()
	var q := PhysicsRayQueryParameters3D.create(from, to, 1)
	var res := get_world_3d().direct_space_state.intersect_ray(q)
	return res.is_empty()

func _process(delta: float) -> void:
	if not GameState.is_running or GameState.is_paused or GameState.is_game_over:
		return
	var player := GameState.player_ref
	if not player or player.jumpscare_active:
		return

	var progress: float = clampf(GameState.elapsed_seconds / GameState.night_duration, 0.0, 1.0)
	var is_nm := (GameState.difficulty == "nightmare")
	var speed_mult := (1.28 if is_nm else 1.0) * (1.0 + progress * 0.35)
	timer -= delta

	match state:
		State.ROAM:
			visible = false
			if timer <= 0.0 and not GameState.windows.is_empty():
				var free := GameState.windows.filter(func(w): return w.occupied_by == null and not w.is_boarded)
				if free.is_empty():
					free = GameState.windows.filter(func(w): return w.occupied_by == null)
				if not free.is_empty():
					target_win = free[randi() % free.size()]
					target_win.occupied_by = self
					global_position = target_win.get_far_pos()
					flash_stun = 0.0
					curtain_stress = 0.0
					red_scan = false
					visible = true
					_set_eye_color(Color(1.0, 0.88, 0.52), 0.35)
					state = State.APPROACH
				else:
					timer = 2.0

		State.APPROACH:
			var stand := target_win.get_outside_stand_pos()
			var ground_target := Vector3(stand.x, 0.0, stand.z)
			var dist := global_position.distance_to(ground_target)
			var dir := (ground_target - global_position).normalized()
			global_position += dir * (1.65 * speed_mult * delta)
			_safe_look_at(self, ground_target)

			var t := Time.get_ticks_msec() * 0.005
			head_pivot.rotation.z = sin(t * 0.7) * 0.22
			arm_l.rotation.x = sin(t) * 0.35
			arm_r.rotation.x = -sin(t) * 0.35

			if player.flashlight_on and not target_win.curtain_closed and not target_win.is_boarded and dist > 3.5:
				var to_m := (head_pivot.global_position - player.get_eye_position()).normalized()
				var fwd: Vector3 = -player.cam.global_transform.basis.z
				if fwd.angle_to(to_m) < 0.30 and _can_see_player(player):
					flash_stun += delta
					if flash_stun > 1.2:
						AudioManager.play_sfx("sting_spotted", -4.0)
						GameState.trigger_subtitle("[Вы спугнули тень лучом фонарика!]")
						target_win.occupied_by = null
						state = State.RETREAT
						timer = 3.2
						return

			if dist < 0.28:
				if target_win.is_second_floor():
					GameState.trigger_subtitle("[Скрежет когтей по стене к окну: %s...]" % target_win.label_name)
					state = State.CLIMB
				else:
					_begin_watch(progress, is_nm)

		State.CLIMB:
			var stand := target_win.get_outside_stand_pos()
			global_position.x = stand.x
			global_position.z = stand.z
			global_position.y = move_toward(global_position.y, stand.y, 1.8 * speed_mult * delta)
			_safe_look_at(self, Vector3(0, global_position.y, 0))
			var twitch := sin(Time.get_ticks_msec() * 0.02) * 0.45
			arm_l.rotation.x = -1.6 + twitch
			arm_r.rotation.x = -1.6 - twitch
			if absf(global_position.y - stand.y) < 0.06:
				_begin_watch(progress, is_nm)

		State.WATCH:
			var stand := target_win.get_outside_stand_pos()
			global_position = stand
			_safe_look_at(self, Vector3(0, stand.y, 0))
			_safe_look_at(head_pivot, player.get_eye_position())
			head_pivot.rotation.z = sin(Time.get_ticks_msec() * 0.002 + watcher_id) * 0.16
			arm_l.rotation.x = -1.25
			arm_r.rotation.x = -1.32

			tap_timer -= delta
			if tap_timer <= 0.0:
				AudioManager.play_sfx_3d("glass_tap", target_win.global_position, -2.0)
				GameState.trigger_subtitle("[Стук в стекло: %s]" % target_win.label_name)
				tap_timer = randf_range(2.2, 3.8)

			if target_win.is_boarded:
				_set_eye_color(Color(1.0, 0.88, 0.52), 0.3)
				if timer <= 0.0:
					target_win.occupied_by = null
					state = State.RETREAT
					timer = 3.5
				return

			var sees := _can_see_player(player)
			if sees:
				player.spotted_timer = 0.25
				_set_eye_color(Color(1.0, 0.1, 0.1), 1.8)
				var rate: float = 40.0 if player.flashlight_on else 20.0
				if red_scan: rate *= 1.35
				if not GameState.power_on: rate *= 1.25
				if player.exposure < 10.0:
					AudioManager.play_sfx("sting_spotted", -3.0)
				player.exposure = minf(100.0, player.exposure + rate * delta)
				if player.exposure >= 100.0:
					_catch_player(player, "Наблюдатель заметил вас в окне (%s)!" % target_win.label_name)
					return
			else:
				var col := Color(1.0, 0.18, 0.18) if red_scan else Color(1.0, 0.88, 0.52)
				_set_eye_color(col, 0.9 if red_scan else 0.45)

				if target_win.curtain_closed:
					curtain_stress += delta * (1.25 if is_nm else 1.0)
					if curtain_stress > (7.5 if red_scan else 10.5):
						target_win.set_curtain(false)
						curtain_stress = 0.0
						AudioManager.play_sfx("sting_spotted", -2.0)
						GameState.trigger_warning("Монстр сдёрнул шторы: %s!" % target_win.label_name)

			if timer <= 0.0 and not sees:
				if progress > 0.30 and GameState.power_on and randf() < (0.28 if is_nm else 0.16):
					GameState.set_power(false)
				if progress > 0.38 and red_scan and randf() < (0.34 if is_nm else 0.22):
					_start_breach(player)
				else:
					target_win.occupied_by = null
					state = State.RETREAT
					timer = 3.5

		State.HUNT_INSIDE:
			_set_eye_color(Color(1.0, 0.08, 0.08), 1.6)
			if hunt_idx < hunt_path.size():
				var wp := hunt_path[hunt_idx]
				var dir := (wp - global_position)
				if dir.length() < 0.35:
					hunt_idx += 1
				else:
					global_position += dir.normalized() * (2.6 * speed_mult * delta)
					_safe_look_at(self, Vector3(wp.x, global_position.y, wp.z))
			else:
				target_win.occupied_by = null
				state = State.RETREAT
				timer = 3.5

			if _can_see_player(player) and global_position.distance_to(player.global_position) < 9.0:
				player.spotted_timer = 0.25
				player.exposure = minf(100.0, player.exposure + 55.0 * delta)
				if player.exposure >= 100.0 or global_position.distance_to(player.global_position) < 1.35:
					_catch_player(player, "Тень прорвалась в дом и настигла вас в коридоре!")

		State.RETREAT:
			var far := target_win.get_far_pos()
			global_position.y = move_toward(global_position.y, 0.0, 3.0 * delta)
			var d := (far - global_position)
			d.y = 0
			if d.length() > 0.2:
				global_position += d.normalized() * (3.5 * delta)
				_safe_look_at(self, Vector3(far.x, global_position.y, far.z))
			if timer <= 0.0:
				state = State.ROAM
				timer = randf_range(3.0, 6.5) if not is_nm else randf_range(1.8, 4.2)

func _begin_watch(progress: float, is_nm: bool) -> void:
	state = State.WATCH
	timer = 5.0 if target_win.is_boarded else randf_range(9.0, 13.5)
	tap_timer = 1.0
	red_scan = (progress > 0.20 and randf() < (0.50 if is_nm else 0.32))
	AudioManager.play_sfx_3d("glass_tap", target_win.global_position, -1.0)
	GameState.trigger_subtitle("[Кто-то подошёл к окну: %s]" % target_win.label_name)

func _start_breach(player: Node3D) -> void:
	if target_win.is_boarded:
		target_win.occupied_by = null
		state = State.RETREAT
		timer = 3.5
		return
	state = State.HUNT_INSIDE
	AudioManager.play_sfx_3d("glass_break", target_win.global_position, 1.0)
	GameState.trigger_warning("ОКНО ВЫБИТО (%s)! МОНСТР ВНУТРИ ДОМА! ПРЯЧЬТЕСЬ!" % target_win.label_name)
	var entry_id := GameState.nav_graph.astar.get_closest_point(target_win.global_position)
	global_position = GameState.nav_graph.astar.get_point_position(entry_id)
	hunt_path = GameState.nav_graph.get_path_between(global_position, player.global_position)
	hunt_idx = 0

func _catch_player(player: Node3D, reason: String) -> void:
	player.trigger_jumpscare_lock()
	AudioManager.play_sfx("jumpscare", 2.0, 0.0)
	var fwd: Vector3 = -player.cam.global_transform.basis.z
	global_position = player.get_eye_position() + fwd * 0.72 - Vector3(0, 1.78, 0)
	_safe_look_at(self, Vector3(player.global_position.x, global_position.y, player.global_position.z))
	_set_eye_color(Color(1.0, 0.0, 0.0), 3.8)
	await get_tree().create_timer(1.15).timeout
	GameState.finish_game(false, reason)