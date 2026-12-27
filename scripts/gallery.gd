extends Node3D

## Procedural museum shell: floor slab, ceiling slab and all wall segments
## with openings (lintels) and baseboard trim. Every structural piece is a
## StaticBody3D with a matching CollisionShape3D so the whole building is
## walkable and the player never falls through the ground.
##
## Enhanced with premium wall detailing: dark-walnut wainscoting panels,
## cream chair-rail, full-height pilasters at segment boundaries, decorative
## panel-frame molding on the upper wall, continuous crown molding, and
## warm wall-sconce fixtures.

const WALL_HEIGHT    := 4.4
const WALL_THICKNESS := 0.15
const OPEN_HEIGHT    := 2.3
const FLOOR_HALF_X   := 20.0
const FLOOR_HALF_Z   := 15.0
const FLOOR_CENTER_Z := 0.5

## Wall-detail dimensions
const WAINSCOT_H   := 0.88   ## dark-wood wainscoting height
const CHAIR_RAIL_H := 0.065  ## chair-rail strip height
const CROWN_H      := 0.14   ## crown molding height
const CROWN_D      := 0.12   ## crown molding depth (projection)
const WAINSCOT_XTR := 0.024  ## how far wainscoting extends beyond each wall face

var _wall_mat:  Material = preload("res://assets/materials/wall.tres")
var _floor_mat: Material = preload("res://assets/materials/floor.tres")

## Runtime-created detail materials
var _trim_mat:       StandardMaterial3D
var _wainscot_mat:   StandardMaterial3D
var _chair_rail_mat: StandardMaterial3D
var _sconce_body_mat:  StandardMaterial3D
var _sconce_shade_mat: StandardMaterial3D

func _ready() -> void:
	_init_detail_mats()
	_build_floor()
	_build_ceiling()
	_build_walls()
	_build_crown_molding()
	_build_wall_sconces()
	_build_advanced_ceilings()

# --------------------------------------------------------------------------
# Material initialisation
# --------------------------------------------------------------------------

func _init_detail_mats() -> void:
	## Cream trim (chair rail, crown, pilasters, panel frames)
	_trim_mat = StandardMaterial3D.new()
	_trim_mat.albedo_color = Color(0.95, 0.92, 0.87)
	_trim_mat.roughness    = 0.35
	_trim_mat.metallic     = 0.06

	## Dark walnut wainscoting
	_wainscot_mat = StandardMaterial3D.new()
	_wainscot_mat.albedo_color = Color(0.26, 0.16, 0.09)
	_wainscot_mat.roughness    = 0.42
	_wainscot_mat.metallic     = 0.0

	## Warm cream chair rail (slightly more lustrous than trim)
	_chair_rail_mat = StandardMaterial3D.new()
	_chair_rail_mat.albedo_color = Color(0.93, 0.89, 0.82)
	_chair_rail_mat.roughness    = 0.26
	_chair_rail_mat.metallic     = 0.10

	## Brushed-gold sconce bracket
	_sconce_body_mat = StandardMaterial3D.new()
	_sconce_body_mat.albedo_color = Color(0.60, 0.47, 0.24)
	_sconce_body_mat.roughness    = 0.20
	_sconce_body_mat.metallic     = 0.90

	## Sconce shade — warm cream with subtle self-emission
	_sconce_shade_mat = StandardMaterial3D.new()
	_sconce_shade_mat.albedo_color               = Color(0.94, 0.90, 0.80)
	_sconce_shade_mat.roughness                  = 0.58
	_sconce_shade_mat.emission_enabled           = true
	_sconce_shade_mat.emission                   = Color(1.0, 0.84, 0.60)
	_sconce_shade_mat.emission_energy_multiplier = 0.36

# --------------------------------------------------------------------------
# Generic mesh helpers
# --------------------------------------------------------------------------

func _add_box(center: Vector3, size: Vector3, mat: Material, with_collision: bool, node_name: String) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	body.add_child(mi)
	if with_collision:
		var cs    := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		cs.shape = shape
		body.add_child(cs)
	body.position = center
	$Layout.add_child(body)

