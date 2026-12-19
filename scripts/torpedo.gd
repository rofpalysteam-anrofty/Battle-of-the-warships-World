extends Node3D

signal hit(target: Node3D)

var direction := Vector3.FORWARD
var fired_by_player := true
var speed := 27.0
var lifetime := 7.0
var damage := 55.0
var _age := 0.0

func _ready() -> void:
	var body := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.22
	mesh.bottom_radius = 0.22
	mesh.height = 2.4
	body.mesh = mesh
	body.rotation.x = PI / 2.0
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.20, 0.24, 0.25)
	material.metallic = 0.75
	body.material_override = material
	add_child(body)

	var nose := MeshInstance3D.new()
	var nose_mesh := SphereMesh.new()
	nose_mesh.radius = 0.23
	nose_mesh.height = 0.45
	nose.mesh = nose_mesh
	nose.position.z = -1.15
	nose.material_override = material
	add_child(nose)

func tick(delta: float) -> void:
	_age += delta
	lifetime -= delta
	position += direction.normalized() * speed * delta
	position.y = 0.15 + sin(_age * 5.0) * 0.08
	for node in get_parent().get_children():
		if node == self or not node is Node3D:
			continue
		if node.has_method("take_damage") and node.get("is_player") != fired_by_player:
			if global_position.distance_to(node.global_position) < 6.5:
				hit.emit(node)
				queue_free()
				return
	if lifetime <= 0.0:
		queue_free()
