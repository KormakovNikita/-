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
var parking_brake := true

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
var cabin: Node3D
var panel: CabinPanel

const STALL_SPEED := 17.0
const ROTATE_SPEED := 23.0
const FUEL_CAPACITY := 80.0
const MASS := 900.0
const MAX_SINK := 3.8

var pitch_rate := 0.0
var roll_rate := 0.0
var yaw_rate := 0.0
var pitch_trim := 0.0
var wind := Vector3(2.0, 0.0, 0.0)
var cargo_kg := 0.0

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	var packed := load("res://assets/models/light_aircraft_open.glb") as PackedScene
	if packed:
		var model := packed.instantiate()
		model.name = "Airframe"
		add_child(model)
		_finish_airframe(model)
	else:
		_add_box_mesh(Vector3(0, 0.4, 0), Vector3(1.2, 1.0, 6.0), Color(0.7, 0.68, 0.6))
	var cabin_packed := load("res://assets/models/cabin_interior.glb") as PackedScene
	if cabin_packed:
		cabin = cabin_packed.instantiate() as Node3D
		cabin.name = "CabinInterior"
		add_child(cabin)
		_finish_cabin_materials(cabin)
		_raise_pilot_controls()
		for visor_name in ["VisorL", "VisorR", "VisorPivotL", "VisorPivotR"]:
			var visor := cabin.find_child(visor_name, true, false) as Node3D
			if visor:
				visor.visible = false
	_add_box_collision(Vector3(0, 1.36, 0), Vector3(2.2, 2.64, 8.4))
	_build_walkable_cabin()
	panel = CabinPanel.new()
	panel.name = "CabinPanel"
	add_child(panel)
	if cabin:
		panel.bind(cabin, self)
	var cabin_fill := OmniLight3D.new()
	cabin_fill.name = "CabinFill"
	cabin_fill.position = Vector3(-0.05, 2.28, 0.18)
	cabin_fill.light_color = Color(0.78, 0.70, 0.84)
	cabin_fill.light_energy = 0.46
	cabin_fill.omni_range = 3.2
	cabin_fill.shadow_enabled = false
	add_child(cabin_fill)
	floor_snap_length = 0.35
	up_direction = Vector3.UP

func _raise_pilot_controls() -> void:
	if cabin == null:
		return
	var yoke := cabin.find_child("Yoke", true, false) as Node3D
	if yoke:
		yoke.position.y += 0.30
		yoke.position.z += 0.06

func door_point() -> Vector3:
	return global_transform * Vector3(2.35, 0.05, 0.55)

func step_approach() -> Vector3:
	return global_transform * Vector3(2.15, -0.45, 0.5)

func step_point() -> Vector3:
	return global_transform * Vector3(1.18, 0.82, 0.55)

func seat_point() -> Vector3:
	return global_transform * Vector3(-0.24, 1.92, 0.52)

func stand_point() -> Vector3:
	return global_transform * Vector3(0.02, 1.24, 0.78)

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
	var cabin_body := AnimatableBody3D.new()
	cabin_body.name = "CabinWalk"
	cabin_body.collision_layer = 8
	cabin_body.collision_mask = 0
	cabin_body.sync_to_physics = false
	add_child(cabin_body)
	_cabin_collision(cabin_body, Vector3(0.04, 1.16, 0.28), Vector3(1.36, 0.08, 1.7))
	_cabin_collision(cabin_body, Vector3(0.78, 1.16, 0.5), Vector3(0.7, 0.08, 0.86))
	_cabin_collision(cabin_body, Vector3(-0.64, 2.05, 0.28), Vector3(0.06, 1.7, 1.55))
	_cabin_collision(cabin_body, Vector3(0.72, 2.05, -0.36), Vector3(0.05, 1.7, 0.36))
	_cabin_collision(cabin_body, Vector3(0.72, 2.05, 1.12), Vector3(0.05, 1.7, 0.2))
	_cabin_collision(cabin_body, Vector3(0, 2.05, -0.5), Vector3(1.2, 1.7, 0.06))
	_cabin_collision(cabin_body, Vector3(0, 2.05, 1.12), Vector3(1.2, 1.7, 0.06))
	_cabin_collision(cabin_body, Vector3(0, 3.08, 0.2), Vector3(1.15, 0.06, 1.4))
	_cabin_collision(cabin_body, Vector3(0, 0.45, 0.2), Vector3(1.15, 1.0, 4.2))
	_cabin_collision(cabin_body, Vector3(-1.15, 1.15, 0.3), Vector3(0.28, 2.3, 5.4))
	_cabin_collision(cabin_body, Vector3(1.08, 1.2, -1.25), Vector3(0.1, 2.4, 2.1))
	_cabin_collision(cabin_body, Vector3(1.08, 1.2, 2.05), Vector3(0.1, 2.4, 1.7))
	_cabin_collision(cabin_body, Vector3(0, 1.2, -2.35), Vector3(1.7, 2.4, 0.4))
	_cabin_collision(cabin_body, Vector3(0, 1.35, 2.7), Vector3(1.5, 2.5, 0.45))
	_cabin_collision(cabin_body, Vector3(1.92, -0.4, 0.5), Vector3(0.42, 0.28, 0.7))
	_cabin_collision(cabin_body, Vector3(1.58, 0.02, 0.5), Vector3(0.38, 0.28, 0.7))
	_cabin_collision(cabin_body, Vector3(1.28, 0.38, 0.5), Vector3(0.36, 0.28, 0.7))
	_cabin_collision(cabin_body, Vector3(1.02, 0.74, 0.5), Vector3(0.34, 0.28, 0.7))
	_cabin_collision(cabin_body, Vector3(0.86, 1.16, 0.5), Vector3(0.55, 0.08, 0.86))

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
		parking_brake = true

