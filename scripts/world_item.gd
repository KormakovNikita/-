class_name WorldItem
extends Area3D

var item_id := ""
var title := ""
var locked := false
var lock_hint := ""

func setup(id: String, label: String, size: Vector3, color: Color) -> void:
	item_id = id
	title = label
	monitoring = false
	monitorable = true
	collision_layer = 2
	collision_mask = 0
	var mesh_instance := MeshInstance3D.new()
	var mesh: Mesh
	if id == "fuel_can" or id == "battery":
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = maxf(size.x, size.z) * 0.45
		cylinder.bottom_radius = maxf(size.x, size.z) * 0.5
		cylinder.height = size.y
		mesh = cylinder
	elif id == "mask":
		var sphere := SphereMesh.new()
		sphere.radius = 0.22
		sphere.height = 0.32
		mesh = sphere
	else:
		var box := BoxMesh.new()
		box.size = size
		mesh = box
	mesh_instance.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.42
	mat.metallic = 0.15 if id == "fuel_can" or id == "battery" else 0.05
	mesh_instance.material_override = mat
	add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size + Vector3(0.25, 0.25, 0.25)
	collision.shape = shape
	add_child(collision)

func prompt() -> String:
	if locked:
		return lock_hint
	return "E — взять: %s" % title
