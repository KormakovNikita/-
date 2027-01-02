extends Node3D

const SUIT := Color(0.34, 0.73, 0.86)
const SUIT_DEEP := Color(0.22, 0.56, 0.72)

var aircraft: GreyboxAircraft
var left_arm: Node3D
var right_arm: Node3D
var grip_l: Node3D
var grip_r: Node3D

func bind(owner_aircraft: GreyboxAircraft) -> void:
	aircraft = owner_aircraft
	left_arm = make_grip_arm(true)
	right_arm = make_grip_arm(false)
	add_child(left_arm)
	add_child(right_arm)
	if aircraft and aircraft.cabin:
		grip_l = aircraft.cabin.find_child("YokeGripL", true, false) as Node3D
		grip_r = aircraft.cabin.find_child("YokeGripR", true, false) as Node3D
	_follow_grips()

func _process(_delta: float) -> void:
	if aircraft == null or left_arm == null:
		return
	var cam := get_parent() as Camera3D
	var looking_down := cam != null and cam.rotation.x < deg_to_rad(-42.0)
	visible = not looking_down
	if looking_down:
		return
	_follow_grips()

func _follow_grips() -> void:
	var cam := get_parent() as Camera3D
	if cam == null:
		return
	_place_grip(left_arm, grip_l, cam, true)
	_place_grip(right_arm, grip_r, cam, false)

func _place_grip(arm: Node3D, grip: Node3D, cam: Camera3D, left: bool) -> void:
	if arm == null:
		return
	var side := -1.0 if left else 1.0
	var grip_pos: Vector3
	if grip:
		grip_pos = grip.global_position
	else:
		grip_pos = cam.to_global(Vector3(side * 0.10, -0.24, -0.28))
	var shoulder := cam.to_global(Vector3(side * 0.22, -0.34, 0.04))
	var to_shoulder := shoulder - grip_pos
	if to_shoulder.length() < 0.02:
		to_shoulder = cam.global_transform.basis.z
	arm.global_transform = Transform3D(Basis.looking_at(-to_shoulder.normalized(), cam.global_transform.basis.y), grip_pos)

static func make_grip_arm(left: bool) -> Node3D:
	var root := Node3D.new()
	root.name = "LeftArm" if left else "RightArm"
	var side := -1.0 if left else 1.0

	var palm := _ball(0.048, SUIT)
	palm.position = Vector3(side * -0.006, 0.004, 0.006)
	palm.scale = Vector3(1.18, 0.82, 1.05)
	root.add_child(palm)

	var fingers := _ball(0.040, SUIT)
	fingers.position = Vector3(side * -0.004, -0.006, -0.028)
	fingers.scale = Vector3(1.22, 0.72, 0.92)
	root.add_child(fingers)

	var thumb := _capsule(0.016, 0.07, SUIT)
	thumb.position = Vector3(side * 0.038, 0.010, 0.004)
	thumb.rotation_degrees = Vector3(-18.0, side * 42.0, side * 10.0)
	root.add_child(thumb)

	var wrist := _ball(0.040, SUIT)
	wrist.position = Vector3(side * 0.01, -0.01, 0.05)
	root.add_child(wrist)

	var forearm := _capsule(0.048, 0.42, SUIT)
	forearm.position = Vector3(side * 0.04, -0.08, 0.24)
	forearm.rotation_degrees = Vector3(72.0, side * -10.0, side * 8.0)
	root.add_child(forearm)

	var elbow := _ball(0.052, SUIT)
	elbow.position = Vector3(side * 0.07, -0.16, 0.44)
	root.add_child(elbow)
	return root

static func make_rubber_arm(left: bool) -> Node3D:
	return make_walk_limb(left)

static func make_walk_limb(left: bool) -> Node3D:
	var root := Node3D.new()
	root.name = "LeftWalk" if left else "RightWalk"
	var side := -1.0 if left else 1.0

	var forearm := _capsule(0.050, 0.36, SUIT)
	forearm.position = Vector3(0.0, -0.04, -0.06)
	forearm.rotation_degrees = Vector3(-22.0, side * 10.0, side * 8.0)
	root.add_child(forearm)

	var wrist := _ball(0.046, SUIT)
	wrist.position = Vector3(side * -0.008, 0.03, -0.24)
	root.add_child(wrist)

	var palm := _ball(0.058, SUIT)
	palm.position = Vector3(side * -0.010, 0.042, -0.31)
	palm.scale = Vector3(1.16, 0.72, 1.08)
	root.add_child(palm)

	var thumb := _capsule(0.020, 0.09, SUIT)
	thumb.position = Vector3(side * 0.048, 0.038, -0.30)
	thumb.rotation_degrees = Vector3(-16.0, side * 40.0, side * 12.0)
	root.add_child(thumb)

	var fingers := _ball(0.046, SUIT)
	fingers.position = Vector3(side * -0.008, 0.038, -0.38)
	fingers.scale = Vector3(1.20, 0.64, 0.96)
	root.add_child(fingers)
	return root

static func rubber_material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.48
	mat.metallic = 0.0
	mat.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	mat.metallic_specular = 0.28
	return mat

static func _capsule(radius: float, height: float, color: Color) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 20
	mesh.rings = 10
	return _mesh(mesh, color)

static func _ball(radius: float, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 20
	mesh.rings = 12
	return _mesh(mesh, color)

static func _mesh(mesh: Mesh, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = rubber_material(color)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node
