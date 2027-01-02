class_name CabinPanel
extends Node

const NEEDLE_ZERO := 120.0
const NEEDLE_SWEEP := -240.0

var aircraft: GreyboxAircraft
var root: Node3D
var focus := ""
var starter_held := false

var _needles := {}
var _attitude: Node3D
var _compass: Node3D
var _yoke: Node3D
var _master: Node3D
var _starter: Node3D
var _throttle: Node3D
var _brake: Node3D
var _pedal_left: Node3D
var _pedal_right: Node3D
var _lamps := {}
var _faces: Array[MeshInstance3D] = []
var _lamp: OmniLight3D
var _panel_light: SpotLight3D

func bind(cabin: Node3D, owner_aircraft: GreyboxAircraft) -> void:
	root = cabin
	aircraft = owner_aircraft
	for gauge in ["Airspeed", "Altitude", "VSI", "Fuel", "RPM"]:
		_needles[gauge] = _find("Needle" + gauge)
		_set_needle(_needles[gauge], 0.0)
		_show_face(gauge, _gauge_texture(gauge), false)
	_attitude = _show_face("Attitude", "res://assets/textures/gauges/attitude.png", true)
	_show_ring()
	var plate := _find("SwitchFace") as MeshInstance3D
	if plate:
		plate.visible = false
	_show_plate()
	_yoke = _find("Yoke")
	_master = _find("SwitchMaster")
	_starter = _find("ButtonStarter")
	_throttle = _find("LeverThrottle")
	_brake = _find("LeverBrake")
	_pedal_left = _find("PedalLeft")
	_pedal_right = _find("PedalRight")
	_lamps["bus"] = _find("LampBusCap")
	_lamps["engine"] = _find("LampEngineCap")
	_lamps["fuel"] = _find("LampFuelCap")
	_add_pick("master", Vector3(0.265, 1.52, -0.16), Vector3(0.09, 0.1, 0.08))
	_add_pick("starter", Vector3(0.415, 1.52, -0.16), Vector3(0.09, 0.1, 0.08))
	_add_pick("throttle", Vector3(-0.03, 1.47, 0.34), Vector3(0.11, 0.16, 0.18))
	_add_pick("brake", Vector3(0.09, 1.42, 0.43), Vector3(0.08, 0.12, 0.1))
	_add_pick("yoke", Vector3(-0.24, 1.28, 0.16), Vector3(0.24, 0.2, 0.12))
	_compass = _show_compass()
	_show_quadrant()
	_lamp = OmniLight3D.new()
	_lamp.position = Vector3(0.0, 2.28, 0.22)
	_lamp.light_color = Color(1.0, 0.86, 0.64)
	_lamp.omni_range = 2.0
	_lamp.light_energy = 0.62
	aircraft.add_child(_lamp)
	_panel_light = SpotLight3D.new()
	_panel_light.position = Vector3(-0.2, 1.78, 0.08)
	_panel_light.rotation_degrees = Vector3(-28.0, 180.0, 0.0)
	_panel_light.light_color = Color(1.0, 0.9, 0.72)
	_panel_light.spot_range = 1.1
	_panel_light.spot_angle = 42.0
	_panel_light.light_energy = 0.0
	aircraft.add_child(_panel_light)

func update_panel(delta: float) -> void:
	if aircraft == null:
		return
	var lit := aircraft.battery_on
	_set_needle(_needles.get("Airspeed"), aircraft.airspeed_kmh() / 200.0 if lit else 0.0)
	_set_needle(_needles.get("Altitude"), aircraft.altitude_m() / 400.0 if lit else 0.0)
	_set_needle(_needles.get("VSI"), (aircraft.vertical_speed + 8.0) / 16.0 if lit else 0.5)
	_set_needle(_needles.get("Fuel"), aircraft.fuel_liters / GreyboxAircraft.FUEL_CAPACITY if lit else 0.0)
	var rpm := 0.0
	if lit and aircraft.engine_on:
		rpm = 0.28 + aircraft.throttle * 0.72
	elif lit and starter_held:
		rpm = 0.12
	_set_needle(_needles.get("RPM"), rpm)
	if _attitude:
		var pitch := aircraft.rotation.x if lit else 0.0
		var roll := aircraft.rotation.z if lit else 0.0
		_attitude.rotation.z = -roll
		_attitude.position.y = -clampf(pitch, -0.45, 0.45) * 0.05
	if _compass:
		_compass.rotation.z = -aircraft.rotation.y if lit else 0.0
	var face_tint := Color(0.96, 0.84, 0.58) if lit else Color(0.55, 0.52, 0.46)
	for face in _faces:
		var face_mat := face.material_override as StandardMaterial3D
		if face_mat:
			face_mat.albedo_color = face_tint
	if _yoke:
		_yoke.rotation.z = lerpf(_yoke.rotation.z, -aircraft.roll_input * 0.7, 1.0 - exp(-delta * 8.0))
		_yoke.rotation.x = lerpf(_yoke.rotation.x, deg_to_rad(-18.0) + aircraft.pitch_input * 0.18, 1.0 - exp(-delta * 8.0))
	if _master:
		_master.rotation.x = deg_to_rad(-32.0 if aircraft.battery_on else 32.0)
	if _starter:
		_starter.position.z = -0.168 if starter_held else -0.18
	if _throttle:
		_throttle.rotation.x = lerpf(0.55, -0.7, aircraft.throttle)
	if _brake:
		_brake.rotation.x = 0.5 if aircraft.brake_on or aircraft.parking_brake else -0.2
	if _pedal_left:
		_pedal_left.position.z = -0.02 + aircraft.yaw_input * 0.03
	if _pedal_right:
		_pedal_right.position.z = -0.02 - aircraft.yaw_input * 0.03
	_set_lamp(_lamps.get("bus"), lit, Color(0.2, 0.9, 0.35))
	_set_lamp(_lamps.get("engine"), lit and aircraft.engine_on, Color(0.95, 0.7, 0.2))
	_set_lamp(_lamps.get("fuel"), lit and aircraft.fuel_liters < 15.0, Color(0.95, 0.2, 0.12))
	_lamp.light_energy = 1.15 if lit else 0.62
	_panel_light.light_energy = 2.15 if lit else 0.55
	for face in _faces:
		var mat := face.material_override as StandardMaterial3D
		if mat:
			mat.albedo_color = Color(1, 1, 1) if lit else Color(0.42, 0.4, 0.36)
	_tint_focus()

