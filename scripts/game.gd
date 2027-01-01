extends Node3D

const PlayerScript := preload("res://scripts/player.gd")
const AircraftScript := preload("res://scripts/aircraft.gd")
const HudScript := preload("res://scripts/hud.gd")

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

func _ready() -> void:
	_ensure_inputs()
	_build_world()
	_spawn_actors()
	_spawn_repair_route()
	hud = HudScript.new()
	add_child(hud)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var args := OS.get_cmdline_user_args()
	smoke_mode = "--smoke" in args
	demo_mode = "--demo" in args
	if "--board" in args:
		_run_board_check()
	elif "--cabinshot" in args:
		_run_cabin_shot()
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

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
	if smoke_mode or demo_mode:
		return
	if not in_cockpit and event.is_action_pressed("interact"):
		if not _try_world_interact() and player.can_sit(aircraft):
			_sit_down()
	elif in_cockpit and event.is_action_pressed("exit_cockpit") and aircraft.can_exit():
		_stand_up()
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

func _frame_cockpit() -> void:
	cockpit_camera.position = Vector3(-0.24, 1.58, 0.48)
	cockpit_camera.fov = 76
	cockpit_camera.near = 0.035
	cockpit_camera.rotation = Vector3(deg_to_rad(-12.0), 0.0, 0.0)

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