func _add_detail(center: Vector3, size: Vector3, mat: Material, node_name: String) -> void:
	## Decorative-only BoxMesh — no physics body, no collision.
	var mi   := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.name = node_name
	mi.position = center
	$Layout.add_child(mi)

# --------------------------------------------------------------------------
# Floor / ceiling
# --------------------------------------------------------------------------

func _build_floor() -> void:
	_add_box(
		Vector3(0.0, -0.05, FLOOR_CENTER_Z),
		Vector3(FLOOR_HALF_X * 2.0, 0.1, FLOOR_HALF_Z * 2.0),
		_floor_mat, true, "Floor"
	)

func _build_ceiling() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.97, 0.96, 0.94, 1)
	mat.roughness = 0.9
	_add_box(
		Vector3(0.0, 4.45, FLOOR_CENTER_Z),
		Vector3(FLOOR_HALF_X * 2.0, 0.1, FLOOR_HALF_Z * 2.0),
		mat, true, "Ceiling"
	)

# --------------------------------------------------------------------------
# Walls (structural shell + decorative detail)
# --------------------------------------------------------------------------

func _build_walls() -> void:
	var walls: Array = [
		{"axis": "x", "fixed": -14.5, "from": -20.0, "to": 20.0,  "open": []},
		{"axis": "x", "fixed": -3.5,  "from": -20.0, "to": 20.0,  "open": [[-11.7, -8.3], [-1.7, 1.7], [8.3, 11.7]]},
		{"axis": "x", "fixed":  3.5,  "from": -13.0, "to": 20.0,  "open": [[-3.0, 3.0], [9.0, 12.0]]},
		{"axis": "x", "fixed": 15.5,  "from": -5.0,  "to": 20.0,  "open": [[-2.2, 2.2]]},
		{"axis": "z", "fixed": -20.0, "from": -14.5, "to": 3.5,   "open": []},
		{"axis": "z", "fixed":  20.0, "from": -14.5, "to": 15.5,  "open": []},
		{"axis": "z", "fixed":  -6.5, "from": -14.5, "to": -3.5,  "open": []},
		{"axis": "z", "fixed":   6.5, "from": -14.5, "to": -3.5,  "open": []},
		{"axis": "z", "fixed":   5.0, "from":  3.5,  "to": 15.5,  "open": []},
	]
	for wall in walls:
		var axis: String = wall["axis"]
		var fixed: float = wall["fixed"]
		var from: float  = wall["from"]
		var to: float    = wall["to"]
		var opens: Array = wall["open"]
		var cuts: Array  = [from, to]
		for op in opens:
			cuts.append(op[0])
			cuts.append(op[1])
		cuts.sort()
		for i in range(cuts.size() - 1):
			var s: float  = cuts[i]
			var e: float  = cuts[i + 1]
			if e - s < 0.05:
				continue
			var mid: float = (s + e) / 2.0
			var seg: float = e - s
			var in_open := false
			for op in opens:
				if mid > op[0] and mid < op[1]:
					in_open = true
					break
			if in_open:
				# Lintel sitting above the opening.
				if axis == "x":
					_add_box(
						Vector3(mid, OPEN_HEIGHT + (WALL_HEIGHT - OPEN_HEIGHT) / 2.0, fixed),
						Vector3(seg, WALL_HEIGHT - OPEN_HEIGHT, WALL_THICKNESS),
						_wall_mat, true, "Lintel"
					)
				else:
					_add_box(
						Vector3(fixed, OPEN_HEIGHT + (WALL_HEIGHT - OPEN_HEIGHT) / 2.0, mid),
						Vector3(WALL_THICKNESS, WALL_HEIGHT - OPEN_HEIGHT, seg),
						_wall_mat, true, "Lintel"
					)
			else:
				# Solid wall segment + full decorative detail stack.
				if axis == "x":
					_add_box(
						Vector3(mid, WALL_HEIGHT / 2.0, fixed),
						Vector3(seg, WALL_HEIGHT, WALL_THICKNESS),
						_wall_mat, true, "WallBody"
					)
					_add_box(
						Vector3(mid, 0.07, fixed),
						Vector3(seg, 0.11, WALL_THICKNESS + 0.05),
						_wall_mat, false, "Baseboard"
					)
					_add_wall_detail_x(mid, fixed, seg)
				else:
					_add_box(
						Vector3(fixed, WALL_HEIGHT / 2.0, mid),
						Vector3(WALL_THICKNESS, WALL_HEIGHT, seg),
						_wall_mat, true, "WallBody"
					)
					_add_box(
						Vector3(fixed, 0.07, mid),
						Vector3(WALL_THICKNESS + 0.05, 0.11, seg),
						_wall_mat, false, "Baseboard"
					)
					_add_wall_detail_z(fixed, mid, seg)

