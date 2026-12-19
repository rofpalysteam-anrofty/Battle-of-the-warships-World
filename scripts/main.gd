extends Node3D

const ShipScript = preload("res://scripts/ship.gd")
const ShellScript = preload("res://scripts/shell.gd")
const TorpedoScript = preload("res://scripts/torpedo.gd")
const ExplosionScript = preload("res://scripts/explosion.gd")
const AircraftScript = preload("res://scripts/aircraft.gd")
const MissileScript = preload("res://scripts/missile.gd")
const RadarScript = preload("res://scripts/radar_display.gd")
const MedicalSupportScript = preload("res://scripts/medical_support.gd")
const VirtualJoystickScript = preload("res://scripts/virtual_joystick.gd")

var player: Node3D
var camera: Camera3D
var enemies: Array[Node3D] = []
var shells: Array[Node3D] = []
var hud: Label
var status_label: Label
var ship_lore_label: Label
var medical_button: Button
var medical_status_label: Label
var medical_support: Node3D
var medical_support_enabled := true
var player_max_health := 100.0
var selected_ship_combat_capable := true
var fire_button: Button
var move_vector := Vector2.ZERO
var virtual_joystick: Control
var fire_cooldown := 0.0
var torpedo_cooldown := 0.0
var airstrike_cooldown := 0.0
var airstrike_button: Button
var dive_button: Button
var sonar_button: Button
var sonar_cooldown := 0.0
var defense_cooldown := 0.0
var defense_time_left := 0.0
var defense_button: Button
var target_lock_button: Button
var locked_target: Node3D
var torpedo_button: Button
var score := 0
var ocean_time := 0.0
var enemy_fire_timers: Dictionary = {}
var enemy_torpedo_timers: Dictionary = {}
var enemy_airstrike_timers: Dictionary = {}
var enemy_missile_timers: Dictionary = {}
var missile_cooldown := 0.0
var missile_button: Button
var radar_button: Button
var radar_display: Control
var threat_warning_label: Label
var ciws_cooldown := 0.0
var radar_cooldown := 0.0
var radar_contacts := 0
var intercepted_missiles := 0
var battle_over := false
var ship_profiles: Dictionary = {}
var ship_catalog: Array = []
var selected_ship_index := 9
var mission_era := "WWII"
var mission_total := 0
var mission_destroyed := 0
var mission_wave := 1
var mission_generation := 0
var menu_panel: PanelContainer
var menu_backdrop: ColorRect
var menu_content: Label
var menu_context_button: Button
var menu_ship_actions: HBoxContainer
var menu_status_label: Label
var menu_footer_label: Label
var home_port_root: Node3D
var home_port_lights: Array[OmniLight3D] = []
var home_map_label: Label
var home_map_actions: HBoxContainer
var home_era_button: Button
var home_preview_map_index := 0
var menu_page := "HOME"
var starter_choice_id := ""
var starter_choice_buttons: Dictionary = {}
var starter_ui_controls: Array[Control] = []
var starter_confirm_button: Button
const STARTER_SHIP_IDS := ["uss_johnston_dd557", "sms_emden", "uss_texas_bb35"]
const STARTER_PROFILE_PATH := "user://captain_profile.cfg"
var world_environment: WorldEnvironment
var ocean_plane: MeshInstance3D
var ocean_material: ShaderMaterial
var sun_light: DirectionalLight3D
var active_map_root: Node3D
var current_map_index := -1
var active_map_half_extent := 15000.0
var active_map_name := "NORTH ATLANTIC APPROACH"

const MAP_CATALOG := [
	{"name":"NORTH ATLANTIC APPROACH","history":"North Atlantic convoy battles","size_km":36.0,"weather":"STORM / LOW CLOUD","sky_top":Color(0.045,0.085,0.14),"sky_horizon":Color(0.28,0.38,0.46),"fog":Color(0.34,0.45,0.54),"fog_density":0.0018,"sun":0.62,"wave":0.62,"wave_speed":0.82,"water":Color(0.004,0.025,0.055),"mid":Color(0.012,0.095,0.15),"crest":Color(0.55,0.68,0.72),"islands":[Vector3(-12,-8,2.2),Vector3(-9,10,1.4),Vector3(11,8,2.8),Vector3(14,-9,1.7)]},
	{"name":"NORMANDY COAST","history":"Allied landings in Normandy","size_km":30.0,"weather":"DAWN MIST / LIGHT WIND","sky_top":Color(0.16,0.22,0.30),"sky_horizon":Color(0.68,0.58,0.48),"fog":Color(0.62,0.65,0.66),"fog_density":0.00135,"sun":0.88,"wave":0.28,"wave_speed":0.48,"water":Color(0.025,0.065,0.09),"mid":Color(0.08,0.19,0.22),"crest":Color(0.68,0.72,0.70),"islands":[Vector3(-10,-11,3.0),Vector3(-4,-12,2.0),Vector3(3,-12,2.4),Vector3(10,-11,3.2),Vector3(14,8,1.2)]},
	{"name":"MIDWAY ATOLL","history":"Carrier battles around Midway","size_km":42.0,"weather":"TROPICAL CLEAR / TRADE WINDS","sky_top":Color(0.08,0.30,0.53),"sky_horizon":Color(0.52,0.72,0.79),"fog":Color(0.55,0.72,0.78),"fog_density":0.00055,"sun":1.55,"wave":0.24,"wave_speed":0.56,"water":Color(0.005,0.10,0.16),"mid":Color(0.015,0.29,0.34),"crest":Color(0.62,0.83,0.82),"islands":[Vector3(-7,-4,1.3),Vector3(-5,-2,0.8),Vector3(8,6,1.1),Vector3(10,8,0.7),Vector3(-13,12,0.6),Vector3(13,-13,0.9)]},
	{"name":"LEYTE GULF","history":"Battle of Leyte Gulf","size_km":48.0,"weather":"MONSOON CLOUD / ROUGH SEA","sky_top":Color(0.07,0.12,0.18),"sky_horizon":Color(0.34,0.40,0.43),"fog":Color(0.40,0.48,0.52),"fog_density":0.0015,"sun":0.78,"wave":0.52,"wave_speed":0.72,"water":Color(0.008,0.045,0.075),"mid":Color(0.035,0.16,0.19),"crest":Color(0.52,0.65,0.66),"islands":[Vector3(-15,-4,2.5),Vector3(-11,7,1.8),Vector3(-5,12,2.0),Vector3(7,-12,2.6),Vector3(13,-6,2.2),Vector3(15,8,1.8)]},
	{"name":"NORWEGIAN FJORDS","history":"North Sea and Norwegian coastal operations","size_km":52.0,"weather":"COLD HAZE / OVERCAST","sky_top":Color(0.10,0.16,0.22),"sky_horizon":Color(0.40,0.48,0.52),"fog":Color(0.50,0.59,0.63),"fog_density":0.0019,"sun":0.72,"wave":0.34,"wave_speed":0.42,"water":Color(0.006,0.035,0.065),"mid":Color(0.025,0.12,0.17),"crest":Color(0.64,0.73,0.75),"islands":[Vector3(-13,-13,3.2),Vector3(-10,-5,2.8),Vector3(-7,4,2.5),Vector3(-3,13,3.1),Vector3(10,-11,2.6),Vector3(13,1,3.4),Vector3(10,13,2.3)]},
	{"name":"MEDITERRANEAN THEATRE","history":"Mediterranean naval campaigns","size_km":56.0,"weather":"GOLDEN SUNSET / CALM SEA","sky_top":Color(0.20,0.25,0.39),"sky_horizon":Color(0.84,0.48,0.29),"fog":Color(0.68,0.53,0.44),"fog_density":0.0007,"sun":1.18,"wave":0.20,"wave_speed":0.38,"water":Color(0.008,0.055,0.10),"mid":Color(0.045,0.22,0.28),"crest":Color(0.72,0.72,0.65),"islands":[Vector3(-17,-6,2.6),Vector3(-12,-4,1.8),Vector3(11,10,2.4),Vector3(15,12,1.5),Vector3(16,-12,2.8)]},
	{"name":"PACIFIC TYPHOON","history":"Late-war Pacific ocean campaigns","size_km":60.0,"weather":"TYPHOON / DARK SQUALLS","sky_top":Color(0.025,0.055,0.085),"sky_horizon":Color(0.18,0.25,0.30),"fog":Color(0.25,0.34,0.39),"fog_density":0.0022,"sun":0.38,"wave":0.78,"wave_speed":0.95,"water":Color(0.002,0.018,0.04),"mid":Color(0.008,0.075,0.11),"crest":Color(0.48,0.61,0.65),"islands":[Vector3(-20,-15,2.4),Vector3(-15,12,3.0),Vector3(-5,18,2.0),Vector3(11,-17,3.4),Vector3(18,-4,2.8),Vector3(20,15,2.2),Vector3(0,-22,1.8)]}
]
var selected_team := "ALLIED FLEET"
var high_graphics := true
var camera_zoom := 21.0
var camera_yaw_offset := 0.0
var camera_pitch_offset := 0.0
var camera_drag_active := false
var camera_drag_touch_id := -1
var throttle_level := 0.0
var throttle_label: Label
var throttle_levels := [-1.0, -0.5, 0.0, 0.25, 0.5, 0.75, 1.0]
var ship_speed := 0.0
var rudder_angle := 0.0
var ammo_type := "HE"
var ammo_button: Button
var repair_button: Button
var repair_cooldown := 0.0
var scope_active := false
var scope_button: Button
var scope_reticle: Label
var normal_camera_zoom := 21.0
var normal_camera_fov := 64.0
var torpedo_spread_wide := false
var spread_button: Button
var camera_touch_last := Vector2.ZERO
const MISSION_WAVES := 3

func _ready() -> void:
	_load_ship_profiles()
	_load_captain_profile()
	_build_world()
	_build_home_port()
	_build_player()
	_build_hud()
	_select_ship(selected_ship_index)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _input(event: InputEvent) -> void:
	# Drag the open sea area to orbit the chase camera; keep HUD buttons interactive.
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			camera_drag_active = event.pressed
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera_zoom = maxf(10.0, camera_zoom - 1.8)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera_zoom = minf(38.0, camera_zoom + 1.8)
	elif event is InputEventMouseMotion and camera_drag_active:
		camera_yaw_offset = clampf(camera_yaw_offset - event.relative.x * 0.006, -PI * 0.5, PI * 0.5)
		camera_pitch_offset = clampf(camera_pitch_offset + event.relative.y * 0.0025, -0.12, 0.38)
	elif event is InputEventMagnifyGesture:
		camera_zoom = clampf(camera_zoom / event.factor, 10.0, 38.0)
	elif event is InputEventScreenTouch:
		if event.pressed and camera_drag_touch_id == -1 and _is_camera_drag_area(event.position):
			camera_drag_touch_id = event.index
			camera_touch_last = event.position
		elif not event.pressed and event.index == camera_drag_touch_id:
			camera_drag_touch_id = -1
	elif event is InputEventScreenDrag and event.index == camera_drag_touch_id:
		var drag_delta: Vector2 = event.position - camera_touch_last
		camera_touch_last = event.position
		camera_yaw_offset = clampf(camera_yaw_offset - drag_delta.x * 0.006, -PI * 0.5, PI * 0.5)
		camera_pitch_offset = clampf(camera_pitch_offset + drag_delta.y * 0.0025, -0.12, 0.38)

func _is_camera_drag_area(screen_position: Vector2) -> bool:
	var viewport_size := get_viewport().get_visible_rect().size
	var normalized := Vector2(screen_position.x / maxf(1.0, viewport_size.x), screen_position.y / maxf(1.0, viewport_size.y))
	# Reserve screen edges for the helm and combat buttons; the central sea is the camera surface.
	return normalized.x > 0.20 and normalized.x < 0.82 and normalized.y > 0.18 and normalized.y < 0.90

