extends RefCounted
class_name ShipComponents

const DARK := Color(0.07, 0.10, 0.12)
const MID := Color(0.22, 0.29, 0.31)
const LIGHT := Color(0.43, 0.47, 0.45)
const DECK := Color(0.16, 0.20, 0.21)
const RADAR := Color(0.20, 0.34, 0.29)
const YELLOW := Color(0.78, 0.65, 0.28)

static func build(parent: Node3D, role: String, era: String, player_owned: bool, vessel_name: String = "") -> StandardMaterial3D:
	var color := Color(0.16, 0.24, 0.30) if player_owned else Color(0.10, 0.19, 0.22)
	if era == "WWI":
		color = Color(0.32, 0.35, 0.33) if player_owned else Color(0.27, 0.30, 0.29)
	elif era == "MODERN":
		color = Color(0.19, 0.30, 0.35) if player_owned else Color(0.13, 0.22, 0.27)
	# Medical identification takes priority over the era camouflage palette.
	if role == "hospital_ship":
		color = Color(0.90, 0.93, 0.94)
	var hull_mat := _mat(color, 0.62, 0.42)
	var size := _dimensions(role)
	_hull(parent, size, hull_mat, era)
	_deck(parent, size, era)
	# USS Johnston has a dedicated Fletcher-class bridge/funnel/mast assembly;
	# skip the generic superstructure to avoid rendering duplicate fittings.
	if vessel_name != "USS Johnston (DD-557)":
		_bridge(parent, role, era)
	_role(parent, role, era, vessel_name)
	_life_gear(parent, size)
	_navigation_lights(parent, size)
	_surface_detail(parent, size, era, role)
	return hull_mat

static func _dimensions(role: String) -> Vector3:
	match role:
		"hospital_ship": return Vector3(5.0, 1.7, 19.0)
		"aircraft_carrier": return Vector3(6.2, 1.8, 23.0)
		"amphibious_assault": return Vector3(5.8, 1.7, 20.0)
		"battleship", "dreadnought": return Vector3(5.8, 2.0, 19.0)
		"battlecruiser": return Vector3(5.0, 1.8, 18.0)
		"cruiser": return Vector3(4.5, 1.6, 16.0)
		"submarine": return Vector3(2.7, 1.5, 15.0)
		"destroyer", "missile_destroyer": return Vector3(3.7, 1.4, 14.0)
		"frigate": return Vector3(3.4, 1.3, 13.0)
		"corvette": return Vector3(3.0, 1.2, 10.5)
		"patrol_boat": return Vector3(2.4, 1.0, 8.0)
		_: return Vector3(4.0, 1.4, 13.0)

static func _hull(parent: Node3D, s: Vector3, mat: Material, era: String) -> void:
	# A tapered multi-ring hull replaces the old stack of rectangular blocks.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stations := 12
	var sides := 16
	for station in range(stations):
		var t := float(station) / float(stations - 1)
		var z := lerpf(-s.z * 0.5, s.z * 0.5, t)
		# A pointed bow and fuller transom stern create a more ship-like waterline.
		var bow_profile := clampf(t / 0.22, 0.14, 1.0)
		var stern_profile := lerpf(1.0, 0.78, clampf((t - 0.82) / 0.18, 0.0, 1.0))
		var midship_fullness := lerpf(0.72, 1.0, pow(maxf(0.0, sin(PI * t)), 0.35))
		var beam := bow_profile * stern_profile * midship_fullness
		var depth := lerpf(0.62, 1.0, pow(maxf(0.0, sin(PI * t)), 0.45))
		for side in range(sides):
			var angle := TAU * float(side) / float(sides)
			var x := sin(angle) * s.x * 0.5 * beam
			var y := 0.12 - cos(angle) * s.y * 0.48 * depth
			surface.add_vertex(Vector3(x, y, z))
	for station in range(stations - 1):
		for side in range(sides):
			var a := station * sides + side
			var b := station * sides + (side + 1) % sides
			var c := (station + 1) * sides + side
			var d := (station + 1) * sides + (side + 1) % sides
			surface.add_index(a)
			surface.add_index(c)
			surface.add_index(b)
			surface.add_index(b)
			surface.add_index(c)
			surface.add_index(d)
	surface.generate_normals()
	var hull_instance := MeshInstance3D.new()
	hull_instance.name = "TaperedHull"
	hull_instance.mesh = surface.commit()
	hull_instance.material_override = mat
	hull_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(hull_instance)
	# Raised deck, bow bulwark and stern transom retain recognizable ship silhouettes.
	_box(parent, Vector3(s.x * 0.88, 0.12, s.z * 0.82), Vector3(0, 0.86, 0), _mat(DECK))
	_box(parent, Vector3(s.x * 0.76, 0.06, s.z * 0.72), Vector3(0, 0.94, 0), _mat(_deck_color(era)))
	_box(parent, Vector3(s.x * 0.48, 0.18, 1.0), Vector3(0, 0.10, -s.z * 0.47), _mat(MID))
	_box(parent, Vector3(s.x * 0.68, 0.22, 0.45), Vector3(0, 0.05, s.z * 0.48), _mat(DARK))
	for side in [-1.0, 1.0]:
		_box(parent, Vector3(0.07, 0.22, s.z * 0.76), Vector3(side * s.x * 0.47, 0.36, 0), _mat(Color(0.30, 0.34, 0.33)))

static func _deck(parent: Node3D, s: Vector3, era: String) -> void:
	_box(parent, Vector3(s.x * 0.68, 0.10, s.z * 0.62), Vector3(0, 1.0, 0), _mat(_deck_color(era), 0.18, 0.78))
	# Raised fore and aft deck sections break up the long flat silhouette.
	_box(parent, Vector3(s.x * 0.58, 0.10, s.z * 0.16), Vector3(0, 1.10, -s.z * 0.34), _mat(_deck_color(era), 0.22, 0.72))
	_box(parent, Vector3(s.x * 0.46, 0.12, s.z * 0.10), Vector3(0, 1.12, s.z * 0.34), _mat(DECK, 0.22, 0.74))
	for side in [-1.0, 1.0]:
		# Slim bulwarks with repeated stanchions read as ship railings at battle camera distance.
		_box(parent, Vector3(0.055, 0.22, s.z * 0.72), Vector3(side * s.x * 0.43, 1.04, 0), _mat(LIGHT))
		_box(parent, Vector3(0.045, 0.045, s.z * 0.72), Vector3(side * s.x * 0.43, 1.19, 0), _mat(LIGHT))
		for index in range(17):
			var z := -s.z * 0.34 + float(index) * s.z * 0.68 / 16.0
			_box(parent, Vector3(0.035, 0.25, 0.035), Vector3(side * s.x * 0.43, 1.15, z), _mat(MID))
	# Repeated deck access hatches and mooring fittings add scale cues.
	for index in range(6):
		var z := -s.z * 0.30 + float(index) * s.z * 0.12
		_box(parent, Vector3(s.x * 0.22, 0.025, 0.32), Vector3(0, 1.065, z), _mat(DARK))
		for side in [-1.0, 1.0]:
			_box(parent, Vector3(0.16, 0.12, 0.16), Vector3(side * s.x * 0.34, 1.12, z), _mat(LIGHT))

