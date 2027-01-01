class_name GreyboxAircraft
extends CharacterBody3D

var piloted := false
var battery_on := false
var engine_on := false
var throttle := 0.0
var starter_hold := 0.0
var airborne := false

var pitch_input := 0.0
var roll_input := 0.0
var yaw_input := 0.0
var brake_on := true

var speed := 0.0
var vertical_speed := 0.0

var wing_ok := false
var gear_ok := false
var fuel_system_ok := false
var starter_installed := false
var battery_installed := false
var fuel_liters := 0.0
var departed := false

const STALL_SPEED := 16.0
const ROTATE_SPEED := 20.0
const FUEL_CAPACITY := 80.0

func _ready() -> void:
	_add_box_mesh(Vector3(0, 0.15, 0.1), Vector3(1.15, 1.05, 6.4), Color(0.55, 0.42, 0.28))
	_add_box_mesh(Vector3(0, 0.35, -0.2), Vector3(9.6, 0.16, 1.7), Color(0.5, 0.38, 0.25))
	_add_box_mesh(Vector3(0, 0.85, 2.7), Vector3(0.12, 1.3, 1.1), Color(0.48, 0.36, 0.24))
	_add_box_mesh(Vector3(0, 0.55, 2.85), Vector3(3.2, 0.1, 0.7), Color(0.48, 0.36, 0.24))
	_add_box_mesh(Vector3(0, 0.35, -2.85), Vector3(0.7, 0.45, 0.8), Color(0.2, 0.2, 0.22))
	_add_gear(Vector3(-0.85, -0.55, 0.3))
	_add_gear(Vector3(0.85, -0.55, 0.3))
	_add_gear(Vector3(0, -0.5, 2.5))
	_add_box_collision(Vector3(0, 0.05, 0.1), Vector3(1.3, 1.15, 6.4))
	floor_snap_length = 0.4
	up_direction = Vector3.UP

func set_piloted(value: bool) -> void:
	piloted = value
	if value:
		brake_on = true

func toggle_battery() -> void:
	if not battery_installed:
		return
	battery_on = not battery_on
	if not battery_on:
		engine_on = false
		throttle = 0.0

func install_part(part_id: String) -> bool:
	match part_id:
		"wing_kit":
			if wing_ok:
				return false
			wing_ok = true
		"gear_kit":
			if gear_ok:
				return false
			gear_ok = true
		"fuel_kit":
			if fuel_system_ok:
				return false
			fuel_system_ok = true
		"starter_kit":
			if starter_installed:
				return false
			starter_installed = true
		"battery":
			if battery_installed:
				return false
			battery_installed = true
		_:
			return false
	return true

func add_fuel(liters: float) -> float:
	var free := FUEL_CAPACITY - fuel_liters
	var added := minf(liters, free)
	fuel_liters += added
	return added

func is_airworthy() -> bool:
	return wing_ok and gear_ok and fuel_system_ok and starter_installed and battery_installed and fuel_liters >= 40.0

func missing_summary() -> String:
	var missing: PackedStringArray = []
	if not wing_ok:
		missing.append("крыло")
	if not gear_ok:
		missing.append("шасси")
	if not fuel_system_ok:
		missing.append("топливная")
	if not starter_installed:
		missing.append("стартер")
	if not battery_installed:
		missing.append("АКБ")
	if not departed and fuel_liters < 40.0:
		missing.append("топливо %d/40 л" % int(fuel_liters))
	elif departed and fuel_liters <= 0.0:
		missing.append("бак пуст")
	if missing.is_empty():
		return "Самолёт готов к запуску" if not departed else "Узлы в порядке"
	return "Не готово: " + ", ".join(missing)

func can_exit() -> bool:
	return not airborne and speed < 0.8

func airspeed_kmh() -> float:
	return speed * 3.6

func altitude_m() -> float:
	return maxf(global_position.y - 80.0, 0.0)

