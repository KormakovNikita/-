class_name GreyboxPlayer
extends CharacterBody3D

const PilotHands := preload("res://scripts/pilot_hands.gd")

const SPEED := 5.4
const JUMP_VELOCITY := 4.4
const WALK_LAYER := 8
const WALK_MASK := 1 | 8

var camera: Camera3D
var walk_arm: Node3D
var left_walk_arm: Node3D
var right_walk_arm: Node3D
var held_prop: MeshInstance3D
var _bob := 0.0
var active := true
var carried_id := ""
var carried_title := ""
var mask_on := false
var scripted := false
var scripted_dir := Vector3.ZERO
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.28
	shape.height = 1.7
	collision.shape = shape
	collision.position = Vector3(0, 0.85, 0)
	add_child(collision)

	var body_mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.28
	capsule.height = 1.7
	body_mesh.mesh = capsule
	body_mesh.position = Vector3(0, 0.85, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.25, 0.28, 0.3)
	body_mesh.material_override = mat
	body_mesh.visible = false
	add_child(body_mesh)

	camera = Camera3D.new()
	camera.position = Vector3(0, 1.62, 0)
	camera.fov = 96
	camera.near = 0.03
	add_child(camera)
	walk_arm = _make_walk_arm()
	camera.add_child(walk_arm)
	floor_snap_length = 0.28
	collision_layer = WALK_LAYER
	collision_mask = WALK_MASK

func set_active(value: bool) -> void:
	active = value
	visible = true
	camera.current = value
	if walk_arm:
		walk_arm.visible = value
	_refresh_held()
	collision_layer = WALK_LAYER if value else 0
	collision_mask = WALK_MASK if value else 0
	scripted = false
	scripted_dir = Vector3.ZERO
	if value:
		velocity = Vector3.ZERO

func look_collider() -> Object:
	if not active or camera == null:
		return null
	var from := camera.global_position
	var to := from + (-camera.global_transform.basis.z * 3.6)
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	return hit.get("collider")

func walk_scripted(world_dir: Vector3) -> void:
	scripted = true
	scripted_dir = world_dir

func set_cabin_view(inside: bool) -> void:
	if camera == null:
		return
	camera.position.y = 0.98 if inside else 1.62
	camera.fov = 98.0 if inside else 96.0
	if walk_arm:
		walk_arm.scale = Vector3.ONE * (0.70 if inside else 1.0)
		if left_walk_arm:
			left_walk_arm.position = Vector3(-0.26, -0.16, 0.02) if inside else Vector3(-0.22, -0.18, 0.03)
			left_walk_arm.rotation_degrees = Vector3(12.0, 28.0, 16.0) if inside else Vector3(6.0, 18.0, 12.0)
		if right_walk_arm:
			right_walk_arm.position = Vector3(0.28, -0.15, 0.02) if inside else Vector3(0.24, -0.17, 0.02)
			right_walk_arm.rotation_degrees = Vector3(10.0, -30.0, -18.0) if inside else Vector3(4.0, -20.0, -14.0)

func _make_walk_arm() -> Node3D:
	var root := Node3D.new()
	root.name = "WalkArm"
	left_walk_arm = PilotHands.make_walk_limb(true)
	left_walk_arm.position = Vector3(-0.22, -0.18, 0.03)
	left_walk_arm.rotation_degrees = Vector3(6.0, 18.0, 12.0)
	left_walk_arm.scale = Vector3(0.84, 0.84, 0.84)
	root.add_child(left_walk_arm)
	right_walk_arm = PilotHands.make_walk_limb(false)
	right_walk_arm.position = Vector3(0.24, -0.17, 0.02)
	right_walk_arm.rotation_degrees = Vector3(4.0, -20.0, -14.0)
	right_walk_arm.scale = Vector3(0.88, 0.88, 0.88)
	root.add_child(right_walk_arm)
	held_prop = MeshInstance3D.new()
	held_prop.name = "HeldProp"
	var can := CylinderMesh.new()
	can.top_radius = 0.042
	can.bottom_radius = 0.046
	can.height = 0.18
	can.radial_segments = 14
	held_prop.mesh = can
	held_prop.position = Vector3(-0.01, 0.05, -0.40)
	held_prop.rotation_degrees = Vector3(12.0, 0.0, 8.0)
	var held_mat := StandardMaterial3D.new()
	held_mat.albedo_color = Color(0.82, 0.18, 0.14)
	held_mat.roughness = 0.62
	held_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	held_prop.material_override = held_mat
	held_prop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	held_prop.visible = false
	right_walk_arm.add_child(held_prop)
	var cap := MeshInstance3D.new()
	cap.name = "HeldCap"
	var cap_mesh := CylinderMesh.new()
	cap_mesh.top_radius = 0.018
	cap_mesh.bottom_radius = 0.022
	cap_mesh.height = 0.04
	cap_mesh.radial_segments = 10
	cap.mesh = cap_mesh
	cap.position = Vector3(0.0, 0.12, 0.0)
	var cap_mat := StandardMaterial3D.new()
	cap_mat.albedo_color = Color(0.08, 0.08, 0.08)
	cap_mat.roughness = 0.55
	cap_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	cap.material_override = cap_mat
	cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	held_prop.add_child(cap)
	return root

