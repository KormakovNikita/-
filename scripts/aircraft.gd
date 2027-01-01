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
var fueled := false

const STALL_SPEED := 16.0
const ROTATE_SPEED := 20.0
const FUEL_CAPACITY := 80.0

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	var packed := load("res://assets/models/light_aircraft.glb") as PackedScene
	if packed:
		var model := packed.instantiate()
		model.name = "Airframe"
		model.scale = Vector3.ONE * 5.6
		model.rotation_degrees.y = 180.0
		model.position = Vector3(0, 2.05, 0.2)
		add_child(model)
		_cut_entry_door(model)
	else:
		_add_box_mesh(Vector3(0, 0.4, 0), Vector3(1.2, 1.0, 6.0), Color(0.7, 0.68, 0.6))
	_add_box_collision(Vector3(0, 0.62, 0), Vector3(2.2, 2.64, 8.4))
	_build_cockpit()
	_build_walkable_cabin()
	floor_snap_length = 0.6
	up_direction = Vector3.UP

func door_point() -> Vector3:
	return global_transform * Vector3(2.35, 0.05, 0.55)

func step_approach() -> Vector3:
	return global_transform * Vector3(2.15, -0.45, 0.55)

func step_point() -> Vector3:
	return global_transform * Vector3(1.18, 0.82, 0.55)

func seat_point() -> Vector3:
	return global_transform * Vector3(0, 1.92, 0.42)

func stand_point() -> Vector3:
	return global_transform * Vector3(-0.02, 1.23, 0.72)

func _cut_entry_door(model: Node) -> void:
	var mesh_node := _first_mesh(model)
	if mesh_node == null or mesh_node.mesh == null:
		return
	var source := mesh_node.mesh
	var arrays := source.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	if indices.is_empty():
		return
	var kept := PackedInt32Array()
	var face_count := indices.size() / 3
	for face in face_count:
		var ia := indices[face * 3]
		var ib := indices[face * 3 + 1]
		var ic := indices[face * 3 + 2]
		var a := _mesh_to_local(mesh_node, verts[ia])
		var b := _mesh_to_local(mesh_node, verts[ib])
		var c := _mesh_to_local(mesh_node, verts[ic])
		var center := (a + b + c) / 3.0
		if _in_doorway(a) or _in_doorway(b) or _in_doorway(c) or _in_doorway(center):
			continue
		kept.append(ia)
		kept.append(ib)
		kept.append(ic)
	arrays[Mesh.ARRAY_INDEX] = kept
	var opened := ArrayMesh.new()
	opened.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	opened.surface_set_material(0, source.surface_get_material(0))
	mesh_node.mesh = opened

func _mesh_to_local(mesh_node: MeshInstance3D, vertex: Vector3) -> Vector3:
	return global_transform.affine_inverse() * (mesh_node.global_transform * vertex)

func _in_doorway(center: Vector3) -> bool:
	return center.x > 0.22 and center.x < 1.05 and center.y > 1.12 and center.y < 3.08 and center.z > 0.02 and center.z < 1.0

func _first_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D
	for child in node.get_children():
		var found := _first_mesh(child)
		if found:
			return found
	return null