func prompt() -> String:
	match focus:
		"master":
			if not aircraft.battery_installed:
				return "АКБ не установлен"
			return "E или клик — бортовая сеть" if not aircraft.battery_on else "E или клик — выключить сеть"
		"starter":
			if not aircraft.battery_on:
				return "Сначала включить сеть"
			if aircraft.engine_on:
				return "Двигатель работает"
			return "Удерживать E или клик — стартер"
		"throttle":
			return "Колесо или Shift/Ctrl — тяга %d%%" % int(aircraft.throttle * 100.0)
		"brake":
			return "Клик — стояночный тормоз, пробел — тормоза колёс"
		"yoke":
			return "W/S — тангаж, A/D — крен, Q/E — рыскание"
		_:
			return ""

func look_from(camera: Camera3D) -> void:
	focus = ""
	if camera == null or root == null:
		return
	var from := camera.global_position
	var to := from + (-camera.global_transform.basis.z * 1.8)
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	query.collision_mask = 4
	var hit := camera.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var collider := hit.get("collider") as Area3D
	if collider:
		focus = String(collider.get_meta("panel_id", ""))

func _gauge_texture(gauge: String) -> String:
	match gauge:
		"Airspeed":
			return "res://assets/textures/gauges/airspeed.png"
		"Altitude":
			return "res://assets/textures/gauges/altitude.png"
		"VSI":
			return "res://assets/textures/gauges/vsi.png"
		"Fuel":
			return "res://assets/textures/gauges/fuel.png"
		_:
			return "res://assets/textures/gauges/rpm.png"

func _show_face(gauge: String, texture_path: String, moving: bool) -> Node3D:
	var hub := _find("Gauge" + gauge) as Node3D
	var imported := _find("Face" + gauge) as MeshInstance3D
	if imported:
		imported.visible = false
	if hub == null:
		return null
	var pivot := hub
	if moving:
		pivot = Node3D.new()
		pivot.name = "AttitudeBall"
		hub.add_child(pivot)
	var face := MeshInstance3D.new()
	face.name = "LiveFace" + gauge
	if moving:
		face.mesh = _circle_mesh(0.078)
	else:
		var mesh := QuadMesh.new()
		mesh.size = Vector2(0.168, 0.168)
		face.mesh = mesh
	face.scale.x = 1.0
	face.position = Vector3(0.0, 0.0, 0.024)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = load(texture_path)
	mat.albedo_color = Color(1, 1, 1)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	face.material_override = mat
	pivot.add_child(face)
	_faces.append(face)
	return pivot

func _show_compass() -> Node3D:
	var imported := _find("CompassFace") as MeshInstance3D
	if imported:
		imported.visible = false
	var compass := _find("Compass") as Node3D
	if compass == null:
		return null
	var face := MeshInstance3D.new()
	face.name = "LiveCompass"
	face.mesh = _circle_mesh(0.052)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = load("res://assets/textures/gauges/compass.png")
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	face.material_override = mat
	compass.add_child(face)
	face.position = Vector3(0.0, 0.0, 0.018)
	_faces.append(face)
	return face

func _show_quadrant() -> void:
	var imported := _find("QuadrantFace") as MeshInstance3D
	if imported:
		imported.visible = false
	var face := MeshInstance3D.new()
	face.name = "LiveQuadrant"
	face.mesh = _quadrant_mesh(0.16, 0.225)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = load("res://assets/textures/gauges/quadrant.png")
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	face.material_override = mat
	if imported:
		imported.get_parent().add_child(face)
		face.position = imported.position + Vector3(0.0, 0.004, 0.0)
	else:
		root.add_child(face)
		face.position = Vector3(0.03, 1.398, 0.378)
	_faces.append(face)


