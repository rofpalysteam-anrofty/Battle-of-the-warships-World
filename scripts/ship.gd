extends Node3D

signal destroyed(ship: Node3D)

var is_player := false
var ship_name := "WARSHIP"
var health := 100.0
var move_speed := 13.0
var cannon_damage := 35.0
var torpedo_damage := 55.0
var ship_class := "WWII"
var ship_type := "battleship"
var _destroyed := false
var is_submerged := false
var _hull_material: StandardMaterial3D
var _damage_smoke: GPUParticles3D
var _damage_fx_added := false
var _critical_fire_added := false

func _ready() -> void:
	_build_model()

func set_ship_class(class_id: String) -> void:
	if ship_class == class_id:
		return
	ship_class = class_id
	_rebuild_model()

func set_ship_type(type_id: String, class_id: String) -> void:
	ship_type = type_id
	ship_class = class_id
	_rebuild_model()

func _rebuild_model() -> void:
	for child in get_children():
		if child is MeshInstance3D or child is GPUParticles3D or child is OmniLight3D:
			remove_child(child)
			child.queue_free()
	_damage_fx_added = false
	_critical_fire_added = false
	_damage_smoke = null
	_build_model()

func _build_model() -> void:
	var hull := MeshInstance3D.new()
	var hull_mesh := BoxMesh.new()
	hull_mesh.size = Vector3(4.0, 1.4, 13.0)
	hull.mesh = hull_mesh
	hull.position.y = 0.2
	var hull_mat := StandardMaterial3D.new()
	hull_mat.albedo_color = Color(0.10, 0.19, 0.22) if not is_player else Color(0.16, 0.24, 0.30)
	hull_mat.metallic = 0.55
	hull_mat.roughness = 0.48
	hull.material_override = hull_mat
	_hull_material = hull_mat
	add_child(hull)

	_add_box(Vector3(3.0, 1.6, 4.0), Vector3(0, 1.3, 1.5), Color(0.42, 0.45, 0.43))
	_add_box(Vector3(2.2, 2.0, 2.5), Vector3(0, 2.8, 2.0), Color(0.48, 0.50, 0.47))
	_add_box(Vector3(1.2, 2.2, 1.2), Vector3(0, 3.5, 1.5), Color(0.35, 0.39, 0.38))
	_add_box(Vector3(0.12, 3.2, 0.12), Vector3(0, 5.9, 1.5), Color(0.12, 0.15, 0.16))
	_add_box(Vector3(1.7, 0.12, 0.12), Vector3(0, 6.2, 1.5), Color(0.12, 0.15, 0.16))
	_add_box(Vector3(0.12, 0.12, 1.0), Vector3(0, 5.8, 1.5), Color(0.12, 0.15, 0.16))
	for z in [-4.5, 4.0]:
		_add_gun(Vector3(0, 1.2, z))
	_add_gun(Vector3(0, 2.5, 2.4))
	for x in [-1.5, 1.5]:
		_add_box(Vector3(0.45, 0.6, 2.0), Vector3(x, 1.1, -0.5), Color(0.28, 0.31, 0.31))
	for z in [-5.2, -2.0, 2.0, 5.2]:
		_add_box(Vector3(0.18, 0.3, 0.7), Vector3(2.05, 0.9, z), Color(0.72, 0.68, 0.48))
		_add_box(Vector3(0.18, 0.3, 0.7), Vector3(-2.05, 0.9, z), Color(0.72, 0.68, 0.48))
	_build_class_details()
	_build_type_details()
	_add_ship_wake()

func _build_class_details() -> void:
	match ship_class:
		"WWI":
			_add_box(Vector3(2.5, 0.8, 3.0), Vector3(0, 2.0, 0.0), Color(0.38, 0.40, 0.38))
			_add_funnel(Vector3(0, 2.0, -2.0), 1.7)
			_add_funnel(Vector3(0, 2.0, -4.0), 1.7)
			_add_box(Vector3(2.4, 0.18, 0.18), Vector3(0, 4.8, 1.5), Color(0.18, 0.20, 0.20))
		"WWII":
			_add_funnel(Vector3(0, 2.0, -2.8), 2.5)
			_add_box(Vector3(2.8, 0.25, 0.25), Vector3(0, 5.8, 1.5), Color(0.12, 0.14, 0.15))
		"MODERN":
			_add_box(Vector3(2.0, 2.0, 3.0), Vector3(0, 2.4, 1.7), Color(0.27, 0.33, 0.36))
			_add_box(Vector3(1.2, 1.5, 1.8), Vector3(0, 4.0, 1.7), Color(0.30, 0.36, 0.39))
			_add_box(Vector3(0.18, 2.8, 0.18), Vector3(0, 5.9, 1.7), Color(0.12, 0.15, 0.17))
			_add_box(Vector3(2.0, 0.16, 0.16), Vector3(0, 6.8, 1.7), Color(0.12, 0.15, 0.17))
			for side in [-1.0, 1.0]:
				_add_box(Vector3(0.9, 0.8, 1.5), Vector3(side * 1.35, 1.4, -2.8), Color(0.18, 0.24, 0.27))