# --------------------------------------------------------------------------
# Per-segment wall detail: wainscot, chair rail, pilasters, panel frames
# --------------------------------------------------------------------------

func _add_wall_detail_x(mid_x: float, fixed_z: float, seg: float) -> void:
	## All decorative layers for a solid X-axis wall segment.
	var xtr := WAINSCOT_XTR

	# Dark walnut wainscoting panel (lower 88 cm, proud both faces)
	_add_detail(
		Vector3(mid_x, WAINSCOT_H / 2.0, fixed_z),
		Vector3(seg, WAINSCOT_H, WALL_THICKNESS + xtr),
		_wainscot_mat, "Wainscot"
	)
	# Chair rail (cream, slightly more proud than wainscot)
	_add_detail(
		Vector3(mid_x, WAINSCOT_H + CHAIR_RAIL_H / 2.0, fixed_z),
		Vector3(seg, CHAIR_RAIL_H, WALL_THICKNESS + xtr * 3.0),
		_chair_rail_mat, "ChairRail"
	)
	# Pilasters at segment ends — full-height vertical trim strips
	if seg > 1.0:
		var pw := 0.14
		var pd := WALL_THICKNESS + xtr
		_add_detail(Vector3(mid_x - seg / 2.0 + pw / 2.0, WALL_HEIGHT / 2.0, fixed_z),
					Vector3(pw, WALL_HEIGHT, pd), _trim_mat, "Pilaster")
		_add_detail(Vector3(mid_x + seg / 2.0 - pw / 2.0, WALL_HEIGHT / 2.0, fixed_z),
					Vector3(pw, WALL_HEIGHT, pd), _trim_mat, "Pilaster")
	# Decorative panel frames on upper wall area
	if seg >= 1.4:
		_add_panel_frames_x(mid_x, fixed_z, seg)

func _add_wall_detail_z(fixed_x: float, mid_z: float, seg: float) -> void:
	## All decorative layers for a solid Z-axis wall segment.
	var xtr := WAINSCOT_XTR

	_add_detail(
		Vector3(fixed_x, WAINSCOT_H / 2.0, mid_z),
		Vector3(WALL_THICKNESS + xtr, WAINSCOT_H, seg),
		_wainscot_mat, "Wainscot"
	)
	_add_detail(
		Vector3(fixed_x, WAINSCOT_H + CHAIR_RAIL_H / 2.0, mid_z),
		Vector3(WALL_THICKNESS + xtr * 3.0, CHAIR_RAIL_H, seg),
		_chair_rail_mat, "ChairRail"
	)
	if seg > 1.0:
		var pw := 0.14
		var pd := WALL_THICKNESS + xtr
		_add_detail(Vector3(fixed_x, WALL_HEIGHT / 2.0, mid_z - seg / 2.0 + pw / 2.0),
					Vector3(pd, WALL_HEIGHT, pw), _trim_mat, "Pilaster")
		_add_detail(Vector3(fixed_x, WALL_HEIGHT / 2.0, mid_z + seg / 2.0 - pw / 2.0),
					Vector3(pd, WALL_HEIGHT, pw), _trim_mat, "Pilaster")
	if seg >= 1.4:
		_add_panel_frames_z(fixed_x, mid_z, seg)

# --------------------------------------------------------------------------
# Decorative panel frame molding
# --------------------------------------------------------------------------