func _update_hud() -> void:
	var prompt := ""
	if in_cockpit:
		if aircraft.panel:
			prompt = aircraft.panel.prompt()
		if prompt == "" and aircraft.can_exit():
			prompt = "Смотреть на тумблер, тягу или штурвал. X — встать"
		elif prompt == "" and not aircraft.engine_on:
			prompt = "Посмотреть на тумблер сети и нажать E"
	else:
		prompt = _look_prompt()
		if prompt == "" and player.can_sit(aircraft):
			prompt = "E — сесть в кресло пилота"
		elif prompt == "" and player.inside_cabin(aircraft):
			prompt = "Подойти к креслу и сесть"
		elif prompt == "" and player.near_steps(aircraft):
			prompt = "Подняться по ступеням в кабину"
	var footer := "В руках: %s" % (player.carried_title if player.carried_id != "" else "пусто")
	if player.mask_on:
		footer += "\nПротивогаз надет"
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
	player.global_position = aircraft.to_global(Vector3(0.02, 1.22, 0.96))
	player.set_cabin_view(true)
	var seat_look := aircraft.to_global(Vector3(-0.18, 1.52, -0.16))
	player.look_at(Vector3(seat_look.x, player.global_position.y, seat_look.z), Vector3.UP)
	player.camera.look_at(seat_look, Vector3.UP)
	await get_tree().create_timer(0.3).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_cabin.png")
	_sit_down()
	_frame_cockpit()
	await get_tree().create_timer(0.3).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_panel_off.png")
	aircraft.toggle_battery()
	aircraft.throttle = 0.45
	await get_tree().create_timer(0.3).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_panel_on.png")
	_frame_cockpit()
	await get_tree().create_timer(0.2).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_seat.png")
	cockpit_camera.look_at(aircraft.to_global(Vector3(0.03, 1.40, 0.36)), Vector3.UP)
	await get_tree().create_timer(0.2).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_quadrant.png")
	cockpit_camera.look_at(aircraft.to_global(Vector3(0.34, 1.50, -0.16)), Vector3.UP)
	await get_tree().create_timer(0.2).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_switch.png")
	_frame_cockpit()
	aircraft.throttle = 0.0
	await get_tree().create_timer(0.25).timeout
	cockpit_camera.look_at(aircraft.to_global(Vector3(0.03, 1.40, 0.36)), Vector3.UP)
	await get_tree().create_timer(0.2).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_quadrant_idle.png")
	aircraft.throttle = 1.0
	await get_tree().create_timer(0.35).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/shot_quadrant_full.png")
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
			if local_out.x > 2.3 and local_out.y < -0.2 and not player.inside_cabin(aircraft):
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
	var takeoff_alt: float = aircraft.global_position.y
	while elapsed < 28.0:
		var dt := get_physics_process_delta_time()
		if dt <= 0.0:
			dt = 1.0 / 60.0
		var speed_kmh: float = aircraft.airspeed_kmh()
		var alt: float = aircraft.global_position.y
		var pitch := 0.0
		var throttle_axis := 1.0
		var brake := false
		var starter: bool = not aircraft.engine_on
		if aircraft.engine_on and speed_kmh > 78.0 and alt < takeoff_alt + 18.0:
			pitch = 0.7
		if alt > takeoff_alt + 8.0:
			airborne = true
			pitch = 0.08
			throttle_axis = -0.2
		if airborne and elapsed > 10.0:
			pitch = -0.45 if alt > takeoff_alt + 3.0 else 0.15
			throttle_axis = -1.0
			if not aircraft.airborne and alt <= takeoff_alt + 2.0:
				brake = true
				throttle_axis = -1.0
				if aircraft.speed < 1.2:
					landed = true
					break
		aircraft.set_pilot_input(pitch, 0.0, 0.0, throttle_axis, brake, starter, dt)
		await get_tree().physics_frame
		elapsed += dt
	if smoke_mode:
		if airborne and landed:
			print("SMOKE_OK airborne_and_landed alt_peak_check")
			get_tree().quit(0)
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
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	var sky := Sky.new()
	var sky_mat := PanoramaSkyMaterial.new()
	sky_mat.panorama = load("res://assets/hdri/sky.hdr")
	sky.sky_material = sky_mat
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.7
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 0.82
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.38, 0.48, 0.44)
	environment.fog_density = 0.012
	environment.fog_sky_affect = 0.55
	environment.fog_aerial_perspective = 0.65
	environment.fog_height = 62.0
	environment.fog_height_density = 0.18
	environment.adjustment_enabled = true
	environment.adjustment_contrast = 1.08
	environment.adjustment_saturation = 0.86
	env.environment = environment
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-32, 48, 0)
	sun.light_energy = 0.88
	sun.light_color = Color(0.86, 0.9, 0.92)
	sun.shadow_enabled = true
	add_child(sun)

	_build_island()
	_collision_box("HangarBack", Vector3(0, 84.2, 63.5), Vector3(22, 8.4, 0.6))
	_collision_box("HangarLeft", Vector3(-11, 84.2, 52), Vector3(0.6, 8.4, 24))
	_collision_box("HangarRight", Vector3(11, 84.2, 52), Vector3(0.6, 8.4, 24))
	var hangar := _instance_model("res://assets/models/hangar.glb", Vector3(0, 80.0, 52), Vector3.ONE, 180.0)
	_restyle_hangar(hangar)

	var hangar_light := OmniLight3D.new()
	hangar_light.position = Vector3(0, 86.2, 52)
	hangar_light.light_energy = 2.6
	hangar_light.omni_range = 26.0
	hangar_light.light_color = Color(1.0, 0.82, 0.55)
	add_child(hangar_light)

	_scatter_scenery()

	for i in 18:
		var mark := MeshInstance3D.new()
		var mark_mesh := BoxMesh.new()
		mark_mesh.size = Vector3(0.38, 0.02, 4.2)
		mark.mesh = mark_mesh
		mark.position = Vector3(0, 80.09, 42 - i * 16)
		var mark_mat := StandardMaterial3D.new()
		mark_mat.albedo_color = Color(0.86, 0.82, 0.68)
		mark_mat.roughness = 0.7
		mark.material_override = mark_mat
		add_child(mark)
	_add_runway_edges()
	_add_apron()
	_add_windsock()

func _spawn_actors() -> void:
	aircraft = AircraftScript.new()
	aircraft.name = "Aircraft"
	aircraft.position = Vector3(0, 80.7, 28)
	add_child(aircraft)

	cockpit_camera = Camera3D.new()
	cockpit_camera.name = "CockpitCamera"
	cockpit_camera.position = Vector3(-0.24, 1.58, 0.48)
	cockpit_camera.fov = 76
	cockpit_camera.near = 0.035
	aircraft.add_child(cockpit_camera)

	player = PlayerScript.new()
	player.name = "Player"
	player.position = Vector3(0, 80.2, 47)
	add_child(player)
	player.camera.current = true