static func _bridge(parent: Node3D, role: String, era: String) -> void:
	var width := 2.1
	var length := 2.8
	if role in ["aircraft_carrier", "amphibious_assault"]:
		width = 1.7
		length = 2.4
	if role == "submarine":
		width = 1.0
		length = 1.6
	_box(parent, Vector3(width, 1.3, length), Vector3(0, 1.75, 1.1), _mat(LIGHT))
	_box(parent, Vector3(width * 0.82, 0.7, length * 0.68), Vector3(0, 2.65, 1.05), _mat(MID))
	_box(parent, Vector3(width * 0.65, 0.12, length * 0.55), Vector3(0, 3.05, 1.05), _mat(DECK))
	_windows(parent, width, Vector3(0, 2.48, 1.05))
	# Narrow bridge side windows and external bridge wing platforms.
	for side in [-1.0, 1.0]:
		for index in range(3):
			_box(parent, Vector3(0.045, 0.16, 0.22), Vector3(side * width * 0.51, 2.48, 0.42 + float(index) * 0.48), _mat(Color(0.07, 0.16, 0.20), 0.28, 0.2))
		_box(parent, Vector3(0.62, 0.10, 0.55), Vector3(side * (width * 0.5 + 0.28), 2.18, 1.12), _mat(DECK))
	if era == "WWI":
		_funnel(parent, Vector3(0, 1.5, -1.9), 2.0, 0.65)
		_mast(parent, Vector3(0, 3.2, 1.1), 3.2, false)
	elif era == "WWII":
		_funnel(parent, Vector3(0, 1.5, -2.0), 2.3, 0.72)
		_mast(parent, Vector3(0, 3.2, 1.0), 3.5, true)
	else:
		_mast(parent, Vector3(0, 3.0, 1.0), 3.0, true)
		_radar(parent, Vector3(0, 4.8, 1.0), 1.1)
		_sensor(parent, Vector3(0, 3.4, -1.0))

static func _role(parent: Node3D, role: String, era: String, vessel_name: String = "") -> void:
	if vessel_name == "USS Johnston (DD-557)":
		_johnston_dd557(parent)
		return
	match role:
		"hospital_ship": _hospital_ship(parent)
		"aircraft_carrier": _carrier(parent)
		"amphibious_assault": _amphibious(parent)
		"submarine": _submarine(parent, era)
		"battleship", "dreadnought": _battleship(parent, era)
		"battlecruiser": _battlecruiser(parent)
		"cruiser": _cruiser(parent, era)
		"destroyer": _destroyer(parent)
		"missile_destroyer": _missile_destroyer(parent)
		"frigate": _frigate(parent)
		"corvette": _corvette(parent)
		"patrol_boat": _patrol(parent)
		_: _destroyer(parent)

static func _hospital_ship(parent: Node3D) -> void:
	# White medical superstructure and red-cross markings distinguish the protected vessel.
	_box(parent, Vector3(3.4, 0.65, 8.2), Vector3(0, 1.35, 0.0), _mat(Color(0.88, 0.92, 0.93), 0.18, 0.7))
	_box(parent, Vector3(2.6, 1.35, 2.8), Vector3(0, 2.15, 1.0), _mat(Color(0.91, 0.94, 0.94), 0.12, 0.62))
	_box(parent, Vector3(2.0, 0.7, 1.9), Vector3(0, 3.12, 1.0), _mat(Color(0.95, 0.96, 0.94), 0.1, 0.55))
	for side in [-1.0, 1.0]:
		_box(parent, Vector3(0.08, 0.95, 1.05), Vector3(side * 1.34, 2.55, 1.0), _mat(Color(0.96, 0.94, 0.91)))
		_box(parent, Vector3(0.12, 0.18, 0.78), Vector3(side * 1.40, 2.55, 1.0), _mat(Color(0.82, 0.08, 0.12)))
		_box(parent, Vector3(0.12, 0.64, 0.18), Vector3(side * 1.40, 2.55, 1.0), _mat(Color(0.82, 0.08, 0.12)))
	_box(parent, Vector3(0.95, 0.08, 0.08), Vector3(0, 4.1, 1.0), _mat(Color(0.86, 0.12, 0.14)))
	_box(parent, Vector3(0.08, 0.62, 0.08), Vector3(0, 4.1, 1.0), _mat(Color(0.86, 0.12, 0.14)))
	for index in range(4):
		_box(parent, Vector3(0.75, 0.42, 0.8), Vector3(-1.35 + float(index) * 0.9, 1.45, -3.6), _mat(Color(0.72, 0.79, 0.80)))
	_box(parent, Vector3(2.2, 0.05, 0.10), Vector3(0, 1.12, -6.0), _mat(Color(0.82, 0.08, 0.12)))

static func _carrier(parent: Node3D) -> void:
	_box(parent, Vector3(5.0, 0.38, 20.0), Vector3(0, 2.25, -0.4), _mat(LIGHT))
	_box(parent, Vector3(4.6, 0.08, 19.2), Vector3(0, 2.48, -0.4), _mat(DECK))
	_box(parent, Vector3(1.3, 2.4, 2.5), Vector3(2.0, 3.5, 3.5), _mat(MID))
	_box(parent, Vector3(1.0, 0.4, 2.0), Vector3(2.0, 4.9, 3.5), _mat(LIGHT))
	_radar(parent, Vector3(2.0, 5.2, 3.5), 0.8)
	_windows(parent, 1.2, Vector3(2.0, 4.1, 3.5))
	for lane in [-1.5, 1.5]:
		_box(parent, Vector3(0.07, 0.03, 17.0), Vector3(lane, 2.55, -0.8), _mat(Color(0.86, 0.84, 0.72)))
	for mark in range(7):
		_box(parent, Vector3(3.8, 0.025, 0.06), Vector3(0, 2.56, -8.0 + float(mark) * 2.4), _mat(Color(0.72, 0.75, 0.72)))
	# Flight-deck elevator seams, catapult tracks and landing-area boundary.
	for side in [-1.0, 1.0]:
		_box(parent, Vector3(0.045, 0.035, 3.8), Vector3(side * 1.78, 2.57, -6.2), _mat(Color(0.12, 0.15, 0.16)))
		_box(parent, Vector3(0.10, 0.035, 6.0), Vector3(side * 0.72, 2.57, -5.4), _mat(Color(0.65, 0.68, 0.64)))
	_box(parent, Vector3(4.2, 0.035, 0.08), Vector3(0, 2.57, 4.8), _mat(Color(0.82, 0.82, 0.75)))
	_box(parent, Vector3(0.08, 0.035, 5.0), Vector3(0, 2.57, 5.6), _mat(Color(0.82, 0.82, 0.75)))
	_aircraft(parent, Vector3(-1.1, 2.62, -4.0), 0.75)
	_aircraft(parent, Vector3(0.6, 2.62, 1.0), 0.75)
	_aircraft(parent, Vector3(-1.0, 2.62, 6.0), 0.75)
	_gun_line(parent, [-8.0, -3.0, 3.0, 8.0], 2.8)

