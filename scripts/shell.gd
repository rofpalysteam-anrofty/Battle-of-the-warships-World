extends Node3D

signal hit(target: Node3D)

var direction := Vector3.FORWARD
var fired_by_player := true
var speed := 58.0
var lifetime := 4.0
var _mesh: MeshInstance3D

func _ready() -> void:
	_mesh = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.32
	sphere.height = 0.64
	_mesh.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.58, 0.16)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.24, 0.04)
	_mesh.material_override = mat
	add_child(_mesh)

func tick(delta: float) -> void:
	lifetime -= delta
	position += direction.normalized() * speed * delta
	for node in get_parent().get_children():
		if node == self or not node is Node3D:
			continue
		if node.has_method("take_damage") and node.get("is_player") != fired_by_player and global_position.distance_to(node.global_position) < 6.0:
			hit.emit(node)
			queue_free()
			return
	if lifetime <= 0.0:
		queue_free()