func set_pilot_input(pitch: float, roll: float, yaw: float, throttle_axis: float, brake: bool, starter: bool, delta: float) -> void:
	pitch_input = pitch
	roll_input = roll
	yaw_input = yaw
	brake_on = brake
	throttle = clampf(throttle + throttle_axis * delta * 0.55, 0.0, 1.0)
	var fuel_needed := 0.1 if departed else 40.0
	if starter and battery_on and battery_installed and starter_installed and fuel_system_ok and fuel_liters >= fuel_needed and not engine_on:
		starter_hold += delta
		if starter_hold >= 1.1:
			engine_on = true
			starter_hold = 0.0
	elif not starter:
		starter_hold = 0.0

func clear_pilot_input() -> void:
	pitch_input = 0.0
	roll_input = 0.0
	yaw_input = 0.0
	brake_on = true

func _physics_process(delta: float) -> void:
	if engine_on:
		var burn := 0.08 + throttle * 0.18
		if not fuel_system_ok:
			burn *= 4.0
		fuel_liters = maxf(fuel_liters - burn * delta, 0.0)
		if fuel_liters <= 0.0:
			engine_on = false
			throttle = 0.0
	if airborne:
		_fly(delta)
	else:
		_roll(delta)
	move_and_slide()
	speed = Vector3(velocity.x, 0.0, velocity.z).length()
	if airborne and is_on_floor() and vertical_speed <= 0.2 and global_position.y < 82.2:
		airborne = false
		vertical_speed = 0.0
		rotation.x = 0.0
		rotation.z = 0.0

func _roll(delta: float) -> void:
	var target := 0.0
	if engine_on:
		target = throttle * (28.0 if gear_ok else 11.0)
	if brake_on or not engine_on:
		speed = move_toward(speed, 0.0, 16.0 * delta)
	else:
		speed = move_toward(speed, target, 7.5 * delta)
	if piloted:
		rotate_y(-yaw_input * delta * 0.7)
		if wing_ok and gear_ok and speed > ROTATE_SPEED and pitch_input > 0.25:
			airborne = true
			departed = true
			vertical_speed = 2.4
			rotation.x = deg_to_rad(-8.0)
	var forward := -global_transform.basis.z
	velocity = Vector3(forward.x, 0.0, forward.z).normalized() * speed
	velocity.y = -0.4

func _fly(delta: float) -> void:
	var cruise := 14.0 + throttle * 14.0
	speed = move_toward(speed, cruise, 6.0 * delta)
	if piloted:
		rotate_y(-roll_input * delta * 0.9)
		rotate_y(-yaw_input * delta * 0.35)
		rotation.z = lerpf(rotation.z, -roll_input * 0.45, 1.0 - exp(-delta * 4.0))
		rotation.x = lerpf(rotation.x, -pitch_input * 0.35, 1.0 - exp(-delta * 3.0))
		vertical_speed = lerpf(vertical_speed, pitch_input * 7.0 - 0.4, 1.0 - exp(-delta * 2.2))
	else:
		vertical_speed -= 2.0 * delta
	if speed < STALL_SPEED or not wing_ok:
		vertical_speed -= 6.0 * delta
	vertical_speed = clampf(vertical_speed, -12.0, 8.0)
	var forward := -global_transform.basis.z
	var flat := Vector3(forward.x, 0.0, forward.z)
	if flat.length() < 0.05:
		flat = Vector3(0, 0, -1)
	velocity = flat.normalized() * speed
	velocity.y = vertical_speed

func _add_box_mesh(pos: Vector3, size: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.75
	mesh_instance.material_override = mat
	add_child(mesh_instance)

func _add_gear(pos: Vector3) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.22
	mesh.height = 0.44
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.08, 0.08, 0.08)
	mesh_instance.material_override = mat
	add_child(mesh_instance)

func _add_box_collision(pos: Vector3, size: Vector3) -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	collision.position = pos
	add_child(collision)