func _build_island() -> void:
	var width := 97
	var depth := 161
	var heights := PackedFloat32Array()
	heights.resize(width * depth)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z_i in depth:
		for x_i in width:
			var x := (x_i - width / 2) * 1.6
			var z := (z_i - depth / 2) * 3.4 - 40.0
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
	var mesh := st.commit()
	var body := StaticBody3D.new()
	body.name = "Island"
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	var island_mat := ShaderMaterial.new()
	island_mat.shader = load("res://shaders/island.gdshader")
	visual.material_override = island_mat
	body.add_child(visual)
	var collision := CollisionShape3D.new()
	collision.shape = mesh.create_trimesh_shape()
	body.add_child(collision)
	add_child(body)

	var runway := MeshInstance3D.new()
	runway.name = "Runway"
	var runway_mesh := PlaneMesh.new()
	runway_mesh.size = Vector2(22.0, 460)
	runway.mesh = runway_mesh
	runway.position = Vector3(0, 80.07, -50)
	var runway_mat := ShaderMaterial.new()
	runway_mat.shader = load("res://shaders/runway.gdshader")
	runway_mat.set_shader_parameter("asphalt_tex", load("res://assets/textures/asphalt_diff.jpg"))
	runway_mat.set_shader_parameter("asphalt_nor", load("res://assets/textures/asphalt_nor.jpg"))
	runway.material_override = runway_mat
	add_child(runway)
	_add_runway_lights()

func _island_height(x: float, z: float) -> float:
	var nx := x / 62.0
	var nz := (z + 40.0) / 250.0
	var edge := sqrt(nx * nx + nz * nz)
	var height := 80.0
	if edge > 0.72:
		height -= pow((edge - 0.72) / 0.28, 1.35) * 34.0
	var flat := absf(x) < 18.0 and z > -280.0 and z < 72.0
	if not flat:
		height += sin(x * 0.11) * cos(z * 0.07) * 2.4
		height += sin(x * 0.31 + z * 0.17) * 0.85
		height += sin(x * 0.07 - z * 0.05) * 1.1
	if edge > 1.0:
		height = 46.0
	return height

func _island_point(x_i: int, z_i: int, width: int, heights: PackedFloat32Array) -> Vector3:
	var depth := heights.size() / width
	var x := (x_i - width / 2) * 1.6
	var z := (z_i - depth / 2) * 3.4 - 40.0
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
		["res://assets/props/boulder/boulder_01_1k.gltf", Vector3(-28, 80, 10), 1.6, 20.0],
		["res://assets/props/boulder/boulder_01_1k.gltf", Vector3(30, 80, -30), 1.3, 70.0],
		["res://assets/props/boulder/boulder_01_1k.gltf", Vector3(-34, 79.2, -90), 2.1, 10.0],
		["res://assets/props/deadtree/dead_tree_trunk_1k.gltf", Vector3(26, 80, 24), 1.4, 40.0],
		["res://assets/props/deadtree/dead_tree_trunk_1k.gltf", Vector3(-24, 80, -60), 1.7, 120.0],
		["res://assets/props/nature/rock_a.gltf", Vector3(22, 80, -8), 1.4, 15.0],
		["res://assets/props/nature/rock_b.gltf", Vector3(-20, 80, 30), 1.6, 50.0],
		["res://assets/props/nature/tree_a.gltf", Vector3(-32, 79.4, 48), 2.4, 0.0],
		["res://assets/props/nature/tree_b.gltf", Vector3(33, 79.2, 8), 1.6, 25.0],
		["res://assets/props/nature/tree_a.gltf", Vector3(-30, 79.6, 18), 2.0, 40.0],
		["res://assets/props/nature/tree_b.gltf", Vector3(28, 79.4, 36), 1.45, 10.0],
		["res://assets/props/nature/tree_a.gltf", Vector3(-36, 79.1, -24), 2.2, 70.0],
		["res://assets/props/nature/tree_b.gltf", Vector3(31, 79.3, -48), 1.7, 55.0],
		["res://assets/props/nature/bush.gltf", Vector3(-22, 79.8, 16), 1.5, 20.0],
		["res://assets/props/nature/bush.gltf", Vector3(23, 79.7, 20), 1.35, 60.0],
		["res://assets/props/nature/bush.gltf", Vector3(-21, 79.8, -36), 1.4, 15.0],
		["res://assets/props/nature/rock_a.gltf", Vector3(18, 80, 44), 1.2, 30.0],
		["res://assets/props/nature/rock_b.gltf", Vector3(-19, 80, -6), 1.3, 80.0],
		["res://assets/props/boulder/boulder_01_1k.gltf", Vector3(26, 80, 52), 1.1, 25.0],
		["res://assets/props/deadtree/dead_tree_trunk_1k.gltf", Vector3(-29, 80, 38), 1.2, 90.0],
		["res://assets/props/nature/tree_a.gltf", Vector3(36, 78.6, -70), 2.1, 80.0],
		["res://assets/props/nature/bush.gltf", Vector3(-26, 79.6, -18), 1.3, 40.0],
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
	for i in 16:
		for side in [-11.4, 11.4]:
			var post := MeshInstance3D.new()
			var post_mesh := CylinderMesh.new()
			post_mesh.top_radius = 0.025
			post_mesh.bottom_radius = 0.03
			post_mesh.height = 0.28
			post.mesh = post_mesh
			post.position = Vector3(side, 80.2, 40 - i * 16)
			var post_mat := StandardMaterial3D.new()
			post_mat.albedo_color = Color(0.16, 0.16, 0.15)
			post_mat.metallic = 0.4
			post_mat.roughness = 0.45
			post.material_override = post_mat
			add_child(post)
			var lamp := MeshInstance3D.new()
			var mesh := SphereMesh.new()
			mesh.radius = 0.055
			mesh.height = 0.11
			lamp.mesh = mesh
			lamp.position = Vector3(side, 80.36, 40 - i * 16)
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.95, 0.78, 0.42)
			mat.emission_enabled = true
			mat.emission = Color(0.95, 0.7, 0.32)
			mat.emission_energy_multiplier = 2.2
			lamp.material_override = mat
			add_child(lamp)