func _build_walkable_cabin() -> void:
	var cabin := AnimatableBody3D.new()
	cabin.name = "CabinWalk"
	cabin.collision_layer = 8
	cabin.collision_mask = 0
	cabin.sync_to_physics = false
	add_child(cabin)
	_cabin_collision(cabin, Vector3(0, 1.18, 0.46), Vector3(1.28, 0.08, 1.36))
	_cabin_collision(cabin, Vector3(0.78, 1.16, 0.52), Vector3(0.62, 0.1, 0.86))
	_cabin_collision(cabin, Vector3(-0.7, 2.15, 0.46), Vector3(0.08, 1.9, 1.36))
	_cabin_collision(cabin, Vector3(0.66, 2.15, 0.0), Vector3(0.08, 1.9, 0.2))
	_cabin_collision(cabin, Vector3(0.66, 2.15, 1.04), Vector3(0.08, 1.9, 0.2))
	_cabin_collision(cabin, Vector3(0, 2.15, -0.26), Vector3(1.28, 1.9, 0.08))
	_cabin_collision(cabin, Vector3(0, 2.15, 1.18), Vector3(1.28, 1.9, 0.08))
	_cabin_collision(cabin, Vector3(0, 3.24, 0.46), Vector3(1.32, 0.08, 1.4))
	_cabin_collision(cabin, Vector3(0, 0.55, 0.2), Vector3(1.7, 1.2, 4.2))
	_cabin_collision(cabin, Vector3(-1.15, 1.15, 0.3), Vector3(0.28, 2.3, 5.4))
	_cabin_collision(cabin, Vector3(0.94, 1.2, -1.2), Vector3(0.12, 2.4, 2.2))
	_cabin_collision(cabin, Vector3(0.94, 1.2, 1.95), Vector3(0.12, 2.4, 1.9))
	_cabin_collision(cabin, Vector3(0, 1.2, -2.35), Vector3(1.7, 2.4, 0.4))
	_cabin_collision(cabin, Vector3(0, 1.35, 2.7), Vector3(1.5, 2.5, 0.45))
	_cabin_collision(cabin, Vector3(1.92, -0.4, 0.52), Vector3(0.42, 0.28, 0.7))
	_cabin_collision(cabin, Vector3(1.58, 0.02, 0.52), Vector3(0.38, 0.28, 0.7))
	_cabin_collision(cabin, Vector3(1.28, 0.38, 0.52), Vector3(0.36, 0.28, 0.7))
	_cabin_collision(cabin, Vector3(1.02, 0.74, 0.52), Vector3(0.34, 0.28, 0.7))
	_step_mesh(Vector3(1.92, -0.4, 0.52), Vector3(0.42, 0.28, 0.7), Color(0.32, 0.33, 0.34))
	_step_mesh(Vector3(1.58, 0.02, 0.52), Vector3(0.38, 0.28, 0.7), Color(0.28, 0.29, 0.3))
	_step_mesh(Vector3(1.28, 0.38, 0.52), Vector3(0.36, 0.28, 0.7), Color(0.32, 0.33, 0.34))
	_step_mesh(Vector3(1.02, 0.74, 0.52), Vector3(0.34, 0.28, 0.7), Color(0.28, 0.29, 0.3))
	_step_mesh(Vector3(0.78, 1.16, 0.52), Vector3(0.62, 0.1, 0.86), Color(0.24, 0.25, 0.26))
	_build_door_frame()
	_build_cabin_shell()

func _build_cabin_shell() -> void:
	_cockpit_box(Vector3(0, 1.24, 0.46), Vector3(1.16, 0.04, 1.26), Color(0.1, 0.1, 0.09), 0.82)
	_cockpit_box(Vector3(-0.66, 2.15, 0.46), Vector3(0.04, 1.82, 1.24), Color(0.16, 0.17, 0.16), 0.62)
	_cockpit_box(Vector3(0.62, 2.15, 0.0), Vector3(0.04, 1.82, 0.18), Color(0.16, 0.17, 0.16), 0.62)
	_cockpit_box(Vector3(0.62, 2.15, 1.04), Vector3(0.04, 1.82, 0.18), Color(0.16, 0.17, 0.16), 0.62)
	_cockpit_box(Vector3(0, 2.15, 1.12), Vector3(1.16, 1.82, 0.04), Color(0.15, 0.16, 0.15), 0.62)
	_cockpit_box(Vector3(0, 3.2, 0.46), Vector3(1.22, 0.04, 1.28), Color(0.13, 0.14, 0.13), 0.7)
	_cockpit_box(Vector3(-0.5, 2.55, -0.22), Vector3(0.06, 0.85, 0.05), Color(0.08, 0.08, 0.08), 0.4)
	_cockpit_box(Vector3(0.5, 2.55, -0.22), Vector3(0.06, 0.85, 0.05), Color(0.08, 0.08, 0.08), 0.4)
	_cockpit_box(Vector3(0, 2.98, -0.22), Vector3(1.06, 0.06, 0.05), Color(0.08, 0.08, 0.08), 0.4)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0, 2.55, 0.4)
	lamp.light_energy = 1.4
	lamp.light_color = Color(1.0, 0.9, 0.72)
	lamp.omni_range = 2.4
	add_child(lamp)