static func _amphibious(parent: Node3D) -> void:
	_box(parent, Vector3(4.8, 0.34, 17.0), Vector3(0, 2.1, -0.3), _mat(LIGHT))
	_box(parent, Vector3(4.4, 0.07, 16.5), Vector3(0, 2.31, -0.3), _mat(DECK))
	_box(parent, Vector3(1.5, 2.0, 2.6), Vector3(1.5, 3.2, 3.4), _mat(MID))
	_radar(parent, Vector3(1.5, 4.6, 3.4), 0.75)
	_aircraft(parent, Vector3(-1.0, 2.45, -4.0), 0.65)
	_aircraft(parent, Vector3(0.2, 2.45, 1.0), 0.65)
	_landing_marks(parent, 4.0, 12.0)
	_gun_line(parent, [-7.0, 0.0, 7.0], 2.5)

static func _submarine(parent: Node3D, era: String) -> void:
	_cylinder(parent, 1.15, 1.15, 12.0, Vector3(0, 0.15, 0), _mat(DARK), PI / 2.0)
	_cylinder(parent, 0.95, 1.0, 10.0, Vector3(0, 0.2, 0), _mat(MID), PI / 2.0)
	_box(parent, Vector3(1.2, 1.0, 2.0), Vector3(0, 1.25, 0), _mat(LIGHT))
	_box(parent, Vector3(0.14, 1.3, 1.6), Vector3(0, 2.2, 0.1), _mat(DARK))
	_box(parent, Vector3(0.12, 1.2, 1.8), Vector3(0, 1.1, 5.5), _mat(MID))
	for side in [-1.0, 1.0]:
		_box(parent, Vector3(1.0, 0.12, 0.7), Vector3(side, 0.1, 5.8), _mat(DARK))
		_box(parent, Vector3(0.12, 0.75, 1.8), Vector3(side, 0.0, -5.3), _mat(MID))
	_periscope(parent, Vector3(0, 2.8, 0.2))
	if era == "MODERN":
		_sensor(parent, Vector3(0, 2.5, -0.2))
		_sonar_dome(parent, Vector3(0, -0.25, -6.0))

static func _battleship(parent: Node3D, era: String) -> void:
	_turret(parent, Vector3(0, 1.35, -6.2), 1.0, 3, 3.6)
	_turret(parent, Vector3(0, 1.35, -2.5), 1.0, 3, 3.4)
	_turret(parent, Vector3(0, 1.35, 5.6), 1.0, 3, 3.6)
	_secondary(parent, [-5.0, -1.0, 3.0, 7.0], 2.35)
	_rangefinder(parent, Vector3(0, 4.2, 1.0))
	if era == "WWI":
		_funnel(parent, Vector3(0, 2.0, -1.2), 2.8, 0.75)
		_funnel(parent, Vector3(0, 2.0, -3.8), 2.5, 0.7)
	else:
		_funnel(parent, Vector3(0, 2.0, -2.0), 2.2, 0.65)
	_mast(parent, Vector3(0, 4.5, 1.0), 3.8, true)
	_armor(parent, 5.5, 17.0)

static func _battlecruiser(parent: Node3D) -> void:
	_turret(parent, Vector3(0, 1.3, -5.8), 0.85, 2, 3.2)
	_turret(parent, Vector3(0, 1.3, -1.8), 0.85, 2, 3.2)
	_turret(parent, Vector3(0, 1.3, 5.4), 0.85, 2, 3.2)
	_funnel(parent, Vector3(0, 2.0, -2.0), 2.6, 0.7)
	_funnel(parent, Vector3(0, 2.0, -4.2), 2.2, 0.62)
	_mast(parent, Vector3(0, 4.0, 1.0), 3.2, true)
	_secondary(parent, [-4.0, 1.0, 6.0], 2.1)

static func _cruiser(parent: Node3D, era: String) -> void:
	_turret(parent, Vector3(0, 1.3, -5.0), 0.75, 2, 2.8)
	_turret(parent, Vector3(0, 1.3, 4.8), 0.75, 2, 2.8)
	_funnel(parent, Vector3(0, 2.0, -2.4), 2.2, 0.6)
	_mast(parent, Vector3(0, 3.8, 1.2), 3.0, true)
	_secondary(parent, [-3.0, 0.0, 3.0], 1.8)
	if era == "MODERN":
		_vls(parent, Vector3(0, 1.25, -2.5), 8, 0.9)
		_radar(parent, Vector3(0, 5.0, 1.2), 0.9)

static func _destroyer(parent: Node3D) -> void:
	_turret(parent, Vector3(0, 1.2, -4.6), 0.58, 1, 2.5)
	_turret(parent, Vector3(0, 1.2, 4.2), 0.58, 1, 2.5)
	_funnel(parent, Vector3(0, 1.8, -1.5), 1.8, 0.48)
	_mast(parent, Vector3(0, 3.3, 1.0), 2.6, true)
	_torpedoes(parent, Vector3(0, 1.3, -0.2))
	_depth_charges(parent, 5.0)
	_gun_line(parent, [-3.0, 3.0], 2.1)


static func _johnston_dd557(parent: Node3D) -> void:
	# Fletcher-class USS Johnston: five single 5-inch mounts, twin funnels,
	# two quintuple torpedo banks, WWII mast/radar and light AA positions.
	var gun_positions := [-5.7, -3.0, 0.2, 3.45, 5.65]
	for index in range(gun_positions.size()):
		var z := float(gun_positions[index])
		var raised := 0.0
		if index == 1 or index == 3:
			raised = 0.34
		_johnston_5inch_mount(parent, Vector3(0, 1.18 + raised, z), index)
	# Twin funnels, stepped bridge and tripod-style foremast.
	_funnel(parent, Vector3(0, 1.65, -0.85), 2.05, 0.43)
	_funnel(parent, Vector3(0, 1.65, 1.05), 2.05, 0.43)
	_box(parent, Vector3(2.45, 0.72, 2.0), Vector3(0, 1.72, 1.65), _mat(MID))
	_box(parent, Vector3(2.05, 0.72, 1.45), Vector3(0, 2.42, 1.58), _mat(LIGHT))
	_box(parent, Vector3(1.72, 0.12, 1.2), Vector3(0, 2.84, 1.58), _mat(DECK))
	_windows(parent, 1.85, Vector3(0, 2.42, 1.58))
	_mast(parent, Vector3(0, 2.95, -0.05), 3.35, true)
	_radar(parent, Vector3(0, 5.95, -0.05), 0.72)
	_johnston_signal_details(parent)
	# Two quintuple 21-inch torpedo mounts, athwartships amidships.
	_johnston_torpedo_mount(parent, Vector3(0, 1.38, -1.95), -1.0)
	_johnston_torpedo_mount(parent, Vector3(0, 1.38, 2.95), 1.0)
	# Twin Bofors 40 mm mounts and single Oerlikon 20 mm positions.
	_johnston_aa_mount(parent, Vector3(-1.15, 1.45, -4.25), true, -1.0)
	_johnston_aa_mount(parent, Vector3(1.15, 1.45, 4.45), true, 1.0)
	_johnston_aa_mount(parent, Vector3(-1.22, 1.38, -2.75), false, -1.0)
	_johnston_aa_mount(parent, Vector3(1.22, 1.38, -0.75), false, -1.0)
	_johnston_aa_mount(parent, Vector3(-1.22, 1.38, 1.15), false, 1.0)
	_johnston_aa_mount(parent, Vector3(1.22, 1.38, 3.75), false, 1.0)
	# Stern depth-charge racks and K-gun throwers.
	for side in [-1.0, 1.0]:
		_box(parent, Vector3(0.58, 0.20, 1.15), Vector3(side * 1.18, 1.22, 5.55), _mat(DARK))
		for index in range(4):
			_cylinder(parent, 0.12, 0.14, 0.52, Vector3(side * 1.18, 1.42, 5.12 + float(index) * 0.28), _mat(MID))
		_box(parent, Vector3(0.42, 0.22, 0.65), Vector3(side * 1.25, 1.32, 3.95), _mat(MID))
	# Distinctive deck fittings, vents and lifeboats remain visible from overhead.
	for z in [-4.8, -3.8, -0.1, 0.9, 4.9]:
		_box(parent, Vector3(0.42, 0.08, 0.55), Vector3(0, 1.12, z), _mat(DECK))
	for side in [-1.0, 1.0]:
		for z in [-1.0, 0.0, 1.0]:
			_cylinder(parent, 0.07, 0.09, 0.18, Vector3(side * 1.48, 1.35, z), _mat(YELLOW))
	# Underwater running gear: twin shafts, four-blade propellers and a stern rudder.
	_johnston_underwater_gear(parent)
	# Hull-side anchor recesses and small service doors.
	for side in [-1.0, 1.0]:
		_box(parent, Vector3(0.08, 0.34, 0.52), Vector3(side * 1.73, 0.05, -5.95), _mat(DARK))
		_box(parent, Vector3(0.07, 0.24, 0.34), Vector3(side * 1.76, 0.30, 2.15), _mat(MID))
	_johnston_deck_finish(parent)
	_johnston_hull_finish(parent)

