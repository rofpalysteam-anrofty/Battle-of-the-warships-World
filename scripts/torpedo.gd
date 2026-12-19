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
	var wake := GPUParticles3D.new()
	wake.name = "TorpedoWake"
	wake.position = Vector3(0.0, 0.0, 1.0)
	wake.amount = 22
	wake.lifetime = 1.15
	wake.emitting = true
	var wake_process := ParticleProcessMaterial.new()
	wake_process.direction = Vector3(0.0, 0.0, 1.0)
	wake_process.spread = 18.0
	wake_process.initial_velocity_min = 0.5
	wake_process.initial_velocity_max = 2.0
	wake_process.gravity = Vector3.ZERO
	wake_process.scale_min = 0.12
	wake_process.scale_max = 0.32
	wake_process.color = Color(0.72, 0.86, 0.92, 0.55)
	wake.process_material = wake_process
	var wake_mesh := SphereMesh.new()
	wake_mesh.radius = 0.22
	wake_mesh.height = 0.44
	wake.draw_pass_1 = wake_mesh
	add_child(wake)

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