func _build_door_frame() -> void:
	_step_mesh(Vector3(0.84, 2.08, 0.1), Vector3(0.08, 1.84, 0.08), Color(0.12, 0.12, 0.12))
	_step_mesh(Vector3(0.84, 2.08, 0.92), Vector3(0.08, 1.84, 0.08), Color(0.12, 0.12, 0.12))
	_step_mesh(Vector3(0.84, 3.0, 0.51), Vector3(0.08, 0.08, 0.9), Color(0.12, 0.12, 0.12))
	_step_mesh(Vector3(0.84, 1.18, 0.51), Vector3(0.1, 0.06, 0.9), Color(0.18, 0.18, 0.18))

func _cabin_collision(cabin: AnimatableBody3D, pos: Vector3, size: Vector3) -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	collision.position = pos
	cabin.add_child(collision)

func _step_mesh(pos: Vector3, size: Vector3, color: Color = Color(0.16, 0.17, 0.18)) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = 0.28
	mat.roughness = 0.5
	mesh_instance.material_override = mat
	add_child(mesh_instance)

func _build_cockpit() -> void:
	_cockpit_box(Vector3(0, 1.18, 0.32), Vector3(0.92, 0.05, 1.35), Color(0.11, 0.11, 0.1), 0.7)
	_cockpit_box(Vector3(0, 1.4, 0.58), Vector3(0.46, 0.1, 0.46), Color(0.2, 0.17, 0.14), 0.62)
	_cockpit_box(Vector3(0, 1.7, 0.8), Vector3(0.46, 0.52, 0.08), Color(0.18, 0.16, 0.13), 0.62)
	_cockpit_box(Vector3(-0.48, 1.42, 0.28), Vector3(0.04, 0.42, 1.15), Color(0.14, 0.15, 0.14), 0.45)
	_cockpit_box(Vector3(0.48, 1.42, 0.28), Vector3(0.04, 0.42, 1.15), Color(0.14, 0.15, 0.14), 0.45)
	_cockpit_box(Vector3(0, 1.46, -0.28), Vector3(0.86, 0.28, 0.07), Color(0.08, 0.09, 0.09), 0.4)
	for x in [-0.24, 0.0, 0.24]:
		var gauge := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.07
		cyl.bottom_radius = 0.07
		cyl.height = 0.02
		gauge.mesh = cyl
		gauge.rotation_degrees.x = 90
		gauge.position = Vector3(x, 1.48, -0.23)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.08, 0.08, 0.07)
		mat.emission_enabled = true
		mat.emission = Color(0.85, 0.62, 0.28)
		mat.emission_energy_multiplier = 0.7
		gauge.material_override = mat
		add_child(gauge)
	var yoke := MeshInstance3D.new()
	var yoke_mesh := TorusMesh.new()
	yoke_mesh.inner_radius = 0.11
	yoke_mesh.outer_radius = 0.15
	yoke.mesh = yoke_mesh
	yoke.position = Vector3(0, 1.4, -0.02)
	yoke.rotation_degrees.x = 70
	var yoke_mat := StandardMaterial3D.new()
	yoke_mat.albedo_color = Color(0.12, 0.12, 0.11)
	yoke_mat.roughness = 0.4
	yoke.material_override = yoke_mat
	add_child(yoke)

func _cockpit_box(pos: Vector3, size: Vector3, color: Color, roughness: float) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mesh_instance.material_override = mat
	add_child(mesh_instance)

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
	if fuel_liters >= 40.0:
		fueled = true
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
	if not fueled and fuel_liters < 40.0:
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
	var fuel_needed := 0.1 if fueled else 40.0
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
	velocity.y = 0.0 if is_on_floor() else -0.4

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
