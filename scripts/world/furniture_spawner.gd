extends Node

const HidingSpotScript := preload("res://scripts/interactables/hiding_spot.gd")
const BreakerBoxScript := preload("res://scripts/interactables/breaker_box.gd")
const BatteryPickupScript := preload("res://scripts/interactables/battery_pickup.gd")
const BoardPickupScript := preload("res://scripts/interactables/board_pickup.gd")
const LoreNoteScript := preload("res://scripts/interactables/lore_note.gd")
const SecurityMonitorScript := preload("res://scripts/interactables/security_monitor.gd")

func populate(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "FurnitureAndProps"
	parent.add_child(root)

	var y2 := 3.52

	# ===== 1-Й ЭТАЖ =====
	AssetLibrary.instantiate_model_fit("side_table_01", Vector3(0.7, 0.75, 0.7), root, Vector3(-4.5, 0.0, 5.9), 0.0, true)
	AssetLibrary.instantiate_model_fit("wooden_axe_02", Vector3(0.35, 0.92, 0.18), root, Vector3(-3.3, 0.0, 6.62), -14.0, false)
	AssetLibrary.instantiate_model_fit("wooden_ladder", Vector3(0.65, 1.85, 0.85), root, Vector3(0.9, 0.0, 5.8), 160.0, true)
	AssetLibrary.instantiate_model_fit("hanging_picture_frame_02", Vector3(0.85, 1.05, 0.1), root, Vector3(-0.3, 1.85, 1.66), 180.0, false)

	AssetLibrary.instantiate_model_fit("power_box_01", Vector3(0.55, 0.75, 0.18), root, Vector3(-0.3, 1.02, 6.76), 180.0, false)
	var breaker := Node3D.new()
	breaker.set_script(BreakerBoxScript)
	breaker.position = Vector3(-0.3, 1.38, 6.72)
	breaker.rotation_degrees.y = 180.0
	root.add_child(breaker)
	breaker.setup()

	_spawn_hiding_spot(root, "Спрятаться в чулане", Vector3(-4.2, 0.0, 0.6), 90.0, 0.65)
	AssetLibrary.instantiate_model_fit("modern_wooden_cabinet", Vector3(1.1, 2.2, 1.5), root, Vector3(-4.2, 0.0, 0.6), 90.0, true)

	AssetLibrary.instantiate_model_fit("Sofa_01", Vector3(2.25, 1.12, 1.05), root, Vector3(-1.4, 0.0, -4.6), 0.0, true)
	AssetLibrary.instantiate_model_fit("CoffeeTable_01", Vector3(1.35, 0.52, 0.85), root, Vector3(-1.4, 0.0, -2.9), 0.0, true)
	AssetLibrary.instantiate_model_fit("ArmChair_01", Vector3(1.0, 1.1, 0.95), root, Vector3(-3.3, 0.0, -3.5), 45.0, true)
	AssetLibrary.instantiate_model_fit("wooden_display_shelves_01", Vector3(1.5, 2.05, 0.55), root, Vector3(0.8, 0.0, -6.3), 0.0, true)
	AssetLibrary.instantiate_model_fit("mantel_clock_01", Vector3(0.45, 0.38, 0.25), root, Vector3(-1.4, 0.52, -2.9), 0.0, false)
	AssetLibrary.instantiate_model_fit("fancy_picture_frame_02", Vector3(1.15, 0.9, 0.1), root, Vector3(-4.2, 1.85, -6.82), 0.0, false)

	AssetLibrary.instantiate_model_fit("dining_table", Vector3(2.35, 0.88, 1.42), root, Vector3(4.8, 0.0, -2.5), 0.0, true)
	AssetLibrary.instantiate_model_fit("painted_wooden_chair_01", Vector3(0.55, 0.95, 0.55), root, Vector3(3.4, 0.0, -2.5), 90.0, true)
	AssetLibrary.instantiate_model_fit("painted_wooden_chair_01", Vector3(0.55, 0.95, 0.55), root, Vector3(6.2, 0.0, -2.5), -90.0, true)
	AssetLibrary.instantiate_model_fit("wooden_bowl_01", Vector3(0.32, 0.14, 0.32), root, Vector3(4.9, 0.88, -2.4), 0.0, false)
	AssetLibrary.instantiate_model_fit("wooden_candlestick", Vector3(0.18, 0.35, 0.18), root, Vector3(4.4, 0.88, -2.6), 0.0, false)
	_spawn_candle_flame(root, Vector3(4.4, 1.24, -2.6))
	AssetLibrary.instantiate_model_fit("WoodenTable_03", Vector3(1.75, 1.05, 0.65), root, Vector3(6.8, 0.0, 2.8), -90.0, true)

	var table_spot := Node3D.new()
	table_spot.set_script(HidingSpotScript)
	table_spot.position = Vector3(4.8, 0.0, -2.5)
	root.add_child(table_spot)
	table_spot.setup("Залезть под обеденный стол", Vector3(0, 0.05, 0), 0.48, 0.0, 1.35)

	# ===== 2-Й ЭТАЖ =====
	AssetLibrary.instantiate_model_fit("fancy_picture_frame_02", Vector3(1.1, 0.85, 0.1), root, Vector3(-0.2, y2 + 1.85, -6.82), 0.0, false)
	AssetLibrary.instantiate_model_fit("GothicBed_01", Vector3(2.1, 1.55, 2.4), root, Vector3(3.6, y2, -5.3), 0.0, true)
	_spawn_hiding_spot(root, "Спрятаться в готическом шкафу", Vector3(6.8, y2, -5.8), 180.0, 0.65)
	AssetLibrary.instantiate_model_fit("GothicCabinet_01", Vector3(1.5, 2.35, 0.95), root, Vector3(6.8, y2, -5.8), 0.0, true)
	AssetLibrary.instantiate_model_fit("GothicCommode_01", Vector3(1.4, 1.05, 0.65), root, Vector3(1.6, y2, -1.0), 180.0, true)
	AssetLibrary.instantiate_model_fit("wooden_candlestick", Vector3(0.18, 0.35, 0.18), root, Vector3(1.6, y2 + 1.05, -1.0), 0.0, false)
	_spawn_candle_flame(root, Vector3(1.6, y2 + 1.41, -1.0))

	AssetLibrary.instantiate_model_fit("WoodenTable_03", Vector3(1.65, 0.88, 0.85), root, Vector3(3.0, y2, 5.7), 180.0, true)
	AssetLibrary.instantiate_model_fit("desk_lamp_arm_01", Vector3(0.45, 0.55, 0.45), root, Vector3(2.4, y2 + 0.88, 5.7), 140.0, false)
	_spawn_candle_flame(root, Vector3(2.45, y2 + 1.25, 5.65), 0.7)
	AssetLibrary.instantiate_model_fit("vintage_video_camera", Vector3(0.35, 0.32, 0.35), root, Vector3(3.65, y2 + 0.88, 5.75), -150.0, false)
	AssetLibrary.instantiate_model_fit("painted_wooden_nightstand", Vector3(0.7, 0.78, 0.65), root, Vector3(1.3, y2, 5.9), 180.0, true)
	AssetLibrary.instantiate_model_fit("ArmChair_01", Vector3(1.05, 1.1, 1.0), root, Vector3(3.0, y2, 4.4), 0.0, true)
	AssetLibrary.instantiate_model_fit("wooden_display_shelves_01", Vector3(1.6, 2.1, 0.55), root, Vector3(4.5, y2, 0.48), 0.0, true)

	var monitor := Node3D.new()
	monitor.set_script(SecurityMonitorScript)
	monitor.position = Vector3(3.0, y2 + 0.88, 5.7)
	monitor.rotation_degrees.y = 180.0
	root.add_child(monitor)
	monitor.setup()

	var bat_pts := [
		Vector3(-1.4, 0.54, -2.6),
		Vector3(5.3, 0.90, -2.5),
		Vector3(-4.5, 0.76, 5.9),
		Vector3(1.6, y2 + 1.07, -1.0),
		Vector3(1.3, y2 + 0.80, 5.9),
	]
	for bp in bat_pts:
		var bat := Node3D.new()
		bat.set_script(BatteryPickupScript)
		bat.position = bp
		root.add_child(bat)
		bat.setup()

	var board_pts := [
		Vector3(0.4, 0.05, 5.8),
		Vector3(6.8, 1.07, 2.8),
		Vector3(-3.8, y2 + 0.05, -5.0),
		Vector3(6.2, y2 + 0.05, 4.5),
	]
	for bpt in board_pts:
		var brd := Node3D.new()
		brd.set_script(BoardPickupScript)
		brd.position = bpt
		root.add_child(brd)
		brd.setup()

	var notes := [
		[Vector3(-4.5, 0.76, 6.1), "Дневник сторожа #1", "Окна на первом этаже нельзя оставлять без присмотра. Если они ещё далеко в деревьях — бей туда лучом фонаря."],
		[Vector3(4.5, 0.90, -2.2), "Записка на столе", "Как только чьё-то лицо прижимается к стеклу — ГАСИ ФОНАРИК. Свет приводит их в бешенство."],
		[Vector3(-2.8, y2 + 0.04, -5.8), "Обрывок страницы", "Я думал, второй этаж безопасен... Но сегодня ночью услышал, как чьи-то когти скребутся по стене прямо к окну спальни."],
		[Vector3(1.6, y2 + 1.07, -0.85), "Про камеры CCTV", "В кабинете 2-го этажа стоит монитор наружных камер. Нажми [E], чтобы осмотреть двор, и [Q] / [Пробел] для уличной вспышки!"],
		[Vector3(2.4, y2 + 0.90, 5.8), "Последняя запись", "Собирай доски по дому и жми [R] у самых опасных окон, чтобы заколотить их наглухо. Выдержи до 06:00."]
	]
	for n in notes:
		var note := Node3D.new()
		note.set_script(LoreNoteScript)
		note.position = n[0]
		root.add_child(note)
		note.setup(n[1], n[2])

func _spawn_candle_flame(parent: Node3D, pos: Vector3, energy: float = 0.55) -> void:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = Color(1.0, 0.65, 0.25)
	l.light_energy = energy
	l.omni_range = 4.2
	parent.add_child(l)

	var fl := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.025
	fl.mesh = sm
	fl.position = pos
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(1.0, 0.78, 0.32)
	fm.emission_enabled = true
	fm.emission = Color(1.0, 0.68, 0.20)
	fm.emission_energy_multiplier = 3.0
	fl.material_override = fm
	parent.add_child(fl)

func _spawn_hiding_spot(parent: Node3D, label: String, pos: Vector3, rot_deg: float, yaw_rng: float) -> void:
	var spot := Node3D.new()
	spot.set_script(HidingSpotScript)
	spot.position = pos
	parent.add_child(spot)
	spot.setup(label, Vector3.ZERO, 1.48, deg_to_rad(rot_deg), yaw_rng)