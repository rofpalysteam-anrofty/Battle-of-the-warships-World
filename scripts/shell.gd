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
		_spawn_water_splash()
		queue_free()

func _spawn_water_splash() -> void:
	var splash := GPUParticles3D.new()
	splash.name = "ShellWaterSplash"
	splash.position = global_position
	splash.amount = 30
	splash.one_shot = true
	splash.explosiveness = 0.95
	splash.lifetime = 0.75
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(0.0, 1.0, 0.0)
	process.spread = 58.0
	process.initial_velocity_min = 3.0
	process.initial_velocity_max = 7.0
	process.gravity = Vector3(0.0, -9.8, 0.0)
	process.scale_min = 0.12
	process.scale_max = 0.32
	process.color = Color(0.62, 0.82, 0.92, 0.82)
	splash.process_material = process
	var droplet := SphereMesh.new()
	droplet.radius = 0.16
	droplet.height = 0.32
	splash.draw_pass_1 = droplet
	get_parent().add_child(splash)
	splash.emitting = true
	var cleanup := get_tree().create_timer(1.2)
	cleanup.timeout.connect(splash.queue_free)
