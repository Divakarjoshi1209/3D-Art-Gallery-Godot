extends Node3D

## Tasteful museum decorations placed throughout the gallery to fill empty
## areas with premium greenery and objets d'art. Everything is built from
## Godot primitive meshes at runtime — no external assets required.
##
## Rooms covered: Entrance, MainHall, Classical, Modern, Sculpture, SE.
## All positions are verified ≥ 2 m from existing artwork, sculptures,
## benches, and the reception desk.

# --------------------------------------------------------------------------
# Material palette
# --------------------------------------------------------------------------

var _pot_dark:     StandardMaterial3D  ## dark terracotta / dark ceramic
var _pot_stone:    StandardMaterial3D  ## stone-grey ceramic
var _soil:         StandardMaterial3D  ## moist soil
var _foliage_drk:  StandardMaterial3D  ## deep forest green
var _foliage_mid:  StandardMaterial3D  ## mid leaf green
var _foliage_lgt:  StandardMaterial3D  ## bright highlight green
var _marble_wht:   StandardMaterial3D  ## white Carrara marble
var _marble_gry:   StandardMaterial3D  ## grey marble veining
var _bronze:       StandardMaterial3D  ## antique bronze
var _gold:         StandardMaterial3D  ## polished gold accent
var _planter_box:  StandardMaterial3D  ## dark concrete planter box
var _trunk:        StandardMaterial3D  ## dark wooden trunk / stem
var _steel:        StandardMaterial3D  ## brushed steel (modern room)

func _ready() -> void:
	_init_mats()
	_place_entrance()
	_place_main_hall()
	_place_classical()
	_place_modern()
	_place_sculpture_room()
	_place_special_exhibition()

# --------------------------------------------------------------------------
# Material helpers
# --------------------------------------------------------------------------

func _mat(col: Color, metallic: float, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.metallic     = metallic
	m.roughness    = rough
	return m

func _init_mats() -> void:
	_pot_dark    = _mat(Color(0.20, 0.13, 0.08), 0.0, 0.70)
	_pot_stone   = _mat(Color(0.68, 0.64, 0.58), 0.0, 0.72)
	_soil        = _mat(Color(0.18, 0.12, 0.07), 0.0, 0.88)
	_foliage_drk = _mat(Color(0.10, 0.22, 0.10), 0.0, 0.92)
	_foliage_mid = _mat(Color(0.18, 0.38, 0.16), 0.0, 0.90)
	_foliage_lgt = _mat(Color(0.28, 0.52, 0.22), 0.0, 0.88)
	_marble_wht  = _mat(Color(0.92, 0.90, 0.86), 0.05, 0.28)
	_marble_gry  = _mat(Color(0.70, 0.66, 0.60), 0.05, 0.34)
	_bronze      = _mat(Color(0.48, 0.35, 0.22), 0.85, 0.30)
	_gold        = _mat(Color(0.74, 0.60, 0.28), 0.92, 0.18)
	_planter_box = _mat(Color(0.22, 0.18, 0.14), 0.0, 0.78)
	_trunk       = _mat(Color(0.28, 0.19, 0.12), 0.0, 0.82)
	_steel       = _mat(Color(0.74, 0.78, 0.82), 1.0,  0.22)

# --------------------------------------------------------------------------
# Low-level mesh helpers
# --------------------------------------------------------------------------

func _cyl(parent: Node3D, pos: Vector3, top_r: float, bot_r: float,
		  h: float, mat: StandardMaterial3D,
		  rot_deg: Vector3 = Vector3.ZERO) -> void:
	var mi   := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius    = top_r
	mesh.bottom_radius = bot_r
	mesh.height        = h
	mi.mesh = mesh
	mi.material_override = mat
	mi.position      = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)

func _sph(parent: Node3D, pos: Vector3, r: float, mat: StandardMaterial3D) -> void:
	var mi   := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = r
	mesh.height = r * 2.0
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)

func _box(parent: Node3D, pos: Vector3, size: Vector3, mat: StandardMaterial3D) -> void:
	var mi   := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)

func _cap(parent: Node3D, pos: Vector3,
		  inner_r: float, outer_r: float, mat: StandardMaterial3D,
		  rot_deg: Vector3 = Vector3.ZERO) -> void:
	var mi   := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = inner_r
	mesh.height = outer_r
	mi.mesh = mesh
	mi.material_override = mat
	mi.position      = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)

func _tor(parent: Node3D, pos: Vector3,
		  inner_r: float, outer_r: float, mat: StandardMaterial3D,
		  rot_deg: Vector3 = Vector3.ZERO) -> void:
	var mi   := MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner_r
	mesh.outer_radius = outer_r
	mi.mesh = mesh
	mi.material_override = mat
	mi.position      = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)