func _add_panel_frames_x(mid_x: float, fixed_z: float, seg: float) -> void:
	## Cream molding rectangles on both faces of an X-axis wall segment.
	## Panel occupies the upper wall zone (above chair rail, below crown).
	var pw  := minf(seg * 0.68, 1.80)   ## panel inner width
	var ph  := 1.90                      ## panel inner height
	var py  := (WALL_HEIGHT - CROWN_H + WAINSCOT_H + CHAIR_RAIL_H) / 2.0
	var bt  := 0.040                     ## bar thickness (square cross-section)
	var bd  := WALL_THICKNESS / 2.0 + bt ## bar face distance from wall centre
	var n   := mini(4, maxi(1, int(seg / 3.4)))
	var sp  := seg / float(n)
	for pi in range(n):
		var px := mid_x - seg / 2.0 + sp * (float(pi) + 0.5)
		for sz: float in [1.0, -1.0]:   ## both faces
			var fz := fixed_z + sz * bd
			# Top bar
			_add_detail(Vector3(px, py + ph / 2.0 + bt / 2.0, fz),
						Vector3(pw + bt * 2.0, bt, bt), _trim_mat, "PF_Top")
			# Bottom bar
			_add_detail(Vector3(px, py - ph / 2.0 - bt / 2.0, fz),
						Vector3(pw + bt * 2.0, bt, bt), _trim_mat, "PF_Bot")
			# Left bar
			_add_detail(Vector3(px - pw / 2.0 - bt / 2.0, py, fz),
						Vector3(bt, ph + bt * 2.0, bt), _trim_mat, "PF_L")
			# Right bar
			_add_detail(Vector3(px + pw / 2.0 + bt / 2.0, py, fz),
						Vector3(bt, ph + bt * 2.0, bt), _trim_mat, "PF_R")

func _add_panel_frames_z(fixed_x: float, mid_z: float, seg: float) -> void:
	## Cream molding rectangles on both faces of a Z-axis wall segment.
	var pw := minf(seg * 0.68, 1.80)
	var ph := 1.90
	var py := (WALL_HEIGHT - CROWN_H + WAINSCOT_H + CHAIR_RAIL_H) / 2.0
	var bt := 0.040
	var bd := WALL_THICKNESS / 2.0 + bt
	var n  := mini(4, maxi(1, int(seg / 3.4)))
	var sp := seg / float(n)
	for pi in range(n):
		var pz := mid_z - seg / 2.0 + sp * (float(pi) + 0.5)
		for sx: float in [1.0, -1.0]:
			var fx := fixed_x + sx * bd
			# Top bar
			_add_detail(Vector3(fx, py + ph / 2.0 + bt / 2.0, pz),
						Vector3(bt, bt, pw + bt * 2.0), _trim_mat, "PF_Top")
			# Bottom bar
			_add_detail(Vector3(fx, py - ph / 2.0 - bt / 2.0, pz),
						Vector3(bt, bt, pw + bt * 2.0), _trim_mat, "PF_Bot")
			# Left bar
			_add_detail(Vector3(fx, py, pz - pw / 2.0 - bt / 2.0),
						Vector3(bt, ph + bt * 2.0, bt), _trim_mat, "PF_L")
			# Right bar
			_add_detail(Vector3(fx, py, pz + pw / 2.0 + bt / 2.0),
						Vector3(bt, ph + bt * 2.0, bt), _trim_mat, "PF_R")

# --------------------------------------------------------------------------
# Crown molding — continuous strip at ceiling–wall junction
# --------------------------------------------------------------------------

func _build_crown_molding() -> void:
	var y := WALL_HEIGHT - CROWN_H / 2.0
	## X-axis wall runs (molding runs along X, projects in Z)
	var x_runs: Array = [
		{"z": -14.5, "x0": -20.0, "x1": 20.0},
		{"z": -3.5,  "x0": -20.0, "x1": 20.0},
		{"z":  3.5,  "x0": -13.0, "x1": 20.0},
		{"z": 15.5,  "x0":  -5.0, "x1": 20.0},
	]
	for r in x_runs:
		var lx: float = float(r["x1"]) - float(r["x0"])
		_add_detail(
			Vector3((float(r["x0"]) + float(r["x1"])) / 2.0, y, float(r["z"])),
			Vector3(lx, CROWN_H, CROWN_D), _trim_mat, "Crown"
		)
	## Z-axis wall runs (molding runs along Z, projects in X)
	var z_runs: Array = [
		{"x": -20.0, "z0": -14.5, "z1":  3.5},
		{"x":  20.0, "z0": -14.5, "z1": 15.5},
		{"x":  -6.5, "z0": -14.5, "z1": -3.5},
		{"x":   6.5, "z0": -14.5, "z1": -3.5},
		{"x":   5.0, "z0":  3.5,  "z1": 15.5},
	]
	for r in z_runs:
		var lz: float = float(r["z1"]) - float(r["z0"])
		_add_detail(
			Vector3(float(r["x"]), y, (float(r["z0"]) + float(r["z1"])) / 2.0),
			Vector3(CROWN_D, CROWN_H, lz), _trim_mat, "Crown"
		)

