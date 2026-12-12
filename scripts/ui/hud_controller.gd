extends CanvasLayer

signal start_requested(difficulty: String)
signal restart_requested()
signal resume_requested()

var selected_diff: String = "normal"
var active_cam_idx: int = 0
var cctv_open: bool = false

var vignette_rect: ColorRect
var vig_mat: ShaderMaterial
var clock_lbl: Label
var stats_lbl: Label
var stealth_lbl: Label
var cursor_hint_lbl: Label
var sub_lbl: Label
var bat_bar: ProgressBar
var stam_bar: ProgressBar
var panic_bar: ProgressBar
var panic_box: VBoxContainer
var prompt_lbl: Label
var warn_lbl: Label
var hide_hint_lbl: Label
var crosshair: ColorRect

var cctv_panel: PanelContainer
var cctv_tex_rect: TextureRect
var cctv_title_lbl: Label
var cctv_flash_btn: Button

var start_panel: PanelContainer
var pause_panel: PanelContainer
var end_panel: PanelContainer
var note_panel: PanelContainer
var note_title_lbl: Label
var note_body_lbl: Label
var end_title_lbl: Label
var end_reason_lbl: Label
var warn_timer: float = 0.0
var sub_timer: float = 0.0

func _ready() -> void:
	_build_ui()
	GameState.warning_triggered.connect(_on_warning)
	GameState.subtitle_triggered.connect(_on_subtitle)
	GameState.note_collected.connect(_on_note_collected)
	GameState.game_ended.connect(_on_game_ended)
	GameState.cctv_toggled.connect(_on_cctv_toggled)

