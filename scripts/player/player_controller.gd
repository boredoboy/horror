extends CharacterBody3D

@onready var head: Node3D = $Head
@onready var cam: Camera3D = $Head/Camera3D
@onready var flashlight: SpotLight3D = $Head/Camera3D/Flashlight
@onready var interact_ray: RayCast3D = $Head/Camera3D/InteractRay
@onready var body_col: CollisionShape3D = $CollisionShape3D

var torch_mesh: Node3D
var yaw: float = 0.0
var pitch: float = 0.0
var crouching: bool = false
var flashlight_on: bool = true
var battery: float = 100.0
var stamina: float = 100.0
var exposure: float = 0.0
var panic: float = 0.0
var boards: int = 0
var in_cctv: bool = false
var spotted_timer: float = 0.0

var hiding_spot: Node = null
var pre_hide_pos: Vector3 = Vector3.ZERO
var pre_hide_yaw: float = 0.0

var current_interactable: Node = null
var bob_phase: float = 0.0
var step_dist: float = 0.0
var jumpscare_active: bool = false

func _ready() -> void:
	yaw = rotation.y
	body_col.disabled = false
	cam.make_current()
	_build_torch_prop()
	_apply_settings()
	GameState.settings_changed.connect(_apply_settings)

func _build_torch_prop() -> void:
	torch_mesh = Node3D.new()
	torch_mesh.position = Vector3(0.20, -0.18, -0.28)
	cam.add_child(torch_mesh)

	var tube := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.024; cm.bottom_radius = 0.022; cm.height = 0.18
	tube.mesh = cm
	tube.rotation.x = PI * 0.5
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.14, 0.15, 0.17)
	m.metallic = 0.7; m.roughness = 0.4
	tube.material_override = m
	torch_mesh.add_child(tube)

	var lens := MeshInstance3D.new()
	var lm := CylinderMesh.new()
	lm.top_radius = 0.032; lm.bottom_radius = 0.026; lm.height = 0.04
	lens.mesh = lm
	lens.rotation.x = PI * 0.5
	lens.position.z = -0.10
	lens.material_override = m
	torch_mesh.add_child(lens)

func _apply_settings() -> void:
	if is_instance_valid(flashlight):
		flashlight.shadow_enabled = GameState.shadows_enabled

func _input(event: InputEvent) -> void:
	if not GameState.is_running or GameState.is_paused or GameState.is_game_over or jumpscare_active:
		return
	if in_cctv:
		return

	# Клик мышью по игре автоматически возвращает захват курсора
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			get_viewport().gui_release_focus()
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return

	# Вращение камеры: при захваченном курсоре ИЛИ при зажатой ЛКМ (резерв)
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			var sens := GameState.mouse_sensitivity
			yaw -= event.relative.x * sens
			pitch = clampf(pitch - event.relative.y * sens, -1.38, 1.38)
			if hiding_spot:
				var diff := wrapf(yaw - hiding_spot.look_yaw, -PI, PI)
				diff = clampf(diff, -hiding_spot.yaw_range, hiding_spot.yaw_range)
				yaw = hiding_spot.look_yaw + diff

	if event is InputEventKey and event.pressed and not event.echo:
		var kc: Key = event.physical_keycode
		if event.is_action_pressed("flashlight") or kc == KEY_F:
			if battery > 0.0:
				flashlight_on = not flashlight_on
				AudioManager.play_sfx("flashlight_click", -2.0)
			else:
				flashlight_on = false
				AudioManager.play_sfx("flashlight_click", -8.0, 0.2)

		elif (event.is_action_pressed("crouch") or kc == KEY_C or kc == KEY_CTRL) and not hiding_spot:
			crouching = not crouching

		elif event.is_action_pressed("interact") or kc == KEY_E:
			if hiding_spot:
				exit_hiding(false)
			elif current_interactable and current_interactable.has_method("interact"):
				current_interactable.interact(self)

		elif (event.is_action_pressed("board_window") or kc == KEY_R) and not hiding_spot:
			if current_interactable and current_interactable.has_method("board_up"):
				current_interactable.board_up(self)

func enter_hiding(spot: Node) -> void:
	if hiding_spot:
		return
	pre_hide_pos = global_position
	pre_hide_yaw = yaw
	hiding_spot = spot
	crouching = false
	yaw = spot.look_yaw
	pitch = 0.0
	body_col.disabled = true
	AudioManager.play_sfx("door_creak", -4.0)

func exit_hiding(forced: bool) -> void:
	if not hiding_spot:
		return
	hiding_spot = null
	global_position = pre_hide_pos
	yaw = pre_hide_yaw
	body_col.disabled = false
	AudioManager.play_sfx("door_creak", -4.0)
	if forced:
		exposure = minf(90.0, exposure + 45.0)
		AudioManager.play_sfx("sting_spotted", -1.0)
		GameState.trigger_warning("УДУШЬЕ! Вы вырвались из укрытия с громким вздохом!")

func add_battery(amount: float) -> void:
	battery = clampf(battery + amount, 0.0, 100.0)
	AudioManager.play_sfx("pickup", -2.0)