static func _johnston_signal_details(parent: Node3D) -> void:
	# Additional Fletcher-class bridge and mast fittings for close-up inspection.
	_box(parent, Vector3(1.45, 0.10, 0.12), Vector3(0, 5.15, -0.05), _mat(DARK))
	_box(parent, Vector3(0.10, 0.10, 1.10), Vector3(0, 5.15, -0.05), _mat(DARK))
	for side in [-1.0, 1.0]:
		var stay := _box(parent, Vector3(0.045, 2.35, 0.045), Vector3(side * 0.56, 4.25, -0.05), _mat(LIGHT))
		stay.rotation.z = side * -0.22
		_cylinder(parent, 0.09, 0.11, 0.18, Vector3(side * 0.72, 3.08, 1.58), _mat(DARK))
		_box(parent, Vector3(0.26, 0.18, 0.22), Vector3(side * 0.72, 3.22, 1.58), _mat(LIGHT))
	# Bridge wing signal lamps and deck-level capstan details.
	for side in [-1.0, 1.0]:
		_box(parent, Vector3(0.16, 0.14, 0.16), Vector3(side * 1.42, 2.34, 1.15), _mat(YELLOW))
		_cylinder(parent, 0.13, 0.16, 0.18, Vector3(side * 1.38, 1.12, -5.85), _mat(DARK))
		_cylinder(parent, 0.07, 0.09, 0.20, Vector3(side * 1.38, 1.28, -5.85), _mat(LIGHT))
	# Narrow bridge-side access ladders with evenly spaced metal rungs.
	var ladder_mat := _mat(Color(0.43, 0.49, 0.50), 0.78, 0.42)
	for side in [-1.0, 1.0]:
		for rail_offset in [-0.13, 0.13]:
			var ladder_rail := _box(parent, Vector3(0.035, 0.82, 0.035), Vector3(side * 1.13 + rail_offset, 2.05, 1.60), ladder_mat)
			ladder_rail.rotation.z = side * -0.08
		for rung in range(6):
			_box(parent, Vector3(0.30, 0.035, 0.045), Vector3(side * 1.13, 1.72 + float(rung) * 0.13, 1.60), ladder_mat)
	# Fletcher-class hull strakes, access plates and scupper openings for side-on inspection.
	var plate_mat := _mat(Color(0.12, 0.17, 0.19), 0.58, 0.72)
	var seam_mat := _mat(Color(0.34, 0.39, 0.39), 0.48, 0.78)
	for side in [-1.0, 1.0]:
		_box(parent, Vector3(0.035, 0.055, 10.8), Vector3(side * 1.72, 0.18, 0.0), plate_mat)
		_box(parent, Vector3(0.04, 0.045, 9.6), Vector3(side * 1.70, -0.18, 0.0), seam_mat)
		for plate_index in range(8):
			var plate_z := -5.0 + float(plate_index) * 1.42
			_box(parent, Vector3(0.045, 0.36, 0.025), Vector3(side * 1.73, 0.08, plate_z), seam_mat)
		for opening_index in range(9):
			var opening_z := -4.8 + float(opening_index) * 1.18
			_box(parent, Vector3(0.035, 0.07, 0.22), Vector3(side * 1.735, 0.52, opening_z), _mat(Color(0.025, 0.045, 0.052), 0.18, 0.9))
		# Small hull service covers and anchor hawse reinforcement.
		_box(parent, Vector3(0.045, 0.28, 0.42), Vector3(side * 1.74, 0.18, -5.55), plate_mat)
		_box(parent, Vector3(0.05, 0.16, 0.30), Vector3(side * 1.74, 0.20, 4.95), seam_mat)
	# Low-profile deck hatches and ventilation grilles around the machinery spaces.
	for z in [-1.25, -0.45, 0.55, 1.85, 4.85]:
		_box(parent, Vector3(0.72, 0.035, 0.42), Vector3(0, 1.13, z), _mat(DARK))
		for rib in range(4):
			_box(parent, Vector3(0.58, 0.025, 0.035), Vector3(0, 1.16, z - 0.14 + float(rib) * 0.09), _mat(LIGHT))

static func _johnston_underwater_gear(parent: Node3D) -> void:
	for side in [-1.0, 1.0]:
		_cylinder(parent, 0.075, 0.075, 2.15, Vector3(side * 0.78, -0.43, 4.75), _mat(DARK), PI / 2.0)
		# Shaft strut fairings brace each propeller shaft to the hull underside.
		var strut := _box(parent, Vector3(0.13, 0.56, 0.22), Vector3(side * 0.78, -0.17, 4.92), _mat(MID))
		strut.rotation.z = side * 0.20
		_cylinder(parent, 0.30, 0.34, 0.12, Vector3(side * 0.78, -0.43, 5.85), _mat(MID), PI / 2.0)
		_cylinder(parent, 0.12, 0.08, 0.20, Vector3(side * 0.78, -0.43, 6.02), _mat(LIGHT), PI / 2.0)
		for blade in range(4):
			var angle := TAU * float(blade) / 4.0
			var blade_part := _box(parent, Vector3(0.10, 0.42, 0.16), Vector3(side * 0.78 + cos(angle) * 0.20, -0.43 + sin(angle) * 0.20, 5.90), _mat(YELLOW))
			# BoxMesh length follows local Y; rotate it onto the radial direction from the hub.
			blade_part.rotation.z = angle - PI / 2.0
	# Reinforced rudder stock, balanced rudder blade and lower stern shoe.
	_cylinder(parent, 0.10, 0.10, 0.62, Vector3(0, -0.16, 6.30), _mat(LIGHT))
	_box(parent, Vector3(0.16, 1.10, 0.95), Vector3(0, -0.38, 6.35), _mat(DARK))
	_box(parent, Vector3(0.10, 0.82, 0.60), Vector3(0, -0.42, 6.92), _mat(MID))
	_box(parent, Vector3(0.22, 0.16, 0.38), Vector3(0, -0.82, 6.65), _mat(DARK))