func _build_type_details() -> void:
	match ship_type:
		"aircraft_carrier":
			_add_box(Vector3(3.2, 0.45, 10.0), Vector3(0, 2.3, -0.2), Color(0.30, 0.34, 0.36))
			_add_box(Vector3(2.8, 0.12, 8.0), Vector3(0, 2.58, -0.2), Color(0.16, 0.20, 0.22))
		"submarine":
			_add_box(Vector3(1.5, 1.5, 3.0), Vector3(0, 1.5, 0.0), Color(0.12, 0.17, 0.19))
		"destroyer", "frigate", "corvette", "patrol_boat":
			_add_box(Vector3(1.5, 1.1, 2.4), Vector3(0, 2.1, 1.5), Color(0.32, 0.38, 0.40))
			_add_box(Vector3(0.12, 2.0, 0.12), Vector3(0, 4.1, 1.4), Color(0.12, 0.15, 0.16))
		"cruiser", "battlecruiser":
			_add_funnel(Vector3(0, 2.0, -3.8), 2.1)
			_add_box(Vector3(2.6, 0.7, 2.8), Vector3(0, 2.0, 2.8), Color(0.38, 0.41, 0.40))
		"battleship", "dreadnought":
			_add_gun(Vector3(0, 1.4, -2.4))
			_add_gun(Vector3(0, 1.4, 4.8))
		"amphibious_assault":
			_add_box(Vector3(3.0, 0.6, 8.5), Vector3(0, 2.2, -0.2), Color(0.34, 0.39, 0.40))
		"missile_destroyer":
			_add_box(Vector3(2.0, 0.35, 2.4), Vector3(0, 1.7, -3.8), Color(0.15, 0.19, 0.21))
			_add_box(Vector3(2.0, 0.35, 2.4), Vector3(0, 1.7, 3.8), Color(0.15, 0.19, 0.21))
func _add_funnel(at: Vector3, height: float) -> void:
	var funnel := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.38
	mesh.bottom_radius = 0.58
	mesh.height = height
	funnel.mesh = mesh
	funnel.position = at + Vector3(0, height * 0.5, 0)
	funnel.material_override = _metal_material(Color(0.28, 0.31, 0.30))
	add_child(funnel)

func _add_box(size: Vector3, at: Vector3, tint: Color) -> void:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.metallic = 0.35
	part.material_override = mat
	add_child(part)

func _add_gun(at: Vector3) -> void:
	var base := MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 0.75
	base_mesh.bottom_radius = 0.85
	base_mesh.height = 0.5
	base.mesh = base_mesh
	base.position = at
	base.material_override = _metal_material(Color(0.18, 0.22, 0.23))
	add_child(base)
	var barrel := MeshInstance3D.new()
	var barrel_mesh := CylinderMesh.new()
	barrel_mesh.top_radius = 0.12
	barrel_mesh.bottom_radius = 0.16
	barrel_mesh.height = 2.8
	barrel.mesh = barrel_mesh
	barrel.rotation.x = PI / 2
	barrel.position = at + Vector3(0, 0.25, -1.5)
	barrel.material_override = _metal_material(Color(0.08, 0.10, 0.11))
	add_child(barrel)

