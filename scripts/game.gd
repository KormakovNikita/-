extends Node3D

const PlayerScript := preload("res://scripts/player.gd")
const AircraftScript := preload("res://scripts/aircraft.gd")
const HudScript := preload("res://scripts/hud.gd")
const AirfieldScript := preload("res://scripts/airfield.gd")

var player: GreyboxPlayer
var aircraft: GreyboxAircraft
var hud: CanvasLayer
var cockpit_camera: Camera3D
var in_cockpit := false
var smoke_mode := false
var demo_mode := false
var film_mode := false
var starter_click := false
var generator_charged := false
var charge_left := 0.0
var items: Array[WorldItem] = []
var _cutout_cache := {}
var world_ready := false
var _loading_layer: CanvasLayer
var _loading_status: Label
var _shake_t := 0.0
const COCKPIT_BASE := Vector3(-0.24, 1.84, 0.46)
const PilotHandsScript := preload("res://scripts/pilot_hands.gd")
var pilot_hands: Node3D

func _ready() -> void:
	_ensure_inputs()
	var args := OS.get_cmdline_user_args()
	smoke_mode = "--smoke" in args
	demo_mode = "--demo" in args
	if _is_check_run(args):
		await _setup_world()
		_start_checks(args)
	else:
		_show_loading("Сборка плато…")
		await get_tree().process_frame
		await _setup_world()
		_hide_loading()

func _is_check_run(args: PackedStringArray) -> bool:
	for flag in ["--smoke", "--demo", "--board", "--cabinshot", "--worldshot", "--keyshot", "--oneshot", "--tour", "--panel", "--cabinfilm", "--walk", "--prologue"]:
		if flag in args:
			return true
	return false

func _start_checks(args: PackedStringArray) -> void:
	if "--board" in args:
		_run_board_check()
	elif "--cabinshot" in args:
		_run_cabin_shot()
	elif "--worldshot" in args:
		_run_world_shot()
	elif "--keyshot" in args:
		_run_key_shot()
	elif "--oneshot" in args:
		_run_one_shot()
	elif "--tour" in args:
		_run_world_tour()
	elif "--panel" in args:
		_run_panel_check()
	elif "--cabinfilm" in args:
		_run_cabin_film()
	elif "--walk" in args:
		_run_walk_check()
	elif "--prologue" in args:
		_run_prologue_check()
	elif smoke_mode or demo_mode:
		_run_scripted_flight()

func _setup_world() -> void:
	_set_loading("Собираю остров…")
	await get_tree().process_frame
	await _build_world()
	_set_loading("Ставлю ангар и борт…")
	await get_tree().process_frame
	_spawn_actors()
	_spawn_repair_route()
	_clay_scene(self)
	hud = HudScript.new()
	add_child(hud)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	world_ready = true

func _show_loading(text: String) -> void:
	_loading_layer = CanvasLayer.new()
	_loading_layer.layer = 20
	add_child(_loading_layer)
	var bg := ColorRect.new()
	bg.color = Color(0.062, 0.07, 0.066, 1)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_layer.add_child(bg)
	var title := Label.new()
	title.text = "DEAD ALTITUDE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(0.86, 0.72, 0.42))
	title.set_anchors_preset(Control.PRESET_CENTER)
	title.offset_left = -280
	title.offset_right = 280
	title.offset_top = -48
	title.offset_bottom = 8
	_loading_layer.add_child(title)
	_loading_status = Label.new()
	_loading_status.text = text
	_loading_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_status.add_theme_font_size_override("font_size", 18)
	_loading_status.add_theme_color_override("font_color", Color(0.72, 0.76, 0.7))
	_loading_status.set_anchors_preset(Control.PRESET_CENTER)
	_loading_status.offset_left = -320
	_loading_status.offset_right = 320
	_loading_status.offset_top = 16
	_loading_status.offset_bottom = 52
	_loading_layer.add_child(_loading_status)
	var hint := Label.new()
	hint.text = "Первый запуск может занять несколько минут"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.5, 0.54, 0.5))
	hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -48
	hint.offset_bottom = -16
	_loading_layer.add_child(hint)

func _set_loading(text: String) -> void:
	if _loading_status:
		_loading_status.text = text

func _hide_loading() -> void:
	if _loading_layer:
		_loading_layer.queue_free()
		_loading_layer = null
		_loading_status = null

func _unhandled_input(event: InputEvent) -> void:
	if not world_ready:
		return
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
	if smoke_mode or demo_mode:
		return
	if not in_cockpit and event.is_action_pressed("interact"):
		if not _try_world_interact() and player.can_sit(aircraft):
			_sit_down()
	elif in_cockpit and event.is_action_pressed("exit_cockpit") and aircraft.can_exit():
		_stand_up()
	elif in_cockpit and event.is_action_pressed("trim_up"):
		aircraft.nudge_trim(0.006)
	elif in_cockpit and event.is_action_pressed("trim_down"):
		aircraft.nudge_trim(-0.006)
	elif in_cockpit and event.is_action_pressed("battery"):
		aircraft.toggle_battery()
	elif in_cockpit and event.is_action_pressed("interact") and aircraft.panel and aircraft.panel.focus == "master":
		aircraft.toggle_battery()
	elif in_cockpit and event is InputEventMouseButton and event.pressed and aircraft.panel:
		if aircraft.panel.focus == "throttle" and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			aircraft.throttle = clampf(aircraft.throttle + 0.06, 0.0, 1.0)
		elif aircraft.panel.focus == "throttle" and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			aircraft.throttle = clampf(aircraft.throttle - 0.06, 0.0, 1.0)
		elif event.button_index == MOUSE_BUTTON_LEFT and aircraft.panel.focus == "master":
			aircraft.toggle_battery()
		elif event.button_index == MOUSE_BUTTON_LEFT and aircraft.panel.focus == "brake":
			aircraft.toggle_parking_brake()
		elif event.button_index == MOUSE_BUTTON_LEFT and aircraft.panel.focus == "starter":
			starter_click = true
	elif in_cockpit and event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		starter_click = false
	if in_cockpit and event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		cockpit_camera.rotate_y(-event.relative.x * 0.0022)
		cockpit_camera.rotate_x(-event.relative.y * 0.0022)
		cockpit_camera.rotation.x = clampf(cockpit_camera.rotation.x, deg_to_rad(-55.0), deg_to_rad(40.0))
		cockpit_camera.rotation.y = clampf(cockpit_camera.rotation.y, deg_to_rad(-110.0), deg_to_rad(110.0))
		cockpit_camera.rotation.z = 0.0

func _process(delta: float) -> void:
	if not world_ready:
		return
	if charge_left > 0.0:
		charge_left = maxf(charge_left - delta, 0.0)
		if charge_left <= 0.0:
			generator_charged = true
			_unlock_battery()
	if not in_cockpit:
		player.set_cabin_view(player.inside_cabin(aircraft))
	if in_cockpit and not smoke_mode and not demo_mode and not film_mode:
		if aircraft.panel:
			aircraft.panel.look_from(cockpit_camera)
			aircraft.panel.starter_held = Input.is_action_pressed("starter") or starter_click or (aircraft.panel.focus == "starter" and Input.is_action_pressed("interact"))
		var starter_held := Input.is_action_pressed("starter")
		if aircraft.panel and aircraft.panel.starter_held:
			starter_held = true
		var yaw_right := 0.0 if aircraft.panel and aircraft.panel.focus in ["master", "starter"] else Input.get_action_strength("yaw_right")
		aircraft.set_pilot_input(
			Input.get_action_strength("pitch_up") - Input.get_action_strength("pitch_down"),
			Input.get_action_strength("roll_right") - Input.get_action_strength("roll_left"),
			yaw_right - Input.get_action_strength("yaw_left"),
			Input.get_action_strength("throttle_up") - Input.get_action_strength("throttle_down"),
			Input.is_action_pressed("wheel_brake"),
			starter_held,
			delta
		)
	elif aircraft.panel and not film_mode:
		aircraft.panel.starter_held = false
		aircraft.panel.focus = ""
	if in_cockpit and cockpit_camera:
		_shake_t += delta
		var shake := Vector3.ZERO
		if aircraft.engine_on:
			var amp := 0.012 + aircraft.throttle * 0.028
			if aircraft.airborne:
				amp += 0.014 + absf(aircraft.roll_rate) * 0.030 + absf(aircraft.pitch_rate) * 0.016
			shake = Vector3(sin(_shake_t * 41.0), sin(_shake_t * 31.0), sin(_shake_t * 23.0) * 0.45) * amp
		if not aircraft.airborne and aircraft.speed > 3.0:
			shake.y += sin(_shake_t * 24.0) * minf(aircraft.speed * 0.0007, 0.018)
		if film_mode:
			cockpit_camera.position = COCKPIT_BASE
		else:
			cockpit_camera.position = COCKPIT_BASE + shake
		cockpit_camera.rotation.z = 0.0
		if aircraft.airborne:
			cockpit_camera.fov = 96.0 + clampf(aircraft.speed * 0.11, 0.0, 8.5)
		else:
			cockpit_camera.fov = 96.0
	_update_hud()

func _enter_cockpit() -> void:
	_sit_down()

func _sit_down() -> void:
	in_cockpit = true
	player.set_active(false)
	aircraft.set_piloted(true)
	_set_pilot_cushion_visible(false)
	_frame_cockpit()
	cockpit_camera.current = true
	if pilot_hands:
		pilot_hands.visible = true

func _frame_cockpit() -> void:
	cockpit_camera.position = COCKPIT_BASE
	cockpit_camera.fov = 96
	cockpit_camera.near = 0.02
	cockpit_camera.rotation = Vector3(deg_to_rad(-4.0), 0.0, 0.0)

func _set_pilot_cushion_visible(shown: bool) -> void:
	if aircraft.cabin == null:
		return
	for node_name in ["PilotPan", "PilotBolsterL", "PilotBolsterR", "PilotWelt"]:
		var mesh := aircraft.cabin.find_child(node_name, true, false) as MeshInstance3D
		if mesh:
			mesh.visible = shown

func _stand_up() -> void:
	in_cockpit = false
	_set_pilot_cushion_visible(true)
	aircraft.set_piloted(false)
	aircraft.clear_pilot_input()
	player.global_position = aircraft.stand_point()
	player.rotation.y = aircraft.rotation.y - PI * 0.5
	player.camera.rotation = Vector3.ZERO
	player.set_active(true)
	player.camera.current = true
	if pilot_hands:
		pilot_hands.visible = false

func _update_hud() -> void:
	var prompt := ""
	if in_cockpit:
		if aircraft.panel:
			prompt = aircraft.panel.prompt()
		if not aircraft.gear_ok:
			prompt = "Шасси повреждено после грубой посадки"
		elif prompt == "" and aircraft.airborne:
			prompt = "S — нос вверх, A/D — крен, Shift — газ"
		elif prompt == "" and aircraft.engine_on and aircraft.speed > 18.0:
			prompt = "S — поднять нос на разбеге"
		elif prompt == "" and aircraft.can_exit():
			prompt = "Смотреть на тумблер, тягу или штурвал. X — встать"
		elif prompt == "" and not aircraft.engine_on:
			prompt = "Посмотреть на тумблер сети и нажать E"
	else:
		prompt = _look_prompt()
		if prompt == "" and player.can_sit(aircraft):
			prompt = "[E]  сесть в кресло пилота"
		elif prompt == "" and player.inside_cabin(aircraft):
			prompt = "Подойти к креслу и сесть"
		elif prompt == "" and player.near_steps(aircraft):
			prompt = "Подняться по ступеням в кабину"
	var footer := "В руках: %s" % (player.carried_title if player.carried_id != "" else "пусто")
	if player.mask_on:
		footer += "\nПротивогаз надет"
	elif not in_cockpit and player.global_position.y < 71.4:
		footer += "\nРадиоактивный туман. Нужен противогаз"
	hud.show_state(in_cockpit, aircraft, prompt, footer)

func _run_cabin_film() -> void:
	await get_tree().process_frame
	film_mode = true
	_prepare_airworthy()
	var approach := aircraft.step_approach()
	player.global_position = Vector3(approach.x + 1.4, aircraft.global_position.y - 0.55, approach.z + 0.8)
	player.rotation.y = aircraft.rotation.y + PI * 0.5
	for _i in 220:
		var local := aircraft.to_local(player.global_position)
		if local.x < 0.2 and local.y > 1.05:
			break
		var target := aircraft.to_global(Vector3(-0.1, local.y, 0.55))
		var delta := target - player.global_position
		delta.y = 0.0
		player.walk_scripted(delta)
		_face_walk(delta)
		await get_tree().physics_frame
	player.walk_scripted(Vector3.ZERO)
	for _j in 80:
		if player.can_sit(aircraft):
			break
		var seat := aircraft.to_global(Vector3(-0.24, 1.24, 0.55))
		var to_seat := seat - player.global_position
		to_seat.y = 0.0
		player.walk_scripted(to_seat)
		_face_walk(to_seat)
		await get_tree().physics_frame
	player.walk_scripted(Vector3.ZERO)
	await get_tree().create_timer(0.4).timeout
	_sit_down()
	cockpit_camera.look_at(aircraft.to_global(Vector3(0.265, 1.53, -0.14)), Vector3.UP)
	await get_tree().create_timer(0.7).timeout
	aircraft.panel.look_from(cockpit_camera)
	aircraft.toggle_battery()
	await get_tree().create_timer(0.7).timeout
	cockpit_camera.look_at(aircraft.to_global(Vector3(0.415, 1.53, -0.14)), Vector3.UP)
	for _k in 90:
		aircraft.panel.starter_held = true
		aircraft.set_pilot_input(0.0, 0.0, 0.0, 0.8, false, true, 1.0 / 60.0)
		await get_tree().physics_frame
	aircraft.panel.starter_held = false
	_frame_cockpit()
	await get_tree().create_timer(0.4).timeout
	var elapsed := 0.0
	while elapsed < 8.0:
		var dt := get_physics_process_delta_time()
		if dt <= 0.0:
			dt = 1.0 / 60.0
		var pitch := 0.65 if aircraft.airspeed_kmh() > 78.0 else 0.0
		aircraft.set_pilot_input(pitch, 0.0, 0.0, 1.0, false, false, dt)
		await get_tree().physics_frame
		elapsed += dt
	await get_tree().create_timer(0.6).timeout
	get_tree().quit(0)