static func _johnston_deck_finish(parent: Node3D) -> void:
	# Narrow non-slip walkways and transverse expansion seams on the Fletcher deck.
	var nonskid := _mat(Color(0.105, 0.135, 0.14), 0.24, 0.88)
	var seam := _mat(Color(0.34, 0.38, 0.37), 0.52, 0.7)
	for side in [-1.0, 1.0]:
		_box(parent, Vector3(0.30, 0.035, 7.8), Vector3(side * 1.43, 1.075, 0.05), nonskid)
		for z in [-5.0, -3.7, -2.4, -1.1, 0.2, 1.5, 2.8, 4.1, 5.2]:
			_box(parent, Vector3(0.28, 0.018, 0.035), Vector3(side * 1.43, 1.096, z), seam)
		# Mooring bitts at the forecastle and quarterdeck.
		for z in [-6.05, -5.55, 5.35, 5.85]:
			_cylinder(parent, 0.075, 0.09, 0.22, Vector3(side * 1.28, 1.18, z), _mat(DARK))
			_box(parent, Vector3(0.22, 0.055, 0.07), Vector3(side * 1.28, 1.30, z), _mat(LIGHT))
	# Two short anchor-chain runs lead from the hawse recesses to the windlass area.
	for side in [-1.0, 1.0]:
		for link in range(5):
			var chain := _cylinder(parent, 0.035, 0.035, 0.28, Vector3(side * 1.18, 1.10, -5.65 + float(link) * 0.30), _mat(DARK))
			chain.rotation.z = PI / 2.0
	_cylinder(parent, 0.18, 0.20, 0.20, Vector3(0, 1.17, -5.35), _mat(MID))
	_box(parent, Vector3(0.62, 0.10, 0.22), Vector3(0, 1.28, -5.35), _mat(LIGHT))
	# Removable safety rails around exposed deck edges, kept clear of weapons.
	var rail_mat := _mat(Color(0.48, 0.54, 0.55), 0.72, 0.38)
	for side in [-1.0, 1.0]:
		for segment in [[-6.0, -4.85], [-3.65, -2.35], [0.75, 2.15], [4.75, 5.95]]:
			var rail_start: float = segment[0]
			var rail_end: float = segment[1]
			var rail_length: float = rail_end - rail_start
			var rail_mid: float = (rail_start + rail_end) * 0.5
			for post_index in range(4):
				var post_z := rail_start + rail_length * float(post_index) / 3.0
				_cylinder(parent, 0.022, 0.022, 0.42, Vector3(side * 1.58, 1.31, post_z), rail_mat)
			_box(parent, Vector3(0.035, 0.035, rail_length), Vector3(side * 1.58, 1.52, rail_mid), rail_mat)
			_box(parent, Vector3(0.03, 0.03, rail_length), Vector3(side * 1.58, 1.39, rail_mid), rail_mat)

static func _johnston_hull_finish(parent: Node3D) -> void:
	# Twin bilge keels and reinforced side-shell access plates.
	var keel_mat := _mat(Color(0.055, 0.085, 0.095), 0.72, 0.62)
	var plate_mat := _mat(Color(0.25, 0.30, 0.31), 0.58, 0.74)
	for side in [-1.0, 1.0]:
		_box(parent, Vector3(0.10, 0.16, 8.4), Vector3(side * 1.18, -0.48, 0.05), keel_mat)
		for z in [-4.6, -3.2, -1.8, -0.4, 1.0, 2.4, 3.8, 5.0]:
			_box(parent, Vector3(0.045, 0.28, 0.42), Vector3(side * 1.75, 0.12, z), plate_mat)
			_box(parent, Vector3(0.025, 0.08, 0.16), Vector3(side * 1.78, 0.12, z), _mat(DARK))
	# Small transom reinforcement strip and centerline skeg detail.
	_box(parent, Vector3(0.16, 0.22, 0.72), Vector3(0, -0.42, 6.18), keel_mat)
	_box(parent, Vector3(0.08, 0.12, 0.55), Vector3(0, -0.50, 5.75), plate_mat)
	# Fletcher boot-topping and anti-corrosion bands, placed on both hull sides.
	var boot_top := _mat(Color(0.055, 0.105, 0.13), 0.38, 0.82)
	var oxide_red := _mat(Color(0.30, 0.105, 0.085), 0.48, 0.76)
	var upper_hull := _mat(Color(0.17, 0.22, 0.24), 0.62, 0.58)
	for side in [-1.0, 1.0]:
		_box(parent, Vector3(0.045, 0.11, 10.2), Vector3(side * 1.755, -0.30, 0.0), boot_top)
		_box(parent, Vector3(0.045, 0.07, 9.8), Vector3(side * 1.765, -0.43, 0.0), oxide_red)
		_box(parent, Vector3(0.04, 0.16, 8.8), Vector3(side * 1.745, 0.43, 0.0), upper_hull)
		# Fine transverse plating seams follow the long destroyer hull.
		for seam_index in range(1, 8):
			var seam_z := -5.1 + float(seam_index) * 1.45
			_box(parent, Vector3(0.025, 0.20, 0.035), Vector3(side * 1.785, 0.12, seam_z), plate_mat)

static func _johnston_5inch_mount(parent: Node3D, at: Vector3, index: int) -> void:
	# The two forward mounts train toward the bow; the three aft mounts face astern.
	var barrel_direction := -1.0 if index < 2 else 1.0
	_cylinder(parent, 0.39, 0.44, 0.30, at, _mat(DARK))
	_box(parent, Vector3(0.88, 0.68, 0.92), at + Vector3(0, 0.48, 0.10), _mat(MID))
	_box(parent, Vector3(0.72, 0.08, 0.76), at + Vector3(0, 0.86, 0.10), _mat(LIGHT))
	_cylinder(parent, 0.105, 0.13, 1.52, at + Vector3(0, 0.56, barrel_direction * 0.88), _mat(DARK), barrel_direction * PI / 2.0)
	_cylinder(parent, 0.14, 0.14, 0.18, at + Vector3(0, 0.56, barrel_direction * 1.48), _mat(LIGHT), barrel_direction * PI / 2.0)
	_box(parent, Vector3(0.22, 0.12, 0.24), at + Vector3(0, 0.92, 0.18), _mat(DARK))
	# Sloped side cheeks, rear access panel and compact optical sight.
	for side in [-1.0, 1.0]:
		var cheek := _box(parent, Vector3(0.075, 0.42, 0.72), at + Vector3(side * 0.43, 0.50, 0.08), _mat(LIGHT))
		cheek.rotation.x = side * -0.10
		_cylinder(parent, 0.12, 0.12, 0.10, at + Vector3(side * 0.48, 0.55, 0.10), _mat(DARK), PI / 2.0)
	_box(parent, Vector3(0.38, 0.28, 0.06), at + Vector3(0, 0.42, 0.53), _mat(DARK))
	_box(parent, Vector3(0.10, 0.08, 0.18), at + Vector3(0, 0.98, 0.35), _mat(YELLOW))