func _metal_material(tint: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.metallic = 0.7
	mat.roughness = 0.3
	return mat

func set_submerged(active: bool) -> void:
	if ship_type != "submarine" or _destroyed or is_submerged == active:
		return
	is_submerged = active
	var dive_tween := create_tween()
	dive_tween.tween_property(self, "position:y", -2.4 if active else 0.0, 0.8)

func reset_for_new_mission(max_health: float) -> void:
	# Rebuild the player ship so damage effects from the previous battle are removed.
	health = max_health
	_destroyed = false
	is_submerged = false
	position.y = 0.0
	rotation.z = 0.0
	_rebuild_model()

func take_damage(amount: float) -> void:
	if _destroyed:
		return
	health = maxf(0.0, health - amount)
	_update_damage_appearance()
	if health <= 0.0:
		_destroyed = true
		destroyed.emit(self)
		var sink_tween := create_tween()
		sink_tween.set_parallel(true)
		sink_tween.tween_property(self, "position:y", -5.0, 2.5)
		sink_tween.tween_property(self, "rotation:z", 0.35, 2.5)
		sink_tween.set_parallel(false)
		sink_tween.tween_callback(queue_free)

func _update_damage_appearance() -> void:
	var hull_ratio := clampf(health / 100.0, 0.0, 1.0)
	if is_instance_valid(_hull_material):
		var clean_color := Color(0.16, 0.24, 0.30) if is_player else Color(0.10, 0.19, 0.22)
		var scorched_color := Color(0.12, 0.10, 0.09)
		_hull_material.albedo_color = scorched_color.lerp(clean_color, hull_ratio)
		_hull_material.roughness = lerpf(0.9, 0.48, hull_ratio)
	if hull_ratio <= 0.25 and not _critical_fire_added:
		_add_critical_fire()
	if hull_ratio <= 0.55 and not _damage_fx_added:
		_damage_fx_added = true
		_damage_smoke = GPUParticles3D.new()
		_damage_smoke.name = "DamageSmoke"
		_damage_smoke.position = Vector3(0.0, 3.4, -1.0)
		_damage_smoke.amount = 28
		_damage_smoke.lifetime = 2.4
		_damage_smoke.emitting = true
		var smoke_material := ParticleProcessMaterial.new()
		smoke_material.direction = Vector3(0.0, 1.0, 0.0)
		smoke_material.spread = 24.0
		smoke_material.initial_velocity_min = 0.8
		smoke_material.initial_velocity_max = 2.8
		smoke_material.gravity = Vector3(0.0, 1.2, 0.0)
		smoke_material.scale_min = 0.25
		smoke_material.scale_max = 0.75
		smoke_material.color = Color(0.18, 0.19, 0.20, 0.65)
		_damage_smoke.process_material = smoke_material
		var smoke_mesh := SphereMesh.new()
		smoke_mesh.radius = 0.42
		smoke_mesh.height = 0.84
		_damage_smoke.draw_pass_1 = smoke_mesh
		add_child(_damage_smoke)

func _add_critical_fire() -> void:
	_critical_fire_added = true
	var fire := GPUParticles3D.new()
	fire.name = "CriticalFire"
	fire.position = Vector3(0.7, 1.8, -1.8)
	fire.amount = 36
	fire.lifetime = 0.9
	fire.emitting = true
	var fire_process := ParticleProcessMaterial.new()
	fire_process.direction = Vector3(0.0, 1.0, 0.0)
	fire_process.spread = 32.0
	fire_process.initial_velocity_min = 1.0
	fire_process.initial_velocity_max = 3.8
	fire_process.gravity = Vector3(0.0, 1.8, 0.0)
	fire_process.scale_min = 0.18
	fire_process.scale_max = 0.48
	fire_process.color = Color(1.0, 0.28, 0.035, 0.92)
	fire.process_material = fire_process
	var flame_mesh := SphereMesh.new()
	flame_mesh.radius = 0.28
	flame_mesh.height = 0.56
	fire.draw_pass_1 = flame_mesh
	add_child(fire)
	var glow := OmniLight3D.new()
	glow.name = "CriticalFireGlow"
	glow.position = fire.position
	glow.light_color = Color(1.0, 0.24, 0.035)
	glow.light_energy = 2.2
	glow.omni_range = 9.0
	add_child(glow)

func _add_ship_wake() -> void:
	var wake := GPUParticles3D.new()
	wake.name = "ShipWake"
	wake.position = Vector3(0.0, -0.15, 6.5)
	wake.amount = 42
	wake.lifetime = 1.8
	wake.emitting = true
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(0.0, 0.0, 1.0)
	process.spread = 22.0
	process.initial_velocity_min = 0.6
	process.initial_velocity_max = 2.6
	process.gravity = Vector3(0.0, -0.15, 0.0)
	process.scale_min = 0.12
	process.scale_max = 0.38
	process.color = Color(0.68, 0.84, 0.91, 0.48)
	wake.process_material = process
	var foam := SphereMesh.new()
	foam.radius = 0.2
	foam.height = 0.4
	wake.draw_pass_1 = foam
	add_child(wake)
