class_name GreyboxPlayer
extends CharacterBody3D

const SPEED := 4.6
const JUMP_VELOCITY := 4.2

var camera: Camera3D
var active := true
var carried_id := ""
var carried_title := ""
var mask_on := false
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.35
	shape.height = 1.7
	collision.shape = shape
	collision.position = Vector3(0, 0.85, 0)
	add_child(collision)

	var body_mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.35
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
	add_child(camera)

func set_active(value: bool) -> void:
	active = value
	visible = not value
	camera.current = value
	collision_layer = 1 if value else 0
	collision_mask = 1 if value else 0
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

func can_board(aircraft: GreyboxAircraft) -> bool:
	if not active:
		return false
	var door := aircraft.door_point()
	if global_position.distance_to(door) > 2.4:
		return false
	var forward := -camera.global_transform.basis.z
	var to_door := door - global_position
	if to_door.length() < 0.2:
		return true
	return forward.dot(to_door.normalized()) > 0.15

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
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	move_and_slide()