static func _johnston_torpedo_mount(parent: Node3D, at: Vector3, facing: float) -> void:
	# Five longitudinal tubes; the forward and aft banks train in opposite directions.
	_cylinder(parent, 0.48, 0.52, 0.24, at, _mat(DARK))
	_box(parent, Vector3(1.18, 0.30, 1.35), at + Vector3(0, 0.25, 0), _mat(MID))
	for index in range(5):
		var x := (float(index) - 2.0) * 0.22
		_cylinder(parent, 0.075, 0.09, 1.35, at + Vector3(x, 0.42, facing * 0.12), _mat(DARK), facing * PI / 2.0)
		_cylinder(parent, 0.10, 0.10, 0.10, at + Vector3(x, 0.42, facing * 0.78), _mat(LIGHT), facing * PI / 2.0)

static func _johnston_aa_mount(parent: Node3D, at: Vector3, twin: bool, facing: float) -> void:
	# Gun barrels are aligned toward the nearest bow or stern firing arc.
	_cylinder(parent, 0.24, 0.28, 0.24, at, _mat(DARK))
	_box(parent, Vector3(0.55, 0.34, 0.55), at + Vector3(0, 0.28, 0), _mat(MID))
	var barrels := 2 if twin else 1
	for index in range(barrels):
		var x := (float(index) - float(barrels - 1) * 0.5) * 0.18
		_cylinder(parent, 0.045, 0.055, 0.72, at + Vector3(x, 0.52, facing * 0.42), _mat(DARK), facing * PI / 2.0)
	_box(parent, Vector3(0.62, 0.07, 0.62), at + Vector3(0, 0.04, 0), _mat(LIGHT))
	# Open gun shield and simple ring sight, kept clear of the barrel muzzles.
	_box(parent, Vector3(0.58, 0.30, 0.07), at + Vector3(0, 0.42, -facing * 0.25), _mat(LIGHT))
	_box(parent, Vector3(0.08, 0.18, 0.08), at + Vector3(0, 0.76, facing * 0.05), _mat(DARK))
	_cylinder(parent, 0.035, 0.035, 0.12, at + Vector3(0, 0.72, facing * 0.16), _mat(YELLOW), PI / 2.0)

static func _missile_destroyer(parent: Node3D) -> void:
	_turret(parent, Vector3(0, 1.2, -5.0), 0.62, 1, 2.6)
	_vls(parent, Vector3(0, 1.3, -2.8), 16, 0.75)
	_vls(parent, Vector3(0, 1.3, 4.0), 12, 0.75)
	_mast(parent, Vector3(0, 3.4, 1.0), 2.8, true)
	_radar(parent, Vector3(0, 5.2, 1.0), 1.0)
	_sensor(parent, Vector3(0, 3.6, -1.8))
	_ciws(parent, Vector3(1.25, 1.6, 4.8))
	_ciws(parent, Vector3(-1.25, 1.6, 4.8))

static func _frigate(parent: Node3D) -> void:
	_turret(parent, Vector3(0, 1.15, -4.2), 0.5, 1, 2.2)
	_vls(parent, Vector3(0, 1.25, -2.0), 8, 0.62)
	_mast(parent, Vector3(0, 3.2, 1.0), 2.7, true)
	_radar(parent, Vector3(0, 4.9, 1.0), 0.8)
	_torpedoes(parent, Vector3(0, 1.25, 0.2))
	_ciws(parent, Vector3(0, 1.5, 4.2))
	_helicopter_pad(parent, 4.5, 2.5)

static func _corvette(parent: Node3D) -> void:
	_turret(parent, Vector3(0, 1.1, -3.5), 0.48, 1, 2.0)
	_mast(parent, Vector3(0, 3.0, 0.8), 2.3, true)
	_radar(parent, Vector3(0, 4.4, 0.8), 0.65)
	_launchers(parent, Vector3(0, 1.3, -0.5), 4)
	_gun_line(parent, [-2.0, 2.0], 1.7)

static func _patrol(parent: Node3D) -> void:
	_turret(parent, Vector3(0, 1.0, -2.8), 0.4, 1, 1.6)
	_mast(parent, Vector3(0, 2.8, 0.6), 1.9, false)
	_radar(parent, Vector3(0, 4.0, 0.6), 0.5)
	_windows(parent, 1.8, Vector3(0, 2.2, 1.0))
	_life_ring(parent, Vector3(-1.2, 1.7, 2.4))
	_life_ring(parent, Vector3(1.2, 1.7, 2.4))

static func _turret(parent: Node3D, at: Vector3, radius: float, barrels: int, length: float) -> void:
	# Layered barbette, rounded gun house, roof fittings and individually banded barrels.
	_cylinder(parent, radius, radius * 1.08, 0.52, at, _mat(DARK))
	_cylinder(parent, radius * 0.84, radius, 0.24, at + Vector3(0, 0.35, 0), _mat(MID))
	_box(parent, Vector3(radius * 1.48, 0.12, radius * 1.35), at + Vector3(0, 0.51, 0.08), _mat(LIGHT))
	for index in range(barrels):
		var offset := (float(index) - float(barrels - 1) * 0.5) * 0.22
		var barrel_at := at + Vector3(offset, 0.48, -length * 0.48)
		_cylinder(parent, 0.105, 0.13, length, barrel_at, _mat(DARK), PI / 2.0)
		_cylinder(parent, 0.135, 0.135, 0.16, barrel_at + Vector3(0, 0, -length * 0.43), _mat(MID), PI / 2.0)
	# Small sighting housing on the turret roof.
	_box(parent, Vector3(radius * 0.42, 0.10, radius * 0.32), at + Vector3(0, 0.66, 0.16), _mat(DARK))

static func _secondary(parent: Node3D, positions: Array, height: float) -> void:
	for z in positions:
		for side in [-1.0, 1.0]:
			_turret(parent, Vector3(side * 1.75, height, float(z)), 0.32, 1, 1.4)

static func _gun_line(parent: Node3D, positions: Array, height: float) -> void:
	for z in positions:
		for side in [-1.0, 1.0]:
			_cylinder(parent, 0.28, 0.32, 0.28, Vector3(side * 1.75, height, float(z)), _mat(DARK))
			_box(parent, Vector3(0.12, 0.12, 0.9), Vector3(side * 1.75, height + 0.18, float(z) - 0.35), _mat(LIGHT))

static func _funnel(parent: Node3D, at: Vector3, height: float, radius: float) -> void:
	_cylinder(parent, radius * 0.72, radius, height, at + Vector3(0, height * 0.5, 0), _mat(MID))
	_cylinder(parent, radius * 0.78, radius * 0.78, 0.18, at + Vector3(0, height + 0.08, 0), _mat(DARK))
	_box(parent, Vector3(radius * 1.8, 0.12, radius * 1.8), at + Vector3(0, 0.22, 0), _mat(DARK))

static func _mast(parent: Node3D, at: Vector3, height: float, braced: bool) -> void:
	_cylinder(parent, 0.07, 0.11, height, at + Vector3(0, height * 0.5, 0), _mat(DARK))
	_box(parent, Vector3(1.5, 0.08, 0.08), at + Vector3(0, height * 0.72, 0), _mat(MID))
	_box(parent, Vector3(0.08, 0.08, 1.2), at + Vector3(0, height * 0.72, 0), _mat(MID))
	if braced:
		for side in [-1.0, 1.0]:
			_box(parent, Vector3(0.07, height * 0.62, 0.07), at + Vector3(side * 0.38, height * 0.30, 0), _mat(DARK))
	_antenna(parent, at + Vector3(0, height, 0))