func add_board() -> void:
	boards += 1
	AudioManager.play_sfx("pickup", -3.0, 0.15)
	GameState.trigger_warning("Подобрана доска! Подойдите к окну и нажмите [R], чтобы заколотить.")

func get_eye_position() -> Vector3:
	return cam.global_position

func get_stealth_label() -> String:
	if hiding_spot and not flashlight_on:
		return "СКРЫТ (в укрытии)"
	if spotted_timer > 0.0:
		return "ВАС ВИДЯТ!"
	if crouching:
		return "ПРИСЕД (тихо)"
	if flashlight_on:
		return "СВЕТИТЕ (заметно)"
	return "В ТЕМНОТЕ"

func trigger_jumpscare_lock() -> void:
	jumpscare_active = true
	if in_cctv:
		GameState.open_cctv(false)
	if hiding_spot:
		exit_hiding(false)

func _physics_process(delta: float) -> void:
	if not GameState.is_running or GameState.is_paused or GameState.is_game_over or jumpscare_active:
		return

	if spotted_timer > 0.0:
		spotted_timer = maxf(0.0, spotted_timer - delta)

	_update_flashlight(delta)
	_update_interact_ray()

	if in_cctv:
		return

	# Запасной поворот стрелками влево/вправо
	if Input.is_physical_key_pressed(KEY_LEFT):
		yaw += 1.9 * delta
	if Input.is_physical_key_pressed(KEY_RIGHT):
		yaw -= 1.9 * delta

	if hiding_spot:
		global_position = global_position.lerp(hiding_spot.hide_anchor.global_position, minf(1.0, delta * 10.0))
		head.position.y = lerpf(head.position.y, hiding_spot.eye_offset_y, minf(1.0, delta * 10.0))
		panic = minf(100.0, panic + delta * 6.8)
		if panic >= 100.0:
			panic = 65.0
			exit_hiding(true)
	else:
		panic = maxf(0.0, panic - delta * 17.0)
		_move_character(delta)

	rotation.y = yaw
	head.rotation.x = pitch

func _move_character(delta: float) -> void:
	var input_dir := Vector2.ZERO
	if Input.is_action_pressed("move_forward") or Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		input_dir.y -= 1.0
	if Input.is_action_pressed("move_backward") or Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		input_dir.y += 1.0
	if Input.is_action_pressed("move_left") or Input.is_physical_key_pressed(KEY_A):
		input_dir.x -= 1.0
	if Input.is_action_pressed("move_right") or Input.is_physical_key_pressed(KEY_D):
		input_dir.x += 1.0
	input_dir = input_dir.normalized()

	var moving := input_dir.length() > 0.05
	var want_sprint := Input.is_action_pressed("sprint") or Input.is_physical_key_pressed(KEY_SHIFT)
	var sprinting := moving and not crouching and want_sprint and stamina > 2.0
	if sprinting:
		stamina = maxf(0.0, stamina - delta * 24.0)
	else:
		stamina = minf(100.0, stamina + delta * 15.0)

	var speed := 2.05 if crouching else (5.6 if sprinting else 3.45)
	var move_vec := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	velocity.x = move_vec.x * speed
	velocity.z = move_vec.z * speed
	if not is_on_floor():
		velocity.y -= 16.0 * delta
	else:
		if Input.is_action_just_pressed("jump") or Input.is_physical_key_pressed(KEY_SPACE):
			velocity.y = 4.6
		else:
			velocity.y = 0.0

	move_and_slide()

	var target_h := 0.86 if crouching else 1.58
	head.position.y = lerpf(head.position.y, target_h, minf(1.0, delta * 10.0))
	if moving and is_on_floor():
		var horiz_len := Vector2(velocity.x, velocity.z).length() * delta
		bob_phase += horiz_len * 3.4
		head.position.y += sin(bob_phase) * (0.02 if crouching else 0.032)
		if torch_mesh:
			torch_mesh.position.y = -0.18 + sin(bob_phase * 2.0) * 0.012
			torch_mesh.position.x = 0.20 + cos(bob_phase) * 0.010
		step_dist += horiz_len
		if step_dist > (1.25 if crouching else 1.45):
			step_dist = 0.0
			AudioManager.play_sfx("footstep_wood", -12.0 if crouching else -5.0, 0.12)

func _update_flashlight(delta: float) -> void:
	if flashlight_on and battery > 0.0:
		battery = maxf(0.0, battery - delta * 1.05)
		var flicker := 1.0
		if battery < 18.0:
			flicker = 0.8 if randf() > 0.14 else 0.1
		flashlight.light_energy = 2.9 * flicker
		if battery <= 0.0:
			flashlight_on = false
			AudioManager.play_sfx("flashlight_click", -5.0)
			GameState.trigger_warning("Фонарик сел! Ищите запасную батарейку!")
	else:
		flashlight.light_energy = 0.0

func _update_interact_ray() -> void:
	current_interactable = null
	if hiding_spot or in_cctv:
		return
	interact_ray.force_raycast_update()
	if interact_ray.is_colliding():
		var col = interact_ray.get_collider()
		if col:
			var p := col.get_parent()
			if p and p.has_method("get_prompt"):
				current_interactable = p
			elif col.has_method("get_prompt"):
				current_interactable = col