func toggle_parking_brake() -> void:
	parking_brake = not parking_brake

func nudge_trim(amount: float) -> void:
	pitch_trim = clampf(pitch_trim + amount * 0.7, -0.08, 0.1)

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
	throttle = clampf(throttle + throttle_axis * delta * 0.55, 0.0, 1.0)
	if throttle > 0.08 and engine_on:
		parking_brake = false
	brake_on = brake or parking_brake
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

func _process(delta: float) -> void:
	if panel:
		panel.update_panel(delta)

func _physics_process(delta: float) -> void:
	if engine_on:
		var burn := 0.004 + throttle * 0.019
		if not fuel_system_ok:
			burn *= 4.0
		fuel_liters = maxf(fuel_liters - burn * delta, 0.0)
		if fuel_liters <= 0.0:
			engine_on = false
			throttle = 0.0
	var flying := airborne
	floor_snap_length = 0.0 if airborne else 0.35
	if airborne:
		_fly(delta)
	else:
		_roll(delta)
	move_and_slide()
	var air := velocity - (wind if flying else Vector3.ZERO)
	speed = Vector3(air.x, 0.0, air.z).length()
	if airborne and is_on_floor() and vertical_speed <= 0.2:
		if vertical_speed < -MAX_SINK or absf(rotation.z) > deg_to_rad(14.0) or speed > 44.0 or rotation.x < deg_to_rad(-10.0):
			gear_ok = false
		airborne = false
		vertical_speed = 0.0
		speed *= 0.9
		pitch_rate = 0.0
		roll_rate = 0.0

func _mass() -> float:
	return MASS + fuel_liters * 1.15 + cargo_kg

func _rotate_speed() -> float:
	return ROTATE_SPEED * sqrt(_mass() / (MASS + 46.0))

func _stall_speed() -> float:
	return STALL_SPEED * sqrt(_mass() / (MASS + 46.0))

func _agl() -> float:
	var space := get_world_3d().direct_space_state
	if space == null:
		return 90.0
	var query := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.6, global_position + Vector3.DOWN * 90.0, 1)
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return 90.0
	return maxf(global_position.y - float(hit.position.y), 0.0)