func _process(delta: float) -> void:
	ocean_time += delta
	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	torpedo_cooldown = maxf(0.0, torpedo_cooldown - delta)
	airstrike_cooldown = maxf(0.0, airstrike_cooldown - delta)
	sonar_cooldown = maxf(0.0, sonar_cooldown - delta)
	defense_cooldown = maxf(0.0, defense_cooldown - delta)
	defense_time_left = maxf(0.0, defense_time_left - delta)
	missile_cooldown = maxf(0.0, missile_cooldown - delta)
	radar_cooldown = maxf(0.0, radar_cooldown - delta)
	ciws_cooldown = maxf(0.0, ciws_cooldown - delta)
	repair_cooldown = maxf(0.0, repair_cooldown - delta)
	_update_player(delta)
	_update_camera(delta)
	if is_instance_valid(menu_panel) and menu_panel.visible and is_instance_valid(camera):
		camera.global_position = Vector3(0.0, 16.0, 38.0)
		camera.look_at(Vector3(0.0, 0.0, -18.0), Vector3.UP)
	_update_enemy_ai(delta)
	for shell in shells.duplicate():
		if is_instance_valid(shell):
			shell.tick(delta)
	_update_point_defense()
	_update_threat_warning()
	_update_radar_display()
	_update_hud()

func _build_world() -> void:
	world_environment = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.055, 0.13, 0.23)
	sky_mat.sky_horizon_color = Color(0.42, 0.54, 0.61)
	sky_mat.ground_bottom_color = Color(0.045, 0.075, 0.09)
	sky_mat.ground_horizon_color = Color(0.24, 0.34, 0.39)
	sky_mat.sun_angle_max = 18.0
	sky_mat.sun_curve = 0.12
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65, 0.75, 0.88)
	env.ambient_light_energy = 0.78
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.92
	env.ambient_light_sky_contribution = 0.72
	env.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	env.fog_enabled = true
	env.fog_light_color = Color(0.52, 0.66, 0.74)
	env.fog_density = 0.00125
	env.fog_sky_affect = 0.32
	world_environment.environment = env
	add_child(world_environment)

	ocean_plane = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(36000, 36000)
	plane.subdivide_width = 128
	plane.subdivide_depth = 128
	ocean_plane.mesh = plane
	var water_shader := load("res://shaders/ocean.gdshader") as Shader
	ocean_material = ShaderMaterial.new()
	ocean_material.shader = water_shader
	ocean_plane.material_override = ocean_material
	ocean_plane.position.y = -0.5
	add_child(ocean_plane)

	sun_light = DirectionalLight3D.new()
	sun_light.rotation_degrees = Vector3(-48, -32, 0)
	sun_light.light_energy = 1.35
	sun_light.directional_shadow_max_distance = 18000.0
	sun_light.shadow_bias = 0.035
	sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun_light.shadow_enabled = true
	add_child(sun_light)

func _build_home_port() -> void:
	home_port_root = Node3D.new()
	home_port_root.name = "HOME_3D_NAVAL_HARBOR"
	add_child(home_port_root)
	var concrete := StandardMaterial3D.new()
	concrete.albedo_color = Color(0.19, 0.24, 0.28)
	concrete.roughness = 0.92
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color(0.12, 0.18, 0.22)
	steel.metallic = 0.72
	steel.roughness = 0.48
	var warm_light := StandardMaterial3D.new()
	warm_light.albedo_color = Color(1.0, 0.62, 0.25)
	warm_light.emission_enabled = true
	warm_light.emission = Color(1.0, 0.34, 0.08) * 1.8
	_add_home_port_box("NORTH_PIER", Vector3(0.0, -0.25, -64.0), Vector3(150.0, 2.0, 18.0), concrete)
	_add_home_port_box("WEST_PIER", Vector3(-76.0, -0.35, -25.0), Vector3(18.0, 2.2, 90.0), concrete)
	_add_home_port_box("EAST_PIER", Vector3(76.0, -0.35, -25.0), Vector3(18.0, 2.2, 90.0), concrete)
	_add_home_port_box("DOCK_WAREHOUSE", Vector3(-48.0, 8.0, -78.0), Vector3(34.0, 16.0, 22.0), steel)
	_add_home_port_box("WAREHOUSE_ROOF", Vector3(-48.0, 16.5, -78.0), Vector3(36.0, 1.0, 24.0), concrete)
	for crane_index in range(3):
		var crane_x := -58.0 + float(crane_index) * 58.0
		_add_home_port_box("CRANE_%d_TOWER" % crane_index, Vector3(crane_x, 17.0, -82.0), Vector3(2.0, 34.0, 2.0), steel)
		_add_home_port_box("CRANE_%d_BOOM" % crane_index, Vector3(crane_x + 11.0, 32.0, -82.0), Vector3(24.0, 1.8, 2.0), steel)
		_add_home_port_box("CRANE_%d_COUNTERWEIGHT" % crane_index, Vector3(crane_x - 8.0, 32.0, -82.0), Vector3(8.0, 4.0, 5.0), concrete)
		_add_home_port_box("CRANE_%d_LEG_A" % crane_index, Vector3(crane_x - 4.0, 5.0, -82.0), Vector3(1.2, 10.0, 1.2), steel)
		_add_home_port_box("CRANE_%d_LEG_B" % crane_index, Vector3(crane_x + 4.0, 5.0, -82.0), Vector3(1.2, 10.0, 1.2), steel)
	for bollard_index in range(12):
		var bollard_x := -66.0 + float(bollard_index) * 12.0
		_add_home_port_cylinder("PIER_BOLLARD_%02d" % bollard_index, Vector3(bollard_x, 1.0, -53.0), 0.7, 2.0, steel)
	for light_index in range(6):
		var lamp_x := -62.0 + float(light_index) * 25.0
		_add_home_port_box("PIER_LAMP_POST_%02d" % light_index, Vector3(lamp_x, 5.0, -52.0), Vector3(0.45, 8.0, 0.45), steel)
		_add_home_port_box("PIER_LAMP_HEAD_%02d" % light_index, Vector3(lamp_x, 9.0, -52.0), Vector3(2.0, 0.45, 0.8), warm_light)
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(lamp_x, 8.8, -52.0)
		lamp.light_color = Color(1.0, 0.66, 0.36)
		lamp.light_energy = 1.1
		lamp.omni_range = 22.0
		home_port_root.add_child(lamp)
		home_port_lights.append(lamp)
	_add_home_port_box("HARBOR_CONTROL_TOWER", Vector3(58.0, 13.0, -90.0), Vector3(14.0, 26.0, 14.0), steel)
	_add_home_port_box("CONTROL_TOWER_BRIDGE", Vector3(58.0, 27.0, -90.0), Vector3(18.0, 2.0, 18.0), concrete)
	_add_home_port_box("CONTROL_TOWER_RADAR", Vector3(58.0, 31.0, -90.0), Vector3(1.0, 6.0, 1.0), steel)
	_add_home_port_cylinder("CONTROL_TOWER_RADAR_DISH", Vector3(58.0, 35.0, -90.0), 3.0, 0.35, steel)