# --------------------------------------------------------------------------
# Wall sconces (bracket + shade + warm OmniLight3D)
# --------------------------------------------------------------------------

func _build_wall_sconces() -> void:
	## Height chosen to clear doorway lintels and sit at comfortable eye level.
	var H := WALL_HEIGHT * 0.52   ## ≈ 2.29 m
	## Each entry: world position on the wall face + which axis the wall follows.
	## axis "z" → Z-axis wall (at fixed x); arm protrudes in ±X.
	## axis "x" → X-axis wall (at fixed z); arm protrudes in ±Z.
	var sconces: Array = [
		# West outer wall  (x = −20)
		{"pos": Vector3(-20.0, H, -10.5), "axis": "z"},
		{"pos": Vector3(-20.0, H,  -5.5), "axis": "z"},
		{"pos": Vector3(-20.0, H,   0.5), "axis": "z"},
		# East outer wall  (x = +20)
		{"pos": Vector3( 20.0, H, -10.5), "axis": "z"},
		{"pos": Vector3( 20.0, H,  -5.5), "axis": "z"},
		{"pos": Vector3( 20.0, H,   5.5), "axis": "z"},
		{"pos": Vector3( 20.0, H,  11.0), "axis": "z"},
		# Back wall        (z = −14.5)  — between artworks
		{"pos": Vector3(-12.0, H, -14.5), "axis": "x"},
		{"pos": Vector3(  7.0, H, -14.5), "axis": "x"},
		{"pos": Vector3( 15.0, H, -14.5), "axis": "x"},
		# Entrance wall    (z = +15.5)
		{"pos": Vector3(  5.0, H,  15.5), "axis": "x"},
		{"pos": Vector3( 14.5, H,  15.5), "axis": "x"},
	]
	for s in sconces:
		_add_sconce(s["pos"], s["axis"])

func _add_sconce(world_pos: Vector3, wall_axis: String) -> void:
	## Builds a horizontal bracket arm, truncated-cone shade, and warm OmniLight3D.
	var arm_off:   Vector3
	var shade_off: Vector3
	var light_off: Vector3

	if wall_axis == "z":   ## sconce on a Z-axis wall; arm reaches into room along ±X
		var sx := 1.0 if world_pos.x < 0.0 else -1.0
		arm_off   = Vector3(sx * 0.19,  0.00, 0.0)
		shade_off = Vector3(sx * 0.33,  0.06, 0.0)
		light_off = Vector3(sx * 0.36,  0.10, 0.0)
	else:                  ## sconce on an X-axis wall; arm reaches into room along ±Z
		var sz := 1.0 if world_pos.z < 0.0 else -1.0
		arm_off   = Vector3(0.0, 0.00,  sz * 0.19)
		shade_off = Vector3(0.0, 0.06,  sz * 0.33)
		light_off = Vector3(0.0, 0.10,  sz * 0.36)

	## Bracket arm — thin cylinder lying horizontal
	var arm      := MeshInstance3D.new()
	var arm_mesh := CylinderMesh.new()
	arm_mesh.top_radius    = 0.013
	arm_mesh.bottom_radius = 0.013
	arm_mesh.height        = 0.22
	arm.mesh = arm_mesh
	arm.material_override = _sconce_body_mat
	arm.position = world_pos + arm_off
	arm.rotation_degrees = Vector3(0.0, 0.0, 90.0) if wall_axis == "z" else Vector3(90.0, 0.0, 0.0)
	$Layout.add_child(arm)

	## Sconce shade — truncated cone, wider at top (classic bell shape)
	var shade      := MeshInstance3D.new()
	var shade_mesh := CylinderMesh.new()
	shade_mesh.top_radius    = 0.10
	shade_mesh.bottom_radius = 0.06
	shade_mesh.height        = 0.13
	shade.mesh = shade_mesh
	shade.material_override = _sconce_shade_mat
	shade.position = world_pos + shade_off
	$Layout.add_child(shade)

	## Warm accent light (no shadow, short range — purely atmospheric)
	var light := OmniLight3D.new()
	light.light_color    = Color(1.0, 0.80, 0.55)
	light.light_energy   = 0.50
	light.omni_range     = 3.2
	light.shadow_enabled = false
	light.position = world_pos + light_off
	add_child(light)   ## added to Gallery root, not Layout, for clean hierarchy