static func _radar(parent: Node3D, at: Vector3, radius: float) -> void:
	_cylinder(parent, 0.08, 0.12, 0.45, at + Vector3(0, 0.22, 0), _mat(DARK))
	_box(parent, Vector3(radius * 1.8, 0.12, 0.18), at + Vector3(0, 0.5, 0), _mat(RADAR))
	_box(parent, Vector3(0.12, 0.12, radius * 1.8), at + Vector3(0, 0.5, 0), _mat(RADAR))
	_cylinder(parent, 0.07, 0.07, 0.7, at + Vector3(0, 0.9, 0), _mat(DARK))

static func _sensor(parent: Node3D, at: Vector3) -> void:
	for side in [-1.0, 1.0]:
		_box(parent, Vector3(0.12, 0.8, 0.16), at + Vector3(side * 0.48, 0.4, 0), _mat(RADAR))
	_box(parent, Vector3(1.3, 0.12, 0.18), at + Vector3(0, 0.8, 0), _mat(DARK))
	_box(parent, Vector3(0.18, 0.18, 0.18), at + Vector3(0, 1.0, 0), _mat(YELLOW))

static func _windows(parent: Node3D, width: float, at: Vector3) -> void:
	for index in range(5):
		var x := -width * 0.36 + float(index) * width * 0.18
		_box(parent, Vector3(0.16, 0.18, 0.04), at + Vector3(x, 0, -0.72), _mat(Color(0.08, 0.22, 0.29), 0.3, 0.18))

static func _vls(parent: Node3D, at: Vector3, cells: int, spacing: float) -> void:
	var rows := int(ceil(float(cells) / 2.0))
	for index in range(cells):
		var row := int(index / 2)
		var side := -1.0 if index % 2 == 0 else 1.0
		var z := float(row) * spacing - float(rows - 1) * spacing * 0.5
		_box(parent, Vector3(0.34, 0.32, 0.34), at + Vector3(side * 0.38, 0, z), _mat(DARK))
		_box(parent, Vector3(0.22, 0.08, 0.22), at + Vector3(side * 0.38, 0.2, z), _mat(LIGHT))

static func _ciws(parent: Node3D, at: Vector3) -> void:
	_box(parent, Vector3(0.9, 0.45, 0.9), at, _mat(MID))
	_cylinder(parent, 0.34, 0.42, 0.3, at + Vector3(0, 0.34, 0), _mat(DARK))
	for index in range(6):
		var angle := TAU * float(index) / 6.0
		_box(parent, Vector3(0.07, 0.07, 0.72), at + Vector3(cos(angle) * 0.16, 0.55, -0.25), _mat(DARK))

static func _torpedoes(parent: Node3D, at: Vector3) -> void:
	for side in [-1.0, 1.0]:
		_cylinder(parent, 0.16, 0.18, 1.6, at + Vector3(side * 0.42, 0.22, 0), _mat(DARK), PI / 2.0)
		_cylinder(parent, 0.18, 0.18, 0.08, at + Vector3(side * 0.42, 0.22, -0.82), _mat(LIGHT), PI / 2.0)

static func _depth_charges(parent: Node3D, z: float) -> void:
	for side in [-1.0, 1.0]:
		_box(parent, Vector3(0.7, 0.22, 1.0), Vector3(side * 1.2, 1.2, z), _mat(DARK))
		for index in range(3):
			_cylinder(parent, 0.14, 0.16, 0.7, Vector3(side * 1.2, 1.42, z - 0.3 + float(index) * 0.3), _mat(MID))

static func _launchers(parent: Node3D, at: Vector3, count: int) -> void:
	for index in range(count):
		var side := -1.0 if index % 2 == 0 else 1.0
		var row := int(index / 2)
		_box(parent, Vector3(0.46, 0.42, 1.5), at + Vector3(side * 0.85, 0, float(row)), _mat(DARK))
		_box(parent, Vector3(0.32, 0.26, 1.3), at + Vector3(side * 0.85, 0.34, float(row)), _mat(MID))

static func _helicopter_pad(parent: Node3D, z: float, width: float) -> void:
	_box(parent, Vector3(width, 0.08, 3.0), Vector3(0, 1.45, z), _mat(DECK))
	_box(parent, Vector3(width * 0.6, 0.025, 0.08), Vector3(0, 1.51, z), _mat(YELLOW))
	_box(parent, Vector3(0.08, 0.025, 2.0), Vector3(0, 1.51, z), _mat(YELLOW))

static func _aircraft(parent: Node3D, at: Vector3, factor: float) -> void:
	_box(parent, Vector3(0.38, 0.16, 1.25), at, _mat(MID))
	_box(parent, Vector3(2.1, 0.08, 0.38) * factor, at + Vector3(0, 0.06, 0), _mat(LIGHT))
	_box(parent, Vector3(0.8, 0.06, 0.28) * factor, at + Vector3(0, 0.10, 0.48), _mat(MID))
	_cylinder(parent, 0.08, 0.1, 0.4, at + Vector3(0, 0.08, -0.7), _mat(DARK), PI / 2.0)

static func _landing_marks(parent: Node3D, width: float, length: float) -> void:
	for side in [-1.0, 1.0]:
		_box(parent, Vector3(0.06, 0.03, length), Vector3(side * width * 0.38, 2.37, -0.2), _mat(Color(0.82, 0.82, 0.72)))
	_box(parent, Vector3(width * 0.55, 0.03, 0.08), Vector3(0, 2.37, -length * 0.35), _mat(YELLOW))

static func _rangefinder(parent: Node3D, at: Vector3) -> void:
	_box(parent, Vector3(1.5, 0.18, 0.3), at, _mat(DARK))
	for side in [-1.0, 1.0]:
		_cylinder(parent, 0.13, 0.13, 0.18, at + Vector3(side * 0.55, 0, -0.18), _mat(Color(0.08, 0.16, 0.20)), PI / 2.0)

static func _periscope(parent: Node3D, at: Vector3) -> void:
	_cylinder(parent, 0.045, 0.055, 1.2, at + Vector3(0, 0.6, 0), _mat(LIGHT))
	_box(parent, Vector3(0.36, 0.08, 0.08), at + Vector3(0, 1.15, 0), _mat(DARK))

static func _sonar_dome(parent: Node3D, at: Vector3) -> void:
	_cylinder(parent, 0.42, 0.55, 0.35, at, _mat(DARK))
	_cylinder(parent, 0.34, 0.42, 0.18, at + Vector3(0, -0.18, 0), _mat(MID))

static func _antenna(parent: Node3D, at: Vector3) -> void:
	_cylinder(parent, 0.025, 0.035, 0.9, at + Vector3(0, 0.45, 0), _mat(DARK))
	_box(parent, Vector3(0.65, 0.04, 0.04), at + Vector3(0, 0.65, 0), _mat(LIGHT))

static func _life_ring(parent: Node3D, at: Vector3) -> void:
	_cylinder(parent, 0.16, 0.16, 0.07, at, _mat(Color(0.82, 0.28, 0.12)), PI / 2.0)

static func _life_gear(parent: Node3D, size: Vector3) -> void:
	for side in [-1.0, 1.0]:
		for index in range(3):
			var z := -size.z * 0.25 + float(index) * size.z * 0.25
			_life_ring(parent, Vector3(side * size.x * 0.40, 1.4, z))
			_box(parent, Vector3(0.34, 0.22, 0.65), Vector3(side * size.x * 0.35, 1.22, z + 0.5), _mat(Color(0.72, 0.30, 0.12)))