func _add_home_port_box(node_name: String, world_position: Vector3, dimensions: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	mesh_instance.material_override = material
	mesh_instance.position = world_position
	home_port_root.add_child(mesh_instance)

func _add_home_port_cylinder(node_name: String, world_position: Vector3, radius: float, height: float, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	mesh_instance.mesh = cylinder
	mesh_instance.material_override = material
	mesh_instance.position = world_position
	home_port_root.add_child(mesh_instance)

func _apply_battle_map(map_index: int) -> void:
	if map_index < 0 or map_index >= MAP_CATALOG.size():
		return
	var map_data: Dictionary = MAP_CATALOG[map_index]
	active_map_name = str(map_data["name"])
	var map_size_m: float = float(map_data["size_km"]) * 1000.0
	active_map_half_extent = map_size_m * 0.5
	var plane := ocean_plane.mesh as PlaneMesh
	if is_instance_valid(plane):
		plane.size = Vector2(map_size_m, map_size_m)
		plane.subdivide_width = 128
		plane.subdivide_depth = 128
	var env := world_environment.environment
	var sky := env.sky.sky_material as ProceduralSkyMaterial
	if is_instance_valid(sky):
		sky.sky_top_color = map_data["sky_top"]
		sky.sky_horizon_color = map_data["sky_horizon"]
		sky.ground_horizon_color = map_data["sky_horizon"].darkened(0.18)
	env.fog_light_color = map_data["fog"]
	env.fog_density = float(map_data["fog_density"])
	env.ambient_light_color = map_data["sky_horizon"].lightened(0.12)
	env.ambient_light_energy = 0.72 if float(map_data["sun"]) < 0.7 else 0.9
	sun_light.light_energy = float(map_data["sun"])
	sun_light.rotation_degrees = Vector3(-38.0 if float(map_data["sun"]) > 1.0 else -54.0, -32.0, 0.0)
	ocean_material.set_shader_parameter("deep_color", map_data["water"])
	ocean_material.set_shader_parameter("mid_color", map_data["mid"])
	ocean_material.set_shader_parameter("crest_color", map_data["crest"])
	ocean_material.set_shader_parameter("wave_height", float(map_data["wave"]))
	ocean_material.set_shader_parameter("wave_speed", float(map_data["wave_speed"]))
	if is_instance_valid(active_map_root):
		active_map_root.queue_free()
	active_map_root = Node3D.new()
	active_map_root.name = "Battlefield_" + active_map_name.replace(" ", "_")
	add_child(active_map_root)
	_build_map_islands(map_data)
	print("BATTLEFIELD LOADED: %s | %.0f x %.0f km | %s" % [active_map_name, map_data["size_km"], map_data["size_km"], map_data["weather"]])


func _build_map_islands(map_data: Dictionary) -> void:
	var island_index := 0
	for island_data in map_data["islands"]:
		island_index += 1
		var island_spec: Vector3 = island_data
		var radius_m: float = island_spec.z * 1000.0
		var center := Vector3(island_spec.x * 1000.0, -42.0, island_spec.y * 1000.0)
		var beach := MeshInstance3D.new()
		var beach_mesh := SphereMesh.new()
		beach_mesh.radius = 1.0
		beach_mesh.height = 2.0
		beach.mesh = beach_mesh
		beach.scale = Vector3(radius_m * 1.18, 48.0, radius_m * 0.92)
		beach.position = center + Vector3(0.0, -10.0, 0.0)
		var beach_material := StandardMaterial3D.new()
		beach_material.albedo_color = Color(0.48, 0.43, 0.31)
		beach_material.roughness = 0.96
		beach.material_override = beach_material
		active_map_root.add_child(beach)
		var land := MeshInstance3D.new()
		var land_mesh := SphereMesh.new()
		land_mesh.radius = 1.0
		land_mesh.height = 2.0
		land.mesh = land_mesh
		land.scale = Vector3(radius_m, 105.0 + radius_m * 0.10, radius_m * (0.62 + float(island_index % 3) * 0.12))
		land.position = center + Vector3(0.0, 22.0, 0.0)
		var land_material := StandardMaterial3D.new()
		land_material.albedo_color = Color(0.19, 0.25, 0.16) if map_data["name"] == "NORWEGIAN FJORDS" else Color(0.24, 0.29, 0.18)
		land_material.roughness = 1.0
		land.material_override = land_material
		active_map_root.add_child(land)
		if island_spec.z > 2.0:
			var ridge := MeshInstance3D.new()
			var ridge_mesh := SphereMesh.new()
			ridge_mesh.radius = 1.0
			ridge_mesh.height = 2.0
			ridge.mesh = ridge_mesh
			ridge.scale = Vector3(radius_m * 0.34, radius_m * 0.20, radius_m * 0.30)
			ridge.position = center + Vector3(radius_m * 0.12, 125.0, -radius_m * 0.08)
			var ridge_material := StandardMaterial3D.new()
			ridge_material.albedo_color = Color(0.28, 0.31, 0.29) if map_data["name"] == "NORWEGIAN FJORDS" else Color(0.30, 0.30, 0.23)
			ridge_material.roughness = 1.0
			ridge.material_override = ridge_material
			active_map_root.add_child(ridge)


func _build_player() -> void:
	player = ShipScript.new()
	player.is_player = true
	player.ship_name = "WNS DESTINY"
	player.ship_class = "WWII"
	if not ship_catalog.is_empty():
		player_max_health = float(ship_catalog[selected_ship_index].get("health", 100.0))
	player.max_health = player_max_health
	player.health = player_max_health
	player.position = Vector3(0, 0, 0)
	add_child(player)

	camera = Camera3D.new()
	camera.current = true
	camera.fov = 64
	add_child(camera)
	camera.global_position = Vector3(0, 9.5, 21.0)
	camera.look_at(player.global_position, Vector3.UP)

func _build_enemies() -> void:
	_start_mission("WWII")

func _start_mission(era: String) -> void:
	mission_generation += 1
	current_map_index = (current_map_index + 1) % MAP_CATALOG.size()
	_apply_battle_map(current_map_index)
	mission_era = era
	battle_over = false
	locked_target = null
	mission_destroyed = 0
	mission_wave = 1
	score = 0
	# Remove projectiles and aircraft from the previous mission before spawning its new fleet.
	for old_projectile in shells:
		if is_instance_valid(old_projectile):
			old_projectile.queue_free()
	shells.clear()
	for old_enemy in enemies:
		if is_instance_valid(old_enemy):
			old_enemy.queue_free()
	enemies.clear()
	enemy_fire_timers.clear()
	enemy_torpedo_timers.clear()
	enemy_airstrike_timers.clear()
	enemy_missile_timers.clear()
	var candidates: Array = []
	for profile in ship_catalog:
		if str(profile.get("era", "")) == era and bool(profile.get("combat_capable", true)):
			candidates.append(profile)
	if candidates.is_empty():
		status_label.text = "NO SHIPS AVAILABLE FOR " + era
		return
	# Restore the selected ship and clear temporary combat states for a fresh mission.
	if is_instance_valid(player) and not ship_catalog.is_empty():
		player.reset_for_new_mission(player_max_health)
		_refresh_medical_support()
		player.position = Vector3.ZERO
		player.rotation = Vector3.ZERO
	fire_cooldown = 0.0
	throttle_level = 0.0
	repair_cooldown = 0.0
	ship_speed = 0.0
	rudder_angle = 0.0
	torpedo_cooldown = 0.0
	airstrike_cooldown = 0.0
	sonar_cooldown = 0.0
	defense_cooldown = 0.0
	defense_time_left = 0.0
	missile_cooldown = 0.0
	radar_cooldown = 0.0
	ciws_cooldown = 0.0
	mission_total = mini(5, candidates.size()) * MISSION_WAVES
	for i in range(mini(5, candidates.size())):
		var candidate_index := 0 if mini(5, candidates.size()) == 1 else int(round(float(i) * float(candidates.size() - 1) / float(mini(5, candidates.size()) - 1)))
		var profile: Dictionary = candidates[candidate_index]
		var enemy := ShipScript.new()
		enemy.is_player = false
		enemy.ship_name = str(profile["name"])
		enemy.set_meta("catalog_id", str(profile["id"]))
		enemy.position = Vector3(-46.0 + i * 23.0, 0, -62.0 - (i % 2) * 24.0)
		enemy.rotation.y = PI
		enemy.max_health = float(profile["health"])
		enemy.health = enemy.max_health
		enemy.move_speed = float(profile["speed"])
		enemy.cannon_damage = float(profile["cannon_damage"])
		enemy.torpedo_damage = float(profile["torpedo_damage"])
		enemy.destroyed.connect(_on_enemy_destroyed)
		add_child(enemy)
		enemy.set_ship_type(str(profile["role"]), str(profile["era"]))
		enemies.append(enemy)
		enemy_fire_timers[enemy.get_instance_id()] = 1.5 + float(i) * 0.7
		enemy_torpedo_timers[enemy.get_instance_id()] = 5.0 + float(i) * 1.1
		if enemy.ship_type == "missile_destroyer":
			enemy_missile_timers[enemy.get_instance_id()] = 8.0 + float(i)
		if enemy.ship_type in ["aircraft_carrier", "amphibious_assault"]:
			enemy_airstrike_timers[enemy.get_instance_id()] = 9.0 + float(i)
	status_label.text = "%s • %s • %.0f x %.0f KM • WAVE 1/%d • %d HOSTILES" % [era, active_map_name, MAP_CATALOG[current_map_index]["size_km"], MAP_CATALOG[current_map_index]["size_km"], MISSION_WAVES, mission_total]

func _add_mission_button(layer: CanvasLayer, era: String, at: Vector2) -> void:
	var btn := Button.new()
	btn.text = era + " MISSION"
	btn.position = at
	btn.size = Vector2(125, 40)
	btn.pressed.connect(func() -> void: _start_mission(era))
	layer.add_child(btn)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	# SVG artwork provides crisp tactical framing; 3D ships and water remain real-time geometry.
	var tactical_overlay := TextureRect.new()
	tactical_overlay.texture = load("res://assets/hud_tactical_overlay.svg") as Texture2D
	tactical_overlay.position = Vector2.ZERO
	tactical_overlay.size = Vector2(1280, 720)
	tactical_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tactical_overlay.stretch_mode = TextureRect.STRETCH_SCALE
	tactical_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(tactical_overlay)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 16)
	panel.custom_minimum_size = Vector2(330, 154)
	layer.add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	hud = Label.new()
	hud.add_theme_font_size_override("font_size", 18)
	hud.text = "BATTLE OF THE WARSHIPS"
	box.add_child(hud)
	status_label = Label.new()
	status_label.text = "WWII FLEET  •  TRAINING ZONE"
	status_label.add_theme_font_size_override("font_size", 14)
	box.add_child(status_label)
	ship_lore_label = Label.new()
	ship_lore_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ship_lore_label.custom_minimum_size = Vector2(300, 56)
	ship_lore_label.add_theme_font_size_override("font_size", 13)
	box.add_child(ship_lore_label)

	var fire := Button.new()
	fire.text = "FIRE  •  SPACE"
	fire.position = Vector2(1040, 570)
	fire.size = Vector2(190, 105)
	fire.add_theme_font_size_override("font_size", 24)
	fire.pressed.connect(fire_cannon)
	layer.add_child(fire)
	fire_button = fire

	# Dedicated camera controls for touch devices: zoom and restore chase view.
	var zoom_in := Button.new()
	zoom_in.text = "ZOOM +"
	zoom_in.position = Vector2(450, 635)
	zoom_in.size = Vector2(100, 48)
	zoom_in.add_theme_font_size_override("font_size", 17)
	zoom_in.pressed.connect(func() -> void: _adjust_camera_zoom(-2.5))
	layer.add_child(zoom_in)

	var zoom_out := Button.new()
	zoom_out.text = "ZOOM -"
	zoom_out.position = Vector2(558, 635)
	zoom_out.size = Vector2(100, 48)
	zoom_out.add_theme_font_size_override("font_size", 17)
	zoom_out.pressed.connect(func() -> void: _adjust_camera_zoom(2.5))
	layer.add_child(zoom_out)

	var camera_reset := Button.new()
	camera_reset.text = "CAMERA RESET"
	camera_reset.position = Vector2(666, 635)
	camera_reset.size = Vector2(145, 48)
	camera_reset.add_theme_font_size_override("font_size", 15)
	camera_reset.pressed.connect(_reset_camera_view)
	layer.add_child(camera_reset)

	var torpedo := Button.new()
	torpedo.text = "TORPEDO"
	torpedo.position = Vector2(1040, 485)
	torpedo.size = Vector2(190, 70)
	torpedo.add_theme_font_size_override("font_size", 21)
	torpedo.pressed.connect(fire_torpedo)
	layer.add_child(torpedo)
	torpedo_button = torpedo

	var airstrike := Button.new()
	airstrike.text = "AIR STRIKE"
	airstrike.position = Vector2(1040, 400)
	airstrike.size = Vector2(190, 70)
	airstrike.add_theme_font_size_override("font_size", 21)
	airstrike.pressed.connect(launch_airstrike)
	layer.add_child(airstrike)
	airstrike_button = airstrike

	var dive := Button.new()
	dive.text = "DIVE / SURFACE"
	dive.position = Vector2(1040, 315)
	dive.size = Vector2(190, 70)
	dive.add_theme_font_size_override("font_size", 19)
	dive.pressed.connect(toggle_submarine_dive)
	layer.add_child(dive)
	dive_button = dive

	var sonar := Button.new()
	sonar.text = "SONAR PING"
	sonar.position = Vector2(1040, 230)
	sonar.size = Vector2(190, 70)
	sonar.add_theme_font_size_override("font_size", 20)
	sonar.pressed.connect(sonar_ping)
	layer.add_child(sonar)
	sonar_button = sonar

	var defense := Button.new()
	defense.text = "AA DEFENSE"
	defense.position = Vector2(1040, 145)
	defense.size = Vector2(190, 70)
	defense.add_theme_font_size_override("font_size", 20)
	defense.pressed.connect(activate_defense)
	layer.add_child(defense)
	defense_button = defense

	var lock_btn := Button.new()
	lock_btn.text = "LOCK TARGET"
	lock_btn.position = Vector2(1040, 60)
	lock_btn.size = Vector2(190, 70)
	lock_btn.add_theme_font_size_override("font_size", 20)
	lock_btn.pressed.connect(lock_next_target)
	layer.add_child(lock_btn)
	target_lock_button = lock_btn

	var missile_btn := Button.new()
	missile_btn.text = "GUIDED MISSILE"
	missile_btn.position = Vector2(820, 110)
	missile_btn.size = Vector2(190, 70)
	missile_btn.add_theme_font_size_override("font_size", 19)
	missile_btn.pressed.connect(fire_guided_missile)
	layer.add_child(missile_btn)
	missile_button = missile_btn

	medical_button = Button.new()
	medical_button.text = "MEDIC SUPPORT: ON"
	medical_button.position = Vector2(820, 280)
	medical_button.size = Vector2(190, 58)
	medical_button.add_theme_font_size_override("font_size", 17)
	medical_button.pressed.connect(_toggle_medical_support)
	layer.add_child(medical_button)
	medical_status_label = Label.new()
	medical_status_label.position = Vector2(820, 340)
	medical_status_label.size = Vector2(190, 42)
	medical_status_label.add_theme_font_size_override("font_size", 13)
	medical_status_label.text = "FIELD HOSPITAL STANDBY"
	layer.add_child(medical_status_label)

	var radar_btn := Button.new()
	radar_btn.text = "RADAR SCAN"
	radar_btn.position = Vector2(820, 195)
	radar_btn.size = Vector2(190, 70)
	radar_btn.add_theme_font_size_override("font_size", 19)
	radar_btn.pressed.connect(radar_scan)
	layer.add_child(radar_btn)
	radar_button = radar_btn

	radar_display = RadarScript.new()
	radar_display.position = Vector2(24, 112)
	radar_display.size = Vector2(190, 190)
	layer.add_child(radar_display)

	threat_warning_label = Label.new()
	threat_warning_label.position = Vector2(420, 112)
	threat_warning_label.size = Vector2(380, 48)
	threat_warning_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	threat_warning_label.add_theme_font_size_override("font_size", 23)
	threat_warning_label.add_theme_color_override("font_color", Color(1.0, 0.28, 0.16))
	threat_warning_label.text = ""
	layer.add_child(threat_warning_label)

	var class_label := Label.new()
	class_label.text = "SELECT CLASS"
	class_label.position = Vector2(370, 22)
	class_label.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0))
	layer.add_child(class_label)
	_add_class_button(layer, "WWI", Vector2(370, 52))
	_add_class_button(layer, "WWII", Vector2(470, 52))
	_add_class_button(layer, "MODERN", Vector2(570, 52))
	_add_mission_button(layer, "WWI", Vector2(370, 102))
	_add_mission_button(layer, "WWII", Vector2(500, 102))
	_add_mission_button(layer, "MODERN", Vector2(630, 102))
	_add_ship_select_button(layer, "◀ SHIP", Vector2(690, 52), -1)
	_add_ship_select_button(layer, "SHIP ▶", Vector2(800, 52), 1)

	var controls := Label.new()
	controls.text = "MOVE: WASD / ARROWS     AIM: SHIP DIRECTION"
	controls.position = Vector2(20, 660)
	controls.add_theme_color_override("font_color", Color(0.85, 0.93, 1))
	layer.add_child(controls)

	# Analog helm control for precise touch steering.
	virtual_joystick = VirtualJoystickScript.new()
	virtual_joystick.position = Vector2(22, 500)
	virtual_joystick.size = Vector2(190, 190)
	virtual_joystick.vector_changed.connect(func(value: Vector2) -> void: move_vector = value)
	layer.add_child(virtual_joystick)
	var helm_label := Label.new()
	helm_label.text = "HELM"
	helm_label.position = Vector2(84, 684)
	helm_label.add_theme_font_size_override("font_size", 13)
	helm_label.add_theme_color_override("font_color", Color(0.75, 0.9, 1.0))
	layer.add_child(helm_label)

	var zoom_in := Button.new()
	zoom_in.text = "+ ZOOM"
	zoom_in.position = Vector2(230, 500)
	zoom_in.size = Vector2(110, 48)
	zoom_in.pressed.connect(func() -> void: camera_zoom = maxf(10.0, camera_zoom - 2.5))
	layer.add_child(zoom_in)
	var zoom_out := Button.new()
	zoom_out.text = "− ZOOM"
	zoom_out.position = Vector2(230, 555)
	zoom_out.size = Vector2(110, 48)
	zoom_out.pressed.connect(func() -> void: camera_zoom = minf(38.0, camera_zoom + 2.5))
	layer.add_child(zoom_out)

	var camera_reset := Button.new()
	camera_reset.text = "CAM RESET"
	camera_reset.position = Vector2(230, 610)
	camera_reset.size = Vector2(110, 42)
	camera_reset.pressed.connect(func() -> void:
		camera_yaw_offset = 0.0
		camera_pitch_offset = 0.0
		camera_zoom = 21.0
	)
	layer.add_child(camera_reset)

	var throttle_up := Button.new()
	throttle_up.text = "ENGINE +"
	throttle_up.position = Vector2(360, 570)
	throttle_up.size = Vector2(120, 42)
	throttle_up.pressed.connect(_increase_throttle)
	layer.add_child(throttle_up)
	var throttle_down := Button.new()
	throttle_down.text = "ENGINE −"
	throttle_down.position = Vector2(360, 618)
	throttle_down.size = Vector2(120, 42)
	throttle_down.pressed.connect(_decrease_throttle)
	layer.add_child(throttle_down)
	throttle_label = Label.new()
	throttle_label.position = Vector2(490, 584)
	throttle_label.size = Vector2(150, 50)
	throttle_label.add_theme_font_size_override("font_size", 17)
	throttle_label.add_theme_color_override("font_color", Color(0.88, 0.96, 1.0))
	layer.add_child(throttle_label)
	ammo_button = Button.new()
	ammo_button.text = "AMMO: HE"
	ammo_button.position = Vector2(820, 570)
	ammo_button.size = Vector2(190, 58)
	ammo_button.pressed.connect(_toggle_ammo_type)
	layer.add_child(ammo_button)

	repair_button = Button.new()
	repair_button.text = "DAMAGE CONTROL"
	repair_button.position = Vector2(820, 410)
	repair_button.size = Vector2(190, 55)
	repair_button.add_theme_font_size_override("font_size", 17)
	repair_button.pressed.connect(_activate_damage_control)
	layer.add_child(repair_button)

	scope_button = Button.new()
	scope_button.text = "BINOCULAR VIEW"
	scope_button.position = Vector2(820, 475)
	scope_button.size = Vector2(190, 40)
	scope_button.add_theme_font_size_override("font_size", 15)
	scope_button.pressed.connect(_toggle_scope)
	layer.add_child(scope_button)

	spread_button = Button.new()
	spread_button.text = "TORPEDO: NARROW"
	spread_button.position = Vector2(820, 520)
	spread_button.size = Vector2(190, 40)
	spread_button.add_theme_font_size_override("font_size", 15)
	spread_button.pressed.connect(_toggle_torpedo_spread)
	layer.add_child(spread_button)

	scope_reticle = Label.new()
	scope_reticle.text = "⊕"
	scope_reticle.position = Vector2(600, 315)
	scope_reticle.size = Vector2(80, 80)
	scope_reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scope_reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scope_reticle.add_theme_font_size_override("font_size", 46)
	scope_reticle.add_theme_color_override("font_color", Color(0.72, 0.95, 1.0, 0.9))
	scope_reticle.visible = false
	layer.add_child(scope_reticle)

	var menu_button := Button.new()
	menu_button.text = "☰ MENU"
	menu_button.position = Vector2(24, 315)
	menu_button.size = Vector2(150, 48)
	menu_button.pressed.connect(_toggle_menu)
	layer.add_child(menu_button)

	menu_backdrop = ColorRect.new()
	menu_backdrop.position = Vector2.ZERO
	menu_backdrop.size = Vector2(1280, 720)
	menu_backdrop.color = Color(0.015, 0.045, 0.075, 0.48)
	menu_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	menu_backdrop.visible = true
	layer.add_child(menu_backdrop)
	menu_panel = PanelContainer.new()
	menu_panel.position = Vector2(145, 54)
	menu_panel.size = Vector2(990, 612)
	menu_panel.visible = true
	var command_style := StyleBoxFlat.new()
	command_style.bg_color = Color(0.012, 0.035, 0.065, 0.96)
	command_style.border_color = Color(0.12, 0.62, 0.82, 0.95)
	command_style.set_border_width_all(2)
	command_style.set_corner_radius_all(12)
	command_style.content_margin_left = 28.0
	command_style.content_margin_right = 28.0
	command_style.content_margin_top = 20.0
	command_style.content_margin_bottom = 20.0
	menu_panel.add_theme_stylebox_override("panel", command_style)
	layer.add_child(menu_panel)
	var menu_box := VBoxContainer.new()
	menu_box.add_theme_constant_override("separation", 9)
	menu_panel.add_child(menu_box)
	var menu_title := Label.new()
	menu_title.text = "BATTLE OF THE WARSHIPS  •  FLEET COMMAND"
	menu_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	menu_title.add_theme_font_size_override("font_size", 30)
	menu_title.add_theme_color_override("font_color", Color(0.82, 0.94, 1.0))
	menu_box.add_child(menu_title)
	var menu_subtitle := Label.new()
	menu_subtitle.text = "NAVAL OPERATIONS  /  COMMANDER BRIDGE  /  VERSION 1.01.00"
	menu_subtitle.add_theme_font_size_override("font_size", 12)
	menu_subtitle.add_theme_color_override("font_color", Color(0.34, 0.72, 0.86))
	menu_box.add_child(menu_subtitle)
	var page_tabs := HBoxContainer.new()
	menu_box.add_child(page_tabs)
	for page in ["HOME", "FLEET", "RANK", "FEATURES", "SETTINGS"]:
		var tab := Button.new()
		tab.text = page
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.custom_minimum_size = Vector2(0, 48)
		tab.add_theme_font_size_override("font_size", 17)
		_style_menu_button(tab, false)
		tab.pressed.connect(_show_menu_page.bind(page))
		page_tabs.add_child(tab)
	menu_content = Label.new()
	menu_status_label = Label.new()
	menu_status_label.text = "●  COMMAND LINK ACTIVE     •     READY FOR DEPLOYMENT"
	menu_status_label.add_theme_font_size_override("font_size", 14)
	menu_status_label.add_theme_color_override("font_color", Color(0.25, 0.92, 0.68))
	menu_box.add_child(menu_status_label)
	menu_content.custom_minimum_size = Vector2(980, 250)
	menu_content.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	menu_content.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	menu_content.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	menu_content.add_theme_font_size_override("font_size", 20)
	menu_content.add_theme_color_override("font_color", Color(0.78, 0.91, 1.0))
	var content_style := StyleBoxFlat.new()
	content_style.bg_color = Color(0.025, 0.075, 0.115, 0.92)
	content_style.border_color = Color(0.08, 0.38, 0.53, 0.85)
	content_style.set_border_width_all(1)
	content_style.set_corner_radius_all(8)
	content_style.content_margin_left = 24.0
	content_style.content_margin_right = 24.0
	content_style.content_margin_top = 18.0
	content_style.content_margin_bottom = 18.0
	menu_content.add_theme_stylebox_override("normal", content_style)
	menu_box.add_child(menu_content)
	var starter_title := Label.new()
	starter_title.text = "CHOOSE YOUR FIRST WARSHIP"
	starter_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	starter_title.add_theme_font_size_override("font_size", 20)
	starter_title.add_theme_color_override("font_color", Color(0.95, 0.75, 0.35))
	menu_box.add_child(starter_title)
	starter_ui_controls.append(starter_title)
	var starter_hint := Label.new()
	starter_hint.text = "SELECT ONE STARTER VESSEL • YOUR CHOICE WILL BE SAVED"
	starter_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	starter_hint.add_theme_font_size_override("font_size", 12)
	starter_hint.add_theme_color_override("font_color", Color(0.55, 0.78, 0.86))
	menu_box.add_child(starter_hint)
	starter_ui_controls.append(starter_hint)
	var starter_cards := HBoxContainer.new()
	starter_cards.add_theme_constant_override("separation", 12)
	for starter_id in STARTER_SHIP_IDS:
		var starter_profile := _get_ship_profile_by_id(starter_id)
		var starter_button := Button.new()
		starter_button.text = "%s\n%s\nHULL %s HP\nSPEED %s kn\nGUN %s • TORP %s" % [str(starter_profile.get("name", starter_id)), str(starter_profile.get("vessel_type", "WARSHIP")), str(starter_profile.get("health", "?")), str(starter_profile.get("speed", "?")), str(starter_profile.get("cannon_damage", "?")), str(starter_profile.get("torpedo_damage", "?"))]
		starter_button.custom_minimum_size = Vector2(0, 132)
		starter_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		starter_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		starter_button.add_theme_font_size_override("font_size", 14)
		_style_menu_button(starter_button, false)
		starter_button.pressed.connect(_select_starter_ship.bind(starter_id))
		starter_cards.add_child(starter_button)
		starter_choice_buttons[starter_id] = starter_button
	menu_box.add_child(starter_cards)
	starter_ui_controls.append(starter_cards)
	starter_confirm_button = Button.new()
	starter_confirm_button.text = "CONFIRM STARTER SHIP"
	starter_confirm_button.custom_minimum_size = Vector2(0, 52)
	starter_confirm_button.disabled = true
	_style_menu_button(starter_confirm_button, true)
	starter_confirm_button.pressed.connect(_confirm_starter_ship)
	menu_box.add_child(starter_confirm_button)
	home_map_actions = HBoxContainer.new()
	home_map_actions.add_theme_constant_override("separation", 10)
	var map_back := Button.new()
	map_back.text = "◀ PREVIOUS THEATRE"
	map_back.custom_minimum_size = Vector2(0, 42)
	map_back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_menu_button(map_back, false)
	map_back.pressed.connect(_cycle_home_map.bind(-1))
	home_map_actions.add_child(map_back)
	home_map_label = Label.new()
	home_map_label.text = "THEATRE PREVIEW"
	home_map_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	home_map_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	home_map_label.custom_minimum_size = Vector2(260, 42)
	home_map_label.add_theme_font_size_override("font_size", 15)
	home_map_label.add_theme_color_override("font_color", Color(0.85, 0.93, 1.0))
	home_map_actions.add_child(home_map_label)
	var map_forward := Button.new()
	map_forward.text = "NEXT THEATRE ▶"
	map_forward.custom_minimum_size = Vector2(0, 42)
	map_forward.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_menu_button(map_forward, false)
	map_forward.pressed.connect(_cycle_home_map.bind(1))
	home_map_actions.add_child(map_forward)
	menu_box.add_child(home_map_actions)
	home_era_button = Button.new()
	home_era_button.custom_minimum_size = Vector2(0, 38)
	_style_menu_button(home_era_button, false)
	home_era_button.pressed.connect(_cycle_home_era)
	menu_box.add_child(home_era_button)
	menu_context_button = Button.new()
	menu_context_button.custom_minimum_size = Vector2(0, 64)
	menu_context_button.add_theme_font_size_override("font_size", 20)
	menu_context_button.custom_minimum_size = Vector2(0, 58)
	_style_menu_button(menu_context_button, true)
	menu_context_button.visible = false
	menu_context_button.pressed.connect(_on_menu_context_pressed)
	menu_box.add_child(menu_context_button)
	menu_ship_actions = HBoxContainer.new()
	menu_ship_actions.visible = false
	menu_box.add_child(menu_ship_actions)
	var previous_ship := Button.new()
	previous_ship.text = "◀ PREVIOUS SHIP"
	previous_ship.custom_minimum_size = Vector2(0, 40)
	previous_ship.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_menu_button(previous_ship, false)
	previous_ship.pressed.connect(func() -> void: _select_ship(selected_ship_index - 1); _show_menu_page("FLEET"))
	menu_ship_actions.add_child(previous_ship)
	var next_ship := Button.new()
	next_ship.text = "NEXT SHIP ▶"
	next_ship.custom_minimum_size = Vector2(0, 40)
	next_ship.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_menu_button(next_ship, false)
	next_ship.pressed.connect(func() -> void: _select_ship(selected_ship_index + 1); _show_menu_page("FLEET"))
	menu_ship_actions.add_child(next_ship)
	var close_menu := Button.new()
	close_menu.text = "CLOSE COMMAND CENTER"
	close_menu.custom_minimum_size = Vector2(0, 38)
	_style_menu_button(close_menu, false)
	close_menu.pressed.connect(_toggle_menu)
	menu_box.add_child(close_menu)
	menu_footer_label = Label.new()
	menu_footer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_footer_label.text = "35 VESSELS  •  7 THEATRES  •  SAIL / FIGHT / VICTORY"
	menu_footer_label.add_theme_font_size_override("font_size", 12)
	menu_footer_label.add_theme_color_override("font_color", Color(0.40, 0.66, 0.76))
	menu_box.add_child(menu_footer_label)
	var captain_config := ConfigFile.new()
	var has_saved_starter := captain_config.load(STARTER_PROFILE_PATH) == OK and bool(captain_config.get_value("captain", "starter_selection_complete", false))
	if has_saved_starter:
		_show_menu_page("HOME")
	else:
		_show_menu_page("STARTER_SELECT")

	# Keep the fixed 16:9 HUD layout proportional on extra-wide and compact phones.
	_fit_hud_to_viewport(layer)
	get_viewport().size_changed.connect(_fit_hud_to_viewport.bind(layer))