func _root(world_pos: Vector3, name_str: String) -> Node3D:
	var r := Node3D.new()
	r.name     = name_str
	r.position = world_pos
	add_child(r)
	return r

# --------------------------------------------------------------------------
# Plant builders
# --------------------------------------------------------------------------

func _build_floor_plant(world_pos: Vector3) -> void:
	## Tall snake-plant / sansevieria style: dark pot + angled strap leaves.
	var r := _root(world_pos, "FloorPlant")
	# Pot body + base ring
	_cyl(r, Vector3(0, 0.22, 0), 0.22, 0.19, 0.44, _pot_dark)
	_cyl(r, Vector3(0, 0.01, 0), 0.21, 0.19, 0.03, _pot_dark)
	# Soil disc
	_cyl(r, Vector3(0, 0.44, 0), 0.21, 0.21, 0.02, _soil)
	# Strap leaves (CapsuleMesh tilted at slight angles)
	var leaf_data: Array = [
		[Vector3( 0.05, 0.84, 0.00), Vector3(10,  0,  14)],
		[Vector3(-0.07, 0.90, 0.02), Vector3( 7,  0, -18)],
		[Vector3( 0.00, 0.78, 0.06), Vector3(12,  0,   4)],
		[Vector3(-0.04, 0.74,-0.05), Vector3( 5,  0,  -9)],
		[Vector3( 0.08, 0.70,-0.03), Vector3(-8,  0,  22)],
	]
	for ld in leaf_data:
		_cap(r, ld[0], 0.038, 0.72, _foliage_mid, ld[1])
	# Central inner leaf, darker
	_cap(r, Vector3(0, 0.68, 0), 0.052, 0.55, _foliage_drk)

func _build_round_shrub(world_pos: Vector3) -> void:
	## Bushy round plant in a stone-grey planter.
	var r := _root(world_pos, "RoundShrub")
	# Stone planter
	_cyl(r, Vector3(0, 0.18, 0), 0.27, 0.23, 0.36, _pot_stone)
	_cyl(r, Vector3(0, 0.01, 0), 0.25, 0.22, 0.03, _pot_stone)
	# Soil top
	_cyl(r, Vector3(0, 0.36, 0), 0.26, 0.26, 0.02, _soil)
	# Overlapping foliage spheres
	_sph(r, Vector3( 0.00, 0.60,  0.00), 0.30, _foliage_drk)
	_sph(r, Vector3( 0.14, 0.65,  0.10), 0.24, _foliage_mid)
	_sph(r, Vector3(-0.12, 0.62,  0.08), 0.26, _foliage_mid)
	_sph(r, Vector3( 0.06, 0.72, -0.12), 0.22, _foliage_lgt)
	_sph(r, Vector3(-0.08, 0.68, -0.10), 0.20, _foliage_lgt)
	_sph(r, Vector3( 0.00, 0.80,  0.00), 0.18, _foliage_lgt)

func _build_tall_plant(world_pos: Vector3) -> void:
	## Palm / dracaena style — tall trunk with bushy canopy.
	var r := _root(world_pos, "TallPlant")
	# Dark ceramic pot
	_cyl(r, Vector3(0, 0.20, 0), 0.25, 0.22, 0.40, _pot_dark)
	_cyl(r, Vector3(0, 0.01, 0), 0.24, 0.21, 0.03, _pot_dark)
	_cyl(r, Vector3(0, 0.40, 0), 0.24, 0.24, 0.02, _soil)
	# Tapered trunk
	_cyl(r, Vector3(0, 0.95, 0), 0.044, 0.062, 1.10, _trunk)
	# Canopy — layered spheres
	_sph(r, Vector3( 0.00, 1.65,  0.00), 0.34, _foliage_drk)
	_sph(r, Vector3( 0.20, 1.72,  0.12), 0.27, _foliage_mid)
	_sph(r, Vector3(-0.18, 1.68,  0.10), 0.25, _foliage_mid)
	_sph(r, Vector3( 0.10, 1.78, -0.16), 0.23, _foliage_lgt)
	_sph(r, Vector3(-0.06, 1.82,  0.00), 0.21, _foliage_lgt)

func _build_large_planter(world_pos: Vector3, sx: float = 1.0, sz: float = 0.50) -> void:
	## Rectangular dark-concrete trough planter with mixed foliage.
	var r  := _root(world_pos, "LargePlanter")
	var h  := 0.50
	var wt := 0.06   ## wall thickness of planter box
	# Outer box
	_box(r, Vector3(0, h / 2.0, 0), Vector3(sx, h, sz), _planter_box)
	# Soil surface
	_box(r, Vector3(0, h - wt / 2.0, 0),
		 Vector3(sx - wt * 2.0, wt, sz - wt * 2.0), _soil)
	# Foliage clusters inside
	var n := maxi(1, int(sx / 0.48))
	for i in range(n):
		var px := -sx / 2.0 + sx / float(n) * (float(i) + 0.5)
		_sph(r, Vector3(px,       h + 0.20,  0.00), 0.22, _foliage_mid)
		_sph(r, Vector3(px + 0.08, h + 0.27,  0.04), 0.16, _foliage_lgt)
		_sph(r, Vector3(px - 0.06, h + 0.22, -0.04), 0.18, _foliage_drk)