func _run_panel_check() -> void:
	await get_tree().process_frame
	smoke_mode = true
	_prepare_airworthy()
	_sit_down()
	await get_tree().process_frame
	var master := aircraft.to_global(Vector3(0.265, 1.53, -0.14))
	cockpit_camera.look_at(master, Vector3.UP)
	aircraft.panel.look_from(cockpit_camera)
	if aircraft.panel.focus != "master":
		print("PANEL_FAIL focus=", aircraft.panel.focus)
		get_tree().quit(1)
		return
	aircraft.toggle_battery()
	if not aircraft.battery_on:
		print("PANEL_FAIL battery")
		get_tree().quit(1)
		return
	var starter := aircraft.to_global(Vector3(0.415, 1.53, -0.14))
	cockpit_camera.look_at(starter, Vector3.UP)
	aircraft.panel.look_from(cockpit_camera)
	if aircraft.panel.focus != "starter":
		print("PANEL_FAIL starter focus=", aircraft.panel.focus)
		get_tree().quit(1)
		return
	for _i in 80:
		aircraft.panel.starter_held = true
		aircraft.set_pilot_input(0.0, 0.0, 0.0, 0.0, true, true, 1.0 / 60.0)
		await get_tree().physics_frame
	if not aircraft.engine_on:
		print("PANEL_FAIL engine")
		get_tree().quit(1)
		return
	print("PANEL_OK battery_and_starter")
	get_tree().quit(0)

func _run_world_tour() -> void:
	await get_tree().process_frame
	player.set_active(true)
	var shots := [
		[Vector3(0, 80.2, 42), Vector3(0, 82.0, 8)],
		[Vector3(-18, 80.2, 22), Vector3(-46, 82.4, 2)],
		[Vector3(-8, 80.2, 12), Vector3(-30, 81.8, -8)],
		[Vector3(52, _island_height(52, -118) + 2.4, -118), Vector3(78, _island_height(78, -148) + 3.0, -148)],
		[Vector3(62, _island_height(62, 58) + 1.8, 58), Vector3(46, _island_height(46, 74) + 4.2, 74)],
		[Vector3(-148, _island_height(-148, 92) + 2.0, 92), Vector3(-168, _island_height(-168, 108) + 4.0, 108)],
		[Vector3(-210, _island_height(-210, 40) + 2.2, 40), Vector3(-230, _island_height(-230, 70) + 8.0, 70)],
		[Vector3(180, _island_height(180, -160) + 2.4, -160), Vector3(198, _island_height(198, -210) + 6.0, -210)],
		[Vector3(500, _island_height(500, -52) + 2.1, -52), Vector3(536, _island_height(536, -28) + 0.3, -28)],
		[Vector3(-400, _island_height(-400, -160) + 2.2, -160), Vector3(-430, _island_height(-430, -180) + 6.0, -180)],
		[Vector3(360, _island_height(360, 250) + 2.2, 250), Vector3(390, _island_height(390, 280) + 7.0, 280)],
		[Vector3(-410, _island_height(-410, 240) + 2.2, 240), Vector3(-440, _island_height(-440, 270) + 5.0, 270)],
	]
	for shot in shots:
		player.global_position = shot[0]
		player.camera.look_at(shot[1], Vector3.UP)
		await get_tree().create_timer(2.4).timeout
	get_tree().quit(0)