func _style_menu_button(button: Button, is_primary: bool) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.08, 0.22, 0.31, 0.98) if is_primary else Color(0.035, 0.105, 0.16, 0.96)
	normal.border_color = Color(0.92, 0.65, 0.20, 1.0) if is_primary else Color(0.12, 0.48, 0.62, 0.9)
	normal.set_border_width_all(2 if is_primary else 1)
	normal.set_corner_radius_all(7)
	normal.content_margin_left = 12.0
	normal.content_margin_right = 12.0
	normal.content_margin_top = 7.0
	normal.content_margin_bottom = 7.0
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.12, 0.34, 0.43, 1.0)
	hover.border_color = Color(0.35, 0.88, 1.0, 1.0)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.025, 0.08, 0.12, 1.0)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color(0.88, 0.96, 1.0))
	button.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0))
	button.add_theme_color_override("font_pressed_color", Color(0.65, 0.85, 0.92))

func _get_ship_profile_by_id(ship_id: String) -> Dictionary:
	for profile_value in ship_catalog:
		var profile: Dictionary = profile_value
		if str(profile.get("id", "")) == ship_id:
			return profile
	return {}

func _find_ship_index_by_id(ship_id: String) -> int:
	for index in range(ship_catalog.size()):
		if str(ship_catalog[index].get("id", "")) == ship_id:
			return index
	return -1