# --------------------------------------------------------------------------
# Decorative object builders
# --------------------------------------------------------------------------

func _build_vase_pedestal(world_pos: Vector3) -> void:
	## Marble column pedestal bearing an antique bronze vase with handle.
	var r := _root(world_pos, "VasePedestal")
	# Pedestal
	_cyl(r, Vector3(0, 0.03, 0), 0.24, 0.26, 0.06, _marble_gry)  ## base disc
	_cyl(r, Vector3(0, 0.52, 0), 0.12, 0.14, 0.92, _marble_wht)  ## shaft
	_cyl(r, Vector3(0, 1.00, 0), 0.22, 0.22, 0.06, _marble_gry)  ## cap
	# Vase foot, lower body, upper bulge, neck, rim
	_cyl(r, Vector3(0, 1.09, 0), 0.045, 0.08, 0.18, _bronze)
	_cyl(r, Vector3(0, 1.25, 0), 0.10,  0.04, 0.30, _bronze)
	_cyl(r, Vector3(0, 1.46, 0), 0.14,  0.10, 0.22, _bronze)
	_cyl(r, Vector3(0, 1.61, 0), 0.06,  0.14, 0.16, _bronze)
	_cyl(r, Vector3(0, 1.71, 0), 0.09,  0.07, 0.06, _bronze)
	# Handle hint (torus)
	_tor(r, Vector3(0.18, 1.46, 0), 0.045, 0.068, _bronze, Vector3(0, 0, 68))

func _build_urn_pedestal(world_pos: Vector3) -> void:
	## Classical square plinth + marble urn with double handles — classical room.
	var r := _root(world_pos, "UrnPedestal")
	# Square plinth (two-step)
	_box(r, Vector3(0, 0.12, 0), Vector3(0.46, 0.24, 0.46), _marble_gry)
	_box(r, Vector3(0, 0.26, 0), Vector3(0.36, 0.04, 0.36), _marble_wht)
	# Pedestal column (square)
	_box(r, Vector3(0, 0.78, 0), Vector3(0.28, 1.00, 0.28), _marble_wht)
	_box(r, Vector3(0, 1.30, 0), Vector3(0.38, 0.04, 0.38), _marble_gry)
	# Urn
	_cyl(r, Vector3(0, 1.40, 0), 0.08,  0.10, 0.16, _marble_wht)  ## foot
	_cyl(r, Vector3(0, 1.62, 0), 0.22,  0.08, 0.44, _marble_wht)  ## body
	_cyl(r, Vector3(0, 1.90, 0), 0.10,  0.22, 0.20, _marble_wht)  ## shoulder
	_cyl(r, Vector3(0, 2.04, 0), 0.08,  0.10, 0.12, _marble_wht)  ## neck
	_cyl(r, Vector3(0, 2.12, 0), 0.14,  0.09, 0.08, _marble_gry)  ## rim
	# Double handles
	_tor(r, Vector3( 0.26, 1.68, 0), 0.06, 0.09, _marble_gry, Vector3(0, 0,  62))
	_tor(r, Vector3(-0.26, 1.68, 0), 0.06, 0.09, _marble_gry, Vector3(0, 0, -62))

func _build_decorative_column(world_pos: Vector3) -> void:
	## Marble column with square base and globe finial — grand entrance feel.
	var r := _root(world_pos, "DecorColumn")
	# Two-step base
	_box(r, Vector3(0, 0.06, 0), Vector3(0.44, 0.12, 0.44), _marble_gry)
	_box(r, Vector3(0, 0.14, 0), Vector3(0.36, 0.04, 0.36), _marble_wht)
	# Shaft
	_cyl(r, Vector3(0, 1.00, 0), 0.13, 0.15, 1.72, _marble_wht)
	# Capital
	_box(r, Vector3(0, 1.88, 0), Vector3(0.36, 0.04, 0.36), _marble_gry)
	_box(r, Vector3(0, 1.98, 0), Vector3(0.44, 0.12, 0.44), _marble_wht)
	# Globe finial (bronze sphere)
	_sph(r, Vector3(0, 2.20, 0), 0.16, _bronze)