func _roll(delta: float) -> void:
	var thrust := 0.0
	if engine_on:
		thrust = throttle * 3900.0 * maxf(1.0 - speed / 68.0, 0.18)
		if not gear_ok:
			thrust *= 0.32
	var drag := 22.0 * speed + 1.05 * speed * speed
	var rolling := 280.0 + speed * 6.0
	if brake_on:
		rolling += 6200.0
	elif not engine_on:
		rolling += 780.0
	var accel := (thrust - drag - rolling) / _mass()
	speed = maxf(speed + accel * delta, 0.0)
	if piloted:
		var steer := 0.42 + clampf(speed / 20.0, 0.0, 0.38)
		if speed > 0.6:
			yaw_rate = lerpf(yaw_rate, -yaw_input * steer, 1.0 - exp(-delta * 4.2))
			rotate_y(yaw_rate * delta)
		else:
			yaw_rate = 0.0
		var rotate_at := _rotate_speed()
		if wing_ok and gear_ok and pitch_input > 0.2 and speed > rotate_at * 0.90:
			var rise := clampf((speed - rotate_at * 0.90) / maxf(rotate_at * 0.16, 0.5), 0.0, 1.0)
			rotation.x = lerpf(rotation.x, deg_to_rad(8.0) * rise, 1.0 - exp(-delta * 4.0))
		if wing_ok and gear_ok and speed > rotate_at and pitch_input > 0.2:
			airborne = true
			departed = true
			vertical_speed = 1.55
			rotation.x = maxf(rotation.x, deg_to_rad(8.6))
			floor_snap_length = 0.0
			velocity.y = vertical_speed
		elif not (wing_ok and gear_ok and pitch_input > 0.2 and speed > rotate_at * 0.90):
			rotation.x = lerpf(rotation.x, 0.0, 1.0 - exp(-delta * 3.4))
			rotation.z = lerpf(rotation.z, 0.0, 1.0 - exp(-delta * 3.4))
	else:
		yaw_rate = 0.0
		rotation.x = lerpf(rotation.x, 0.0, 1.0 - exp(-delta * 2.2))
		rotation.z = lerpf(rotation.z, 0.0, 1.0 - exp(-delta * 2.2))
	var forward := -global_transform.basis.z
	var heading := Vector3(forward.x, 0.0, forward.z)
	if heading.length() < 0.05:
		heading = Vector3(0, 0, -1)
	heading = heading.normalized()
	var side := Vector3(-heading.z, 0.0, heading.x)
	var lateral := velocity.dot(side) * exp(-delta * 2.4)
	velocity = heading * speed + side * lateral
	if airborne:
		velocity.y = vertical_speed
	else:
		velocity.y = 0.0 if is_on_floor() else -0.4