func _load_captain_profile() -> void:
	var config := ConfigFile.new()
	if config.load(STARTER_PROFILE_PATH) != OK:
		return
	var saved_id := str(config.get_value("captain", "starter_ship_id", ""))
	if not saved_id.is_empty():
		var saved_index := _find_ship_index_by_id(saved_id)
		if saved_index >= 0:
			selected_ship_index = saved_index

func _select_starter_ship(ship_id: String) -> void:
	if not STARTER_SHIP_IDS.has(ship_id):
		return
	starter_choice_id = ship_id
	var ship_index := _find_ship_index_by_id(ship_id)
	if ship_index >= 0:
		_select_ship(ship_index)
	_show_menu_page("STARTER_SELECT")

func _confirm_starter_ship() -> void:
	if not STARTER_SHIP_IDS.has(starter_choice_id):
		return
	var ship_index := _find_ship_index_by_id(starter_choice_id)
	if ship_index < 0:
		return
	var config := ConfigFile.new()
	config.set_value("captain", "starter_ship_id", starter_choice_id)
	config.set_value("captain", "starter_selection_complete", true)
	var save_error := config.save(STARTER_PROFILE_PATH)
	if save_error != OK:
		push_error("Could not save the starter ship selection.")
		return
	_select_ship(ship_index)
	_show_menu_page("HOME")

func _toggle_menu() -> void:
	if is_instance_valid(menu_panel):
		menu_panel.visible = not menu_panel.visible
		menu_backdrop.visible = menu_panel.visible

func _show_menu_page(page: String) -> void:
	menu_page = page
	var starter_screen := page == "STARTER_SELECT"
	for starter_control in starter_ui_controls:
		starter_control.visible = starter_screen
	if is_instance_valid(menu_content):
		menu_content.visible = not starter_screen
	if is_instance_valid(starter_confirm_button):
		starter_confirm_button.visible = starter_screen
	for starter_button_id in starter_choice_buttons:
		var starter_button: Button = starter_choice_buttons[starter_button_id]
		starter_button.visible = starter_screen
		_style_menu_button(starter_button, str(starter_button_id) == starter_choice_id)
	if is_instance_valid(home_map_actions):
		home_map_actions.visible = page == "HOME"
	if is_instance_valid(home_era_button):
		home_era_button.visible = page == "HOME"
	if is_instance_valid(home_map_label) and not MAP_CATALOG.is_empty():
		home_map_label.text = str(MAP_CATALOG[home_preview_map_index].get("name", "THEATRE"))
	if is_instance_valid(home_era_button):
		home_era_button.text = "OPERATION ERA: %s  •  TAP TO CHANGE" % mission_era
	if is_instance_valid(menu_status_label):
		menu_status_label.text = "●  %s  /  COMMAND LINK ACTIVE" % page
	if is_instance_valid(menu_footer_label):
		menu_footer_label.text = "35 VESSELS  •  7 THEATRES  •  %s" % page
	if is_instance_valid(menu_ship_actions):
		menu_ship_actions.visible = page == "FLEET"
	if not is_instance_valid(menu_content):
		return
	menu_context_button.visible = false
	if starter_screen:
		if is_instance_valid(starter_confirm_button):
			starter_confirm_button.disabled = starter_choice_id.is_empty()
		return
	match page:
		"HOME":
			var home_profile: Dictionary = ship_catalog[selected_ship_index] if not ship_catalog.is_empty() else {}
			var map_preview: Dictionary = MAP_CATALOG[home_preview_map_index]
			var ship_name: String = str(home_profile.get("name", "WARSHIP"))
			var ship_era: String = str(home_profile.get("era", ""))
			var ship_country: String = str(home_profile.get("country", ""))
			var ship_role: String = str(home_profile.get("role", ""))
			var ship_health: String = str(home_profile.get("health", "?"))
			var ship_speed_value: String = str(home_profile.get("speed", "?"))
			var combat_state: String = "COMBAT READY" if bool(home_profile.get("combat_capable", true)) else "MEDICAL / NON-COMBAT"
			menu_content.text = "COMMAND STATUS     •     FLEET READY\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\nYOUR FLAGSHIP\n%s\n%s   /   %s   /   %s\n%s\nHULL STRENGTH     %s HP       TOP SPEED     %s kn\n\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\nNEXT DEPLOYMENT\n%s\nAREA     %.0f × %.0f KM\nCONDITIONS     %s\nHISTORICAL THEATRE     %s\n\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\nFLEET DATABASE     35 SHIPS  •  WWI / WWII / MODERN\nBATTLE AREAS     7 ROTATING THEATRES  •  3 WAVES PER MISSION\n\nSelect START BATTLE to deploy into the next operation." % [ship_name, ship_era, ship_country, ship_role, combat_state, ship_health, ship_speed_value, map_preview["name"], map_preview["size_km"], map_preview["size_km"], map_preview["weather"], map_preview["history"]]
			menu_context_button.text = "▶   DEPLOY TO SELECTED THEATRE"
			menu_context_button.visible = true
		"FLEET":
			if not ship_catalog.is_empty():
				var profile: Dictionary = ship_catalog[selected_ship_index]
				menu_content.text = "FLEET HANGAR / SHIP SELECTION\nSHIP %d OF %d\n\n%s\n%s • %s\nCLASS: %s\nHULL: %s HP • SPEED: %s\n\nUse PREVIOUS / NEXT SHIP to browse." % [selected_ship_index + 1, ship_catalog.size(), profile.get("name", "WARSHIP"), profile.get("era", ""), profile.get("country", ""), profile.get("vessel_type", ""), profile.get("health", "?"), profile.get("speed", "?")]
			else:
				menu_content.text = "FLEET DATA UNAVAILABLE"
		"TEAM":
			menu_content.text = "FLEET COMMAND\nSELECTED SIDE: %s\nChoose your fleet identity." % selected_team
			menu_context_button.text = "SWITCH TEAM"
			menu_context_button.visible = true
		"RANK":
			menu_content.text = "COMMANDER RANK\n\nCURRENT RANK: CADET\nRANK PROGRESSION: NOT YET ACTIVE\n\nThe rank system is being prepared. Battle XP, victories, medals and ship mastery will be used for progression after this screen is connected to saved player data."
		"FEATURES":
			menu_content.text = "GAME FEATURES\n\n• 35 historical ship profiles\n• WWI, WWII and modern operations\n• Seven rotating battlefields\n• Cannon, torpedo, missile and air-strike combat\n• Radar, target lock and binocular aiming\n• Hospital-ship medical support\n\nMore command systems will be added in later development."
		"SETTINGS":
			menu_content.text = "GAME SETTINGS\n\nGRAPHICS PRESET: %s\nCAMERA FIELD OF VIEW: %d°\n\nUse the button to switch the current visual preset. Audio, control layout and language options are not connected yet." % ["HIGH" if high_graphics else "PERFORMANCE", int(camera.fov) if is_instance_valid(camera) else 62]
			menu_context_button.text = "TOGGLE GRAPHICS PRESET"
			menu_context_button.visible = true
		_:
			menu_content.text = "COMMAND"
func _cycle_home_map(direction: int) -> void:
	home_preview_map_index = posmod(home_preview_map_index + direction, MAP_CATALOG.size())
	_show_menu_page("HOME")