func _add_runway_edges() -> void:
	for side in [-10.4, 10.4]:
		var edge := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.16, 0.015, 360)
		edge.mesh = mesh
		edge.position = Vector3(side, 80.088, -40)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.78, 0.74, 0.6)
		mat.roughness = 0.72
		edge.material_override = mat
		add_child(edge)

func _add_apron() -> void:
	var line := MeshInstance3D.new()
	var line_mesh := BoxMesh.new()
	line_mesh.size = Vector3(0.12, 0.012, 10)
	line.mesh = line_mesh
	line.position = Vector3(-4.6, 80.09, 30)
	var line_mat := StandardMaterial3D.new()
	line_mat.albedo_color = Color(0.78, 0.62, 0.28)
	line.material_override = line_mat
	add_child(line)

func _add_windsock() -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.03
	pole_mesh.bottom_radius = 0.04
	pole_mesh.height = 3.2
	pole.mesh = pole_mesh
	pole.position = Vector3(-14.5, 81.7, 18)
	var pole_mat := StandardMaterial3D.new()
	pole_mat.albedo_color = Color(0.72, 0.72, 0.68)
	pole_mat.metallic = 0.35
	pole_mat.roughness = 0.4
	pole.material_override = pole_mat
	add_child(pole)
	for i in 4:
		var band := MeshInstance3D.new()
		var band_mesh := CylinderMesh.new()
		band_mesh.top_radius = 0.16 - i * 0.025
		band_mesh.bottom_radius = 0.18 - i * 0.025
		band_mesh.height = 0.28
		band.mesh = band_mesh
		band.rotation_degrees = Vector3(0, 0, 90)
		band.position = Vector3(-14.15 + i * 0.28, 83.15, 18)
		var band_mat := StandardMaterial3D.new()
		band_mat.albedo_color = Color(0.82, 0.28, 0.16) if i % 2 == 0 else Color(0.9, 0.88, 0.8)
		band.material_override = band_mat
		add_child(band)

func _restyle_hangar(hangar: Node) -> void:
	if hangar == null:
		return
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.18, 0.2, 0.2)
	metal.metallic = 0.55
	metal.roughness = 0.38
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.12, 0.12, 0.11)
	floor_mat.roughness = 0.7
	_apply_material(hangar, metal, floor_mat)