func _build_ui() -> void:
	vignette_rect = ColorRect.new()
	vignette_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	vignette_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vig_mat = ShaderMaterial.new()
	vig_mat.shader = preload("res://shaders/horror_vignette.gdshader")
	vignette_rect.material = vig_mat
	add_child(vignette_rect)

	var tl := VBoxContainer.new()
	tl.position = Vector2(24, 20)
	tl.custom_minimum_size = Vector2(250, 0)
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tl)

	var sub := Label.new()
	sub.text = "ВЫЖИТЬ ДО 06:00"
	sub.add_theme_font_size_override("font_size", 12)
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tl.add_child(sub)

	clock_lbl = Label.new()
	clock_lbl.text = "00:00"
	clock_lbl.add_theme_font_size_override("font_size", 32)
	clock_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tl.add_child(clock_lbl)

	stats_lbl = Label.new()
	stats_lbl.text = "Доски [R]: 0  |  Записки: 0/5"
	stats_lbl.add_theme_font_size_override("font_size", 13)
	stats_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tl.add_child(stats_lbl)

	stealth_lbl = Label.new()
	stealth_lbl.text = "Статус: В ТЕМНОТЕ"
	stealth_lbl.add_theme_font_size_override("font_size", 13)
	stealth_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tl.add_child(stealth_lbl)

	bat_bar = _add_bar(tl, "Фонарик [F]")
	stam_bar = _add_bar(tl, "Выносливость [Shift]")

	panic_box = VBoxContainer.new()
	panic_box.visible = false
	panic_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tl.add_child(panic_box)
	panic_bar = _add_bar(panic_box, "Удушье в укрытии")

	cursor_hint_lbl = Label.new()
	cursor_hint_lbl.text = "Кликните ЛКМ по экрану для поворота мышью (или стрелками ←/→)"
	cursor_hint_lbl.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	cursor_hint_lbl.offset_left = -460; cursor_hint_lbl.offset_right = -20
	cursor_hint_lbl.offset_top = 18; cursor_hint_lbl.offset_bottom = 45
	cursor_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cursor_hint_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	cursor_hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cursor_hint_lbl.visible = false
	add_child(cursor_hint_lbl)

	crosshair = ColorRect.new()
	crosshair.custom_minimum_size = Vector2(6, 6)
	crosshair.color = Color(1, 1, 1, 0.7)
	crosshair.set_anchors_preset(Control.PRESET_CENTER)
	crosshair.offset_left = -3; crosshair.offset_top = -3
	crosshair.offset_right = 3; crosshair.offset_bottom = 3
	crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(crosshair)

	prompt_lbl = Label.new()
	prompt_lbl.set_anchors_preset(Control.PRESET_CENTER)
	prompt_lbl.offset_left = -260; prompt_lbl.offset_right = 260
	prompt_lbl.offset_top = 36; prompt_lbl.offset_bottom = 95
	prompt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_lbl.add_theme_font_size_override("font_size", 17)
	prompt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_lbl.visible = false
	add_child(prompt_lbl)

	warn_lbl = Label.new()
	warn_lbl.set_anchors_preset(Control.PRESET_TOP_WIDE)
	warn_lbl.offset_top = 75; warn_lbl.offset_bottom = 120
	warn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warn_lbl.add_theme_font_size_override("font_size", 21)
	warn_lbl.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45))
	warn_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	warn_lbl.visible = false
	add_child(warn_lbl)

	sub_lbl = Label.new()
	sub_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	sub_lbl.offset_top = -95; sub_lbl.offset_bottom = -65
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.add_theme_font_size_override("font_size", 15)
	sub_lbl.add_theme_color_override("font_color", Color(0.82, 0.88, 0.96, 0.9))
	sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub_lbl.visible = false
	add_child(sub_lbl)

	hide_hint_lbl = Label.new()
	hide_hint_lbl.text = "[E] Выйти из укрытия   |   [F] Выключить фонарик!"
	hide_hint_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hide_hint_lbl.offset_top = -50; hide_hint_lbl.offset_bottom = -18
	hide_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hide_hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide_hint_lbl.visible = false
	add_child(hide_hint_lbl)

	# Монитор CCTV
	cctv_panel = _make_center_panel(Vector2(760, 510))
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 8)
	cctv_panel.add_child(cv)
	cctv_title_lbl = Label.new()
	cctv_title_lbl.add_theme_font_size_override("font_size", 20)
	cctv_title_lbl.add_theme_color_override("font_color", Color(0.45, 1.0, 0.55))
	cv.add_child(cctv_title_lbl)

	cctv_tex_rect = TextureRect.new()
	cctv_tex_rect.custom_minimum_size = Vector2(720, 380)
	cctv_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cctv_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cv.add_child(cctv_tex_rect)

	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 8)
	cv.add_child(crow)
	for i in range(4):
		var b := Button.new()
		b.text = "CAM 0%d [%d]" % [i + 1, i + 1]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var idx := i
		b.pressed.connect(func(): _switch_cam(idx))
		crow.add_child(b)

	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 10)
	cv.add_child(brow)
	cctv_flash_btn = Button.new()
	cctv_flash_btn.text = "Вспышка прожектора [Q / Пробел]"
	cctv_flash_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cctv_flash_btn.pressed.connect(func(): GameState.fire_cctv_floodlight(active_cam_idx))
	var close_cctv := Button.new()
	close_cctv.text = "Выйти из монитора [E]"
	close_cctv.pressed.connect(func(): GameState.open_cctv(false))
	brow.add_child(cctv_flash_btn)
	brow.add_child(close_cctv)
	cctv_panel.visible = false

	# Записка
	note_panel = _make_center_panel(Vector2(520, 260))
	var nv := VBoxContainer.new()
	note_panel.add_child(nv)
	note_title_lbl = Label.new()
	note_title_lbl.add_theme_font_size_override("font_size", 22)
	nv.add_child(note_title_lbl)
	note_body_lbl = Label.new()
	note_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_body_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	nv.add_child(note_body_lbl)
	var close_note := Button.new()
	close_note.text = "Закрыть [E / ЛКМ]"
	close_note.pressed.connect(func():
		close_note.release_focus()
		note_panel.visible = false
		get_tree().paused = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	)
	nv.add_child(close_note)
	note_panel.visible = false

	# Стартовое меню
	start_panel = _make_center_panel(Vector2(600, 500))
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 10)
	start_panel.add_child(sv)
	var title := Label.new()
	title.text = "ТЕНИ В ОКНАХ (2 ЭТАЖА)"
	title.add_theme_font_size_override("font_size", 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sv.add_child(title)

	var desc := Label.new()
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.text = "Вы заперты в двухэтажном доме. Наблюдатели следят через все 8 окон и карабкаются на 2-й этаж.\nWASD — ходьба | Shift — бег | Пробел — прыжок | C/Ctrl — присесть\nE — двери, шторы, укрытия, щиток, CCTV | R — заколотить окно | F — фонарик | M — звук"
	sv.add_child(desc)

	_add_settings_controls(sv)

	var diff_row := HBoxContainer.new()
	diff_row.add_theme_constant_override("separation", 10)
	sv.add_child(diff_row)
	var b_norm := Button.new(); b_norm.text = "Обычная ночь"; b_norm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var b_nm := Button.new(); b_nm.text = "Кошмар"; b_nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_norm.pressed.connect(func(): selected_diff = "normal"; b_norm.modulate = Color(1, 0.6, 0.6); b_nm.modulate = Color.WHITE)
	b_nm.pressed.connect(func(): selected_diff = "nightmare"; b_nm.modulate = Color(1, 0.6, 0.6); b_norm.modulate = Color.WHITE)
	b_norm.modulate = Color(1, 0.6, 0.6)
	diff_row.add_child(b_norm); diff_row.add_child(b_nm)

	var play_btn := Button.new()
	play_btn.text = "ВОЙТИ В ДОМ"
	play_btn.custom_minimum_size = Vector2(0, 48)
	play_btn.pressed.connect(func():
		play_btn.release_focus()
		get_viewport().gui_release_focus()
		start_panel.visible = false
		emit_signal("start_requested", selected_diff)
	)
	sv.add_child(play_btn)

	# Пауза
	pause_panel = _make_center_panel(Vector2(420, 320))
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 10)
	pause_panel.add_child(pv)
	var plbl := Label.new(); plbl.text = "ПАУЗА"; plbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	plbl.add_theme_font_size_override("font_size", 26)
	pv.add_child(plbl)
	_add_settings_controls(pv)
	var res_btn := Button.new(); res_btn.text = "Продолжить"
	res_btn.pressed.connect(func():
		res_btn.release_focus()
		get_viewport().gui_release_focus()
		pause_panel.visible = false
		emit_signal("resume_requested")
	)
	var rst_btn := Button.new(); rst_btn.text = "Начать заново"
	rst_btn.pressed.connect(func():
		rst_btn.release_focus()
		get_viewport().gui_release_focus()
		pause_panel.visible = false
		emit_signal("restart_requested")
	)
	pv.add_child(res_btn); pv.add_child(rst_btn)
	pause_panel.visible = false

	# Финал
	end_panel = _make_center_panel(Vector2(480, 250))
	var ev := VBoxContainer.new()
	ev.add_theme_constant_override("separation", 14)
	end_panel.add_child(ev)
	end_title_lbl = Label.new(); end_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_title_lbl.add_theme_font_size_override("font_size", 28)
	end_reason_lbl = Label.new(); end_reason_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var ret_btn := Button.new(); ret_btn.text = "Играть снова"
	ret_btn.custom_minimum_size = Vector2(0, 44)
	ret_btn.pressed.connect(func():
		ret_btn.release_focus()
		get_viewport().gui_release_focus()
		end_panel.visible = false
		emit_signal("restart_requested")
	)
	ev.add_child(end_title_lbl); ev.add_child(end_reason_lbl); ev.add_child(ret_btn)
	end_panel.visible = false

