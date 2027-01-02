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
	var visual := _visual_for(id)
	if visual:
		add_child(visual)
	else:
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

func _visual_for(id: String) -> Node3D:
	var path := ""
	var scale := 1.0
	match id:
		"fuel_can":
			path = "res://assets/props/ph/metal_jerrycan/metal_jerrycan_1k.gltf"
			scale = 1.15
		"fuel_kit":
			path = "res://assets/props/ph/metal_toolbox/metal_toolbox_1k.gltf"
			scale = 1.3
		"wing_kit":
			path = "res://assets/props/ph/old_military_crate/old_military_crate_1k.gltf"
		"gear_kit":
			path = "res://assets/props/ph/old_tyre/old_tyre_1k.gltf"
			scale = 1.1
		"starter_kit":
			path = "res://assets/props/ph/metal_toolbox/metal_toolbox_1k.gltf"
		"battery":
			path = "res://assets/props/ph/power_box_01/power_box_01_1k.gltf"
			scale = 0.7
		"mask":
			path = "res://assets/props/ph/old_gas_mask/old_gas_mask_1k.gltf"
			scale = 1.0
		_:
			return null
	var packed := load(path) as PackedScene
	if packed == null:
		return null
	var node := packed.instantiate() as Node3D
	node.scale = Vector3.ONE * scale
	if id == "mask":
		node.rotation_degrees = Vector3(12.0, 198.0, -8.0)
		node.position = Vector3(0.0, 0.18, 0.0)
		node.scale = Vector3.ONE * 1.35
	else:
		node.position = Vector3(0.0, -0.28, 0.0)
	return node

func _ash_mask(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh:
			for i in mesh.mesh.get_surface_count():
				var source := mesh.get_active_material(i)
				if source is BaseMaterial3D:
					var copy := (source as BaseMaterial3D).duplicate() as BaseMaterial3D
					copy.albedo_color = copy.albedo_color * Color(0.62, 0.58, 0.48)
					copy.roughness = maxf(copy.roughness, 0.78)
					copy.metallic = minf(copy.metallic, 0.18)
					mesh.set_surface_override_material(i, copy)
	for child in node.get_children():
		_ash_mask(child)

func prompt() -> String:
	if locked:
		return lock_hint
	return "[E]  взять: %s" % title
