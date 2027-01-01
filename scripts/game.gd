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

func _ready() -> void:
	_ensure_inputs()
	_build_world()
	_spawn_actors()
	hud = HudScript.new()
	add_child(hud)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var args := OS.get_cmdline_user_args()
	smoke_mode = "--smoke" in args
	demo_mode = "--demo" in args
	if "--walk" in args:
		_run_walk_check()
	elif smoke_mode or demo_mode:
		_run_scripted_flight()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
	if smoke_mode or demo_mode:
		return
	if not in_cockpit and event.is_action_pressed("interact") and player.can_board(aircraft):
		_enter_cockpit()
	elif in_cockpit and event.is_action_pressed("exit_cockpit") and aircraft.can_exit():
		_exit_cockpit()
	elif in_cockpit and event.is_action_pressed("battery"):
		aircraft.toggle_battery()
	if in_cockpit and event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		cockpit_camera.rotate_y(-event.relative.x * 0.0022)
		cockpit_camera.rotate_x(-event.relative.y * 0.0022)
		cockpit_camera.rotation.x = clampf(cockpit_camera.rotation.x, deg_to_rad(-55.0), deg_to_rad(40.0))
		cockpit_camera.rotation.y = clampf(cockpit_camera.rotation.y, deg_to_rad(-110.0), deg_to_rad(110.0))
		cockpit_camera.rotation.z = 0.0

func _process(delta: float) -> void:
	if in_cockpit and not smoke_mode and not demo_mode:
		aircraft.set_pilot_input(
			Input.get_action_strength("pitch_up") - Input.get_action_strength("pitch_down"),
			Input.get_action_strength("roll_right") - Input.get_action_strength("roll_left"),
			Input.get_action_strength("yaw_right") - Input.get_action_strength("yaw_left"),
			Input.get_action_strength("throttle_up") - Input.get_action_strength("throttle_down"),
			Input.is_action_pressed("wheel_brake"),
			Input.is_action_pressed("starter"),
			delta
		)
	_update_hud()

func _enter_cockpit() -> void:
	in_cockpit = true
	player.set_active(false)
	aircraft.set_piloted(true)
	cockpit_camera.current = true
	cockpit_camera.rotation = Vector3.ZERO

func _exit_cockpit() -> void:
	in_cockpit = false
	aircraft.set_piloted(false)
	aircraft.clear_pilot_input()
	var exit_pos: Vector3 = aircraft.global_transform * Vector3(1.8, 0.2, 0.4)
	player.global_position = exit_pos
	player.set_active(true)
	player.camera.current = true

func _update_hud() -> void:
	var prompt := ""
	if in_cockpit:
		if aircraft.can_exit():
			prompt = "X — выйти из кабины"
		elif not aircraft.engine_on:
			prompt = "M — сеть, удерживать B — стартер"
	elif player.can_board(aircraft):
		prompt = "E — сесть в кабину"
	hud.show_state(in_cockpit, aircraft, prompt)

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

func _run_scripted_flight() -> void:
	await get_tree().process_frame
	player.global_position = aircraft.global_transform * Vector3(1.7, 0.1, 0.2)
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
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.42, 0.48, 0.46)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.45, 0.48, 0.46)
	environment.ambient_light_energy = 0.7
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.38, 0.46, 0.4)
	environment.fog_density = 0.012
	environment.fog_sky_affect = 0.4
	env.environment = environment
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 35, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

	_static_box("Plateau", Vector3(0, 78.5, -40), Vector3(96, 3, 520), Color(0.33, 0.34, 0.32))
	_static_box("Runway", Vector3(0, 80.02, -40), Vector3(16, 0.04, 280), Color(0.16, 0.16, 0.15))
	_static_box("HangarFloor", Vector3(0, 80.03, 52), Vector3(22, 0.05, 24), Color(0.28, 0.27, 0.25))
	_static_box("HangarBack", Vector3(0, 84.2, 63.5), Vector3(22, 8.4, 0.6), Color(0.55, 0.5, 0.42))
	_static_box("HangarLeft", Vector3(-11, 84.2, 52), Vector3(0.6, 8.4, 24), Color(0.5, 0.46, 0.4))
	_static_box("HangarRight", Vector3(11, 84.2, 52), Vector3(0.6, 8.4, 24), Color(0.5, 0.46, 0.4))
	_static_box("HangarRoof", Vector3(0, 88.5, 52), Vector3(23, 0.4, 25), Color(0.42, 0.4, 0.36))
	var hangar_light := OmniLight3D.new()
	hangar_light.position = Vector3(0, 86.5, 52)
	hangar_light.light_energy = 3.2
	hangar_light.omni_range = 28.0
	hangar_light.light_color = Color(1.0, 0.86, 0.62)
	add_child(hangar_light)
	_static_box("CrateA", Vector3(-7.5, 80.7, 58), Vector3(1.6, 1.4, 1.6), Color(0.42, 0.32, 0.2))
	_static_box("CrateB", Vector3(7.2, 80.55, 56), Vector3(1.2, 1.1, 2.2), Color(0.4, 0.3, 0.18))

	var fog := MeshInstance3D.new()
	var fog_mesh := BoxMesh.new()
	fog_mesh.size = Vector3(900, 36, 900)
	fog.mesh = fog_mesh
	fog.position = Vector3(0, 58, -40)
	var fog_mat := StandardMaterial3D.new()
	fog_mat.albedo_color = Color(0.45, 0.55, 0.42, 0.72)
	fog_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fog_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fog.material_override = fog_mat
	add_child(fog)

	for i in 9:
		var mark := MeshInstance3D.new()
		var mark_mesh := BoxMesh.new()
		mark_mesh.size = Vector3(0.45, 0.03, 4.0)
		mark.mesh = mark_mesh
		mark.position = Vector3(0, 80.06, 40 - i * 12)
		var mark_mat := StandardMaterial3D.new()
		mark_mat.albedo_color = Color(0.75, 0.72, 0.55)
		mark.material_override = mark_mat
		add_child(mark)

func _spawn_actors() -> void:
	aircraft = AircraftScript.new()
	aircraft.name = "Aircraft"
	aircraft.position = Vector3(0, 80.7, 28)
	add_child(aircraft)

	cockpit_camera = Camera3D.new()
	cockpit_camera.name = "CockpitCamera"
	cockpit_camera.position = Vector3(0, 1.45, 0.55)
	cockpit_camera.fov = 70
	aircraft.add_child(cockpit_camera)

	player = PlayerScript.new()
	player.name = "Player"
	player.position = Vector3(-3.5, 80.1, 54)
	add_child(player)
	player.camera.current = true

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
