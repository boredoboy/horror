extends Node3D

const PlayerScene := preload("res://scenes/player/player.tscn")
const WatcherScene := preload("res://scenes/monster/watcher.tscn")
const HUDScene := preload("res://scenes/ui/hud.tscn")

const HouseBuilderScript := preload("res://scripts/world/house_builder.gd")
const FurnitureSpawnerScript := preload("res://scripts/world/furniture_spawner.gd")
const ExteriorBuilderScript := preload("res://scripts/world/exterior_builder.gd")
const HouseNavGraphScript := preload("res://scripts/ai/house_nav_graph.gd")

var world_root: Node3D
var player: Node3D
var hud: CanvasLayer
var watchers: Array = []

var thunder_light: DirectionalLight3D
var lightning_timer: float = 9.0
var thunder_delay: float = -1.0

func _ready() -> void:
	_setup_environment()
	_rebuild_world()

	hud = HUDScene.instantiate()
	add_child(hud)
	hud.start_requested.connect(_on_start_game)
	hud.restart_requested.connect(_on_restart_game)
	hud.resume_requested.connect(_on_resume_game)

func _setup_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.015, 0.022, 0.04)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.14, 0.17, 0.25)
	env.ambient_light_energy = 0.48
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color(0.02, 0.03, 0.055)
	env.fog_density = 0.05

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	thunder_light = DirectionalLight3D.new()
	thunder_light.light_color = Color(0.68, 0.82, 1.0)
	thunder_light.light_energy = 0.0
	thunder_light.rotation_degrees = Vector3(-48, -35, 0)
	add_child(thunder_light)

func _rebuild_world() -> void:
	if world_root:
		remove_child(world_root)
		world_root.queue_free()
	watchers.clear()

	world_root = Node3D.new()
	world_root.name = "WorldRoot"
	add_child(world_root)

	var house_builder := HouseBuilderScript.new()
	house_builder.name = "HouseBuilder"
	world_root.add_child(house_builder)
	house_builder.build_house(world_root)

	var furn := FurnitureSpawnerScript.new()
	furn.name = "FurnitureSpawner"
	world_root.add_child(furn)
	furn.populate(world_root)

	var ext := ExteriorBuilderScript.new()
	ext.name = "ExteriorBuilder"
	world_root.add_child(ext)
	ext.build_exterior(world_root)

	var nav := HouseNavGraphScript.new()
	nav.name = "HouseNavGraph"
	world_root.add_child(nav)
	nav.build_graph()
	GameState.nav_graph = nav

	player = PlayerScene.instantiate()
	world_root.add_child(player)
	player.global_position = Vector3(-2.5, 0.12, 4.4)
	GameState.player_ref = player

func _capture_mouse_deferred() -> void:
	if GameState.is_running and not GameState.is_paused and not GameState.is_game_over:
		get_viewport().gui_release_focus()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_start_game(diff: String) -> void:
	GameState.reset_session(diff)
	_rebuild_world()
	_spawn_watchers(3 if diff == "normal" else 4)
	call_deferred("_capture_mouse_deferred")

func _on_restart_game() -> void:
	_on_start_game(GameState.difficulty)

func _on_resume_game() -> void:
	GameState.is_paused = false
	get_tree().paused = false
	call_deferred("_capture_mouse_deferred")

func _spawn_watchers(count: int) -> void:
	for i in range(count):
		var w := WatcherScene.instantiate()
		world_root.add_child(w)
		w.setup(i)
		watchers.append(w)

func _process(delta: float) -> void:
	lightning_timer -= delta
	if lightning_timer <= 0.0:
		thunder_light.light_energy = 3.1
		lightning_timer = randf_range(10.0, 20.0)
		thunder_delay = randf_range(0.35, 1.0)
	if thunder_light.light_energy > 0.0:
		thunder_light.light_energy = maxf(0.0, thunder_light.light_energy - delta * 9.0)
	if thunder_delay > 0.0:
		thunder_delay -= delta
		if thunder_delay <= 0.0:
			AudioManager.play_sfx("thunder", -4.0)

	if GameState.floodlight_cooldown > 0.0:
		GameState.floodlight_cooldown = maxf(0.0, GameState.floodlight_cooldown - delta)
	for feed in GameState.cctv_feeds:
		if feed["flash_timer"] > 0.0:
			feed["flash_timer"] -= delta
			if feed["flash_timer"] <= 0.0:
				feed["light"].light_energy = 0.0

	if not GameState.is_running or GameState.is_paused or GameState.is_game_over:
		return

	GameState.elapsed_seconds += delta
	if GameState.elapsed_seconds >= GameState.night_duration:
		GameState.finish_game(true, "Рассвет наступил. Вы пережили эту ночь в двухэтажном доме!")