func _refresh_held() -> void:
	if held_prop:
		held_prop.visible = active and carried_id != ""

func _process(delta: float) -> void:
	if walk_arm == null or not active:
		return
	_refresh_held()
	var moving := Vector2(velocity.x, velocity.z).length() > 0.35
	_bob += delta * (9.4 if moving else 2.2)
	var amp := 0.022 if moving else 0.006
	walk_arm.position.y = sin(_bob) * amp
	walk_arm.position.x = cos(_bob * 0.5) * amp * 0.45
	if right_walk_arm:
		right_walk_arm.rotation_degrees.x = 4.0 + sin(_bob) * (4.6 if moving else 0.8)
		right_walk_arm.position.y = (-0.18 if camera.position.y < 1.2 else -0.17) + sin(_bob) * (0.012 if moving else 0.003)
	if left_walk_arm:
		left_walk_arm.rotation_degrees.x = 6.0 - sin(_bob) * (4.0 if moving else 0.7)
		left_walk_arm.position.y = (-0.20 if camera.position.y < 1.2 else -0.18) - sin(_bob) * (0.010 if moving else 0.003)

func inside_cabin(aircraft: GreyboxAircraft) -> bool:
	if not active:
		return false
	var local := aircraft.to_local(global_position)
	return absf(local.x) < 0.58 and local.z > -0.2 and local.z < 1.08 and local.y > 1.0 and local.y < 1.9

func can_sit(aircraft: GreyboxAircraft) -> bool:
	if not inside_cabin(aircraft):
		return false
	var local := aircraft.to_local(global_position)
	var seat := Vector3(-0.24, local.y, 0.5)
	return Vector2(local.x - seat.x, local.z - seat.z).length() < 0.5

func near_steps(aircraft: GreyboxAircraft) -> bool:
	if not active or inside_cabin(aircraft):
		return false
	return global_position.distance_to(aircraft.step_approach()) < 2.6

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * 0.0022)
		camera.rotate_x(-event.relative.y * 0.0022)
		camera.rotation.x = clampf(camera.rotation.x, deg_to_rad(-80.0), deg_to_rad(80.0))

func _physics_process(delta: float) -> void:
	if not active:
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY
	var direction := Vector3.ZERO
	if scripted:
		direction = scripted_dir
		direction.y = 0.0
		if direction.length() > 0.01:
			direction = direction.normalized()
		else:
			direction = Vector3.ZERO
	else:
		var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	var stepped_from := global_position
	move_and_slide()
	if direction:
		_try_step_up(stepped_from, direction)

func _try_step_up(before: Vector3, direction: Vector3) -> void:
	if not is_on_wall() or global_position.y > before.y + 0.08:
		return
	for height in [0.22, 0.34, 0.46, 0.56]:
		if test_move(global_transform, Vector3(0, height, 0)):
			continue
		var raised := global_transform.translated(Vector3(0, height, 0))
		if test_move(raised, direction * 0.28):
			continue
		global_position.y += height
		move_and_collide(direction * 0.32)
		apply_floor_snap()
		if is_on_floor() and global_position.y > before.y + 0.04:
			return
		global_position = before
		velocity.y = 0.0