static func _navigation_lights(parent: Node3D, size: Vector3) -> void:
	_box(parent, Vector3(0.16, 0.12, 0.24), Vector3(-size.x * 0.46, 1.12, -size.z * 0.38), _mat(Color(0.9, 0.12, 0.08)))
	_box(parent, Vector3(0.16, 0.12, 0.24), Vector3(size.x * 0.46, 1.12, -size.z * 0.38), _mat(Color(0.12, 0.85, 0.25)))

static func _armor(parent: Node3D, width: float, length: float) -> void:
	for side in [-1.0, 1.0]:
		_box(parent, Vector3(0.12, 0.58, length * 0.82), Vector3(side * width * 0.48, 0.05, 0), _mat(Color(0.20, 0.24, 0.24)))

static func _surface_detail(parent: Node3D, size: Vector3, era: String, role: String) -> void:
	# Fine hull strakes, portholes, deck fittings and safety rails add scale cues
	# without replacing the silhouette or adding expensive texture maps.
	var hull_accent := _mat(Color(0.045, 0.075, 0.085), 0.68, 0.72)
	var porthole := _mat(Color(0.025, 0.055, 0.075), 0.25, 0.22)
	var rail_mat := _mat(Color(0.48, 0.54, 0.55), 0.72, 0.38)
	var deck_fitting := _mat(Color(0.26, 0.31, 0.32), 0.62, 0.52)
	for side in [-1.0, 1.0]:
		# Subtle painted waterline and a narrow rubbing strake.
		_box(parent, Vector3(0.035, 0.075, size.z * 0.70), Vector3(side * size.x * 0.455, -0.18, 0), _mat(Color(0.12, 0.20, 0.23), 0.35, 0.76))
		_box(parent, Vector3(0.045, 0.055, size.z * 0.58), Vector3(side * size.x * 0.465, 0.32, 0), hull_accent)
		# Small dark portholes along the upper hull.
		if role not in ["submarine", "patrol_boat"]:
			for index in range(7):
				var z := -size.z * 0.30 + float(index) * size.z * 0.10
				var hole := MeshInstance3D.new()
				var sphere := SphereMesh.new()
				sphere.radius = 0.055
				sphere.height = 0.11
				hole.mesh = sphere
				hole.position = Vector3(side * size.x * 0.46, 0.48, z)
				hole.material_override = porthole
				parent.add_child(hole)
		# Fine guard rails with evenly spaced stanchions.
		var rail_x: float = side * size.x * 0.39
		for index in range(9):
			var z := -size.z * 0.37 + float(index) * size.z * 0.0925
			_cylinder(parent, 0.025, 0.025, 0.34, Vector3(rail_x, 1.22, z), rail_mat)
		_cylinder(parent, 0.025, 0.025, size.z * 0.76, Vector3(rail_x, 1.39, 0), rail_mat, PI / 2.0)
		# Mooring bollards and small deck equipment.
		for z in [-size.z * 0.34, size.z * 0.34]:
			_cylinder(parent, 0.10, 0.12, 0.16, Vector3(side * size.x * 0.32, 1.12, z), deck_fitting)
	# Bow anchor housings, stern fittings and enclosed rescue craft.
	for side in [-1.0, 1.0]:
		_cylinder(parent, 0.12, 0.15, 0.16, Vector3(side * size.x * 0.28, 0.52, -size.z * 0.43), hull_accent, PI / 2.0)
		_box(parent, Vector3(0.34, 0.08, 0.28), Vector3(side * size.x * 0.27, 1.10, size.z * 0.40), deck_fitting)
		for boat_index in range(2):
			var boat_z := -size.z * 0.16 + float(boat_index) * size.z * 0.24
			var boat_at := Vector3(side * size.x * 0.34, 1.42, boat_z)
			_box(parent, Vector3(0.52, 0.20, 1.15), boat_at, _mat(Color(0.68, 0.34, 0.16), 0.18, 0.68))
			_box(parent, Vector3(0.38, 0.16, 0.82), boat_at + Vector3(0, 0.14, 0), _mat(Color(0.78, 0.79, 0.73), 0.12, 0.76))
			_box(parent, Vector3(0.035, 0.04, 0.82), boat_at + Vector3(0, 0.24, 0), _mat(Color(0.22, 0.27, 0.28), 0.15, 0.72))
	# Ventilator cowls and small deck hatches.
	for index in range(4):
		var vent_z := -size.z * 0.22 + float(index) * size.z * 0.14
		_cylinder(parent, 0.12, 0.16, 0.28, Vector3(0, 1.18, vent_z), deck_fitting)
		_box(parent, Vector3(0.34, 0.06, 0.32), Vector3(0, 1.34, vent_z), hull_accent)
	# Distinct structural details by ship class: armor belts for capital ships,
	# angled signature panels for modern escorts, and hangar doors for aviation ships.
	if role in ["battleship", "dreadnought", "battlecruiser"]:
		for side in [-1.0, 1.0]:
			_box(parent, Vector3(0.08, 0.42, size.z * 0.48), Vector3(side * size.x * 0.43, 0.02, 0.02), _mat(Color(0.10, 0.14, 0.16), 0.72, 0.48))
			for index in range(5):
				var armor_z := -size.z * 0.22 + float(index) * size.z * 0.11
				_box(parent, Vector3(0.10, 0.035, 0.72), Vector3(side * size.x * 0.44, 0.25, armor_z), rail_mat)
	elif role in ["missile_destroyer", "frigate", "corvette"]:
		for side in [-1.0, 1.0]:
			var signature_panel := _box(parent, Vector3(0.10, 0.72, size.z * 0.28), Vector3(side * size.x * 0.39, 2.12, 0.15), _mat(Color(0.16, 0.23, 0.26), 0.52, 0.62))
			signature_panel.rotation.z = side * -0.10
			_box(parent, Vector3(0.06, 0.10, size.z * 0.22), Vector3(side * size.x * 0.41, 2.52, 0.15), rail_mat)
	elif role in ["aircraft_carrier", "amphibious_assault"]:
		for side in [-1.0, 1.0]:
			for door_index in range(3):
				var door_z := -size.z * 0.22 + float(door_index) * size.z * 0.17
				_box(parent, Vector3(0.045, 0.62, 1.25), Vector3(side * size.x * 0.43, 1.62, door_z), hull_accent)
				_box(parent, Vector3(0.055, 0.05, 1.12), Vector3(side * size.x * 0.44, 1.92, door_z), rail_mat)

static func _deck_color(era: String) -> Color:
	match era:
		"WWI": return Color(0.38, 0.31, 0.23)
		"WWII": return Color(0.29, 0.33, 0.31)
		_: return Color(0.24, 0.29, 0.31)

static func _mat(color: Color, metallic: float = 0.35, roughness: float = 0.58) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material

static func _box(parent: Node3D, size: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.position = at
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(instance)
	return instance

static func _cylinder(parent: Node3D, top_radius: float, bottom_radius: float, height: float, at: Vector3, material: Material, rotate_x: float = 0.0) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	instance.mesh = mesh
	instance.position = at
	instance.rotation.x = rotate_x
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(instance)
	return instance