func _add_settings_controls(parent: Control) -> void:
	var s_lbl := Label.new()
	s_lbl.text = "Чувствительность мыши"
	parent.add_child(s_lbl)

	var slider := HSlider.new()
	slider.min_value = 0.0008
	slider.max_value = 0.0055
	slider.step = 0.0002
	slider.value = GameState.mouse_sensitivity
	slider.value_changed.connect(func(v: float):
		GameState.mouse_sensitivity = v
	)
	parent.add_child(slider)

	var shad_btn := CheckBox.new()
	shad_btn.text = "Тени от фонарика (выкл = выше FPS на старых ПК)"
	shad_btn.button_pressed = GameState.shadows_enabled
	shad_btn.toggled.connect(func(on: bool):
		GameState.shadows_enabled = on
		GameState.notify_settings_changed()
	)
	parent.add_child(shad_btn)

func _make_center_panel(min_sz: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = min_sz
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.offset_left = -min_sz.x * 0.5; p.offset_right = min_sz.x * 0.5
	p.offset_top = -min_sz.y * 0.5; p.offset_bottom = min_sz.y * 0.5
	add_child(p)
	return p

func _add_bar(parent: Control, title_str: String) -> ProgressBar:
	var l := Label.new(); l.text = title_str
	l.add_theme_font_size_override("font_size", 12)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	var b := ProgressBar.new()
	b.max_value = 100.0; b.value = 100.0
	b.custom_minimum_size = Vector2(215, 16)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(b)
	return b

func _on_cctv_toggled(active: bool) -> void:
	cctv_open = active
	cctv_panel.visible = active
	if active:
		_switch_cam(active_cam_idx)
	else:
		for f in GameState.cctv_feeds:
			f["viewport"].render_target_update_mode = SubViewport.UPDATE_DISABLED

func _switch_cam(idx: int) -> void:
	if GameState.cctv_feeds.is_empty():
		return
	active_cam_idx = posmod(idx, GameState.cctv_feeds.size())
	for i in range(GameState.cctv_feeds.size()):
		var vp: SubViewport = GameState.cctv_feeds[i]["viewport"]
		vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if i == active_cam_idx else SubViewport.UPDATE_DISABLED
	var feed: Dictionary = GameState.cctv_feeds[active_cam_idx]
	cctv_title_lbl.text = "● REC  |  " + feed["name"]
	cctv_tex_rect.texture = feed["viewport"].get_texture()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_mute"):
		AudioManager.toggle_mute()
	if event.is_action_pressed("toggle_fullscreen"):
		var mode := DisplayServer.window_get_mode()
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_WINDOWED if mode == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN
		)
	if note_panel.visible and event.is_action_pressed("interact"):
		note_panel.visible = false
		get_tree().paused = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()
		return

	if cctv_open:
		if event.is_action_pressed("interact") or event.is_action_pressed("pause"):
			GameState.open_cctv(false)
			get_viewport().set_input_as_handled()
			return
		elif event.is_action_pressed("cam_1"): _switch_cam(0)
		elif event.is_action_pressed("cam_2"): _switch_cam(1)
		elif event.is_action_pressed("cam_3"): _switch_cam(2)
		elif event.is_action_pressed("cam_4"): _switch_cam(3)
		elif event.is_action_pressed("move_left"): _switch_cam(active_cam_idx - 1)
		elif event.is_action_pressed("move_right"): _switch_cam(active_cam_idx + 1)
		elif event.is_action_pressed("cctv_flash"): GameState.fire_cctv_floodlight(active_cam_idx)
		return

	if event.is_action_pressed("pause") and GameState.is_running and not GameState.is_game_over:
		GameState.is_paused = not GameState.is_paused
		get_tree().paused = GameState.is_paused
		pause_panel.visible = GameState.is_paused
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if GameState.is_paused else Input.MOUSE_MODE_CAPTURED