func _run_world_shot() -> void:
	await get_tree().process_frame
	player.global_position = Vector3(0, 80.2, 42)
	player.look_at(Vector3(0, 80.2, 10), Vector3.UP)
	player.camera.look_at(Vector3(0, 82.0, 8), Vector3.UP)
	await get_tree().create_timer(0.6).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_runway.png")
	player.global_position = Vector3(-18, 80.2, 22)
	player.camera.look_at(Vector3(-46, _island_height(-46, 2) + 2.4, 2), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_apron.png")
	player.global_position = Vector3(-8, 80.2, 12)
	player.camera.look_at(Vector3(-30, 81.8, -8), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_fuel.png")
	player.global_position = Vector3(470.0, _island_height(470.0, -28.0) + 6.5, -28.0)
	player.camera.look_at(Vector3(534.0, 68.0, -48.0), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_fog_edge.png")
	player.global_position = Vector3(52, _island_height(52, -118) + 2.4, -118)
	player.camera.look_at(Vector3(78, _island_height(78, -148) + 3.0, -148), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_ruin.png")
	player.global_position = Vector3(62, _island_height(62, 58) + 1.8, 58)
	player.camera.look_at(Vector3(46, _island_height(46, 74) + 4.2, 74), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_tower.png")
	player.global_position = Vector3(-148, _island_height(-148, 92) + 2.0, 92)
	player.camera.look_at(Vector3(-168, _island_height(-168, 108) + 4.0, 108), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_block.png")
	player.global_position = Vector3(230.0, _island_height(230.0, 10.0) + 2.4, 10.0)
	player.camera.look_at(Vector3(268.0, _island_height(268.0, 46.0) + 6.0, 46.0), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_factory.png")
	player.global_position = Vector3(-250.0, _island_height(-250.0, -390.0) + 2.2, -390.0)
	player.camera.look_at(Vector3(-286.0, _island_height(-286.0, -430.0) + 5.0, -430.0), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_barracks.png")
	player.global_position = Vector3(-404.0, _island_height(-404.0, -156.0) + 2.2, -156.0)
	player.camera.look_at(Vector3(-430.0, _island_height(-430.0, -180.0) + 7.0, -180.0), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_gastanks.png")
	player.global_position = Vector3(-424.0, _island_height(-424.0, 252.0) + 1.8, 252.0)
	player.camera.look_at(Vector3(-440.0, _island_height(-440.0, 268.0) + 3.2, 268.0), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_camp.png")
	player.global_position = Vector3(350.0, _island_height(350.0, 250.0) + 2.3, 250.0)
	player.camera.look_at(Vector3(390.0, _island_height(390.0, 280.0) + 7.0, 280.0), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_frame.png")
	player.global_position = Vector3(0, 80.2, 42)
	player.camera.look_at(Vector3(0, 81.6, 28), Vector3.UP)
	await get_tree().create_timer(0.5).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_spawn.png")
	player.global_position = Vector3(6.5, 80.2, 24)
	player.camera.look_at(Vector3(0, 81.4, 28), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_plane.png")
	player.global_position = Vector3(7.2, 81.3, 36.0)
	player.camera.look_at(Vector3(0.0, 83.4, 54.0), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_hangar.png")
	get_tree().quit(0)

func _run_one_shot() -> void:
	await get_tree().process_frame
	player.global_position = Vector3(1.2, 81.2, 46.4)
	player.camera.look_at(Vector3(-3.2, 81.05, 53.4), Vector3.UP)
	await get_tree().create_timer(0.6).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_hangar.png")
	get_tree().quit(0)

func _run_key_shot() -> void:
	await get_tree().process_frame
	player.global_position = Vector3(11.5, 80.4, 34.0)
	player.camera.look_at(Vector3(-18.0, 82.2, 6.0), Vector3.UP)
	await get_tree().create_timer(0.6).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_runway.png")
	player.global_position = Vector3(470.0, _island_height(470.0, -28.0) + 6.5, -28.0)
	player.camera.look_at(Vector3(534.0, 68.0, -48.0), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_fog_edge.png")
	player.global_position = Vector3(-9.5, 80.35, 36.0)
	player.camera.look_at(Vector3(8.0, 82.0, 18.0), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_spawn.png")
	player.global_position = Vector3(7.4, 80.35, 27.5)
	player.camera.look_at(Vector3(-3.5, 81.7, 42.0), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_plane.png")
	player.global_position = Vector3(-1.2, 81.35, 43.8)
	player.camera.look_at(Vector3(-5.2, 81.15, 47.0), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_hangar.png")
	player.global_position = Vector3(3.3, 80.55, 45.4)
	player.camera.look_at(Vector3(4.6, 81.02, 47.2), Vector3.UP)
	await get_tree().create_timer(0.3).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_mask.png")
	player.global_position = Vector3(40.0, 132.0, -40.0)
	player.camera.look_at(Vector3(210.0, 58.0, -260.0), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_flight.png")
	player.global_position = Vector3(488.0, _island_height(488.0, -40.0) + 2.4, -40.0)
	player.camera.look_at(Vector3(528.0, 70.0, -40.0), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_basin.png")
	get_tree().quit(0)

func _run_cabin_shot() -> void:
	await get_tree().process_frame
	player.global_position = Vector3(0, 80.2, 42)
	player.look_at(Vector3(0, 80.2, 28), Vector3.UP)
	player.camera.look_at(Vector3(0, 81.6, 28), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_spawn.png")
	player.global_position = Vector3(6.5, 80.2, 24)
	player.camera.look_at(Vector3(0, 81.8, 28), Vector3.UP)
	await get_tree().create_timer(0.3).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_plane.png")
	_prepare_airworthy()
	player.global_position = aircraft.to_global(Vector3(3.05, -0.55, -0.55))
	var stair_look := aircraft.to_global(Vector3(1.25, 0.42, 0.48))
	player.look_at(Vector3(stair_look.x, player.global_position.y, stair_look.z), Vector3.UP)
	player.camera.look_at(stair_look, Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_stairs.png")
	player.global_position = aircraft.to_global(Vector3(0.02, 1.20, 0.96))
	player.set_cabin_view(true)
	var seat_look := aircraft.to_global(Vector3(-0.10, 1.58, -0.22))
	player.look_at(Vector3(seat_look.x, player.global_position.y, seat_look.z), Vector3.UP)
	player.camera.look_at(seat_look, Vector3.UP)
	await get_tree().create_timer(0.3).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_cabin.png")
	_sit_down()
	_frame_cockpit()
	await get_tree().create_timer(0.3).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_seat.png")
	get_tree().quit(0)

func _run_board_check() -> void:
	await get_tree().process_frame
	var approach := aircraft.step_approach()
	player.global_position = Vector3(approach.x + 1.6, aircraft.global_position.y - 0.55, approach.z)
	player.rotation.y = aircraft.rotation.y + PI * 0.5
	var climbed := false
	for _i in 300:
		var local := aircraft.to_local(player.global_position)
		if local.x < 0.35 and local.y > 1.05:
			climbed = true
			break
		var target := aircraft.to_global(Vector3(0.0, local.y, 0.55))
		var delta := target - player.global_position
		delta.y = 0.0
		player.walk_scripted(delta)
		await get_tree().physics_frame
	player.walk_scripted(Vector3.ZERO)
	if not climbed or not player.inside_cabin(aircraft):
		var hits := ""
		for i in player.get_slide_collision_count():
			var col := player.get_slide_collision(i)
			var shape_i := col.get_collider_shape_index()
			var cabin_body := aircraft.get_node("CabinWalk")
			var shape_node := cabin_body.shape_owner_get_owner(cabin_body.shape_find_owner(shape_i)) as CollisionShape3D
			hits += " %s n=%s shape=%s pos=%s" % [col.get_collider().name, col.get_normal(), shape_i, shape_node.position if shape_node else Vector3.ZERO]
		print("BOARD_FAIL climb local=", aircraft.to_local(player.global_position), " inside=", player.inside_cabin(aircraft), " floor=", player.is_on_floor(), " wall=", player.is_on_wall(), " hits=", hits)
		get_tree().quit(1)
		return
	for _j in 90:
		if player.can_sit(aircraft):
			break
		var seat := aircraft.to_global(Vector3(-0.24, 1.24, 0.55))
		var to_seat := seat - player.global_position
		to_seat.y = 0.0
		player.walk_scripted(to_seat)
		await get_tree().physics_frame
	player.walk_scripted(Vector3.ZERO)
	if not player.can_sit(aircraft):
		print("BOARD_FAIL seat local=", aircraft.to_local(player.global_position))
		get_tree().quit(1)
		return
	var seat_look := aircraft.to_global(Vector3(-0.24, 1.5, -0.4))
	player.look_at(Vector3(seat_look.x, player.global_position.y, seat_look.z), Vector3.UP)
	await get_tree().create_timer(0.4).timeout
	_sit_down()
	await get_tree().physics_frame
	if in_cockpit and cockpit_camera.current:
		print("BOARD_OK seated")
		await get_tree().create_timer(1.2).timeout
		_stand_up()
		await get_tree().physics_frame
		if player.inside_cabin(aircraft) and not in_cockpit:
			print("BOARD_OK stood_up")
		else:
			print("BOARD_FAIL stand local=", aircraft.to_local(player.global_position))
			get_tree().quit(1)
			return
		for _k in 220:
			var local_out := aircraft.to_local(player.global_position)
			if local_out.x > 2.3 and player.is_on_floor() and not player.inside_cabin(aircraft):
				print("BOARD_OK exited")
				get_tree().quit(0)
				return
			var exit_goal := Vector3(1.7, local_out.y, 0.52) if local_out.x < 1.05 else Vector3(3.15, local_out.y, 0.52)
			var outbound := aircraft.to_global(exit_goal) - player.global_position
			outbound.y = 0.0
			player.walk_scripted(outbound)
			await get_tree().physics_frame
		print("BOARD_FAIL exit local=", aircraft.to_local(player.global_position), " floor=", player.is_on_floor())
		get_tree().quit(1)
	else:
		print("BOARD_FAIL seated=", in_cockpit)
		get_tree().quit(1)

func _run_walk_check() -> void:
	var start := player.global_position
	for _i in 90:
		player.velocity = Vector3(0, 0, -4.6)
		player.move_and_slide()
		await get_tree().physics_frame
	var moved := start.distance_to(player.global_position)
	if moved > 4.0 and player.is_on_floor():
		print("WALK_OK moved=", moved)
		get_tree().quit(0)
	else:
		print("WALK_FAIL moved=", moved, " on_floor=", player.is_on_floor(), " pos=", player.global_position)
		get_tree().quit(1)

func _run_prologue_check() -> void:
	await get_tree().process_frame
	player.global_position = aircraft.global_transform * Vector3(1.7, 0.1, 0.2)
	_enter_cockpit()
	aircraft.toggle_battery()
	aircraft.battery_on = true
	for _i in 90:
		aircraft.set_pilot_input(0.0, 0.0, 0.0, 1.0, false, true, 1.0 / 60.0)
		await get_tree().physics_frame
	if aircraft.engine_on or aircraft.is_airworthy():
		print("PROLOGUE_FAIL engine started before repair")
		get_tree().quit(1)
		return
	_prepare_airworthy()
	if not aircraft.is_airworthy():
		print("PROLOGUE_FAIL prepare did not finish ", aircraft.missing_summary())
		get_tree().quit(1)
		return
	print("PROLOGUE_OK blocked_until_repair")
	get_tree().quit(0)

func _run_scripted_flight() -> void:
	await get_tree().process_frame
	player.global_position = aircraft.global_transform * Vector3(1.7, 0.1, 0.2)
	_prepare_airworthy()
	_enter_cockpit()
	aircraft.toggle_battery()
	var elapsed := 0.0
	var airborne := false
	var landed := false
	var airborne_at := -1.0
	var takeoff_alt: float = aircraft.global_position.y
	while elapsed < 42.0:
		var dt := get_physics_process_delta_time()
		if dt <= 0.0:
			dt = 1.0 / 60.0
		var speed_kmh: float = aircraft.airspeed_kmh()
		var alt: float = aircraft.global_position.y
		var pitch := 0.0
		var roll := 0.0
		var yaw := 0.0
		var throttle_axis := 1.0
		var brake := false
		var starter: bool = not aircraft.engine_on
		if aircraft.airborne:
			roll = clampf(-aircraft.global_position.x * 0.045, -0.4, 0.4)
			yaw = clampf(-aircraft.global_position.x * 0.02, -0.24, 0.24)
		if aircraft.engine_on and speed_kmh > 82.0 and alt < takeoff_alt + 18.0:
			pitch = 0.7
		if alt > takeoff_alt + 8.0:
			if not airborne:
				airborne_at = elapsed
			airborne = true
			pitch = 0.08
			throttle_axis = -0.2
		if airborne and airborne_at >= 0.0 and elapsed > airborne_at + 3.4:
			throttle_axis = -1.0
			if alt > takeoff_alt + 5.0:
				pitch = -0.16
			elif alt > takeoff_alt + 1.4:
				pitch = 0.2
			else:
				pitch = 0.06
			if not aircraft.airborne and alt <= takeoff_alt + 2.0:
				brake = true
				throttle_axis = -1.0
				if aircraft.speed < 1.2:
					landed = true
					break
		aircraft.set_pilot_input(pitch, roll, yaw, throttle_axis, brake, starter, dt)
		await get_tree().physics_frame
		elapsed += dt
	if smoke_mode:
		var on_strip := absf(aircraft.global_position.y - takeoff_alt) < 1.2 and absf(aircraft.global_position.x) < 11.0 and aircraft.global_position.z > -740.0 and aircraft.global_position.z < 80.0 and aircraft.gear_ok
		if airborne and landed and on_strip:
			print("SMOKE_OK airborne_and_landed alt_peak_check")
			get_tree().quit(0)
		elif airborne and landed:
			print("SMOKE_FAIL off_strip pos=", aircraft.global_position)
			get_tree().quit(1)
		elif airborne:
			print("SMOKE_FAIL landed=", landed, " alt=", aircraft.global_position.y, " speed=", aircraft.airspeed_kmh(), " pos=", aircraft.global_position, " airborne=", aircraft.airborne)
			get_tree().quit(1)
		else:
			print("SMOKE_FAIL no_takeoff alt=", aircraft.global_position.y, " speed=", aircraft.airspeed_kmh(), " engine=", aircraft.engine_on)
			get_tree().quit(1)
	elif demo_mode:
		await get_tree().create_timer(1.5).timeout
		get_tree().quit(0)

func _build_world() -> void:
	await get_tree().process_frame
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	var sky := Sky.new()
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = load("res://shaders/ash_sky.gdshader")
	sky_mat.set_shader_parameter("panorama_tex", load("res://assets/hdri/sky.hdr"))
	sky.sky_material = sky_mat
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.78, 0.72, 0.80)
	environment.ambient_light_energy = 0.96
	environment.background_energy_multiplier = 1.02
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 0.98
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.86, 0.76, 0.74)
	environment.fog_density = 0.00008
	environment.fog_sky_affect = 0.08
	environment.fog_aerial_perspective = 0.18
	environment.fog_height = 68.0
	environment.fog_height_density = 0.030
	environment.adjustment_enabled = true
	environment.adjustment_contrast = 0.96
	environment.adjustment_saturation = 1.08
	env.environment = environment
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-28, -38, 0)
	sun.light_energy = 1.04
	sun.light_color = Color(1.0, 0.94, 0.88)
	sun.shadow_enabled = true
	sun.shadow_blur = 2.4
	sun.shadow_opacity = 0.48
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18, 132, 0)
	fill.light_energy = 0.52
	fill.light_color = Color(0.62, 0.70, 0.84)
	fill.shadow_enabled = false
	add_child(fill)

	_set_loading("Собираю остров…")
	await get_tree().process_frame
	_build_island()
	await get_tree().process_frame
	_collision_box("HangarBack", Vector3(0, 84.2, 63.5), Vector3(22, 8.4, 0.6))
	_collision_box("HangarLeft", Vector3(-11, 84.2, 52), Vector3(0.6, 8.4, 24))
	_collision_box("HangarRight", Vector3(11, 84.2, 52), Vector3(0.6, 8.4, 24))
	var hangar := _instance_model("res://assets/models/hangar.glb", Vector3(0, 80.0, 52), Vector3.ONE, 180.0)
	_restyle_hangar(hangar)
	_drop_hangar_walls(hangar)
	seat_model(hangar, 12.0)
	_hide_named_floor(hangar)
	_bury_hangar_floor(hangar)
	var hangar_floor := MeshInstance3D.new()
	var hangar_floor_mesh := BoxMesh.new()
	hangar_floor_mesh.size = Vector3(22.4, 0.08, 22.0)
	hangar_floor.mesh = hangar_floor_mesh
	hangar_floor.position = Vector3(0.0, 80.04, 51.0)
	var hangar_floor_mat := StandardMaterial3D.new()
	hangar_floor_mat.albedo_texture = load("res://assets/textures/stylized/ash_concrete.png")
	hangar_floor_mat.normal_enabled = false
	hangar_floor_mat.uv1_triplanar = true
	hangar_floor_mat.uv1_scale = Vector3(0.46, 0.46, 0.46)
	hangar_floor_mat.albedo_color = Color(0.52, 0.46, 0.40)
	hangar_floor_mat.roughness = 0.97
	hangar_floor_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	hangar_floor.material_override = hangar_floor_mat
	add_child(hangar_floor)
	_collision_box("HangarFloor", Vector3(0.0, 80.04, 51.0), Vector3(22.4, 0.08, 22.0))

	var hangar_light := OmniLight3D.new()
	hangar_light.position = Vector3(0, 86.2, 52)
	hangar_light.light_energy = 4.2
	hangar_light.omni_range = 24.0
	hangar_light.light_color = Color(1.0, 0.72, 0.42)
	add_child(hangar_light)
	for lamp_pos in [Vector3(-7.2, 82.6, 60.0), Vector3(-8.2, 82.4, 49.5)]:
		var bench := OmniLight3D.new()
		bench.position = lamp_pos
		bench.light_energy = 2.6
		bench.omni_range = 7.5
		bench.light_color = Color(1.0, 0.62, 0.28)
		add_child(bench)
	var mouth := OmniLight3D.new()
	mouth.position = Vector3(0.0, 82.6, 43.5)
	mouth.light_energy = 3.8
	mouth.omni_range = 18.0
	mouth.light_color = Color(1.0, 0.64, 0.30)
	add_child(mouth)
	var hanging := _instance_model("res://assets/props/ph/caged_hanging_light/caged_hanging_light_1k.gltf", Vector3(-7.2, 84.4, 52.0), Vector3.ONE * 1.15, 20.0)
	if hanging:
		hanging.rotation_degrees.x = 180.0
	_instance_model("res://assets/props/ph/vintage_radio_transceiver/vintage_radio_transceiver_1k.gltf", Vector3(-6.4, 81.05, 58.6), Vector3.ONE * 1.15, 18.0)
	_instance_model("res://assets/props/ph/Barrel_01/Barrel_01_1k.gltf", Vector3(8.4, 80.16, 57.2), Vector3.ONE, 12.0)
	_instance_model("res://assets/props/ph/portable_generator/portable_generator_1k.gltf", Vector3(-6.2, 80.16, 45.4), Vector3.ONE * 1.15, 28.0)
	_instance_model("res://assets/props/ph/old_military_compressor/old_military_compressor_1k.gltf", Vector3(5.6, 80.16, 45.8), Vector3.ONE, -24.0)
	_instance_model("res://assets/props/ph/portable_welding_cart/portable_welding_cart_1k.gltf", Vector3(-3.8, 80.16, 46.6), Vector3.ONE, 64.0)
	_instance_model("res://assets/props/ph/steel_frame_shelves_01/steel_frame_shelves_01_1k.gltf", Vector3(7.2, 80.16, 48.8), Vector3.ONE, 90.0)
	_instance_model("res://assets/props/ph/metal_toolbox/metal_toolbox_1k.gltf", Vector3(-4.6, 80.28, 44.8), Vector3.ONE * 1.2, 18.0)
	var tool_cart := _instance_model("res://assets/props/ph/tool_cart/tool_cart_1k.gltf", Vector3(-1.6, 80.16, 48.4), Vector3.ONE * 1.15, 24.0)
	_grime(tool_cart, Color(0.42, 0.40, 0.34))
	_instance_model("res://assets/props/ph/metal_tool_chest/metal_tool_chest_1k.gltf", Vector3(-7.4, 80.16, 46.2), Vector3.ONE * 1.1, 12.0)
	_instance_model("res://assets/props/ph/bench_vice_01/bench_vice_01_1k.gltf", Vector3(-5.4, 81.02, 47.1), Vector3.ONE * 1.35, -18.0)
	_instance_model("res://assets/props/crate/wooden_crate_01_1k.gltf", Vector3(-5.5, 80.16, 47.0), Vector3.ONE * 0.92, 8.0)
	_instance_model("res://assets/props/ph/metal_jerrycan/metal_jerrycan_1k.gltf", Vector3(-2.4, 80.16, 45.2), Vector3.ONE * 1.15, 30.0)
	_instance_model("res://assets/props/ph/can_rusted/can_rusted_1k.gltf", Vector3(2.2, 80.16, 44.6), Vector3.ONE * 1.2, -20.0)
	_instance_model("res://assets/props/ph/industrial_storage_cart/industrial_storage_cart_1k.gltf", Vector3(6.1, 80.16, 47.4), Vector3.ONE, 78.0)
	_instance_model("res://assets/props/ph/wooden_ladder/wooden_ladder_1k.gltf", Vector3(-9.2, 80.16, 52.4), Vector3.ONE, 8.0)
	_instance_model("res://assets/props/ph/modular_airduct_circular_01/modular_airduct_circular_01_1k.gltf", Vector3(-8.6, 80.16, 50.4), Vector3.ONE, 80.0)
	_instance_model("res://assets/models/tevy/rubble-heap-small.glb", Vector3(-8.8, 80.18, 58.6), Vector3.ONE * 0.7, 20.0)
	_instance_model("res://assets/models/tevy/rubble-heap-small.glb", Vector3(8.6, 80.18, 54.2), Vector3.ONE * 0.62, 70.0)
	_instance_model("res://assets/props/ph/bark_debris_01/bark_debris_01_1k.gltf", Vector3(7.4, 80.18, 43.6), Vector3.ONE * 1.1, 30.0)
	_instance_model("res://assets/models/tevy/rubble-heap-small.glb", Vector3(-9.4, 80.18, 44.2), Vector3.ONE * 0.8, 12.0)
	for lamp_at in [Vector3(36.0, 83.6, 58.0), Vector3(-86.0, 0.0, -62.0)]:
		var lamp := OmniLight3D.new()
		var lamp_pos: Vector3 = lamp_at
		if lamp_pos.y < 1.0:
			lamp_pos.y = _island_height(lamp_pos.x, lamp_pos.z) + 3.2
		lamp.position = lamp_pos
		lamp.light_energy = 2.4
		lamp.omni_range = 18.0
		lamp.light_color = Color(1.0, 0.72, 0.38)
		add_child(lamp)

	_set_loading("Расставляю руины…")
	await get_tree().process_frame
	var dresser := AirfieldScript.new()
	dresser.host = self
	dresser.dress()
	_scatter_scenery()
	await get_tree().process_frame

	_add_runway_edges()
	_add_apron()
	_add_concrete_pads()
	# Windsock reads as a working field. The plateau keeps only wreckage.
	_add_fog_sea()
	_add_far_islands()

func _spawn_actors() -> void:
	aircraft = AircraftScript.new()
	aircraft.name = "Aircraft"
	aircraft.position = Vector3(0, 80.2, 28)
	add_child(aircraft)

	cockpit_camera = Camera3D.new()
	cockpit_camera.name = "CockpitCamera"
	cockpit_camera.position = COCKPIT_BASE
	cockpit_camera.fov = 96
	cockpit_camera.near = 0.02
	aircraft.add_child(cockpit_camera)
	pilot_hands = PilotHandsScript.new()
	pilot_hands.name = "PilotHands"
	pilot_hands.visible = false
	cockpit_camera.add_child(pilot_hands)
	pilot_hands.bind(aircraft)

	player = PlayerScript.new()
	player.name = "Player"
	player.position = Vector3(0, 80.2, 40)
	add_child(player)
	player.camera.current = true

func _build_island() -> void:
	var width := 1521
	var depth := 1647
	var heights := PackedFloat32Array()
	heights.resize(width * depth)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z_i in depth:
		for x_i in width:
			var x := (x_i - width / 2) * 3.4
			var z := (z_i - depth / 2) * 5.2 - 40.0
			heights[z_i * width + x_i] = _island_height(x, z)
	for z_i in depth - 1:
		for x_i in width - 1:
			var p00 := _island_point(x_i, z_i, width, heights)
			var p10 := _island_point(x_i + 1, z_i, width, heights)
			var p01 := _island_point(x_i, z_i + 1, width, heights)
			var p11 := _island_point(x_i + 1, z_i + 1, width, heights)
			_add_tri(st, p00, p10, p11)
			_add_tri(st, p00, p11, p01)
	st.generate_normals()
	st.generate_tangents()
	var mesh := st.commit()
	var body := StaticBody3D.new()
	body.name = "Island"
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	var island_mat := ShaderMaterial.new()
	island_mat.shader = load("res://shaders/island.gdshader")
	island_mat.set_shader_parameter("grass_tex", load("res://assets/textures/stylized/ash_ground.png"))
	island_mat.set_shader_parameter("mud_tex", load("res://assets/textures/stylized/ash_mud.png"))
	island_mat.set_shader_parameter("rock_tex", load("res://assets/textures/stylized/ash_rock.png"))
	island_mat.set_shader_parameter("burn_tex", load("res://assets/textures/stylized/ash_burn.png"))
	island_mat.set_shader_parameter("rubble_tex", load("res://assets/textures/stylized/ash_rubble.png"))
	island_mat.set_shader_parameter("dry_tex", load("res://assets/textures/stylized/ash_dry.png"))
	island_mat.set_shader_parameter("dirt_tex", load("res://assets/textures/stylized/ash_burn.png"))
	island_mat.set_shader_parameter("ash_tex", load("res://assets/textures/stylized/ash_ground.png"))
	island_mat.set_shader_parameter("dry_ground_tex", load("res://assets/textures/pbr/rubble/rubble_diff_1k.jpg"))
	island_mat.set_shader_parameter("grass_nor", load("res://assets/textures/pbr/rocks_ground_02/rocks_ground_02_nor_gl_1k.jpg"))
	island_mat.set_shader_parameter("mud_nor", load("res://assets/textures/pbr/dry_ground_01/dry_ground_01_nor_gl_1k.jpg"))
	island_mat.set_shader_parameter("rock_nor", load("res://assets/textures/pbr/aerial_rocks_02/aerial_rocks_02_nor_gl_1k.jpg"))
	island_mat.set_shader_parameter("ash_nor", load("res://assets/textures/pbr/rocks_ground_02/rocks_ground_02_nor_gl_1k.jpg"))
	visual.material_override = island_mat
	body.add_child(visual)
	var collision := CollisionShape3D.new()
	collision.shape = mesh.create_trimesh_shape()
	body.add_child(collision)
	add_child(body)

	var runway := MeshInstance3D.new()
	runway.name = "Runway"
	var runway_mesh := PlaneMesh.new()
	runway_mesh.size = Vector2(15.0, 700)
	runway.mesh = runway_mesh
	runway.position = Vector3(0, 80.07, -300)
	var runway_mat := ShaderMaterial.new()
	runway_mat.shader = load("res://shaders/runway.gdshader")
	runway_mat.set_shader_parameter("asphalt_tex", load("res://assets/textures/stylized/ash_asphalt.png"))
	runway_mat.set_shader_parameter("asphalt_nor", load("res://assets/textures/pbr/asphalt_02/asphalt_02_nor_gl_1k.jpg"))
	runway_mat.set_shader_parameter("asphalt_rough", load("res://assets/textures/pbr/asphalt_02/asphalt_02_rough_1k.jpg"))
	runway_mat.set_shader_parameter("mud_tex", load("res://assets/textures/stylized/ash_mud.png"))
	runway.material_override = runway_mat
	# A continuous slab reads as a working strip. Broken remnants stay in the ground shader.
	runway.visible = false
	add_child(runway)
	_add_broken_slabs()
	_add_runway_lights()

func _island_height(x: float, z: float) -> float:
	var nx := x / (2560.0 if x < 0.0 else 2520.0)
	var nz := (z + 40.0) / (4260.0 if z < -40.0 else 4180.0)
	var edge := sqrt(nx * nx + nz * nz)
	var height := 80.0
	if edge > 0.965:
		height -= pow((edge - 0.965) / 0.035, 1.15) * 48.0
	var runway_flat := absf(x) < 7.2 and z > -92.0 and z < 54.0
	if not runway_flat:
		var relief := smoothstep(6.2, 20.0, absf(x))
		if absf(x) < 7.2 and z <= -92.0:
			relief = 0.42
		if absf(x) < 12.0 and z > -560.0 and z < 58.0:
			relief = minf(relief, 0.34)
		height += (sin(x * 0.038) * cos(z * 0.026) * 3.2 + sin(x * 0.11 + z * 0.06) * 1.3) * relief
		if absf(x) > 42.0:
			height += sin(x * 0.021) * cos(z * 0.016) * 5.4
		var outer := maxf(smoothstep(160.0, 260.0, absf(x)), maxf(smoothstep(-520.0, -740.0, z), smoothstep(300.0, 500.0, z)))
		height += sin(x * 0.014 + 1.7) * cos(z * 0.011) * 5.2 * outer
		if z > -1100.0 and z < 120.0 and absf(x) < 70.0:
			height += sin(x * 0.17 + z * 0.09) * 0.42 + sin(x * 0.31 - z * 0.14) * 0.22
	height = _flatten_pad(height, x, z, 0.0, 52.0, 18.0)
	height = _flatten_pad(height, x, z, -46.0, 2.0, 18.0)
	height = _flatten_pad(height, x, z, 78.0, -148.0, 40.0)
	height = _flatten_pad(height, x, z, -92.0, -168.0, 22.0)
	height = _flatten_pad(height, x, z, -86.0, -62.0, 14.0)
	height = _flatten_pad(height, x, z, 46.0, 74.0, 14.0)
	height = _flatten_pad(height, x, z, -168.0, 108.0, 20.0)
	height = _flatten_pad(height, x, z, 156.0, 118.0, 20.0)
	height = _flatten_pad(height, x, z, -64.0, -28.0, 10.0)
	height = _flatten_pad(height, x, z, 36.0, 58.0, 10.0)
	height = _flatten_pad(height, x, z, -72.0, 36.0, 16.0)
	height = _flatten_pad(height, x, z, 64.0, -18.0, 12.0)
	height = _flatten_pad(height, x, z, -210.0, -70.0, 38.0)
	height = _flatten_pad(height, x, z, 198.0, -210.0, 40.0)
	height = _flatten_pad(height, x, z, -230.0, 190.0, 46.0)
	height = _flatten_pad(height, x, z, 220.0, 150.0, 28.0)
	height = _flatten_pad(height, x, z, 118.0, 86.0, 30.0)
	height = _flatten_pad(height, x, z, -128.0, -300.0, 22.0)
	height = _flatten_pad(height, x, z, 148.0, -310.0, 18.0)
	height = _flatten_pad(height, x, z, 528.0, -34.0, 22.0, 67.2)
	height = _flatten_pad(height, x, z, -54.0, -36.0, 22.0)
	height = _flatten_pad(height, x, z, 46.0, -18.0, 16.0)
	height = _flatten_pad(height, x, z, -132.0, 28.0, 28.0)
	height = _flatten_pad(height, x, z, 168.0, 36.0, 32.0)
	height = _flatten_pad(height, x, z, -148.0, -48.0, 36.0)
	height = _flatten_pad(height, x, z, 148.0, -88.0, 24.0)
	height = _flatten_pad(height, x, z, -108.0, 96.0, 18.0)
	height = _flatten_pad(height, x, z, 58.0, 118.0, 22.0)
	height = _flatten_pad(height, x, z, 36.0, 176.0, 26.0)
	height = _flatten_pad(height, x, z, -64.0, 148.0, 18.0)
	height = _flatten_pad(height, x, z, 112.0, 168.0, 24.0)
	height = _flatten_pad(height, x, z, -188.0, 72.0, 18.0)
	height = _flatten_pad(height, x, z, 210.0, -140.0, 24.0)
	height = _flatten_pad(height, x, z, -430.0, -180.0, 28.0)
	height = _flatten_pad(height, x, z, 390.0, 280.0, 28.0)
	height = _flatten_pad(height, x, z, -440.0, 270.0, 26.0)
	height = _flatten_pad(height, x, z, 360.0, -540.0, 24.0)
	height = _flatten_pad(height, x, z, -360.0, -560.0, 30.0)
	height = _flatten_pad(height, x, z, -286.0, -430.0, 32.0)
	height = _flatten_pad(height, x, z, 268.0, 46.0, 54.0)
	height = _flatten_pad(height, x, z, -96.0, 390.0, 32.0)
	height = _flatten_pad(height, x, z, 310.0, -430.0, 22.0)
	height = _flatten_pad(height, x, z, -340.0, 80.0, 20.0)
	height = _flatten_pad(height, x, z, 198.0, -210.0, 36.0)
	height = _flatten_pad(height, x, z, -210.0, -70.0, 34.0)
	height = _flatten_pad(height, x, z, -230.0, 190.0, 42.0)
	height = _flatten_pad(height, x, z, 300.0, 430.0, 34.0)
	height = _flatten_pad(height, x, z, 420.0, -120.0, 32.0)
	height = _flatten_pad(height, x, z, -620.0, -80.0, 36.0)
	height = _flatten_pad(height, x, z, -540.0, 360.0, 30.0)
	height = _flatten_pad(height, x, z, 180.0, 620.0, 32.0)
	height = _flatten_pad(height, x, z, -80.0, -980.0, 30.0)
	height = _flatten_pad(height, x, z, 470.0, -420.0, 26.0)
	height = _flatten_pad(height, x, z, -640.0, -420.0, 28.0)
	height = _flatten_pad(height, x, z, -200.0, 560.0, 28.0)
	height = _flatten_pad(height, x, z, 80.0, 540.0, 18.0)
	height = _flatten_pad(height, x, z, 86.0, 36.0, 22.0)
	height = _flatten_pad(height, x, z, -118.0, -36.0, 18.0)
	height = _flatten_pad(height, x, z, 132.0, 48.0, 28.0)
	height = _flatten_pad(height, x, z, -128.0, 148.0, 26.0)
	height = _flatten_pad(height, x, z, 210.0, 168.0, 36.0)
	height = _flatten_pad(height, x, z, -168.0, -320.0, 34.0)
	height = _flatten_pad(height, x, z, 248.0, -280.0, 32.0)
	height = _flatten_pad(height, x, z, 108.0, -248.0, 18.0)
	height = _flatten_pad(height, x, z, -36.0, -168.0, 20.0)
	height = _flatten_pad(height, x, z, 156.0, -72.0, 20.0)
	height = _flatten_pad(height, x, z, 560.0, 220.0, 52.0)
	height = _flatten_pad(height, x, z, -760.0, 180.0, 40.0)
	height = _flatten_pad(height, x, z, -788.0, 214.0, 24.0)
	height = _flatten_pad(height, x, z, 240.0, 980.0, 42.0)
	height = _flatten_pad(height, x, z, -118.0, -86.0, 24.0)
	height = _flatten_pad(height, x, z, 126.0, -96.0, 28.0)
	height = _flatten_pad(height, x, z, -96.0, 168.0, 22.0)
	height = _flatten_pad(height, x, z, 104.0, 156.0, 22.0)
	height = _flatten_pad(height, x, z, -320.0, -40.0, 26.0)
	height = _flatten_pad(height, x, z, 340.0, -60.0, 26.0)
	height = _flatten_pad(height, x, z, -720.0, -620.0, 32.0)
	height = _flatten_pad(height, x, z, 620.0, -280.0, 30.0)
	height = _flatten_pad(height, x, z, -180.0, -1320.0, 36.0)
	height = _flatten_pad(height, x, z, 640.0, 640.0, 40.0)
	height = _flatten_pad(height, x, z, -80.0, -980.0, 48.0)
	height = _flatten_pad(height, x, z, -680.0, 520.0, 28.0)
	height = _flatten_pad(height, x, z, 520.0, 780.0, 22.0)
	height = _flatten_pad(height, x, z, -480.0, -860.0, 24.0)
	height = _flatten_pad(height, x, z, 340.0, -160.0, 26.0)
	height = _flatten_pad(height, x, z, -300.0, 720.0, 22.0)
	height = _flatten_pad(height, x, z, 120.0, -1100.0, 28.0)
	height = _flatten_pad(height, x, z, 700.0, -40.0, 26.0)
	height = _flatten_pad(height, x, z, -540.0, -980.0, 26.0)
	height = _flatten_pad(height, x, z, 628.0, -72.0, 28.0)
	height = _flatten_pad(height, x, z, 612.0, 18.0, 30.0)
	height = _flatten_pad(height, x, z, -640.0, 420.0, 48.0)
	height = _flatten_pad(height, x, z, -700.0, -180.0, 42.0)
	height = _flatten_pad(height, x, z, 480.0, -820.0, 40.0)
	height = _flatten_pad(height, x, z, -700.0, 560.0, 36.0)
	height = _flatten_pad(height, x, z, 620.0, 480.0, 28.0)
	height = _flatten_pad(height, x, z, -180.0, 980.0, 22.0)
	height = _flatten_pad(height, x, z, 80.0, -1400.0, 32.0)
	height = _flatten_pad(height, x, z, -90.0, -1440.0, 24.0)
	height = _flatten_pad(height, x, z, -860.0, 640.0, 36.0)
	height = _flatten_pad(height, x, z, 760.0, 520.0, 40.0)
	height = _flatten_pad(height, x, z, -820.0, -760.0, 34.0)
	height = _flatten_pad(height, x, z, 740.0, -680.0, 32.0)
	height = _flatten_pad(height, x, z, -120.0, 1120.0, 36.0)
	height = _flatten_pad(height, x, z, 160.0, -1560.0, 34.0)
	height = _flatten_pad(height, x, z, -640.0, 980.0, 30.0)
	height = _flatten_pad(height, x, z, 680.0, 980.0, 30.0)
	height = _flatten_pad(height, x, z, -520.0, 240.0, 28.0)
	height = _flatten_pad(height, x, z, 500.0, -360.0, 32.0)
	height = _flatten_pad(height, x, z, -360.0, -720.0, 34.0)
	height = _flatten_pad(height, x, z, 430.0, 720.0, 28.0)
	height = _flatten_pad(height, x, z, -540.0, -220.0, 24.0)
	height = _flatten_pad(height, x, z, 560.0, 40.0, 26.0)
	height = _flatten_pad(height, x, z, -200.0, 860.0, 30.0)
	height = _flatten_pad(height, x, z, 180.0, 860.0, 28.0)
	height = _flatten_pad(height, x, z, -280.0, 420.0, 40.0)
	height = _flatten_pad(height, x, z, 320.0, -500.0, 40.0)
	height = _flatten_pad(height, x, z, -700.0, 300.0, 36.0)
	height = _flatten_pad(height, x, z, 300.0, 500.0, 28.0)
	height = _flatten_pad(height, x, z, -110.0, -1380.0, 28.0)
	height = _flatten_pad(height, x, z, 240.0, 300.0, 22.0)
	height = _flatten_pad(height, x, z, -1040.0, 220.0, 36.0)
	height = _flatten_pad(height, x, z, 980.0, -160.0, 34.0)
	height = _flatten_pad(height, x, z, -920.0, -1180.0, 38.0)
	height = _flatten_pad(height, x, z, 860.0, 1280.0, 36.0)
	height = _flatten_pad(height, x, z, -240.0, 1480.0, 40.0)
	height = _flatten_pad(height, x, z, 280.0, -1880.0, 36.0)
	height = _flatten_pad(height, x, z, -1080.0, 860.0, 32.0)
	height = _flatten_pad(height, x, z, 1020.0, 740.0, 32.0)
	height = _flatten_pad(height, x, z, -760.0, 1320.0, 30.0)
	height = _flatten_pad(height, x, z, 740.0, -1420.0, 30.0)
	height = _flatten_pad(height, x, z, -36.0, 8.0, 16.0)
	height = _flatten_pad(height, x, z, 30.0, -4.0, 18.0)
	height = _flatten_pad(height, x, z, -24.0, 16.0, 14.0)
	height = _flatten_pad(height, x, z, -48.0, -46.0, 18.0)
	height = _flatten_pad(height, x, z, 52.0, -62.0, 18.0)
	height = _flatten_pad(height, x, z, -720.0, 240.0, 22.0)
	height = _flatten_pad(height, x, z, 760.0, -80.0, 24.0)
	height = _flatten_pad(height, x, z, -640.0, -720.0, 22.0)
	height = _flatten_pad(height, x, z, 680.0, 420.0, 20.0)
	height = _flatten_pad(height, x, z, -860.0, -180.0, 22.0)
	height = _flatten_pad(height, x, z, 820.0, 760.0, 16.0)
	height = _flatten_pad(height, x, z, -540.0, 980.0, 20.0)
	height = _flatten_pad(height, x, z, 540.0, -980.0, 18.0)
	height = _flatten_pad(height, x, z, -980.0, 640.0, 28.0)
	height = _flatten_pad(height, x, z, 980.0, -420.0, 16.0)
	height = _flatten_pad(height, x, z, -300.0, 1180.0, 18.0)
	height = _flatten_pad(height, x, z, 360.0, 1120.0, 16.0)
	height = _flatten_pad(height, x, z, 1120.0, 260.0, 20.0)
	height = _flatten_pad(height, x, z, -1180.0, -360.0, 22.0)
	height = _flatten_pad(height, x, z, 240.0, -1480.0, 22.0)
	height = _flatten_pad(height, x, z, -200.0, 1420.0, 20.0)
	height = _flatten_pad(height, x, z, -82.0, 0.0, 22.0)
	height = _flatten_pad(height, x, z, 102.0, -4.0, 20.0)
	height = _flatten_pad(height, x, z, 90.0, -80.0, 18.0)
	height = _flatten_pad(height, x, z, 78.0, -104.0, 28.0)
	height = _flatten_pad(height, x, z, -82.0, -216.0, 36.0)
	var basin_r := Vector2(x - 528.0, z + 40.0).length()
	basin_r += sin(x * 0.11 + z * 0.07) * 7.0 + sin(x * 0.23 - z * 0.19) * 4.0
	var basin := 1.0 - smoothstep(16.0, 52.0, basin_r)
	if basin > 0.0:
		height = lerpf(height, minf(height, 67.0), basin)
	height = _ravine(height, x, z, -118.0, -86.0, 82.0, 67.0)
	height = _ravine(height, x, z, 132.0, -210.0, 90.0, 66.5)
	height = _ravine(height, x, z, 8.0, -1540.0, 280.0, 46.0)
	height = _ravine(height, x, z, -780.0, -240.0, 210.0, 50.0)
	height = _ravine(height, x, z, 820.0, -420.0, 200.0, 50.0)
	height = _ravine(height, x, z, 210.0, -1040.0, 150.0, 47.0)
	height = _ravine(height, x, z, -230.0, -900.0, 140.0, 48.0)
	height = _ravine(height, x, z, -70.0, 210.0, 64.0, 55.0)
	height = _ravine(height, x, z, 78.0, -150.0, 58.0, 63.5)
	height = _ravine(height, x, z, -76.0, -188.0, 54.0, 64.0)
	height = _ravine(height, x, z, 108.0, -540.0, 62.0, 58.0)
	height = _ravine(height, x, z, -102.0, -680.0, 66.0, 57.0)
	height = _ravine(height, x, z, 54.0, -64.0, 46.0, 64.0)
	height = _ravine(height, x, z, -62.0, -118.0, 50.0, 62.5)
	height = _ravine(height, x, z, 128.0, -900.0, 78.0, 54.0)
	height = _ravine(height, x, z, -40.0, -980.0, 70.0, 52.0)
	height = _ravine(height, x, z, 240.0, -760.0, 64.0, 56.0)
	height = _ravine(height, x, z, -640.0, 520.0, 150.0, 54.0)
	height = _ravine(height, x, z, 710.0, 180.0, 160.0, 52.0)
	height = _ravine(height, x, z, -420.0, -1280.0, 170.0, 50.0)
	height = _ravine(height, x, z, 480.0, 980.0, 150.0, 53.0)
	height = _ravine(height, x, z, 980.0, -1180.0, 180.0, 49.0)
	height = _ravine(height, x, z, -1080.0, -640.0, 170.0, 51.0)
	if edge > 1.04:
		height = 38.0
	return height

func _ravine(height: float, x: float, z: float, cx: float, cz: float, radius: float, floor_h: float) -> float:
	var dist := Vector2(x - cx, z - cz).length()
	if dist >= radius:
		return height
	var weight := 1.0 - smoothstep(radius * 0.68, radius, dist)
	return lerpf(height, minf(height, floor_h), weight)

func _flatten_pad(height: float, x: float, z: float, px: float, pz: float, radius: float, target: float = 80.0) -> float:
	var dist := Vector2(x - px, z - pz).length()
	if dist >= radius:
		return height
	var weight := 1.0 - smoothstep(radius * 0.72, radius, dist)
	return lerpf(height, target, weight)

func _island_point(x_i: int, z_i: int, width: int, heights: PackedFloat32Array) -> Vector3:
	var depth := heights.size() / width
	var x := (x_i - width / 2) * 3.4
	var z := (z_i - depth / 2) * 5.2 - 40.0
	return Vector3(x, heights[z_i * width + x_i], z)

func _add_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.set_uv(Vector2(a.x, a.z) * 0.05)
	st.add_vertex(a)
	st.set_uv(Vector2(b.x, b.z) * 0.05)
	st.add_vertex(b)
	st.set_uv(Vector2(c.x, c.z) * 0.05)
	st.add_vertex(c)

func _triplanar(diff_path: String, nor_path: String, rough_path: String, uv_scale: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load(diff_path)
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if nor_path != "":
		mat.normal_enabled = true
		mat.normal_texture = load(nor_path)
	if rough_path != "":
		mat.roughness_texture = load(rough_path)
	else:
		mat.roughness = 0.86
	return mat

func _scatter_scenery() -> void:
	var placements := [
		["res://assets/props/boulder/boulder_01_1k.gltf", Vector3(-46, 80, 24), 1.8, 20.0],
		["res://assets/props/boulder/boulder_01_1k.gltf", Vector3(42, 80, -30), 1.5, 70.0],
		["res://assets/props/boulder/boulder_01_1k.gltf", Vector3(-54, 79.2, -90), 2.1, 10.0],
		["res://assets/props/deadtree/dead_tree_trunk_1k.gltf", Vector3(26, 80, 24), 1.4, 40.0],
		["res://assets/props/deadtree/dead_tree_trunk_1k.gltf", Vector3(-24, 80, -60), 1.7, 120.0],
		["res://assets/props/boulder/boulder_01_1k.gltf", Vector3(38, 80, -8), 1.3, 15.0],
		["res://assets/props/boulder/boulder_01_1k.gltf", Vector3(-38, 80, 34), 1.7, 50.0],
		["res://assets/models/tevy/dead-spruce.glb", Vector3(-34, 79.4, 48), 1.15, 0.0],
		["res://assets/models/tevy/dead-spruce.glb", Vector3(36, 79.2, 8), 1.05, 25.0],
		["res://assets/models/tevy/dead-spruce.glb", Vector3(-32, 79.6, 18), 1.05, 40.0],
		["res://assets/props/ph/dead_tree_trunk/dead_tree_trunk_1k.gltf", Vector3(30, 79.4, 36), 1.2, 10.0],
		["res://assets/models/tevy/dead-spruce.glb", Vector3(-40, 79.1, -24), 1.1, 70.0],
		["res://assets/models/tevy/dead-thornbush.glb", Vector3(33, 79.3, -48), 1.2, 55.0],
		["res://assets/models/tevy/dead-thornbush.glb", Vector3(-26, 79.8, 16), 1.15, 20.0],
		["res://assets/models/tevy/dead-thornbush.glb", Vector3(25, 79.7, 20), 1.1, 60.0],
		["res://assets/models/tevy/dead-thornbush.glb", Vector3(-24, 79.8, -36), 1.05, 15.0],
		["res://assets/props/boulder/boulder_01_1k.gltf", Vector3(34, 80, 44), 1.2, 30.0],
		["res://assets/props/boulder/boulder_01_1k.gltf", Vector3(-42, 80, -6), 1.4, 80.0],
		["res://assets/props/boulder/boulder_01_1k.gltf", Vector3(44, 80, 62), 1.2, 25.0],
		["res://assets/models/tevy/rock-outcrop.glb", Vector3(-20.5, 80.0, 32.0), 1.15, 18.0],
		["res://assets/props/ph/rock_face_02/rock_face_02_1k.gltf", Vector3(18.4, 80.0, 30.0), 1.05, 40.0],
		["res://assets/models/tevy/wrecked-pickup.glb", Vector3(-14.6, 80.0, 24.0), 1.0, 72.0],
		["res://assets/models/tevy/rock-outcrop.glb", Vector3(15.4, 80.0, 20.0), 1.25, 6.0],
		["res://assets/models/tevy/dead-spruce.glb", Vector3(-13.8, 80.0, 40.0), 1.25, 15.0],
		["res://assets/models/tevy/fallen-log.glb", Vector3(14.4, 80.0, 30.0), 1.2, 80.0],
		["res://assets/models/tevy/scrap-wall-straight.glb", Vector3(-15.2, 80.0, 10.0), 1.0, 88.0],
		["res://assets/props/ph/rock_07/rock_07_1k.gltf", Vector3(14.8, 80.0, 38.0), 1.35, 20.0],
		["res://assets/models/tevy/rubble-heap-small.glb", Vector3(-8.6, 80.0, 58.4), 0.7, 12.0],
		["res://assets/props/ph/bark_debris_01/bark_debris_01_1k.gltf", Vector3(8.1, 80.0, 53.4), 1.15, 40.0],
		["res://assets/props/deadtree/dead_tree_trunk_1k.gltf", Vector3(-29, 80, 38), 1.2, 90.0],
		["res://assets/models/tevy/dead-spruce.glb", Vector3(40, 78.6, -70), 1.1, 80.0],
		["res://assets/models/tevy/dead-thornbush.glb", Vector3(-28, 79.6, -18), 1.1, 40.0],
		["res://assets/props/crate/wooden_crate_01_1k.gltf", Vector3(-7.4, 80.0, 58.2), 1.3, 12.0],
		["res://assets/props/crate/wooden_crate_01_1k.gltf", Vector3(7.0, 80.0, 56.4), 1.1, 40.0],
		["res://assets/props/barrel/Barrel_01_1k.gltf", Vector3(-9.2, 80.0, 57.0), 1.0, 0.0],
		["res://assets/props/barrel/Barrel_01_1k.gltf", Vector3(-13.2, 80.0, 9.2), 1.0, 30.0],
	]
	for item in placements:
		var pos: Vector3 = item[1]
		pos.y = _island_height(pos.x, pos.z)
		_instance_model(item[0], pos, Vector3.ONE * float(item[2]), float(item[3]))

func _add_runway_lights() -> void:
	# A line of posts along the dirt reads as a runway edge. Leave the strip unmarked.
	return
	for i in 18:
		if i % 3 != 0:
			continue
		var side := -12.6 if i % 2 == 0 else 13.1
		var post := MeshInstance3D.new()
		var post_mesh := CylinderMesh.new()
		post_mesh.top_radius = 0.03
		post_mesh.bottom_radius = 0.045
		post_mesh.height = 0.22 if i % 4 == 0 else 0.12
		post.mesh = post_mesh
		post.position = Vector3(side, 80.12, 48 - i * 28)
		post.rotation_degrees = Vector3(18.0 if i % 4 == 0 else 62.0, float(i * 17), 8.0)
		var post_mat := StandardMaterial3D.new()
		post_mat.albedo_color = Color(0.18, 0.15, 0.12)
		post_mat.metallic = 0.15
		post_mat.roughness = 0.88
		post.material_override = post_mat
		add_child(post)

func _add_broken_slabs() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 19
	var z := 28.0
	while z > -480.0:
		if rng.randf() < 0.42:
			z -= rng.randf_range(14.0, 26.0)
			continue
		var side := -1.0 if rng.randf() < 0.5 else 1.0
		var x := side * rng.randf_range(10.6, 18.5)
		var path := "res://assets/models/tevy/rock-outcrop.glb"
		if rng.randf() < 0.4:
			path = "res://assets/models/tevy/dead-thornbush.glb"
		elif rng.randf() < 0.25:
			path = "res://assets/props/ph/rock_face_02/rock_face_02_1k.gltf"
		var scale := rng.randf_range(0.7, 1.2)
		_instance_model(path, Vector3(x, _island_height(x, z), z), Vector3.ONE * scale, rng.randf_range(0.0, 360.0))
		z -= rng.randf_range(11.0, 22.0)

func _add_runway_edges() -> void:
	return

func _billow_mesh(size: Vector2, cells: Vector2i, amp: float, seed: int) -> ArrayMesh:
	var noise := FastNoiseLite.new()
	noise.seed = seed
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.03
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 4
	var nx := cells.x
	var nz := cells.y
	var heights := PackedFloat32Array()
	heights.resize((nx + 1) * (nz + 1))
	for z_i in nz + 1:
		for x_i in nx + 1:
			var wx := (float(x_i) / float(nx) - 0.5) * size.x
			var wz := (float(z_i) / float(nz) - 0.5) * size.y
			var h := noise.get_noise_2d(wx, wz) * amp
			h += noise.get_noise_2d(wx * 2.15 + 80.0, wz * 2.15 - 40.0) * amp * 0.35
			h = clampf(h, -amp * 0.85, amp * 0.85)
			heights[z_i * (nx + 1) + x_i] = h
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z_i in nz:
		for x_i in nx:
			var corners := [
				Vector2i(x_i, z_i),
				Vector2i(x_i + 1, z_i),
				Vector2i(x_i + 1, z_i + 1),
				Vector2i(x_i, z_i + 1),
			]
			var pts: Array[Vector3] = []
			for corner in corners:
				var wx := (float(corner.x) / float(nx) - 0.5) * size.x
				var wz := (float(corner.y) / float(nz) - 0.5) * size.y
				pts.append(Vector3(wx, heights[corner.y * (nx + 1) + corner.x], wz))
			for tri in [[0, 1, 2], [0, 2, 3]]:
				var a: Vector3 = pts[tri[0]]
				var b: Vector3 = pts[tri[1]]
				var c: Vector3 = pts[tri[2]]
				var normal := (b - a).cross(c - a).normalized()
				if normal.y < 0.0:
					normal = -normal
				for point in [a, b, c]:
					var lift := clampf((point.y + amp) / maxf(amp * 2.0, 0.1), 0.0, 1.0)
					st.set_color(Color(0.55 + lift * 0.4, 0.58 + lift * 0.34, 0.48 + lift * 0.28))
					st.set_normal(normal)
					st.add_vertex(point)
	return st.commit()

func _fog_layer(mesh: ArrayMesh, height: float, color: Color, noise_scale: float, drift: float, wave_amp: float, priority: int = 0) -> void:
	var fog := MeshInstance3D.new()
	fog.mesh = mesh
	fog.position = Vector3(0, height, -40)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/fog_sea.gdshader")
	mat.render_priority = priority
	mat.set_shader_parameter("fog_color", color)
	mat.set_shader_parameter("noise_scale", noise_scale)
	mat.set_shader_parameter("drift", drift)
	mat.set_shader_parameter("wave_amp", wave_amp)
	fog.material_override = mat
	fog.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(fog)

func _add_fog_sea() -> void:
	_fog_layer(_billow_mesh(Vector2(12800, 14200), Vector2i(96, 108), 12.0, 11), 54.0, Color(0.18, 0.20, 0.19, 1.0), 0.012, 0.01, 1.7, 0)
	_fog_layer(_billow_mesh(Vector2(13000, 14400), Vector2i(140, 156), 10.5, 23), 61.5, Color(0.23, 0.25, 0.23, 1.0), 0.02, 0.014, 1.6, 1)
	_fog_layer(_billow_mesh(Vector2(5200, 6400), Vector2i(160, 188), 9.4, 41), 67.2, Color(0.26, 0.28, 0.25, 1.0), 0.03, 0.02, 1.5, 2)
	_fog_layer(_billow_mesh(Vector2(3600, 4200), Vector2i(160, 180), 8.2, 53), 70.4, Color(0.28, 0.30, 0.26, 1.0), 0.036, 0.026, 1.4, 3)
	_add_basin_fog()
	_add_ravine_fog()

func _add_basin_fog() -> void:
	var fog := MeshInstance3D.new()
	fog.mesh = _billow_mesh(Vector2(250, 250), Vector2i(80, 80), 11.5, 19)
	fog.position = Vector3(528.0, 72.8, -40.0)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/fog_sea.gdshader")
	mat.render_priority = 4
	mat.set_shader_parameter("fog_color", Color(0.22, 0.24, 0.21, 1.0))
	mat.set_shader_parameter("crest_color", Color(0.28, 0.30, 0.26, 1.0))
	mat.set_shader_parameter("deep_color", Color(0.10, 0.12, 0.11, 1.0))
	mat.set_shader_parameter("shore_depth", 14.0)
	mat.set_shader_parameter("noise_scale", 0.062)
	mat.set_shader_parameter("drift", 0.028)
	mat.set_shader_parameter("wave_amp", 2.35)
	mat.set_shader_parameter("basin_center", Vector2(528.0, -40.0))
	mat.set_shader_parameter("basin_radius", 78.0)
	fog.material_override = mat
	fog.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(fog)
	var veil := MeshInstance3D.new()
	veil.mesh = _billow_mesh(Vector2(270, 270), Vector2i(56, 56), 8.4, 29)
	veil.position = Vector3(528.0, 76.6, -40.0)
	var veil_mat := ShaderMaterial.new()
	veil_mat.shader = load("res://shaders/fog_sea.gdshader")
	veil_mat.render_priority = 5
	veil_mat.set_shader_parameter("fog_color", Color(0.25, 0.27, 0.23, 1.0))
	veil_mat.set_shader_parameter("crest_color", Color(0.31, 0.33, 0.28, 1.0))
	veil_mat.set_shader_parameter("deep_color", Color(0.12, 0.14, 0.12, 1.0))
	veil_mat.set_shader_parameter("noise_scale", 0.06)
	veil_mat.set_shader_parameter("drift", 0.03)
	veil_mat.set_shader_parameter("wave_amp", 1.9)
	veil_mat.set_shader_parameter("veil", 1.0)
	veil_mat.set_shader_parameter("shore_depth", 11.0)
	veil_mat.set_shader_parameter("basin_center", Vector2(528.0, -40.0))
	veil_mat.set_shader_parameter("basin_radius", 86.0)
	veil.material_override = veil_mat
	veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(veil)
	var haze := MeshInstance3D.new()
	haze.mesh = _billow_mesh(Vector2(280, 280), Vector2i(60, 60), 7.6, 37)
	haze.position = Vector3(528.0, 79.2, -40.0)
	var haze_mat := ShaderMaterial.new()
	haze_mat.shader = load("res://shaders/fog_sea.gdshader")
	haze_mat.render_priority = 6
	haze_mat.set_shader_parameter("fog_color", Color(0.27, 0.29, 0.24, 1.0))
	haze_mat.set_shader_parameter("crest_color", Color(0.33, 0.35, 0.29, 1.0))
	haze_mat.set_shader_parameter("deep_color", Color(0.14, 0.16, 0.13, 1.0))
	haze_mat.set_shader_parameter("noise_scale", 0.055)
	haze_mat.set_shader_parameter("drift", 0.034)
	haze_mat.set_shader_parameter("wave_amp", 1.55)
	haze_mat.set_shader_parameter("veil", 1.0)
	haze_mat.set_shader_parameter("shore_depth", 8.5)
	haze_mat.set_shader_parameter("basin_center", Vector2(528.0, -40.0))
	haze_mat.set_shader_parameter("basin_radius", 94.0)
	haze.material_override = haze_mat
	haze.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(haze)

func _add_ravine_fog() -> void:
	var pockets := [
		[Vector3(-118.0, 74.6, -86.0), 54.0],
		[Vector3(132.0, 74.4, -210.0), 58.0],
		[Vector3(8.0, 68.0, -1540.0), 240.0],
		[Vector3(-780.0, 68.0, -240.0), 180.0],
		[Vector3(820.0, 68.0, -420.0), 170.0],
		[Vector3(210.0, 66.5, -1040.0), 140.0],
		[Vector3(-230.0, 66.5, -900.0), 128.0],
		[Vector3(78.0, 72.4, -150.0), 52.0],
		[Vector3(-76.0, 72.6, -188.0), 48.0],
		[Vector3(108.0, 68.8, -540.0), 56.0],
		[Vector3(-102.0, 68.4, -680.0), 60.0],
		[Vector3(54.0, 70.2, -64.0), 42.0],
		[Vector3(-62.0, 69.4, -118.0), 46.0],
		[Vector3(128.0, 62.4, -900.0), 72.0],
		[Vector3(-40.0, 60.5, -980.0), 64.0],
		[Vector3(240.0, 63.2, -760.0), 58.0],
		[Vector3(-640.0, 62.0, 520.0), 120.0],
		[Vector3(710.0, 60.5, 180.0), 128.0],
		[Vector3(-420.0, 58.5, -1280.0), 136.0],
		[Vector3(480.0, 61.0, 980.0), 120.0],
		[Vector3(980.0, 57.5, -1180.0), 140.0],
		[Vector3(-1080.0, 59.0, -640.0), 132.0],
	]
	for pocket in pockets:
		var fog := MeshInstance3D.new()
		var radius: float = pocket[1]
		fog.mesh = _billow_mesh(Vector2(radius * 2.3, radius * 2.3), Vector2i(56, 56), 8.4, int(radius))
		var pocket_pos: Vector3 = pocket[0]
		pocket_pos.y += 3.2
		fog.position = pocket_pos
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/fog_sea.gdshader")
		mat.render_priority = 4
		mat.set_shader_parameter("fog_color", Color(0.22, 0.24, 0.21, 1.0))
		mat.set_shader_parameter("crest_color", Color(0.28, 0.30, 0.26, 1.0))
		mat.set_shader_parameter("deep_color", Color(0.10, 0.12, 0.11, 1.0))
		mat.set_shader_parameter("shore_depth", 12.5)
		mat.set_shader_parameter("noise_scale", 0.055)
		mat.set_shader_parameter("drift", 0.026)
		mat.set_shader_parameter("wave_amp", 2.05)
		mat.set_shader_parameter("basin_center", Vector2(pocket[0].x, pocket[0].z))
		mat.set_shader_parameter("basin_radius", radius * 1.18)
		var crown := MeshInstance3D.new()
		crown.mesh = fog.mesh
		crown.position = pocket_pos + Vector3(0.0, 2.6, 0.0)
		var crown_mat := ShaderMaterial.new()
		crown_mat.shader = load("res://shaders/fog_sea.gdshader")
		crown_mat.render_priority = 5
		crown_mat.set_shader_parameter("fog_color", Color(0.26, 0.28, 0.24, 1.0))
		crown_mat.set_shader_parameter("crest_color", Color(0.32, 0.34, 0.28, 1.0))
		crown_mat.set_shader_parameter("deep_color", Color(0.13, 0.15, 0.12, 1.0))
		crown_mat.set_shader_parameter("shore_depth", 8.0)
		crown_mat.set_shader_parameter("noise_scale", 0.062)
		crown_mat.set_shader_parameter("drift", 0.03)
		crown_mat.set_shader_parameter("wave_amp", 1.55)
		crown_mat.set_shader_parameter("veil", 1.0)
		crown_mat.set_shader_parameter("basin_center", Vector2(pocket[0].x, pocket[0].z))
		crown_mat.set_shader_parameter("basin_radius", radius * 1.32)
		crown.material_override = crown_mat
		crown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(crown)
		fog.material_override = mat
		fog.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(fog)

func _add_far_islands() -> void:
	var marks := [
		["res://assets/models/tevy/cliff-face.glb", Vector3(-3180.0, 58.0, -720.0), 1.45, 20.0],
		["res://assets/models/tevy/radio-mast-camp.glb", Vector3(-3220.0, 74.0, -760.0), 1.15, 12.0],
		["res://assets/models/tevy/cooling-tower.glb", Vector3(-3260.0, 62.0, -680.0), 0.5, 18.0],
		["res://assets/models/tevy/cliff-face.glb", Vector3(3120.0, 56.0, -420.0), 1.55, -40.0],
		["res://assets/models/tevy/lattice-tv-tower.glb", Vector3(3160.0, 72.0, -460.0), 0.2, 0.0],
		["res://assets/models/tevy/cliff-face.glb", Vector3(-280.0, 54.0, -4480.0), 1.7, 8.0],
		["res://assets/models/tevy/steam-stack.glb", Vector3(-240.0, 78.0, -4500.0), 5.2, 0.0],
		["res://assets/models/tevy/cliff-face.glb", Vector3(340.0, 55.0, 4360.0), 1.5, 160.0],
		["res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(370.0, 70.0, 4330.0), 1.15, 24.0],
		["res://assets/models/tevy/gas-tanks.glb", Vector3(3220.0, 58.0, 560.0), 0.7, -20.0],
	]
	for mark in marks:
		var node := _instance_model(mark[0], mark[1], Vector3.ONE * float(mark[2]), float(mark[3]))
		if node:
			node.name = "FarIsland"

func _add_concrete_pads() -> void:
	var pads := [
		[Vector3(-46.0, 0.0, 2.0), Vector3(18.0, 0.08, 12.0), 90.0],
		[Vector3(78.0, 0.0, -148.0), Vector3(24.0, 0.08, 30.0), -18.0],
		[Vector3(-72.0, 0.0, 36.0), Vector3(16.0, 0.08, 14.0), 12.0],
		[Vector3(-210.0, 0.0, -70.0), Vector3(36.0, 0.08, 28.0), 8.0],
		[Vector3(198.0, 0.0, -210.0), Vector3(28.0, 0.08, 40.0), -24.0],
		[Vector3(-230.0, 0.0, 190.0), Vector3(42.0, 0.08, 34.0), 16.0],
		[Vector3(118.0, 0.0, 86.0), Vector3(28.0, 0.08, 18.0), 8.0],
	]
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load("res://assets/textures/stylized/ash_concrete.png")
	mat.albedo_color = Color(0.62, 0.58, 0.50)
	mat.normal_enabled = true
	mat.normal_texture = load("res://assets/textures/pbr/concrete_floor_worn_001/concrete_floor_worn_001_nor_gl_1k.jpg")
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(0.16, 0.16, 0.16)
	mat.roughness = 0.96
	mat.albedo_color = Color(0.34, 0.34, 0.32)
	for pad in pads:
		var slab := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = pad[1]
		slab.mesh = mesh
		var pos: Vector3 = pad[0]
		pos.y = _island_height(pos.x, pos.z) + 0.04
		slab.position = pos
		slab.rotation_degrees.y = pad[2]
		slab.material_override = mat
		add_child(slab)

func _add_apron() -> void:
	return

func _add_windsock() -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.03
	pole_mesh.bottom_radius = 0.04
	pole_mesh.height = 3.2
	pole.mesh = pole_mesh
	pole.position = Vector3(-14.5, 81.35, 18)
	pole.rotation_degrees = Vector3(78, 20, 64)
	var pole_mat := StandardMaterial3D.new()
	pole_mat.albedo_color = Color(0.32, 0.28, 0.22)
	pole_mat.metallic = 0.12
	pole_mat.roughness = 0.86
	pole.material_override = pole_mat
	add_child(pole)
	for i in 2:
		var band := MeshInstance3D.new()
		var band_mesh := CylinderMesh.new()
		band_mesh.top_radius = 0.12 - i * 0.02
		band_mesh.bottom_radius = 0.16 - i * 0.02
		band_mesh.height = 0.22
		band.mesh = band_mesh
		band.rotation_degrees = Vector3(82, 16, 70)
		band.position = Vector3(-13.2 + i * 0.28, 80.28, 17.4)
		var band_mat := StandardMaterial3D.new()
		band_mat.albedo_color = Color(0.48, 0.22, 0.14) if i % 2 == 0 else Color(0.55, 0.52, 0.44)
		band.material_override = band_mat
		add_child(band)

func _dress_hangar_shell() -> void:
	var iron := StandardMaterial3D.new()
	iron.albedo_texture = load("res://assets/textures/pbr/rusty_corrugated_iron/rusty_corrugated_iron_diff_1k.jpg")
	iron.normal_enabled = true
	iron.normal_texture = load("res://assets/textures/pbr/rusty_corrugated_iron/rusty_corrugated_iron_nor_gl_1k.jpg")
	iron.uv1_triplanar = true
	iron.uv1_scale = Vector3(1.6, 1.6, 1.6)
	iron.albedo_color = Color(0.55, 0.42, 0.32)
	iron.metallic = 0.42
	iron.roughness = 0.66
	for side in [-1.0, 1.0]:
		var leaf := MeshInstance3D.new()
		var leaf_mesh := BoxMesh.new()
		leaf_mesh.size = Vector3(3.4, 5.6, 0.12)
		leaf.mesh = leaf_mesh
		leaf.position = Vector3(side * 10.4, 82.7, 41.2)
		leaf.rotation_degrees = Vector3(0.0, side * 18.0, side * -8.0)
		leaf.material_override = iron
		add_child(leaf)
	var heights := [3.2, 4.6, 2.4, 5.1, 3.8, 2.8, 4.2]
	for i in heights.size():
		var strip := MeshInstance3D.new()
		var strip_mesh := BoxMesh.new()
		var tall: float = heights[i]
		strip_mesh.size = Vector3(2.6, tall, 0.1)
		strip.mesh = strip_mesh
		strip.position = Vector3(-9.1 + float(i) * 3.05, 86.0 + tall * 0.5, 63.2)
		strip.material_override = iron
		add_child(strip)

func _drop_hangar_walls(hangar: Node) -> void:
	if hangar == null:
		return
	for wall_name in ["Back", "Left", "Right"]:
		var wall := hangar.find_child(wall_name, true, false) as Node3D
		if wall == null:
			continue
		wall.scale.y = 13.2 if wall_name == "Back" else 6.0
		wall.position.y = 6.6 if wall_name == "Back" else 3.0
		if wall_name == "Back":
			wall.scale.x = 22.2
		else:
			wall.scale.z = 24.6
	var beam := hangar.find_child("Cube", true, false) as Node3D
	if beam:
		beam.visible = false
	_dress_hangar_shell()

func _restyle_hangar(hangar: Node) -> void:
	if hangar == null:
		return
	var metal := StandardMaterial3D.new()
	metal.albedo_texture = load("res://assets/textures/pbr/rusty_corrugated_iron/rusty_corrugated_iron_diff_1k.jpg")
	metal.normal_enabled = false
	metal.uv1_triplanar = true
	metal.albedo_color = Color(0.36, 0.24, 0.20)
	metal.uv1_scale = Vector3(1.6, 1.6, 1.6)
	metal.metallic = 0.04
	metal.roughness = 0.96
	metal.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_texture = load("res://assets/textures/stylized/ash_concrete.png")
	floor_mat.normal_enabled = false
	floor_mat.uv1_triplanar = true
	floor_mat.uv1_scale = Vector3(0.55, 0.55, 0.55)
	floor_mat.albedo_color = Color(0.28, 0.24, 0.22)
	floor_mat.roughness = 0.97
	floor_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	_apply_material(hangar, metal, floor_mat)
	_hide_named_floor(hangar)

func _bury_hangar_floor(hangar: Node) -> void:
	if hangar == null:
		return
	var stack: Array[Node] = [hangar]
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		if current is MeshInstance3D:
			var mesh := current as MeshInstance3D
			var label := String(mesh.name).to_lower()
			if label.contains("floor") or label.contains("slab"):
				mesh.visible = false
		for child in current.get_children():
			stack.append(child)

func _hide_named_floor(node: Node) -> void:
	if node is MeshInstance3D and String(node.name).to_lower().contains("floor"):
		(node as MeshInstance3D).visible = false
	for child in node.get_children():
		_hide_named_floor(child)

func _apply_material(node: Node, metal: Material, floor_mat: Material) -> void:
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		mesh_node.material_override = floor_mat if String(node.name).to_lower().contains("floor") else metal
	for child in node.get_children():
		_apply_material(child, metal, floor_mat)

func _instance_model(path: String, pos: Vector3, scale: Vector3, yaw_deg: float) -> Node3D:
	var use_scale := scale
	if path.ends_with("rock-outcrop.glb") or path.ends_with("limestone-rock-small.glb") or path.ends_with("mossy-rocks.glb"):
		path = "res://assets/props/boulder/boulder_01_1k.gltf"
		use_scale = scale * 1.15
	elif path.contains("rock_07"):
		use_scale = scale * 8.0
	elif path.contains("rock_09"):
		use_scale = scale * 12.0
	var packed := load(path) as PackedScene
	if packed == null:
		return null
	var node := packed.instantiate() as Node3D
	node.position = pos
	node.scale = use_scale
	node.rotation_degrees.y = yaw_deg
	add_child(node)
	_prepare_prop(node)
	var low := path.to_lower()
	if "barrier" in low or "rubble" in low or "fence" in low or "limestone" in low or "rock-outcrop" in low or "barricade" in low:
		_grime(node, Color(0.58, 0.56, 0.5))
	if "cliff-face" in low or "mossy-rocks" in low or "rock-outcrop" in low or "rock_face" in low or "boulder" in low or "rock_07" in low or "rock_09" in low:
		_ash_rock(node)
	if "steel-drum-red" in low or "jerrycan" in low or "barrel" in low:
		_rust_paint(node, Color(0.28, 0.16, 0.11))
	if "wreck" in low or "sedan" in low or "truck" in low or "utility-vehicle" in low or "pickup" in low or "wrecked-bus" in low or "ambulance" in low or "helicopter" in low:
		_rust_paint(node, Color(0.46, 0.40, 0.32))
	if "gas-tanks" in low or "crane" in low or "cooling-tower" in low or "silo" in low:
		_grime(node, Color(0.40, 0.32, 0.24))
		_dull_metal(node)
	if "dead-spruce" in low or "spooky-tree" in low or "dead_tree" in low or "thorn" in low:
		_grime(node, Color(0.62, 0.58, 0.48))
	if "grass" in low or "weed" in low or "shrub" in low:
		_grime(node, Color(0.78, 0.74, 0.58))
	return node

func _ash_rock(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh:
			for i in mesh.mesh.get_surface_count():
				var source := mesh.get_active_material(i)
				if source is BaseMaterial3D and (source as BaseMaterial3D).albedo_texture:
					var copy := (source as BaseMaterial3D).duplicate() as BaseMaterial3D
					var source_path := String(copy.albedo_texture.resource_path).to_lower()
					if "cliff" in source_path or "mossy" in source_path:
						var baked := _ash_texture(copy.albedo_texture)
						if baked:
							copy.albedo_texture = baked
						copy.albedo_color = Color(0.52, 0.53, 0.50)
					else:
						copy.albedo_color = Color(0.42, 0.43, 0.41)
					copy.roughness = maxf(copy.roughness, 0.95)
					copy.metallic = 0.0
					mesh.set_surface_override_material(i, copy)
	for child in node.get_children():
		_ash_rock(child)

var _file_textures := {}

func _file_texture(path: String) -> Texture2D:
	if _file_textures.has(path):
		return _file_textures[path]
	var loaded := load(path)
	if loaded is Texture2D:
		_file_textures[path] = loaded
		return loaded
	var img := Image.new()
	if img.load(path) != OK:
		return null
	var tex := ImageTexture.create_from_image(img)
	_file_textures[path] = tex
	return tex

func _ash_texture(tex: Texture2D) -> Texture2D:
	var path := String(tex.resource_path).to_lower()
	if "cliff" in path:
		var cliff := _file_texture("res://assets/textures/cliff_face_ash.png")
		return cliff if cliff else tex
	if "mossy" in path:
		var moss := _file_texture("res://assets/textures/mossy_rocks_ash.png")
		return moss if moss else tex
	if "outcrop" in path:
		var outcrop := _file_texture("res://assets/textures/rock_outcrop_ash.png")
		return outcrop if outcrop else tex
	if "rock_face" in path:
		var face := _file_texture("res://assets/textures/rock_face_ash.png")
		return face if face else tex
	return tex

func _dull_metal(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh:
			for i in mesh.mesh.get_surface_count():
				var source := mesh.get_active_material(i)
				if source == null:
					source = mesh.mesh.surface_get_material(i)
				if source is BaseMaterial3D:
					var copy := (source as BaseMaterial3D).duplicate() as BaseMaterial3D
					copy.metallic = minf(copy.metallic, 0.45)
					copy.roughness = maxf(copy.roughness, 0.72)
					copy.albedo_color = copy.albedo_color * Color(0.62, 0.52, 0.42)
					mesh.set_surface_override_material(i, copy)
				else:
					var rust := StandardMaterial3D.new()
					rust.albedo_texture = load("res://assets/textures/pbr/rusty_metal_02/rusty_metal_02_diff_1k.jpg")
					rust.albedo_color = Color(0.46, 0.32, 0.22)
					rust.roughness = 0.92
					rust.metallic = 0.12
					mesh.set_surface_override_material(i, rust)
	for child in node.get_children():
		_dull_metal(child)

func _rust_paint(node: Node, tint: Color) -> void:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh:
			for i in mesh.mesh.get_surface_count():
				var source := mesh.get_active_material(i)
				var painted := StandardMaterial3D.new()
				painted.roughness = 0.78
				painted.metallic = 0.18
				painted.albedo_color = tint
				if source is BaseMaterial3D:
					var base := source as BaseMaterial3D
					painted.albedo_texture = base.albedo_texture
					if base.roughness_texture:
						painted.roughness_texture = base.roughness_texture
					if base.metallic_texture:
						painted.metallic_texture = base.metallic_texture
					if base.normal_texture:
						painted.normal_enabled = true
						painted.normal_texture = base.normal_texture
						painted.normal_scale = 0.7
				mesh.set_surface_override_material(i, painted)
	for child in node.get_children():
		_rust_paint(child, tint)

func _grime(node: Node, tint: Color) -> void:
	if node == null:
		return
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh:
			for i in mesh.mesh.get_surface_count():
				var source := mesh.get_active_material(i)
				if source is BaseMaterial3D:
					var copy := (source as BaseMaterial3D).duplicate() as BaseMaterial3D
					copy.albedo_color = copy.albedo_color * tint
					copy.roughness = maxf(copy.roughness, 0.82)
					mesh.set_surface_override_material(i, copy)
	for child in node.get_children():
		_grime(child, tint)

func _prepare_prop(node: Node) -> void:
	if node is RigidBody3D:
		var body := node as RigidBody3D
		body.freeze = true
		body.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
		body.collision_layer = 0
		body.collision_mask = 0
	if node is MeshInstance3D:
		_prepare_mesh(node as MeshInstance3D)
	for child in node.get_children():
		_prepare_prop(child)

func _prepare_mesh(mesh: MeshInstance3D) -> void:
	if mesh.mesh == null:
		return
	var mesh_key := String(mesh.name).to_lower()
	for i in mesh.mesh.get_surface_count():
		var source := mesh.get_active_material(i)
		if source == null:
			var fallback := StandardMaterial3D.new()
			fallback.albedo_color = Color(0.28, 0.25, 0.2)
			fallback.roughness = 0.9
			mesh.set_surface_override_material(i, fallback)
			continue
		var mat_key := String(source.resource_name).to_lower()
		var tex_key := ""
		if source is BaseMaterial3D and (source as BaseMaterial3D).albedo_texture:
			tex_key = String((source as BaseMaterial3D).albedo_texture.resource_path).to_lower()
		var key := mesh_key + " " + mat_key + " " + tex_key
		if source is BaseMaterial3D:
			var copy := (source as BaseMaterial3D).duplicate() as BaseMaterial3D
			var changed := false
			if copy.emission_enabled or copy.emission_energy_multiplier > 0.01 or copy.emission_texture:
				copy.emission_enabled = false
				copy.emission_energy_multiplier = 0.0
				copy.emission_texture = null
				changed = true
			var chain_wire := ("chainlink" in key and "wire" in key) or "fence_wire" in key or "chainlink_fence_wire" in key or ("fence" in key and "wire" in key)
			var foliage := "shrub" in key or "weed" in key or "grass" in key or "leaf" in key or "thorn" in key or "needle" in key or "mesh_site" in key
			var see_through := copy.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or chain_wire or foliage
			if see_through and copy.albedo_texture:
				if chain_wire or (_texture_needs_luma_cutout(copy.albedo_texture) and not foliage):
					var cut := ShaderMaterial.new()
					cut.shader = load("res://shaders/cutout.gdshader")
					cut.set_shader_parameter("albedo_tex", copy.albedo_texture)
					cut.set_shader_parameter("cutoff", 0.14 if chain_wire else 0.22)
					cut.set_shader_parameter("tint", Color(0.55, 0.52, 0.44) if chain_wire else Color(0.28, 0.27, 0.2))
					mesh.set_surface_override_material(i, cut)
					continue
				copy.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				copy.alpha_scissor_threshold = 0.38
				copy.cull_mode = BaseMaterial3D.CULL_DISABLED
				copy.metallic = minf(copy.metallic, 0.08)
				copy.roughness = maxf(copy.roughness, 0.78)
				changed = true
			if foliage or "thorn_twig" in key or "thorn_leaves" in key or "thorn_spine" in key or "deadwood" in key:
				copy.albedo_color = copy.albedo_color * Color(0.62, 0.58, 0.46)
				copy.roughness = maxf(copy.roughness, 0.86)
				copy.metallic = 0.0
				changed = true
			if "barrier" in key or "rock_moss" in key or "namaqualand" in key or "mossy" in key or "rubble" in key or "fence" in key or "barricade" in key:
				copy.albedo_color = copy.albedo_color * Color(0.7, 0.66, 0.58)
				copy.roughness = maxf(copy.roughness, 0.86)
				copy.metallic = 0.0
				changed = true
			if "barrel" in key or "canister" in key:
				copy.albedo_color = copy.albedo_color * Color(0.42, 0.36, 0.28)
				copy.roughness = maxf(copy.roughness, 0.82)
				copy.metallic = minf(copy.metallic, 0.2)
				changed = true
			if not foliage and copy.albedo_color.r > 0.82 and copy.albedo_color.g > 0.82 and copy.albedo_color.b > 0.78:
				copy.albedo_color = copy.albedo_color * Color(0.58, 0.54, 0.46)
				copy.roughness = maxf(copy.roughness, 0.78)
				copy.metallic = minf(copy.metallic, 0.22)
				changed = true
			if changed:
				mesh.set_surface_override_material(i, copy)

func _texture_needs_luma_cutout(tex: Texture2D) -> bool:
	if tex == null:
		return false
	var key := tex.get_rid()
	if _cutout_cache.has(key):
		return bool(_cutout_cache[key])
	var needs := false
	var img := tex.get_image()
	if img:
		if img.is_compressed():
			img.decompress()
		needs = img.detect_alpha() == Image.ALPHA_NONE
	_cutout_cache[key] = needs
	return needs

func seat_model(node: Node3D, radius: float) -> void:
	if node == null:
		return
	var box := _world_aabb(node)
	if box.size.length() < 0.05:
		return
	var cx := node.global_position.x
	var cz := node.global_position.z
	var reach := maxf(radius, 2.0)
	var ground := _island_height(cx, cz)
	ground = minf(ground, _island_height(cx + reach, cz))
	ground = minf(ground, _island_height(cx - reach, cz))
	ground = minf(ground, _island_height(cx, cz + reach))
	ground = minf(ground, _island_height(cx, cz - reach))
	ground = minf(ground, _island_height(cx + reach * 0.7, cz + reach * 0.7))
	ground = minf(ground, _island_height(cx - reach * 0.7, cz - reach * 0.7))
	var bottom := box.position.y
	var delta := (ground - 0.14) - bottom
	if absf(delta) > 0.04 and absf(delta) < 36.0:
		node.global_position.y += delta

func _world_aabb(node: Node) -> AABB:
	var box := AABB()
	var started := false
	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		if current is MeshInstance3D:
			var mesh := current as MeshInstance3D
			if mesh.mesh:
				var local := mesh.get_aabb()
				var xf := mesh.global_transform
				var corners := [
					xf * local.position,
					xf * (local.position + Vector3(local.size.x, 0, 0)),
					xf * (local.position + Vector3(0, local.size.y, 0)),
					xf * (local.position + Vector3(0, 0, local.size.z)),
					xf * (local.position + Vector3(local.size.x, local.size.y, 0)),
					xf * (local.position + Vector3(local.size.x, 0, local.size.z)),
					xf * (local.position + Vector3(0, local.size.y, local.size.z)),
					xf * (local.position + local.size),
				]
				for corner in corners:
					if not started:
						box = AABB(corner, Vector3.ZERO)
						started = true
					else:
						box = box.expand(corner)
		for child in current.get_children():
			stack.append(child)
	return box

func _collision_box(node_name: String, pos: Vector3, size: Vector3, yaw_deg: float = 0.0) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.rotation_degrees.y = yaw_deg
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _static_box(node_name: String, pos: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	mesh_instance.material_override = mat
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	var physics_material := PhysicsMaterial.new()
	physics_material.friction = 0.04
	physics_material.bounce = 0.0
	body.physics_material_override = physics_material
	add_child(body)

func _face_walk(direction: Vector3) -> void:
	var flat := Vector3(direction.x, 0.0, direction.z)
	if flat.length() < 0.05:
		return
	player.look_at(player.global_position + flat.normalized(), Vector3.UP)
	player.camera.rotation = Vector3(deg_to_rad(-12.0), 0.0, 0.0)

func _prepare_airworthy() -> void:
	aircraft.install_part("wing_kit")
	aircraft.install_part("gear_kit")
	aircraft.install_part("fuel_kit")
	aircraft.install_part("starter_kit")
	aircraft.install_part("battery")
	aircraft.add_fuel(40.0)

func _spawn_repair_route() -> void:
	_instance_model("res://assets/props/crate/wooden_crate_01_1k.gltf", Vector3(-7.2, 80.16, 60.5), Vector3.ONE * 1.6, 8.0)
	_instance_model("res://assets/props/barrel/Barrel_01_1k.gltf", Vector3(-14.4, 80.0, 8.4), Vector3.ONE, 0.0)
	_instance_model("res://assets/props/barrel/Barrel_01_1k.gltf", Vector3(-13.3, 80.0, 7.4), Vector3.ONE, 25.0)
	_collision_box("Generator", Vector3(-8.2, 80.7, 49.5), Vector3(1.4, 1.3, 1.1))
	var can_spot := Vector3(528.0, 0.0, -40.0)
	can_spot.y = _island_height(can_spot.x, can_spot.z)
	_instance_model("res://assets/props/crate/wooden_crate_01_1k.gltf", can_spot, Vector3.ONE * 1.2, 18.0)
	_add_item("wing_kit", "листы и заклёпки", Vector3(-7.2, 80.78, 60.5), Vector3(0.8, 0.25, 0.5), Color(0.7, 0.72, 0.68))
	_add_item("gear_kit", "пружина и покрышка", Vector3(9.5, 80.45, 18.0), Vector3(0.7, 0.45, 0.7), Color(0.15, 0.15, 0.16))
	var hose_y := _island_height(-22.4, -6.2) + 0.32
	_add_item("fuel_kit", "шланг и фильтр", Vector3(-22.4, hose_y, -6.2), Vector3(0.7, 0.3, 0.4), Color(0.2, 0.35, 0.55))
	_add_item("starter_kit", "стартер и свечи", Vector3(7.2, 80.82, 56.0), Vector3(0.55, 0.4, 0.45), Color(0.45, 0.35, 0.2))
	var battery := _add_item("battery", "аккумулятор 12В", Vector3(-8.2, 81.55, 49.5), Vector3(0.55, 0.4, 0.4), Color(0.15, 0.18, 0.22))
	battery.locked = true
	battery.lock_hint = "АКБ разряжен. E у генератора — зарядить"
	_instance_model("res://assets/props/crate/wooden_crate_01_1k.gltf", Vector3(4.6, 80.16, 47.2), Vector3.ONE * 1.15, 18.0)
	_add_item("mask", "противогаз", Vector3(4.6, 80.98, 47.2), Vector3(0.55, 0.7, 0.45), Color(0.25, 0.28, 0.22))
	var mask_lamp := OmniLight3D.new()
	mask_lamp.position = Vector3(4.6, 82.45, 47.2)
	mask_lamp.light_energy = 1.8
	mask_lamp.omni_range = 5.5
	mask_lamp.light_color = Color(1.0, 0.7, 0.38)
	add_child(mask_lamp)
	var mask_hook := _instance_model("res://assets/props/ph/hanging_industrial_lamp/hanging_industrial_lamp_1k.gltf", Vector3(4.6, 82.7, 47.2), Vector3.ONE * 0.85, 200.0)
	if mask_hook:
		mask_hook.rotation_degrees.x = 180.0
	var can_y := _island_height(528.0, -40.0)
	var can_a := _add_item("fuel_can", "канистра 20 л", Vector3(527.6, can_y + 1.45, -39.2), Vector3(0.55, 0.7, 0.4), Color(0.42, 0.2, 0.12))
	var can_b := _add_item("fuel_can", "канистра 20 л", Vector3(528.8, can_y + 1.45, -40.6), Vector3(0.55, 0.7, 0.4), Color(0.42, 0.2, 0.12))
	can_a.locked = true
	can_b.locked = true
	can_a.lock_hint = "У кромки тумана нужен противогаз"
	can_b.lock_hint = "У кромки тумана нужен противогаз"
	var rim_light := OmniLight3D.new()
	rim_light.position = Vector3(522.0, can_y + 3.4, -38.0)
	rim_light.light_energy = 3.2
	rim_light.omni_range = 28.0
	rim_light.light_color = Color(0.72, 0.76, 0.62)
	add_child(rim_light)

func _add_item(id: String, title: String, pos: Vector3, size: Vector3, color: Color) -> WorldItem:
	var item := WorldItem.new()
	item.setup(id, title, size, color)
	item.position = pos
	add_child(item)
	items.append(item)
	return item

func _unlock_battery() -> void:
	for item in items:
		if item.item_id == "battery":
			item.locked = false

func _look_prompt() -> String:
	var target := player.look_collider()
	if target is WorldItem:
		var item := target as WorldItem
		if item.item_id == "fuel_can" and not player.mask_on:
			return item.lock_hint
		if item.item_id == "battery" and not generator_charged:
			return item.lock_hint
		if player.carried_id != "" and item.item_id != "mask":
			return "Руки заняты: %s" % player.carried_title
		return item.prompt()
	if target is StaticBody3D and (target as StaticBody3D).name == "Generator" and not generator_charged:
		return "[E]  крутить генератор и зарядить АКБ"
	if player.carried_id in ["wing_kit", "gear_kit", "fuel_kit", "starter_kit", "battery"] and player.global_position.distance_to(aircraft.global_position) < 4.5:
		return "[E]  установить на самолёт: %s" % player.carried_title
	if player.carried_id == "fuel_can" and player.global_position.distance_to(aircraft.global_position) < 4.5:
		return "[E]  залить канистру в бак"
	return ""

func _try_world_interact() -> bool:
	var target := player.look_collider()
	if target is StaticBody3D and (target as StaticBody3D).name == "Generator":
		if not generator_charged and charge_left <= 0.0:
			charge_left = 2.0
		return true
	if target is WorldItem:
		_take_item(target as WorldItem)
		return true
	if player.carried_id != "" and player.global_position.distance_to(aircraft.global_position) < 4.5 and not player.inside_cabin(aircraft):
		if player.carried_id == "fuel_can":
			if aircraft.add_fuel(20.0) > 0.0:
				player.carried_id = ""
				player.carried_title = ""
			return true
		if aircraft.install_part(player.carried_id):
			player.carried_id = ""
			player.carried_title = ""
			return true
	return false

func _take_item(item: WorldItem) -> void:
	if item.item_id == "fuel_can" and not player.mask_on:
		return
	if item.item_id == "battery" and not generator_charged:
		return
	if item.locked:
		return
	if item.item_id == "mask":
		player.mask_on = true
		item.queue_free()
		items.erase(item)
		for other in items:
			if other.item_id == "fuel_can":
				other.locked = false
		return
	if player.carried_id != "":
		return
	player.carried_id = item.item_id
	player.carried_title = item.title
	item.queue_free()
	items.erase(item)

func _ensure_inputs() -> void:
	_bind_key("move_forward", KEY_W)
	_bind_key("move_back", KEY_S)
	_bind_key("move_left", KEY_A)
	_bind_key("move_right", KEY_D)
	_bind_key("jump", KEY_SPACE)
	_bind_key("interact", KEY_E)
	_bind_key("exit_cockpit", KEY_X)
	_bind_key("pitch_up", KEY_S)
	_bind_key("pitch_down", KEY_W)
	_bind_key("roll_left", KEY_A)
	_bind_key("roll_right", KEY_D)
	_bind_key("yaw_left", KEY_Q)
	_bind_key("yaw_right", KEY_E)
	_bind_key("throttle_up", KEY_SHIFT)
	_bind_key("throttle_down", KEY_CTRL)
	_bind_key("wheel_brake", KEY_SPACE)
	_bind_key("battery", KEY_M)
	_bind_key("starter", KEY_B)
	_bind_key("trim_up", KEY_BRACKETRIGHT)
	_bind_key("trim_down", KEY_BRACKETLEFT)

func _clay_scene(node: Node) -> void:
	if node == null:
		return
	var skip := String(node.name)
	if skip in ["PilotHands", "WalkArm", "LeftArm", "RightArm", "LeftWalk", "RightWalk", "HeldProp", "HeldCap", "Aircraft", "CabinInterior"]:
		return
	if node is MeshInstance3D:
		_clay_mesh(node as MeshInstance3D)
	for child in node.get_children():
		_clay_scene(child)

func _clay_mesh(mesh: MeshInstance3D) -> void:
	if mesh.mesh == null:
		return
	if mesh.material_override is ShaderMaterial:
		_clay_shader_material(mesh.material_override as ShaderMaterial)
		return
	if mesh.material_override is BaseMaterial3D:
		mesh.material_override = _clay_material(mesh.material_override as BaseMaterial3D)
		return
	for i in mesh.mesh.get_surface_count():
		var source := mesh.get_active_material(i)
		if source is ShaderMaterial:
			_clay_shader_material(source as ShaderMaterial)
		elif source is BaseMaterial3D:
			mesh.set_surface_override_material(i, _clay_material(source as BaseMaterial3D))

func _clay_shader_material(mat: ShaderMaterial) -> void:
	if mat == null or mat.shader == null:
		return
	var path := String(mat.shader.resource_path)
	if path.ends_with("cutout.gdshader"):
		mat.set_shader_parameter("roughness_value", 0.97)
		mat.set_shader_parameter("tint", Color(0.46, 0.38, 0.28))

func _clay_material(source: BaseMaterial3D) -> Material:
	if source.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED and source.albedo_color.a < 0.95:
		var glass := source.duplicate() as BaseMaterial3D
		glass.roughness = maxf(glass.roughness, 0.18)
		glass.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		return glass
	var clay := ShaderMaterial.new()
	clay.shader = load("res://shaders/clay.gdshader")
	var tint := source.albedo_color.lerp(Color(0.58, 0.44, 0.34), 0.28)
	clay.set_shader_parameter("albedo_tint", tint)
	clay.set_shader_parameter("clay_mix", 0.86)
	if source.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		clay.set_shader_parameter("use_alpha", 1.0)
		clay.set_shader_parameter("alpha_cutoff", source.alpha_scissor_threshold if source.alpha_scissor_threshold > 0.0 else 0.38)
	if source.albedo_texture == null:
		var flat := StandardMaterial3D.new()
		flat.albedo_color = Color(0.56, 0.42, 0.32).lerp(tint, 0.35)
		flat.roughness = 0.97
		flat.metallic = 0.0
		flat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		if source.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			flat.transparency = source.transparency
			flat.alpha_scissor_threshold = source.alpha_scissor_threshold
			flat.cull_mode = BaseMaterial3D.CULL_DISABLED
		return flat
	clay.set_shader_parameter("albedo_tex", source.albedo_texture)
	clay.set_shader_parameter("use_tex", 1.0)
	clay.set_shader_parameter("uv_scale", Vector2(source.uv1_scale.x, source.uv1_scale.y))
	return clay

func _bind_key(action: String, keycode: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for event in InputMap.action_get_events(action):
		if event is InputEventKey and event.physical_keycode == keycode:
			return
	var key := InputEventKey.new()
	key.physical_keycode = keycode
	InputMap.action_add_event(action, key)
