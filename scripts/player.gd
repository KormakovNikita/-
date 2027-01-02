class_name GreyboxPlayer
extends CharacterBody3D

const SPEED := 4.6
const JUMP_VELOCITY := 4.2
const WALK_LAYER := 8
const WALK_MASK := 1 | 8

var camera: Camera3D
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
	camera.fov = 75
	camera.near = 0.06
	add_child(camera)
	floor_snap_length = 0.28
	collision_layer = WALK_LAYER
	collision_mask = WALK_MASK

func set_active(value: bool) -> void:
	active = value
	visible = not value
	camera.current = value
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
	camera.position.y = 1.22 if inside else 1.62
	camera.fov = 68.0 if inside else 75.0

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