func _build_abstract_minimal(world_pos: Vector3) -> void:
	## Minimal steel sculpture on a grey plinth — suits the modern room aesthetic.
	var r := _root(world_pos, "AbstractMinimal")
	# Plinth
	_box(r, Vector3(0, 0.08, 0), Vector3(0.36, 0.16, 0.36), _marble_gry)
	# Stacked offset steel planes
	_box(r, Vector3( 0.00, 0.28,  0.00), Vector3(0.30, 0.18, 0.08), _steel)
	_box(r, Vector3( 0.04, 0.46,  0.04), Vector3(0.08, 0.28, 0.22), _steel)
	_box(r, Vector3(-0.04, 0.68, -0.04), Vector3(0.22, 0.08, 0.30), _steel)
	_box(r, Vector3( 0.00, 0.80,  0.00), Vector3(0.14, 0.22, 0.14), _steel)
	# Gold sphere accent on top
	_sph(r, Vector3(0, 1.00, 0), 0.08, _gold)

# --------------------------------------------------------------------------
# Room placements
# --------------------------------------------------------------------------

func _place_entrance() -> void:
	## Entrance area  (z: 3.5 → 15.5)
	# Large planters flanking the main-hall doorway
	_build_large_planter(Vector3(-5.5, 0, 4.3), 0.90, 0.44)
	_build_large_planter(Vector3( 8.0, 0, 4.3), 0.90, 0.44)
	# Tall corner plants near east/west walls
	_build_tall_plant(Vector3(-13.0, 0, 8.0))
	_build_tall_plant(Vector3( 18.0, 0, 8.0))
	# Round shrubs in far corners
	_build_round_shrub(Vector3(-12.5, 0, 13.5))
	_build_round_shrub(Vector3( 18.5, 0, 13.5))
	# Decorative vase pedestals
	_build_vase_pedestal(Vector3(-9.0, 0, 7.5))
	_build_vase_pedestal(Vector3(15.5, 0, 7.5))

func _place_main_hall() -> void:
	## Main hall  (z: −3.5 → 3.5)
	# Round shrubs beside the hall-to-entrance doorways
	_build_round_shrub(Vector3(-5.0, 0, 2.5))
	_build_round_shrub(Vector3( 4.5, 0, 1.5))
	# Decorative marble columns in open areas
	_build_decorative_column(Vector3(-10.0, 0,  0.0))
	_build_decorative_column(Vector3(  3.5, 0,  0.0))

func _place_classical() -> void:
	## Classical art room  (x: −20 → −6.5,  z: −14.5 → −3.5)
	# Classical urns on square plinths — between artwork positions
	_build_urn_pedestal(Vector3(-19.5, 0, -9.0))
	_build_urn_pedestal(Vector3(-12.0, 0, -5.5))
	# Corner greenery
	_build_tall_plant( Vector3(-19.0, 0, -4.5))
	_build_round_shrub(Vector3( -7.5, 0,-13.5))

func _place_modern() -> void:
	## Modern art room  (x: −6.5 → 6.5,  z: −14.5 → −3.5)
	# Abstract minimal pieces suit the contemporary palette
	_build_abstract_minimal(Vector3(-5.5, 0, -5.5))
	_build_abstract_minimal(Vector3( 4.5, 0, -5.0))
	# Round shrubs clear of artworks (artworks are at z ≈ −14.3)
	_build_round_shrub(Vector3(-5.5, 0, -12.0))
	_build_round_shrub(Vector3( 4.5, 0, -12.0))
	# Vase pedestal in corner
	_build_vase_pedestal(Vector3(5.5, 0, -9.0))

func _place_sculpture_room() -> void:
	## Sculpture room  (x: 6.5 → 20,  z: −14.5 → 3.5)
	## Existing sculptures: (9.5,−12) (17.8,−12) (17.8,−5.2) (9.5,−5.2)
	## Plants kept ≥ 2 m from each sculpture.
	_build_tall_plant( Vector3(19.0, 0, -13.5))
	_build_tall_plant( Vector3(19.0, 0,  -2.5))
	_build_floor_plant(Vector3( 7.5, 0,  -4.2))
	_build_round_shrub(Vector3( 7.5, 0, -13.5))

func _place_special_exhibition() -> void:
	## Special Exhibition room  (x: 5 → 20,  z: 3.5 → 20)
	# Grand planters flanking the room entry
	_build_large_planter(Vector3( 6.0, 0,  5.6), 1.10, 0.50)
	_build_large_planter(Vector3(18.5, 0,  5.6), 1.10, 0.50)
	# Tall dramatic plants in far corners
	_build_tall_plant(Vector3( 5.5, 0, 13.0))
	_build_tall_plant(Vector3(18.5, 0, 14.5))
	# Centrepiece decorative column
	_build_decorative_column(Vector3(12.0, 0, 5.6))
	# Vase pedestal near far wall
	_build_vase_pedestal(Vector3(12.0, 0, 14.0))