func _cycle_home_era() -> void:
	var eras := ["WWI", "WWII", "MODERN"]
	var era_index := eras.find(mission_era)
	mission_era = eras[(era_index + 1) % eras.size()]
	_show_menu_page("HOME")

func _on_menu_context_pressed() -> void:
	if menu_page == "HOME":
		current_map_index = home_preview_map_index - 1
		_start_mission(mission_era)
		menu_panel.visible = false
		menu_backdrop.visible = false
	elif menu_page == "TEAM":
		selected_team = "AXIS FLEET" if selected_team == "ALLIED FLEET" else "ALLIED FLEET"
		_show_menu_page("TEAM")
	elif menu_page == "SETTINGS":
		high_graphics = not high_graphics
		if is_instance_valid(camera):
			camera.fov = 62.0 if high_graphics else 68.0
		_show_menu_page("SETTINGS")

func _fit_hud_to_viewport(layer: CanvasLayer) -> void:
	if not is_instance_valid(layer):
		return
	var viewport_size := get_viewport().get_visible_rect().size
	var scale_factor := minf(viewport_size.x / 1280.0, viewport_size.y / 720.0)
	scale_factor = maxf(scale_factor, 0.55)
	var offset := Vector2(
		(viewport_size.x - 1280.0 * scale_factor) * 0.5,
		(viewport_size.y - 720.0 * scale_factor) * 0.5
	)
	layer.transform = Transform2D(Vector2(scale_factor, 0.0), Vector2(0.0, scale_factor), offset)