func _apply_material(node: Node, metal: Material, floor_mat: Material) -> void:
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		mesh_node.material_override = floor_mat if String(node.name).contains("Floor") else metal
	for child in node.get_children():
		_apply_material(child, metal, floor_mat)

func _instance_model(path: String, pos: Vector3, scale: Vector3, yaw_deg: float) -> Node3D:
	var packed := load(path) as PackedScene
	if packed == null:
		return null
	var node := packed.instantiate() as Node3D
	node.position = pos
	node.scale = scale
	node.rotation_degrees.y = yaw_deg
	add_child(node)
	return node

func _collision_box(node_name: String, pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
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
	_instance_model("res://assets/props/crate/wooden_crate_01_1k.gltf", Vector3(-7.2, 80.0, 60.5), Vector3.ONE * 1.6, 8.0)
	_instance_model("res://assets/props/barrel/Barrel_01_1k.gltf", Vector3(-14.4, 80.0, 8.4), Vector3.ONE, 0.0)
	_instance_model("res://assets/props/barrel/Barrel_01_1k.gltf", Vector3(-13.3, 80.0, 7.4), Vector3.ONE, 25.0)
	_collision_box("Generator", Vector3(-8.2, 80.7, 49.5), Vector3(1.4, 1.3, 1.1))
	_instance_model("res://assets/props/barrel/Barrel_01_1k.gltf", Vector3(-8.2, 80.0, 49.5), Vector3.ONE * 1.15, 0.0)
	_instance_model("res://assets/props/crate/wooden_crate_01_1k.gltf", Vector3(40.5, 80.0, -22.0), Vector3.ONE * 1.2, 18.0)
	_add_item("wing_kit", "листы и заклёпки", Vector3(-7.2, 81.25, 60.5), Vector3(0.8, 0.25, 0.5), Color(0.7, 0.72, 0.68))
	_add_item("gear_kit", "пружина и покрышка", Vector3(9.5, 80.45, 18.0), Vector3(0.7, 0.45, 0.7), Color(0.15, 0.15, 0.16))
	_add_item("fuel_kit", "шланг и фильтр", Vector3(-14.0, 82.1, 8.0), Vector3(0.7, 0.3, 0.4), Color(0.2, 0.35, 0.55))
	_add_item("starter_kit", "стартер и свечи", Vector3(7.2, 81.25, 56.0), Vector3(0.55, 0.4, 0.45), Color(0.45, 0.35, 0.2))
	var battery := _add_item("battery", "аккумулятор 12В", Vector3(-8.2, 81.55, 49.5), Vector3(0.55, 0.4, 0.4), Color(0.15, 0.18, 0.22))
	battery.locked = true
	battery.lock_hint = "АКБ разряжен. E у генератора — зарядить"
	_add_item("mask", "противогаз", Vector3(3.6, 80.55, 55.5), Vector3(0.4, 0.35, 0.45), Color(0.25, 0.28, 0.22))
	var can_a := _add_item("fuel_can", "канистра 20 л", Vector3(40.2, 81.05, -21.4), Vector3(0.4, 0.55, 0.3), Color(0.55, 0.18, 0.12))
	var can_b := _add_item("fuel_can", "канистра 20 л", Vector3(41.3, 81.05, -22.6), Vector3(0.4, 0.55, 0.3), Color(0.55, 0.18, 0.12))
	can_a.locked = true
	can_b.locked = true
	can_a.lock_hint = "У кромки тумана нужен противогаз"
	can_b.lock_hint = "У кромки тумана нужен противогаз"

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
		return "E — крутить генератор и зарядить АКБ"
	if player.carried_id in ["wing_kit", "gear_kit", "fuel_kit", "starter_kit", "battery"] and player.global_position.distance_to(aircraft.global_position) < 4.5:
		return "E — установить на самолёт: %s" % player.carried_title
	if player.carried_id == "fuel_can" and player.global_position.distance_to(aircraft.global_position) < 4.5:
		return "E — залить канистру в бак"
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

func _bind_key(action: String, keycode: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for event in InputMap.action_get_events(action):
		if event is InputEventKey and event.physical_keycode == keycode:
			return
	var key := InputEventKey.new()
	key.physical_keycode = keycode
	InputMap.action_add_event(action, key)
