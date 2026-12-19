extends Node3D

signal healed(amount: float, current_health: float, maximum_health: float)

const ShipComponents = preload("res://scripts/ship_components.gd")

var target: Node3D
var maximum_health := 100.0
var heal_interval := 4.0
var heal_fraction := 0.07
var healing_range := 42.0
var follow_distance := 23.0
var heal_timer := 2.0
var _status_light: OmniLight3D
var _is_active := true

func configure(follow_target: Node3D, max_health: float) -> void:
	target = follow_target
	maximum_health = maxf(1.0, max_health)
	heal_timer = 2.0

func _ready() -> void:
	name = "AlliedHospitalShip"
	_hull_material_setup()
	_build_medical_beacon()
	_build_follow_lights()

func _hull_material_setup() -> void:
	ShipComponents.build(self, "hospital_ship", "MODERN", true)
	position = Vector3(0, 0, 20)

func _process(delta: float) -> void:
	if not _is_active or not is_instance_valid(target):
		return
	_follow_target(delta)
	heal_timer = maxf(0.0, heal_timer - delta)
	if heal_timer <= 0.0:
		_try_heal_target()

func _follow_target(delta: float) -> void:
	var desired := target.global_position + target.global_transform.basis * Vector3(0.0, 0.0, follow_distance)
	desired.y = 0.0
	var distance := global_position.distance_to(desired)
	var follow_speed := 2.0 if distance > 52.0 else 1.15
	global_position = global_position.lerp(desired, clampf(delta * follow_speed, 0.0, 1.0))
	var direction := target.global_position - global_position
	direction.y = 0.0
	if direction.length_squared() > 0.1:
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 1.4)

func _try_heal_target() -> void:
	heal_timer = heal_interval
	if not is_instance_valid(target):
		return
	if global_position.distance_to(target.global_position) > healing_range:
		return
	var current_health := float(target.get("health"))
	if current_health <= 0.0 or current_health >= maximum_health:
		return
	var requested_amount := minf(maximum_health - current_health, maximum_health * heal_fraction)
	if requested_amount <= 0.0 or not target.has_method("repair"):
		return
	var amount := float(target.call("repair", requested_amount))
	if amount <= 0.0:
		return
	var repaired_health := float(target.get("health"))
	_play_healing_pulse()
	healed.emit(amount, repaired_health, maximum_health)

func _build_medical_beacon() -> void:
	var mast := MeshInstance3D.new()
	var mast_mesh := BoxMesh.new()
	mast_mesh.size = Vector3(0.18, 2.4, 0.18)
	mast.mesh = mast_mesh
	mast.position = Vector3(0, 5.6, 1.0)
	mast.material_override = _medical_material(Color(0.92, 0.95, 0.96))
	add_child(mast)
	var cross_horizontal := MeshInstance3D.new()
	var horizontal_mesh := BoxMesh.new()
	horizontal_mesh.size = Vector3(1.7, 0.34, 0.22)
	cross_horizontal.mesh = horizontal_mesh
	cross_horizontal.position = Vector3(0, 6.0, 1.0)
	cross_horizontal.material_override = _medical_material(Color(0.86, 0.12, 0.14))
	add_child(cross_horizontal)
	var cross_vertical := MeshInstance3D.new()
	var vertical_mesh := BoxMesh.new()
	vertical_mesh.size = Vector3(0.34, 1.7, 0.22)
	cross_vertical.mesh = vertical_mesh
	cross_vertical.position = Vector3(0, 6.0, 1.0)
	cross_vertical.material_override = cross_horizontal.material_override
	add_child(cross_vertical)
	var beacon := MeshInstance3D.new()
	var beacon_mesh := SphereMesh.new()
	beacon_mesh.radius = 0.28
	beacon_mesh.height = 0.56
	beacon.mesh = beacon_mesh
	beacon.position = Vector3(0, 7.3, 1.0)
	beacon.material_override = _medical_material(Color(0.25, 1.0, 0.62))
	add_child(beacon)

func _build_follow_lights() -> void:
	_status_light = OmniLight3D.new()
	_status_light.light_color = Color(0.20, 1.0, 0.52)
	_status_light.light_energy = 1.3
	_status_light.omni_range = 12.0
	_status_light.position = Vector3(0, 3.8, 0)
	add_child(_status_light)
	var ring := MeshInstance3D.new()
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 1.0
	ring_mesh.outer_radius = 1.12
	ring.mesh = ring_mesh
	ring.position = Vector3(0, 0.25, 0)
	ring.material_override = _medical_material(Color(0.16, 0.96, 0.56, 0.72), true)
	add_child(ring)

func _play_healing_pulse() -> void:
	if not is_instance_valid(target):
		return
	var pulse := MeshInstance3D.new()
	var pulse_mesh := TorusMesh.new()
	pulse_mesh.inner_radius = 0.35
	pulse_mesh.outer_radius = 0.55
	pulse.mesh = pulse_mesh
	pulse.position = target.global_position + Vector3.UP * 0.2
	pulse.rotation.x = PI / 2.0
	var pulse_material := _medical_material(Color(0.15, 1.0, 0.56, 0.82), true)
	pulse.material_override = pulse_material
	get_tree().current_scene.add_child(pulse)
	var animation := create_tween()
	animation.set_parallel(true)
	animation.tween_property(pulse, "scale", Vector3(18.0, 18.0, 18.0), 1.15)
	animation.tween_property(pulse_material, "albedo_color:a", 0.0, 1.15)
	animation.set_parallel(false)
	animation.tween_callback(pulse.queue_free)

func _medical_material(color: Color, transparent: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.12
	material.roughness = 0.34
	if transparent:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return material

func deactivate() -> void:
	_is_active = false