func _show_ring() -> void:
	var hub := _find("GaugeAttitude") as Node3D
	if hub == null:
		return
	var ring := MeshInstance3D.new()
	ring.name = "AttitudeRing"
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.176, 0.176)
	ring.mesh = mesh
	ring.position = Vector3(0.0, 0.0, 0.028)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = load("res://assets/textures/gauges/attitude_ring.png")
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	ring.scale.x = 1.0
	ring.material_override = mat
	hub.add_child(ring)

func _show_plate() -> void:
	_live_on("SwitchFace", "LiveSwitchPlate", "res://assets/textures/gauges/switch_plate.png", false)


func _live_on(source_name: String, live_name: String, texture_path: String, transparent: bool) -> MeshInstance3D:
	var imported := _find(source_name) as MeshInstance3D
	if imported == null or imported.mesh == null:
		return null
	imported.visible = false
	var face := MeshInstance3D.new()
	face.name = live_name
	face.mesh = imported.mesh
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = load(texture_path)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	mat.cull_mode = BaseMaterial3D.CULL_BACK
	if transparent:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	face.material_override = mat
	imported.get_parent().add_child(face)
	face.transform = imported.transform
	var arrays := imported.mesh.surface_get_arrays(0)
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var normal := Vector3(0.0, 0.0, 1.0)
	if not normals.is_empty():
		normal = normals[0].normalized()
	face.position += normal * 0.002
	return face

func _quadrant_mesh(width: float, depth: float) -> ArrayMesh:
	var hw := width * 0.5
	var hd := depth * 0.5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Image top faces the panel (-Z), image left is the pilot's left (-X).
	var corners := [
		[Vector3(-hw, 0.0, -hd), Vector2(0.0, 0.0)],
		[Vector3(hw, 0.0, -hd), Vector2(1.0, 0.0)],
		[Vector3(hw, 0.0, hd), Vector2(1.0, 1.0)],
		[Vector3(-hw, 0.0, hd), Vector2(0.0, 1.0)],
	]
	for index in [0, 1, 2, 0, 2, 3]:
		st.set_normal(Vector3.UP)
		st.set_uv(corners[index][1])
		st.add_vertex(corners[index][0])
	return st.commit()

func _circle_mesh(radius: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 36:
		var a0 := TAU * float(i) / 36.0
		var a1 := TAU * float(i + 1) / 36.0
		st.set_normal(Vector3(0, 0, 1))
		st.set_uv(Vector2(0.5, 0.5))
		st.add_vertex(Vector3.ZERO)
		st.set_uv(Vector2(0.5 + cos(a0) * 0.5, 0.5 - sin(a0) * 0.5))
		st.add_vertex(Vector3(cos(a0) * radius, sin(a0) * radius, 0.0))
		st.set_uv(Vector2(0.5 + cos(a1) * 0.5, 0.5 - sin(a1) * 0.5))
		st.add_vertex(Vector3(cos(a1) * radius, sin(a1) * radius, 0.0))
	return st.commit()

func _set_needle(node: Node3D, fraction: float) -> void:
	if node == null:
		return
	node.rotation.z = deg_to_rad(NEEDLE_ZERO + NEEDLE_SWEEP * clampf(fraction, 0.0, 1.0))

func _set_lamp(node: Node, on: bool, color: Color) -> void:
	var mesh := node as MeshInstance3D
	if mesh == null:
		return
	var mat := mesh.material_override as StandardMaterial3D
	if mat == null:
		mat = StandardMaterial3D.new()
		mesh.material_override = mat
	mat.albedo_color = color if on else Color(0.12, 0.12, 0.11)
	mat.emission_enabled = on
	mat.emission = color
	mat.emission_energy_multiplier = 2.4 if on else 0.0

func _tint_focus() -> void:
	_tint_node(_master, focus == "master")
	_tint_node(_starter, focus == "starter")
	_tint_node(_throttle, focus == "throttle")
	_tint_node(_brake, focus == "brake")
	_tint_node(_yoke, focus == "yoke")

func _tint_node(node: Node, active: bool) -> void:
	if node == null:
		return
	for child in node.get_children():
		var mesh := child as MeshInstance3D
		if mesh == null:
			continue
		var mat := mesh.material_override as StandardMaterial3D
		if mat == null:
			mat = StandardMaterial3D.new()
			var source := mesh.get_active_material(0)
			if source is StandardMaterial3D:
				mat = (source as StandardMaterial3D).duplicate()
			mesh.material_override = mat
		mat.emission_enabled = active
		mat.emission = Color(0.95, 0.78, 0.32)
		mat.emission_energy_multiplier = 0.28 if active else 0.0

func _add_pick(id: String, pos: Vector3, size: Vector3) -> void:
	var area := Area3D.new()
	area.name = "Pick_" + id
	area.collision_layer = 4
	area.collision_mask = 0
	area.monitoring = false
	area.monitorable = true
	area.set_meta("panel_id", id)
	area.position = pos
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	area.add_child(collision)
	aircraft.add_child(area)

func _find(node_name: String) -> Node:
	if root == null:
		return null
	return root.find_child(node_name, true, false)