# --------------------------------------------------------------------------
# Advanced Decorative Ceilings
# --------------------------------------------------------------------------

func _build_advanced_ceilings() -> void:
	## 1. Hide the original basic light panels
	if has_node("Fixtures"):
		for child in $Fixtures.get_children():
			if "Panel" in child.name:
				child.hide()
	
	## 2. Materials for the ceiling
	var c_base := StandardMaterial3D.new()
	c_base.albedo_color = Color(0.96, 0.95, 0.93)
	c_base.roughness = 0.8
	
	var c_dark := StandardMaterial3D.new()
	c_dark.albedo_color = Color(0.18, 0.17, 0.16)
	c_dark.roughness = 0.95
	
	var c_wood := StandardMaterial3D.new()
	c_wood.albedo_color = Color(0.28, 0.19, 0.12)
	c_wood.roughness = 0.65
	
	var c_metal := StandardMaterial3D.new()
	c_metal.albedo_color = Color(0.65, 0.60, 0.55)
	c_metal.metallic = 0.8
	c_metal.roughness = 0.3
	
	var led_mat := StandardMaterial3D.new()
	led_mat.albedo_color = Color(1.0, 0.96, 0.82)
	led_mat.emission_enabled = true
	led_mat.emission = Color(1.0, 0.88, 0.65)
	led_mat.emission_energy_multiplier = 2.0
	
	## 3. Build each room
	# Entrance: Center(-4.0, 9.5), Size(18.0, 12.0). Wood interior, floating center.
	_add_recessed_panel(-4.0, 9.5, 18.0, 12.0, 1.8, c_base, c_wood, led_mat)
	_add_detail(Vector3(-4.0, 4.33, 9.5), Vector3(8.0, 0.04, 6.0), c_base, "CeilEntrFloat")
	
	# Main Hall: Center(0.0, 0.0), Size(40.0, 7.0). Transverse wood beams.
	_add_detail(Vector3(0.0, 4.33, -3.5 + 0.6), Vector3(40.0, 0.14, 1.2), c_base, "HallB_N")
	_add_detail(Vector3(0.0, 4.33, 3.5 - 0.6), Vector3(40.0, 0.14, 1.2), c_base, "HallB_S")
	for i in range(-4, 5):
		var px := i * 4.0
		_add_detail(Vector3(px, 4.31, 0.0), Vector3(0.6, 0.10, 4.6), c_wood, "HallBeam")
		_add_detail(Vector3(px - 0.35, 4.35, 0.0), Vector3(0.1, 0.02, 4.6), led_mat, "HallBeamLED")
		_add_detail(Vector3(px + 0.35, 4.35, 0.0), Vector3(0.1, 0.02, 4.6), led_mat, "HallBeamLED")
		
	# Classical: Center(-13.25, -9.0), Size(13.5, 11.0). Coffered grid.
	_add_recessed_panel(-13.25, -9.0, 13.5, 11.0, 1.2, c_base, c_base, led_mat)
	var cw := 13.5 - 2.4
	var cd := 11.0 - 2.4
	for i in range(1, 3):
		var px := -13.25 - cw/2.0 + (cw/3.0)*i
		_add_detail(Vector3(px, 4.33, -9.0), Vector3(0.3, 0.14, cd), c_base, "ClassBeamX")
	for i in range(1, 3):
		var pz := -9.0 - cd/2.0 + (cd/3.0)*i
		_add_detail(Vector3(-13.25, 4.33, pz), Vector3(cw, 0.14, 0.3), c_base, "ClassBeamZ")
		
	# Modern: Center(0.0, -9.0), Size(13.0, 11.0). Floating cloud + metal slats.
	_add_detail(Vector3(0.0, 4.30, -9.0), Vector3(9.0, 0.04, 7.0), c_base, "ModCloud")
	_add_detail(Vector3(0.0, 4.33, -9.0 - 3.5 + 0.03), Vector3(8.8, 0.04, 0.06), led_mat, "ModLED")
	_add_detail(Vector3(0.0, 4.33, -9.0 + 3.5 - 0.03), Vector3(8.8, 0.04, 0.06), led_mat, "ModLED")
	_add_detail(Vector3(-4.5 + 0.03, 4.33, -9.0), Vector3(0.06, 0.04, 6.8), led_mat, "ModLED")
	_add_detail(Vector3(4.5 - 0.03, 4.33, -9.0), Vector3(0.06, 0.04, 6.8), led_mat, "ModLED")
	for i in range(6):
		var px := -2.5 + i * 1.0
		_add_detail(Vector3(px, 4.26, -9.0), Vector3(0.12, 0.04, 5.0), c_metal, "ModSlat")
		
	# Sculpture: Center(13.25, -9.0), Size(13.5, 11.0). Double recess.
	_add_recessed_panel(13.25, -9.0, 13.5, 11.0, 1.4, c_base, c_dark, led_mat)
	_add_detail(Vector3(13.25, 4.33, -9.0), Vector3(2.0, 0.14, 11.0 - 2.8), c_base, "ScuDiv")
	
	# Special Exhibition: Center(12.5, 9.5), Size(15.0, 12.0). Deep dark recess with longitudinal beams.
	_add_recessed_panel(12.5, 9.5, 15.0, 12.0, 1.5, c_base, c_dark, led_mat)
	_add_detail(Vector3(12.5, 4.33, 9.5 - 2.0), Vector3(12.0, 0.14, 0.4), c_base, "SEBeam")
	_add_detail(Vector3(12.5, 4.33, 9.5 + 2.0), Vector3(12.0, 0.14, 0.4), c_base, "SEBeam")