func _load_ship_profiles() -> void:
	var file := FileAccess.open("res://data/ship_profiles.json", FileAccess.READ)
	if file == null:
		push_error("Ship profile data could not be loaded.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		ship_profiles = parsed
		var catalog_value: Variant = parsed.get("ships", [])
		if catalog_value is Array:
			ship_catalog = catalog_value
		if ship_catalog.size() < 35:
			push_error("Ship catalogue must contain at least 35 entries.")
	else:
		push_error("Ship profile JSON is invalid.")

func _add_class_button(layer: CanvasLayer, class_id: String, at: Vector2) -> void:
	var btn := Button.new()
	btn.text = class_id
	btn.position = at
	btn.size = Vector2(90, 42)
	btn.pressed.connect(func() -> void: _select_ship_class(class_id))
	layer.add_child(btn)

func _add_ship_select_button(layer: CanvasLayer, caption: String, at: Vector2, step: int) -> void:
	var btn := Button.new()
	btn.text = caption
	btn.position = at
	btn.size = Vector2(100, 42)
	btn.pressed.connect(func() -> void: _select_ship(selected_ship_index + step))
	layer.add_child(btn)

func _select_ship_class(class_id: String) -> void:
	for i in range(ship_catalog.size()):
		if str(ship_catalog[i]["era"]) == class_id:
			_select_ship(i)
			return

func _select_ship(index: int) -> void:
	if battle_over or not is_instance_valid(player) or ship_catalog.is_empty():
		return
	selected_ship_index = posmod(index, ship_catalog.size())
	var profile: Dictionary = ship_catalog[selected_ship_index]
	player.ship_name = str(profile["name"])
	selected_ship_combat_capable = bool(profile.get("combat_capable", true))
	player_max_health = float(profile["health"])
	player.max_health = player_max_health
	player.set_ship_type(str(profile["role"]), str(profile["era"]))
	player.health = float(profile["health"])
	player.move_speed = float(profile["speed"])
	player.cannon_damage = float(profile["cannon_damage"])
	player.torpedo_damage = float(profile["torpedo_damage"])
	_refresh_medical_support()
	status_label.text = "%s | %s | %s" % [profile["name"], profile["era"], profile["country"]]
	ship_lore_label.text = "%s  •  %s\n%s\n%s" % [profile["vessel_type"], "COMBAT SHIP" if profile["combat_capable"] else "NON-COMBAT VESSEL", profile["war_context"], profile["historical_story"]]
func _add_move_button(layer: CanvasLayer, caption: String, at: Vector2, direction: Vector2) -> void:
	var btn := Button.new()
	btn.text = caption
	btn.position = at
	btn.size = Vector2(78, 78)
	btn.add_theme_font_size_override("font_size", 28)
	btn.button_down.connect(func() -> void: move_vector = direction)
	btn.button_up.connect(func() -> void: move_vector = Vector2.ZERO)
	layer.add_child(btn)

func _update_player(delta: float) -> void:
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if input_dir == Vector2.ZERO:
		input_dir = move_vector
	# Throttle has stepped engine orders; speed changes gradually to preserve ship inertia.
	var target_speed: float = throttle_level * player.move_speed
	ship_speed = move_toward(ship_speed, target_speed, player.move_speed * (0.30 if throttle_level < 0.0 else 0.18) * delta)
	var rudder_input := input_dir.x
	if absf(rudder_input) > 0.08:
		rudder_angle = move_toward(rudder_angle, signf(rudder_input), delta * 1.7)
	else:
		rudder_angle = move_toward(rudder_angle, 0.0, delta * 1.15)
	var steering_authority := clampf(absf(ship_speed) / maxf(1.0, player.move_speed * 0.35), 0.12, 1.0)
	player.rotation.y += rudder_angle * steering_authority * delta * 0.72
	var forward := -player.global_transform.basis.z
	player.position += forward * ship_speed * delta
	player.position.x = clampf(player.position.x, -active_map_half_extent + 250.0, active_map_half_extent - 250.0)
	player.position.z = clampf(player.position.z, -active_map_half_extent + 250.0, active_map_half_extent - 250.0)
	if Input.is_action_just_pressed("fire_cannon") or Input.is_action_just_pressed("ui_accept"):
		fire_cannon()

func _update_camera(delta: float) -> void:
	var orbit := Basis(Vector3.UP, camera_yaw_offset) * player.global_transform.basis
	var desired := player.global_position + orbit * Vector3(0, 9.5 + camera_pitch_offset * 12.0, camera_zoom)
	camera.global_position = camera.global_position.lerp(desired, minf(1.0, delta * 3.0))
	camera.look_at(player.global_position + Vector3(0, 1.8, 0), Vector3.UP)

func _adjust_camera_zoom(amount: float) -> void:
	camera_zoom = clampf(camera_zoom + amount, 10.0, 38.0)

func _reset_camera_view() -> void:
	camera_zoom = normal_camera_zoom
	camera_yaw_offset = 0.0
	camera_pitch_offset = 0.0
	status_label.text = "CAMERA • CHASE VIEW RESTORED"

func _increase_throttle() -> void:
	var current_index := throttle_levels.find(throttle_level)
	throttle_level = throttle_levels[mini(current_index + 1, throttle_levels.size() - 1)]
	status_label.text = "ENGINE ORDER • %s" % _throttle_name()

func _decrease_throttle() -> void:
	var current_index := throttle_levels.find(throttle_level)
	throttle_level = throttle_levels[maxi(current_index - 1, 0)]
	status_label.text = "ENGINE ORDER • %s" % _throttle_name()

func _throttle_name() -> String:
	if throttle_level <= -0.9:
		return "FULL REVERSE"
	if throttle_level < -0.1:
		return "SLOW REVERSE"
	if absf(throttle_level) <= 0.01:
		return "STOP / NEUTRAL"
	if throttle_level <= 0.3:
		return "1/4 SPEED"
	if throttle_level <= 0.55:
		return "1/2 SPEED"
	if throttle_level <= 0.8:
		return "3/4 SPEED"
	return "FULL SPEED"

func _toggle_ammo_type() -> void:
	ammo_type = "AP" if ammo_type == "HE" else "HE"
	ammo_button.text = "AMMO: " + ammo_type
	status_label.text = "ARMOUR PIERCING SELECTED" if ammo_type == "AP" else "HIGH EXPLOSIVE SELECTED"

func _activate_damage_control() -> void:
	if battle_over or repair_cooldown > 0.0 or not selected_ship_combat_capable:
		return
	if player.health >= player.max_health - 0.1:
		status_label.text = "DAMAGE CONTROL • HULL ALREADY FULL"
		return
	var restored: float = float(player.repair(player.max_health * 0.28))
	repair_cooldown = 38.0
	status_label.text = "DAMAGE CONTROL • RESTORED %d HULL" % roundi(restored)

func fire_cannon() -> void:
	if not selected_ship_combat_capable:
		status_label.text = "NON-COMBAT VESSEL • WEAPONS UNAVAILABLE"
		return
	if battle_over and player.health <= 0.0:
		get_tree().reload_current_scene()
		return
	if battle_over:
		return
	if fire_cooldown > 0.0:
		return
	fire_cooldown = 1.0
	var shell := ShellScript.new()
	var aim_direction: Vector3 = -player.global_transform.basis.z
	var target := locked_target if is_instance_valid(locked_target) and player.global_position.distance_to(locked_target.global_position) <= 180.0 else _get_nearest_enemy(180.0)
	if is_instance_valid(target):
		aim_direction = (target.global_position + Vector3.UP * 1.5 - (player.global_position + Vector3.UP * 2.0)).normalized()
	shell.position = player.global_position + aim_direction * 7.0 + Vector3.UP * 2.0
	shell.direction = aim_direction
	shell.fired_by_player = true
	shell.hit.connect(_on_shell_hit.bind(ammo_type))
	add_child(shell)
	shells.append(shell)
	var recoil := create_tween()
	recoil.tween_property(camera, "fov", 61.0, 0.06)
	recoil.tween_property(camera, "fov", 64.0, 0.18)
	status_label.text = "%s SALVO • RELOADING" % ammo_type

func lock_next_target() -> void:
	if battle_over or enemies.is_empty():
		locked_target = null
		return
	var candidates: Array[Node3D] = []
	for enemy in enemies:
		if is_instance_valid(enemy) and not (enemy.ship_type == "submarine" and enemy.is_submerged) and player.global_position.distance_to(enemy.global_position) <= 250.0:
			candidates.append(enemy)
	if candidates.is_empty():
		locked_target = null
		status_label.text = "NO TARGET WITHIN 250m"
		return
	candidates.sort_custom(func(a: Node3D, b: Node3D) -> bool:
		return player.global_position.distance_squared_to(a.global_position) < player.global_position.distance_squared_to(b.global_position)
	)
	var current_index := candidates.find(locked_target)
	locked_target = candidates[(current_index + 1) % candidates.size()]
	status_label.text = "TARGET LOCKED • %s • %dm" % [locked_target.ship_name, int(player.global_position.distance_to(locked_target.global_position))]

func _get_nearest_enemy(max_range: float) -> Node3D:
	var nearest: Node3D
	var nearest_distance := max_range
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		var distance := player.global_position.distance_to(enemy.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = enemy
	return nearest

func _update_enemy_ai(delta: float) -> void:
	if battle_over:
		return
	for enemy in enemies.duplicate():
		if not is_instance_valid(enemy):
			continue
		var key: int = enemy.get_instance_id()
		enemy_fire_timers[key] = float(enemy_fire_timers.get(key, 2.0)) - delta
		var to_player: Vector3 = player.global_position - enemy.global_position
		var distance_to_player := to_player.length()
		# Enemy fleet manoeuvres to keep combat distance instead of remaining stationary.
		if distance_to_player > 72.0:
			var advance_speed: float = minf(enemy.move_speed * 0.22, 3.0)
			enemy.global_position += to_player.normalized() * advance_speed * delta
		elif distance_to_player < 42.0:
			var retreat_speed: float = minf(enemy.move_speed * 0.18, 2.4)
			enemy.global_position -= to_player.normalized() * retreat_speed * delta
		else:
			var flank_direction := Vector3(-to_player.z, 0.0, to_player.x).normalized()
			var flank_speed: float = minf(enemy.move_speed * 0.10, 1.4)
			enemy.global_position += flank_direction * flank_speed * delta
		enemy.global_position.x = clampf(enemy.global_position.x, -active_map_half_extent + 300.0, active_map_half_extent - 300.0)
		enemy.global_position.z = clampf(enemy.global_position.z, -active_map_half_extent + 300.0, active_map_half_extent - 300.0)
		if distance_to_player > 0.1:
			var desired_yaw := atan2(-to_player.x, -to_player.z)
			enemy.rotation.y = lerp_angle(enemy.rotation.y, desired_yaw, delta * 1.4)
		if distance_to_player < 115.0 and float(enemy_fire_timers[key]) <= 0.0:
			enemy_fire_timers[key] = 3.2 + randf() * 1.8
			var shell := ShellScript.new()
			shell.position = enemy.global_position + to_player.normalized() * 7.0 + Vector3.UP * 2.0
			shell.direction = to_player.normalized()
			shell.fired_by_player = false
			shell.hit.connect(_on_shell_hit)
			add_child(shell)
			shells.append(shell)
		enemy_torpedo_timers[key] = float(enemy_torpedo_timers.get(key, 7.0)) - delta
		if to_player.length() >= 28.0 and to_player.length() < 88.0 and float(enemy_torpedo_timers[key]) <= 0.0:
			enemy_torpedo_timers[key] = 7.0 + randf() * 4.0
			var torpedo := TorpedoScript.new()
			torpedo.position = enemy.global_position + to_player.normalized() * 8.0 + Vector3(0, 0.3, 0)
			torpedo.direction = to_player.normalized()
			torpedo.fired_by_player = false
			torpedo.damage = enemy.torpedo_damage
			torpedo.hit.connect(_on_enemy_torpedo_hit.bind(torpedo.damage))
			add_child(torpedo)
			shells.append(torpedo)
		if enemy.ship_type == "missile_destroyer":
			enemy_missile_timers[key] = float(enemy_missile_timers.get(key, 10.0)) - delta
			if distance_to_player < 175.0 and float(enemy_missile_timers[key]) <= 0.0:
				enemy_missile_timers[key] = 12.0 + randf() * 5.0
				var enemy_missile := MissileScript.new()
				enemy_missile.target = player
				enemy_missile.fired_by_player = false
				enemy_missile.damage = 26.0
				enemy_missile.global_position = enemy.global_position + Vector3.UP * 5.0
				enemy_missile.hit.connect(_on_enemy_missile_hit)
				add_child(enemy_missile)
				shells.append(enemy_missile)
		if enemy.ship_type in ["aircraft_carrier", "amphibious_assault"]:
			enemy_airstrike_timers[key] = float(enemy_airstrike_timers.get(key, 12.0)) - delta
			if to_player.length() < 155.0 and float(enemy_airstrike_timers[key]) <= 0.0:
				enemy_airstrike_timers[key] = 14.0 + randf() * 5.0
				var aircraft := AircraftScript.new()
				aircraft.target = player
				aircraft.damage = 32.0
				aircraft.speed = 31.0
				aircraft.global_position = enemy.global_position + Vector3(0, 13, -5)
				aircraft.strike_hit.connect(_on_enemy_airstrike_hit.bind(aircraft.damage))
				add_child(aircraft)
				shells.append(aircraft)

func _on_shell_hit(target: Node3D, fired_ammo: String = "HE") -> void:
	if not is_instance_valid(target):
		return
	_spawn_explosion(target.global_position + Vector3.UP * 1.2, Color(1.0, 0.42, 0.08))
	if target == player:
		var shell_damage := 6.0 if player.is_submerged else 12.0
		player.take_damage(shell_damage * (0.25 if defense_time_left > 0.0 else 1.0))
		if player.health <= 0.0:
			battle_over = true
			status_label.text = "SHIP LOST  •  TAP FIRE TO RESTART"
	elif target in enemies:
		var damage_multiplier := 1.0
		if fired_ammo == "AP":
			damage_multiplier = 1.35 if target.ship_type in ["battleship", "battlecruiser", "dreadnought"] else 0.85
		else:
			damage_multiplier = 1.15 if target.ship_type in ["destroyer", "frigate", "corvette", "patrol_boat"] else 1.0
		target.take_damage(player.cannon_damage * damage_multiplier)
		if target.health <= 0.0:
			score += 100

func _on_enemy_destroyed(enemy: Node3D) -> void:
	mission_destroyed += 1
	if locked_target == enemy:
		locked_target = null
	enemies.erase(enemy)
	enemy_fire_timers.erase(enemy.get_instance_id())
	enemy_torpedo_timers.erase(enemy.get_instance_id())
	enemy_airstrike_timers.erase(enemy.get_instance_id())
	enemy_missile_timers.erase(enemy.get_instance_id())
	if enemies.is_empty():
		if mission_destroyed < mission_total:
			_advance_mission_wave()
		else:
			battle_over = true
			status_label.text = "MISSION COMPLETE • %s • %d/%d" % [mission_era, mission_destroyed, mission_total]
	else:
		status_label.text = "TARGET DESTROYED • %d REMAINING • WAVE %d/%d" % [enemies.size(), mission_wave, MISSION_WAVES]

func _advance_mission_wave() -> void:
	var wave_generation := mission_generation
	battle_over = true
	status_label.text = "WAVE %d CLEARED • NEXT ENEMY FLEET INCOMING" % mission_wave
	await get_tree().create_timer(1.8).timeout
	if wave_generation != mission_generation or mission_destroyed >= mission_total:
		return
	mission_wave += 1
	var candidates: Array = []
	for profile in ship_catalog:
		if str(profile.get("era", "")) == mission_era and bool(profile.get("combat_capable", true)):
			candidates.append(profile)
	if candidates.is_empty():
		return
	battle_over = false
	for i in range(mini(5, candidates.size())):
		var candidate_index := 0 if mini(5, candidates.size()) == 1 else int(round(float(i) * float(candidates.size() - 1) / float(mini(5, candidates.size()) - 1)))
		var profile: Dictionary = candidates[candidate_index]
		var enemy := ShipScript.new()
		enemy.is_player = false
		enemy.ship_name = str(profile["name"])
		enemy.set_meta("catalog_id", str(profile["id"]))
		enemy.position = Vector3(-46.0 + i * 23.0, 0, -72.0 - (i % 2) * 24.0)
		enemy.rotation.y = PI
		enemy.max_health = float(profile["health"]) * (1.0 + float(mission_wave - 1) * 0.12)
		enemy.health = enemy.max_health
		enemy.move_speed = float(profile["speed"])
		enemy.cannon_damage = float(profile["cannon_damage"]) * (1.0 + float(mission_wave - 1) * 0.08)
		enemy.torpedo_damage = float(profile["torpedo_damage"])
		enemy.destroyed.connect(_on_enemy_destroyed)
		add_child(enemy)
		enemy.set_ship_type(str(profile["role"]), str(profile["era"]))
		enemies.append(enemy)
		var key: int = enemy.get_instance_id()
		enemy_fire_timers[key] = 1.2 + float(i) * 0.6
		enemy_torpedo_timers[key] = 4.5 + float(i)
		if enemy.ship_type == "missile_destroyer":
			enemy_missile_timers[key] = 7.0 + float(i)
		if enemy.ship_type in ["aircraft_carrier", "amphibious_assault"]:
			enemy_airstrike_timers[key] = 8.0 + float(i)
	status_label.text = "%s CAMPAIGN • WAVE %d/%d • %d HOSTILES" % [mission_era, mission_wave, MISSION_WAVES, enemies.size()]

func _update_hud() -> void:
	if is_instance_valid(player):
		hud.text = "%s | HULL %d%% | %s W%d/%d | %d/%d | SCORE %04d" % [player.ship_name, int(player.health), mission_era, mission_wave, MISSION_WAVES, mission_destroyed, mission_total, score]
		throttle_label.text = "ENGINE: " + _throttle_name() + "\nSPEED: %d kn" % roundi(absf(ship_speed) * 1.94)
		ammo_button.disabled = battle_over or not selected_ship_combat_capable
		scope_button.disabled = battle_over
		scope_button.text = "EXIT BINOCULAR" if scope_active else "BINOCULAR VIEW"
		spread_button.disabled = battle_over or not selected_ship_combat_capable
		spread_button.text = "TORPEDO: WIDE" if torpedo_spread_wide else "TORPEDO: NARROW"
		repair_button.disabled = battle_over or repair_cooldown > 0.0 or not selected_ship_combat_capable
		repair_button.text = "REPAIR %ds" % int(ceil(repair_cooldown)) if repair_cooldown > 0.0 else "DAMAGE CONTROL"
		fire_button.disabled = fire_cooldown > 0.0 or battle_over or not selected_ship_combat_capable
		torpedo_button.disabled = torpedo_cooldown > 0.0 or battle_over or not selected_ship_combat_capable
		airstrike_button.disabled = airstrike_cooldown > 0.0 or battle_over or not selected_ship_combat_capable or not _selected_ship_can_launch_aircraft()
		dive_button.disabled = battle_over or player.ship_type != "submarine"
		sonar_button.disabled = battle_over or sonar_cooldown > 0.0 or player.ship_type != "submarine" or not selected_ship_combat_capable
		defense_button.disabled = battle_over or defense_cooldown > 0.0 or not selected_ship_combat_capable or not _selected_ship_can_defend()
		defense_button.text = "AA ACTIVE %ds" % int(ceil(defense_time_left)) if defense_time_left > 0.0 else "AA DEFENSE"
		target_lock_button.disabled = battle_over or enemies.is_empty()
		target_lock_button.text = "LOCK: %s" % locked_target.ship_name if is_instance_valid(locked_target) else "LOCK TARGET"
		missile_button.disabled = battle_over or missile_cooldown > 0.0 or not selected_ship_combat_capable or not _selected_ship_can_launch_missiles()
		radar_button.disabled = battle_over or radar_cooldown > 0.0
		radar_button.text = "RADAR %ds" % int(ceil(radar_cooldown)) if radar_cooldown > 0.0 else "RADAR SCAN"
		medical_button.text = "MEDIC SUPPORT: ON" if medical_support_enabled else "MEDIC SUPPORT: OFF"
		medical_status_label.text = "FIELD HOSPITAL • REPAIR ACTIVE" if is_instance_valid(medical_support) else ("FIELD HOSPITAL • STANDBY" if medical_support_enabled else "SUPPORT DISABLED")
		if player.ship_type == "submarine":
			dive_button.text = "SURFACE" if player.is_submerged else "DIVE"
		else:
			dive_button.text = "SUBMARINE ONLY"

func fire_torpedo() -> void:
	if not selected_ship_combat_capable:
		return
	if battle_over or torpedo_cooldown > 0.0:
		return
	torpedo_cooldown = 8.0
	var fan_angle: float = 0.30 if torpedo_spread_wide else 0.11
	var forward: Vector3 = -player.global_transform.basis.z
	for tube_index in range(3):
		var spread_step: float = float(tube_index - 1)
		var launch_direction: Vector3 = Basis(Vector3.UP, fan_angle * spread_step) * forward
		var torpedo := TorpedoScript.new()
		torpedo.position = player.global_position + forward * 8.0 + player.global_transform.basis.x * spread_step * 1.5 + Vector3(0, 0.3, 0)
		torpedo.direction = launch_direction.normalized()
		torpedo.fired_by_player = true
		torpedo.hit.connect(_on_torpedo_hit)
		add_child(torpedo)
		shells.append(torpedo)
	status_label.text = "THREE-TUBE TORPEDO SALVO • %s SPREAD" % ("WIDE" if torpedo_spread_wide else "NARROW")

func _toggle_torpedo_spread() -> void:
	torpedo_spread_wide = not torpedo_spread_wide
	spread_button.text = "TORPEDO: WIDE" if torpedo_spread_wide else "TORPEDO: NARROW"
	status_label.text = "TORPEDO FAN SET • %s" % ("WIDE" if torpedo_spread_wide else "NARROW")

func _toggle_scope() -> void:
	if scope_active:
		scope_active = false
		camera.fov = normal_camera_fov
		camera_zoom = normal_camera_zoom
		scope_reticle.visible = false
	else:
		normal_camera_fov = camera.fov
		normal_camera_zoom = camera_zoom
		scope_active = true
		camera.fov = 38.0
		camera_zoom = minf(camera_zoom, 12.0)
		scope_reticle.visible = true
	scope_button.text = "EXIT BINOCULAR" if scope_active else "BINOCULAR VIEW"
	status_label.text = "BINOCULAR AIM • 2.0X OPTICAL VIEW" if scope_active else "CHASE CAMERA RESTORED"

func _on_torpedo_hit(target: Node3D) -> void:
	if not is_instance_valid(target):
		return
	_spawn_explosion(target.global_position + Vector3.UP * 0.5, Color(0.95, 0.78, 0.28))
	if target in enemies:
		target.take_damage(player.torpedo_damage)
		if target.health <= 0.0:
			score += 150

func _on_enemy_airstrike_hit(target: Node3D, damage: float) -> void:
	if not is_instance_valid(target) or target != player:
		return
	_spawn_explosion(target.global_position + Vector3.UP * 1.8, Color(1.0, 0.52, 0.16))
	var incoming_multiplier := 0.25 if defense_time_left > 0.0 else 1.0
	player.take_damage(damage * incoming_multiplier)
	if player.health <= 0.0:
		battle_over = true
		status_label.text = "SHIP LOST • ENEMY AIRSTRIKE • TAP FIRE TO RESTART"

func _on_enemy_torpedo_hit(target: Node3D, damage: float) -> void:
	if not is_instance_valid(target) or target != player:
		return
	_spawn_explosion(target.global_position + Vector3.UP * 0.5, Color(1.0, 0.35, 0.12))
	# Submerging helps evade surface-launched torpedoes, but does not grant immunity.
	var torpedo_multiplier := 0.5 if player.is_submerged else 1.0
	if defense_time_left > 0.0:
		torpedo_multiplier *= 0.7
	player.take_damage(damage * torpedo_multiplier)
	if player.health <= 0.0:
		battle_over = true
		status_label.text = "SHIP LOST • TORPEDO IMPACT • TAP FIRE TO RESTART"

func _spawn_explosion(at: Vector3, tint: Color) -> void:
	var blast := ExplosionScript.new()
	blast.tint = tint
	blast.global_position = at
	add_child(blast)
	shells.append(blast)


func _toggle_medical_support() -> void:
	medical_support_enabled = not medical_support_enabled
	_refresh_medical_support()
	status_label.text = "HOSPITAL SHIP SUPPORT REQUESTED" if medical_support_enabled else "HOSPITAL SHIP SUPPORT WITHDRAWN"

func _refresh_medical_support() -> void:
	if is_instance_valid(medical_support):
		medical_support.queue_free()
		medical_support = null
	if not medical_support_enabled or not is_instance_valid(player):
		return
	medical_support = MedicalSupportScript.new()
	medical_support.configure(player, player_max_health)
	medical_support.healed.connect(_on_medical_support_healed)
	add_child(medical_support)

func _on_medical_support_healed(amount: float, current_health: float, maximum_health: float) -> void:
	if is_instance_valid(medical_status_label):
		medical_status_label.text = "MEDIC +%d HP • %d/%d" % [roundi(amount), roundi(current_health), roundi(maximum_health)]

func sonar_ping() -> void:
	if battle_over or sonar_cooldown > 0.0 or player.ship_type != "submarine":
		return
	sonar_cooldown = 12.0
	var contacts: Array[String] = []
	var nearest_name := ""
	var nearest_distance := 999999.0
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		var distance := player.global_position.distance_to(enemy.global_position)
		if distance <= 180.0:
			contacts.append("%s %dm" % [enemy.ship_name, int(distance)])
			if distance < nearest_distance:
				nearest_distance = distance
				nearest_name = enemy.ship_name
	if contacts.is_empty():
		status_label.text = "SONAR PING: NO CONTACTS WITHIN 180m"
	else:
		status_label.text = "SONAR: %d CONTACT(S) • NEAREST %s / %dm" % [contacts.size(), nearest_name, int(nearest_distance)]
	var pulse := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.25
	ring.outer_radius = 0.4
	pulse.mesh = ring
	var sonar_material := StandardMaterial3D.new()
	sonar_material.albedo_color = Color(0.15, 0.85, 1.0, 0.75)
	sonar_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sonar_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pulse.material_override = sonar_material
	pulse.position = player.global_position + Vector3.UP * 0.1
	add_child(pulse)
	var pulse_tween := create_tween()
	pulse_tween.set_parallel(true)
	pulse_tween.tween_property(pulse, "scale", Vector3(180, 1, 180), 1.2)
	pulse_tween.tween_property(sonar_material, "albedo_color:a", 0.0, 1.2)
	pulse_tween.set_parallel(false)
	pulse_tween.tween_callback(pulse.queue_free)

func toggle_submarine_dive() -> void:
	if battle_over or player.ship_type != "submarine":
		return
	player.set_submerged(not player.is_submerged)
	status_label.text = "SUBMERGED • INCOMING CANNON DAMAGE REDUCED" if player.is_submerged else "SUBMARINE AT SURFACE"

func _selected_ship_can_defend() -> bool:
	if ship_catalog.is_empty():
		return false
	var role := str(ship_catalog[selected_ship_index].get("role", ""))
	return role in ["destroyer", "frigate", "cruiser", "missile_destroyer", "aircraft_carrier", "amphibious_assault"]

func activate_defense() -> void:
	if battle_over or defense_cooldown > 0.0 or not _selected_ship_can_defend():
		return
	defense_cooldown = 22.0
	defense_time_left = 6.0
	status_label.text = "AIR DEFENSE ACTIVE • INCOMING WEAPON DAMAGE REDUCED"

func _selected_ship_can_launch_aircraft() -> bool:
	if ship_catalog.is_empty():
		return false
	var profile: Dictionary = ship_catalog[selected_ship_index]
	return str(profile.get("role", "")) in ["aircraft_carrier", "amphibious_assault"]

func launch_airstrike() -> void:
	if not selected_ship_combat_capable:
		return
	if battle_over or airstrike_cooldown > 0.0 or enemies.is_empty() or not _selected_ship_can_launch_aircraft():
		return
	var target: Node3D = enemies[0]
	var nearest := player.global_position.distance_to(target.global_position)
	for enemy in enemies:
		var distance := player.global_position.distance_to(enemy.global_position)
		if distance < nearest:
			nearest = distance
			target = enemy
	var aircraft := AircraftScript.new()
	aircraft.target = target
	aircraft.damage = 45.0
	aircraft.global_position = player.global_position + Vector3(0, 10, 8)
	aircraft.strike_hit.connect(_on_airstrike_hit)
	add_child(aircraft)
	shells.append(aircraft)
	airstrike_cooldown = 18.0

func _on_airstrike_hit(target: Node3D) -> void:
	if not is_instance_valid(target) or target not in enemies:
		return
	_spawn_explosion(target.global_position + Vector3.UP * 1.5, Color(1.0, 0.68, 0.18))
	target.take_damage(45.0)
	if target.health <= 0.0:
		score += 175


func radar_scan() -> void:
	if battle_over or radar_cooldown > 0.0:
		return
	radar_cooldown = 8.0
	radar_contacts = 0
	var nearest_name := ""
	var nearest_distance := 999999.0
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		var distance := player.global_position.distance_to(enemy.global_position)
		if distance <= 250.0:
			radar_contacts += 1
			if distance < nearest_distance:
				nearest_distance = distance
				nearest_name = enemy.ship_name
	if radar_contacts == 0:
		status_label.text = "RADAR: NO CONTACTS WITHIN 250m"
	else:
		status_label.text = "RADAR: %d CONTACT(S) • NEAREST %s / %dm" % [radar_contacts, nearest_name, int(nearest_distance)]

func _update_point_defense() -> void:
	var has_ciws := _selected_ship_has_ciws()
	var intercept_range := 32.0 if defense_time_left > 0.0 else 20.0
	if not has_ciws and defense_time_left <= 0.0:
		return
	for projectile in shells.duplicate():
		if not is_instance_valid(projectile) or not (projectile is MissileScript):
			continue
		if projectile.fired_by_player:
			continue
		if ciws_cooldown <= 0.0 and player.global_position.distance_to(projectile.global_position) <= intercept_range:
			projectile.queue_free()
			shells.erase(projectile)
			intercepted_missiles += 1
			ciws_cooldown = 1.2
			status_label.text = "CIWS INTERCEPTED HOSTILE MISSILE • %d" % intercepted_missiles

func _selected_ship_has_ciws() -> bool:
	if ship_catalog.is_empty():
		return false
	var role := str(ship_catalog[selected_ship_index].get("role", ""))
	return role in ["destroyer", "frigate", "cruiser", "missile_destroyer"]

func _update_radar_display() -> void:
	if not is_instance_valid(radar_display) or not is_instance_valid(player):
		return
	var blips: Array[Vector2] = []
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		var offset: Vector3 = enemy.global_position - player.global_position
		if enemy.ship_type == "submarine" and enemy.is_submerged:
			continue
		if Vector2(offset.x, offset.z).length() <= 250.0:
			blips.append(Vector2(offset.x / 250.0, offset.z / 250.0))
	radar_display.set_contacts(blips)

func _update_threat_warning() -> void:
	if not is_instance_valid(threat_warning_label) or not is_instance_valid(player):
		return
	var nearest_distance := 999999.0
	for projectile in shells:
		if not is_instance_valid(projectile) or not (projectile is MissileScript):
			continue
		if projectile.fired_by_player:
			continue
		var distance := player.global_position.distance_to(projectile.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
	if nearest_distance <= 90.0:
		threat_warning_label.text = "INCOMING MISSILE • %dm" % int(nearest_distance)
		threat_warning_label.visible = true
	else:
		threat_warning_label.text = ""
		threat_warning_label.visible = false

func _selected_ship_can_launch_missiles() -> bool:
	if ship_catalog.is_empty():
		return false
	return str(ship_catalog[selected_ship_index].get("role", "")) == "missile_destroyer"

func fire_guided_missile() -> void:
	if not selected_ship_combat_capable:
		return
	if battle_over or missile_cooldown > 0.0 or enemies.is_empty() or not _selected_ship_can_launch_missiles():
		return
	var target: Node3D = locked_target if is_instance_valid(locked_target) else _get_nearest_enemy(220.0)
	if not is_instance_valid(target):
		status_label.text = "MISSILE: NO TARGET IN RANGE"
		return
	var missile := MissileScript.new()
	missile.target = target
	missile.fired_by_player = true
	missile.damage = 48.0
	missile.global_position = player.global_position + Vector3.UP * 5.0
	missile.hit.connect(_on_player_missile_hit)
	add_child(missile)
	shells.append(missile)
	missile_cooldown = 14.0
	status_label.text = "GUIDED MISSILE LAUNCHED • %s" % target.ship_name

func _on_player_missile_hit(target: Node3D) -> void:
	if not is_instance_valid(target) or target not in enemies:
		return
	_spawn_explosion(target.global_position + Vector3.UP * 2.0, Color(0.25, 0.85, 1.0))
	target.take_damage(48.0)
	if target.health <= 0.0:
		score += 200

func _on_enemy_missile_hit(target: Node3D) -> void:
	if not is_instance_valid(target) or target != player:
		return
	_spawn_explosion(target.global_position + Vector3.UP * 2.0, Color(1.0, 0.25, 0.12))
	var damage_multiplier := 0.25 if defense_time_left > 0.0 else 1.0
	player.take_damage(26.0 * damage_multiplier)
	if player.health <= 0.0:
		battle_over = true
		status_label.text = "SHIP LOST • GUIDED MISSILE IMPACT"
