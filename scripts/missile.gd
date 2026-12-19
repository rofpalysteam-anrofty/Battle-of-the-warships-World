extends Node3D

signal hit(target: Node3D)

var target: Node3D
var fired_by_player := true
var speed := 42.0
var damage := 48.0
var lifetime := 8.0
var _direction := Vector3.FORWARD

func _ready() -> void:
	var body := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.16
	mesh.bottom_radius = 0.16
	mesh.height = 2.2
	body.mesh = mesh
	body.rotation.x = PI / 2.0
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.78, 0.82, 0.86)
	material.metallic = 0.8
	body.material_override = material
	add_child(body)
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.2, 0.65, 1.0) if fired_by_player else Color(1.0, 0.25, 0.1)
	glow.light_energy = 1.2
	glow.omni_range = 5.0
	add_child(glow)

func tick(delta: float) -> void:
	lifetime -= delta
	if not is_instance_valid(target) or lifetime <= 0.0:
		queue_free()
		return
	var desired := (target.global_position + Vector3.UP * 1.5 - global_position).normalized()
	_direction = _direction.lerp(desired, minf(1.0, delta * 2.8)).normalized()
	global_position += _direction * speed * delta
	if global_position.distance_to(target.global_position) < 5.5:
		hit.emit(target)
		queue_free()