func _fly(delta: float) -> void:
	var thrust := 0.0
	if engine_on:
		thrust = throttle * 3700.0 * maxf(1.0 - speed / 74.0, 0.12)
	var local_vel := global_transform.basis.inverse() * (velocity - wind)
	var alpha := rotation.x
	if local_vel.length() > 4.0:
		alpha = atan2(-local_vel.y, maxf(-local_vel.z, 1.0))
	var cl := clampf(0.32 + alpha * 4.4, -0.15, 1.45)
	if alpha > 0.27:
		cl = lerpf(1.45, 0.95, clampf((alpha - 0.27) / 0.12, 0.0, 1.0))
	if not wing_ok:
		cl *= 0.55
	var q := speed * speed
	var lift_acc := (q / (ROTATE_SPEED * ROTATE_SPEED)) * (cl / 0.82) * 9.81 * ((MASS + 46.0) / _mass())
	var agl := _agl()
	var ge := pow(clampf(1.0 - agl / 8.0, 0.0, 1.0), 2.0)
	if not wing_ok or speed < _stall_speed() or (wing_ok and alpha > 0.30 and speed < 28.0 and agl > 2.5):
		ge = 0.0
	lift_acc *= 1.0 + ge * 0.12
	var slip := 0.0
	if speed > 6.0:
		slip = local_vel.x / speed
	var drag := 26.0 + (0.95 + cl * cl * 0.72 * (1.0 - 0.4 * ge) + absf(slip) * 0.55) * speed * speed
	if not wing_ok:
		drag *= 1.35
	var path_accel := -9.81 * vertical_speed / maxf(speed, 10.0)
	speed = maxf(speed + ((thrust - drag) / _mass() + path_accel) * delta, 0.0)
	var stall_speed := _stall_speed()
	var pulled_stall := piloted and pitch_input > 0.9 and agl > 3.0 and (speed < stall_speed + 2.4 or alpha > 0.26)
	var stalled_now := speed < stall_speed or not wing_ok or (wing_ok and alpha > 0.30 and speed < 28.0 and agl > 2.5) or pulled_stall
	if piloted:
		var authority := clampf((speed - 12.0) / 9.0, 0.25, 1.0)
		var pitch_target := pitch_input * 0.44 * authority + pitch_trim
		if absf(pitch_input) < 0.04:
			var hold := lerpf(5.4, 1.0, smoothstep(24.0, 34.0, speed))
			pitch_target = deg_to_rad(hold) * authority + pitch_trim
		if stalled_now and agl > 4.0:
			pitch_target = minf(pitch_target, deg_to_rad(-12.0))
		var roll_target := -roll_input * 1.78 * authority
		if stalled_now and agl > 3.0:
			var drop_sign := -1.0 if rotation.z <= 0.0 else 1.0
			roll_target = deg_to_rad(22.0) * drop_sign + roll_input * 0.08
			authority *= 0.28
		pitch_rate = lerpf(pitch_rate, (pitch_target - rotation.x) * 5.4, 1.0 - exp(-delta * 10.0))
		roll_rate = lerpf(roll_rate, (roll_target - rotation.z) * 8.0, 1.0 - exp(-delta * 11.0))
		rotation.x = clampf(rotation.x + pitch_rate * delta, deg_to_rad(-26.0), deg_to_rad(30.0))
		rotation.z = clampf(rotation.z + roll_rate * delta, deg_to_rad(-68.0), deg_to_rad(68.0))
		var turn := 9.81 * tan(rotation.z) / maxf(speed, 16.0) - yaw_input * 0.22 * authority - slip * 0.35
		rotate_y(turn * delta)
		speed = maxf(speed - absf(rotation.z) * 1.8 * delta, 0.0)
		var climb := (lift_acc - 9.81) * 0.58 - maxf(-rotation.x, 0.0) * 3.2
		climb -= absf(rotation.z) * 1.4
		if throttle < 0.08:
			climb -= 2.4
			if pitch_input < 0.35:
				climb = minf(climb, -1.35)
			else:
				climb = minf(climb, -0.45)
		if wing_ok and not stalled_now and agl < 6.0 and vertical_speed < 0.0 and pitch_input > 0.05:
			climb += (6.0 - agl) * 0.22
		vertical_speed = lerpf(vertical_speed, climb, 1.0 - exp(-delta * 1.9))
	else:
		rotation.x = lerpf(rotation.x, deg_to_rad(-6.0), 1.0 - exp(-delta * 0.8))
		vertical_speed -= 3.4 * delta
	var aoa_stall := wing_ok and alpha > 0.30 and speed < 28.0 and agl > 2.5
	if speed < stall_speed or not wing_ok or aoa_stall or pulled_stall:
		var stall := clampf((stall_speed - speed) / stall_speed, 0.0, 1.0)
		if aoa_stall:
			stall = maxf(stall, clampf((alpha - 0.3) / 0.1, 0.2, 1.0))
		if pulled_stall:
			stall = maxf(stall, 0.55)
		vertical_speed -= (3.8 + stall * 6.5) * delta
		rotation.x = lerpf(rotation.x, deg_to_rad(-12.0), 1.0 - exp(-delta * 1.2))
		var drop := -1.0 if rotation.z <= 0.0 else 1.0
		rotation.z = lerpf(rotation.z, deg_to_rad(24.0) * stall * drop, 1.0 - exp(-delta * 1.35))
	vertical_speed = clampf(vertical_speed, -12.0, 4.6)
	var forward := -global_transform.basis.z
	var flat := Vector3(forward.x, 0.0, forward.z)
	if flat.length() < 0.05:
		flat = Vector3(0, 0, -1)
	var side := Vector3(-flat.z, 0.0, flat.x)
	if side.length() < 0.05:
		side = Vector3.RIGHT
	velocity = flat.normalized() * speed + wind + side.normalized() * slip * speed * 0.28
	velocity.y = vertical_speed

