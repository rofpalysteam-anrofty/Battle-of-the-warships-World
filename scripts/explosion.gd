extends Node3D

var age := 0.0
var duration := 0.65
var tint := Color(1.0, 0.42, 0.08)
var _mesh: MeshInstance3D
var _material: StandardMaterial3D

func _ready() -> void:
	_mesh = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	_mesh.mesh = sphere
	_material = StandardMaterial3D.new()
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material.albedo_color = Color(tint.r, tint.g, tint.b, 0.9)
	_material.emission_enabled = true
	_material.emission = tint
	_mesh.material_override = _material
	add_child(_mesh)

func tick(delta: float) -> void:
	age += delta
	var progress := clampf(age / duration, 0.0, 1.0)
	scale = Vector3.ONE * (0.4 + progress * 4.0)
	var faded := Color(tint.r, tint.g, tint.b, 0.9 * (1.0 - progress))
	_material.albedo_color = faded
	if age >= duration:
		queue_free()