func _on_warning(txt: String) -> void:
	warn_lbl.text = txt
	warn_lbl.visible = true
	warn_timer = 3.0

func _on_subtitle(txt: String) -> void:
	sub_lbl.text = txt
	sub_lbl.visible = true
	sub_timer = 2.6

func _on_note_collected(title: String, body: String, total_found: int) -> void:
	note_title_lbl.text = "%s (%d/%d)" % [title, total_found, GameState.total_notes]
	note_body_lbl.text = body
	note_panel.visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_game_ended(won: bool, reason: String) -> void:
	end_title_lbl.text = "06:00 — ВЫ ВЫЖИЛИ!" if won else "ВЫ ПОГИБЛИ"
	end_title_lbl.add_theme_color_override("font_color", Color(0.5, 1.0, 0.55) if won else Color(1.0, 0.4, 0.4))
	end_reason_lbl.text = reason
	end_panel.visible = true

func _process(delta: float) -> void:
	if warn_timer > 0.0:
		warn_timer -= delta
		if warn_timer <= 0.0:
			warn_lbl.visible = false
	if sub_timer > 0.0:
		sub_timer -= delta
		if sub_timer <= 0.0:
			sub_lbl.visible = false

	if cctv_open:
		if GameState.floodlight_cooldown > 0.0:
			cctv_flash_btn.text = "Перезарядка вспышки: %.0f сек" % GameState.floodlight_cooldown
			cctv_flash_btn.disabled = true
		else:
			cctv_flash_btn.text = "Вспышка прожектора [Q / Пробел]"
			cctv_flash_btn.disabled = false

	var p := GameState.player_ref
	if not p or not GameState.is_running:
		cursor_hint_lbl.visible = false
		return

	cursor_hint_lbl.visible = (not GameState.is_paused and not cctv_open and not note_panel.visible and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED)

	clock_lbl.text = GameState.get_time_string()
	stats_lbl.text = "Доски [R]: %d  |  Записки: %d/%d" % [p.boards, GameState.notes_found, GameState.total_notes]
	stealth_lbl.text = "Статус: " + p.get_stealth_label()
	bat_bar.value = p.battery
	stam_bar.value = p.stamina

	var danger_norm: float = clampf(p.exposure / 100.0, 0.0, 1.0)
	var panic_norm: float = clampf(p.panic / 100.0, 0.0, 1.0)
	vig_mat.set_shader_parameter("danger", danger_norm)
	vig_mat.set_shader_parameter("panic", panic_norm)
	AudioManager.update_heartbeat(maxf(danger_norm, panic_norm))

	panic_box.visible = (p.hiding_spot != null or p.panic > 1.0)
	panic_bar.value = p.panic
	hide_hint_lbl.visible = (p.hiding_spot != null)

	if p.current_interactable and not p.hiding_spot and not cctv_open:
		prompt_lbl.text = p.current_interactable.get_prompt(p)
		prompt_lbl.visible = true
		crosshair.color = Color(1.0, 0.9, 0.35, 1.0)
	else:
		prompt_lbl.visible = false
		crosshair.color = Color(1, 1, 1, 0.65)