func _add_recessed_panel(cx: float, cz: float, w: float, d: float, bw: float, outer: Material, inner: Material, led: Material) -> void:
	## Builds a dropped border from Y=4.26 to 4.40, a recessed interior, and an LED strip inside.
	var y_mid := 4.33  ## (4.26 + 4.40) / 2
	var h     := 0.14
	var hw    := w / 2.0
	var hd    := d / 2.0
	
	# 4 border segments
	_add_detail(Vector3(cx, y_mid, cz - hd + bw/2.0), Vector3(w, h, bw), outer, "CeilBorderTop")
	_add_detail(Vector3(cx, y_mid, cz + hd - bw/2.0), Vector3(w, h, bw), outer, "CeilBorderBot")
	_add_detail(Vector3(cx - hw + bw/2.0, y_mid, cz), Vector3(bw, h, d - bw*2.0), outer, "CeilBorderLeft")
	_add_detail(Vector3(cx + hw - bw/2.0, y_mid, cz), Vector3(bw, h, d - bw*2.0), outer, "CeilBorderRight")
	
	var in_w := w - bw * 2.0
	var in_d := d - bw * 2.0
	
	# Inner ceiling
	if inner != null:
		_add_detail(Vector3(cx, 4.38, cz), Vector3(in_w, 0.04, in_d), inner, "CeilRecess")
		
	# LED strips (0.04 thick, tucked inside the border)
	if led != null:
		var lw := 0.04
		var ly := 4.35
		_add_detail(Vector3(cx, ly, cz - hd + bw + lw/2.0), Vector3(in_w, 0.02, lw), led, "CeilLEDTop")
		_add_detail(Vector3(cx, ly, cz + hd - bw - lw/2.0), Vector3(in_w, 0.02, lw), led, "CeilLEDBot")
		_add_detail(Vector3(cx - hw + bw + lw/2.0, ly, cz), Vector3(lw, 0.02, in_d - lw*2.0), led, "CeilLEDLeft")
		_add_detail(Vector3(cx + hw - bw - lw/2.0, ly, cz), Vector3(lw, 0.02, in_d - lw*2.0), led, "CeilLEDRight")
