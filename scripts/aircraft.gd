extends Node3D

signal strike_hit(target: Node3D)

var target: Node3D
var speed := 38.0
var damage := 45.0
var lifetime := 12.0
var _age := 0.0

func _ready() -> void:
	var body := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.2, 0.22, 2.0)
	body.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.22, 0.27, 0.30)
	mat.metallic = 0.45
	body.material_override = mat
	add_child(body)
	var wing := MeshInstance3D.new()
	var wing_mesh := BoxMesh.new()
	wing_mesh.size = Vector3(4.2, 0.12, 0.65)
	wing.mesh = wing_mesh
	wing.material_override = mat
	add_child(wing)

func tick(delta: float) -> void:
	lifetime -= delta
	_age += delta
	if not is_instance_valid(target) or lifetime <= 0.0:
		queue_free()
		return
	var aim := target.global_position + Vector3.UP * 0.5
	var offset := aim - global_position
	if offset.length() < 5.5:
		strike_hit.emit(target)
		queue_free()
		return
	var direction := offset.normalized()
	global_position += direction * speed * delta
	look_at(global_position + direction, Vector3.UP)
	global_position.y = 10.0 + sin(_age * 2.0) * 0.8