func _finish_airframe(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh:
			for i in mesh.mesh.get_surface_count():
				var source := mesh.get_active_material(i)
				var mat := StandardMaterial3D.new()
				if source is BaseMaterial3D and (source as BaseMaterial3D).albedo_texture:
					var painted := source as BaseMaterial3D
					mat.albedo_texture = painted.albedo_texture
					mat.albedo_color = Color(0.78, 0.70, 0.62)
					mat.roughness = 0.98
					mat.metallic = 0.0
					mat.metallic_specular = 0.0
					mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
					mat.normal_enabled = false
				else:
					mat.albedo_color = Color(0.42, 0.34, 0.28)
					mat.roughness = 0.96
					mat.metallic = 0.0
					mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
					mat.normal_enabled = false
				mesh.material_override = null
				mesh.set_surface_override_material(i, mat)
	for child in node.get_children():
		_finish_airframe(child)

func _finish_cabin_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		var node_name := String(node.name)
		var color := Color(0, 0, 0, 0)
		var metallic := 0.0
		var roughness := 0.7
		if node_name.begins_with("Pilot") or node_name.begins_with("Copilot") or node_name == "Armrest":
			color = Color(0.88, 0.38, 0.16)
			roughness = 0.78
			if "Belt" in node_name:
				color = Color(0.07, 0.07, 0.065)
				roughness = 0.58
			elif "Buckle" in node_name:
				color = Color(0.66, 0.5, 0.22)
				metallic = 0.08
				roughness = 0.72
			elif "Rail" in node_name or "Base" in node_name or "Post" in node_name:
				color = Color(0.28, 0.28, 0.26)
				metallic = 0.06
				roughness = 0.32
			elif "Welt" in node_name or "Stitch" in node_name or "Quilt" in node_name or "Bolster" in node_name or "Head" in node_name or "Shoulder" in node_name or "Lumbar" in node_name or "Wing" in node_name or node_name == "Armrest":
				color = Color(0.80, 0.32, 0.12)
				roughness = 0.80
		elif "Glass" in node_name or node_name == "DoorWindow" or node_name == "VisorL" or node_name == "VisorR":
			color = Color(0.55, 0.68, 0.7, 0.16)
			roughness = 0.04
		elif node_name == "DoorLeaf":
			color = Color(0.18, 0.18, 0.165)
			roughness = 0.55
			metallic = 0.1
		elif node_name == "DoorInner" or node_name == "DoorPocket" or node_name == "DoorOuter":
			color = Color(0.16, 0.16, 0.145)
			roughness = 0.7
		elif node_name == "DoorMap":
			color = Color(0.14, 0.1, 0.07)
			roughness = 0.62
		elif node_name == "DoorStripe":
			color = Color(0.58, 0.16, 0.12)
			roughness = 0.42
		elif node_name.begins_with("Door") and ("Jamb" in node_name or "Header" in node_name or "Sill" in node_name or "Handle" in node_name or "Hinge" in node_name or "Frame" in node_name or "Edge" in node_name or "Seal" in node_name):
			color = Color(0.32, 0.3, 0.26) if "Seal" not in node_name else Color(0.05, 0.05, 0.046)
			metallic = 0.45 if "Seal" not in node_name else 0.0
			roughness = 0.34 if "Seal" not in node_name else 0.86
		elif node_name.begins_with("Headliner"):
			color = Color(0.36, 0.24, 0.40)
			roughness = 0.94
		elif "Window" in node_name or "Pillar" in node_name or "Header" in node_name or node_name.begins_with("Windshield") or "Post" in node_name:
			color = Color(0.14, 0.12, 0.16)
			roughness = 0.70
		elif node_name.begins_with("Left") or node_name.begins_with("Right") or node_name.begins_with("Rear") or node_name.begins_with("Door") or node_name == "DoorSkin":
			color = Color(0.46, 0.34, 0.48)
			roughness = 0.90
			if "Kick" in node_name or "Pocket" in node_name or "Shelf" in node_name:
				color = Color(0.28, 0.22, 0.30)
		elif node_name in ["Floor", "SillTrim"]:
			color = Color(0.08, 0.24, 0.28)
			roughness = 0.92
		elif node_name.begins_with("Carpet"):
			color = Color(0.07, 0.34, 0.38) if node_name == "Carpet" else Color(0.05, 0.26, 0.30)
			roughness = 0.96
		elif node_name.contains("Nose") or node_name.ends_with("BoltL") or "Bolt" in node_name:
			color = Color(0.64, 0.48, 0.22)
			metallic = 0.8
			roughness = 0.28
		elif node_name.contains("Rib"):
			color = Color(0.18, 0.15, 0.1)
			roughness = 0.68
		elif node_name.begins_with("StairStringer"):
			color = Color(0.42, 0.4, 0.34)
			metallic = 0.68
			roughness = 0.3
		elif node_name.begins_with("StairCheek") or node_name.begins_with("StepRiser") or node_name.begins_with("StepSkirt"):
			color = Color(0.3, 0.29, 0.25)
			metallic = 0.48
			roughness = 0.38
		elif node_name.begins_with("Step") or node_name.begins_with("Stair") or node_name.begins_with("Tread"):
			color = Color(0.1, 0.094, 0.08)
			metallic = 0.08
			roughness = 0.74
		elif node_name.begins_with("Handrail") or node_name.begins_with("Midrail") or node_name.begins_with("Rail"):
			color = Color(0.5, 0.47, 0.4) if "Cap" in node_name or "Joint" in node_name else Color(0.38, 0.36, 0.31)
			metallic = 0.72
			roughness = 0.28
		elif node_name.begins_with("SwitchMaster") and ("Lever" in node_name or "Tip" in node_name):
			color = Color(0.04, 0.038, 0.034)
			roughness = 0.7
		elif node_name == "SwitchMasterStem":
			color = Color(0.62, 0.6, 0.52)
			metallic = 0.7
			roughness = 0.28
		elif node_name.begins_with("SwitchMaster"):
			color = Color(0.62, 0.48, 0.22) if "Ring" in node_name else Color(0.12, 0.12, 0.11)
			metallic = 0.78 if "Ring" in node_name else 0.4
			roughness = 0.28 if "Ring" in node_name else 0.4
		elif node_name == "ButtonStarterCap":
			color = Color(0.62, 0.12, 0.08)
			roughness = 0.36
		elif node_name == "ButtonStarterGuard":
			color = Color(0.42, 0.4, 0.34)
			metallic = 0.7
			roughness = 0.3
		elif node_name.begins_with("Pedal") and "Pad" in node_name:
			color = Color(0.05, 0.048, 0.044)
			roughness = 0.86
		elif node_name.begins_with("NeedleTip"):
			color = Color(0.72, 0.12, 0.08)
			roughness = 0.38
		elif node_name.begins_with("NeedleCap"):
			color = Color(0.62, 0.48, 0.22)
			metallic = 0.8
			roughness = 0.28
		elif node_name.begins_with("Needle"):
			color = Color(0.9, 0.82, 0.56)
			roughness = 0.36
		elif node_name.begins_with("Yoke") and ("Grip" in node_name or "Horn" in node_name or "Boot" in node_name):
			color = Color(0.045, 0.04, 0.036)
			roughness = 0.78
		elif node_name.begins_with("Yoke") and ("Collar" in node_name or "Button" in node_name):
			color = Color(0.62, 0.48, 0.22)
			metallic = 0.8
			roughness = 0.28
		elif node_name.begins_with("Yoke"):
			color = Color(0.46, 0.26, 0.14)
			metallic = 0.02
			roughness = 0.62
		elif node_name == "LeverBrakeKnob":
			color = Color(0.66, 0.14, 0.09)
			roughness = 0.4
		elif node_name.begins_with("Lever") and ("Knob" in node_name or node_name.ends_with("Shaft") or node_name.ends_with("Cap")):
			color = Color(0.46, 0.26, 0.12) if "Knob" in node_name else Color(0.5, 0.4, 0.18) if node_name.ends_with("Cap") else Color(0.28, 0.28, 0.25)
			metallic = 0.72 if node_name.ends_with("Cap") or node_name.ends_with("Shaft") else 0.0
			roughness = 0.8 if "Knob" in node_name else 0.28
		elif node_name.begins_with("BezelLip") or node_name.begins_with("DashScrew") or node_name == "PanelPlacard" or node_name == "BrakePlacard":
			color = Color(0.6, 0.46, 0.22)
			metallic = 0.78
			roughness = 0.3
		elif node_name.begins_with("Bezel") or node_name.begins_with("Well"):
			color = Color(0.72, 0.52, 0.18) if node_name.begins_with("Bezel") else Color(0.08, 0.08, 0.075)
			metallic = 0.55
			roughness = 0.38
		elif node_name.begins_with("Compass") and node_name != "CompassFace" and node_name != "CompassGlass" and node_name != "LiveCompass":
			color = Color(0.58, 0.44, 0.2) if "Bezel" in node_name or "Lubber" in node_name else Color(0.09, 0.09, 0.08)
			metallic = 0.76
			roughness = 0.28
		elif (node_name.begins_with("Glareshield") and node_name != "GlareshieldPad") or node_name in ["DashBody", "DashLower", "DashBrow", "DashCheekL", "DashCheekR", "DashCompassWell", "Pedestal", "PedestalLip", "PedestalSideL", "PedestalSideR", "QuadrantPlate", "SwitchPlate"]:
			color = Color(0.02, 0.085, 0.10)
			metallic = 0.02
			roughness = 0.58
		elif node_name in ["KneePadL", "KneePadR", "GlareshieldPad", "ThrottleSlot"]:
			color = Color(0.04, 0.038, 0.034)
			roughness = 0.86
		if color.a > 0.0:
			var mat := StandardMaterial3D.new()
			mat.albedo_color = color
			mat.metallic = metallic
			mat.roughness = roughness
			mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
			if color.a < 0.99:
				mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			if node_name.begins_with("StairCheek"):
				mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			mesh.material_override = mat
	for child in node.get_children():
		_finish_cabin_materials(child)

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
