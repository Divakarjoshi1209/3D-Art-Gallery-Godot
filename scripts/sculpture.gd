extends Node3D

## Reusable museum sculpture. Builds a stone pedestal, a refined abstract
## form from primitives, a plaque and an interact trigger. All metadata
## comes from GalleryData.SCULPTURES keyed by scu_id.

@export var scu_id := ""

var _title := ""
var _artist := ""
var _year := 0

func _ready() -> void:
	var meta: Dictionary = GalleryData.SCULPTURES.get(scu_id, {})
	_title = str(meta.get("title", "Untitled"))
	_artist = str(meta.get("artist", "Unknown"))
	_year = int(meta.get("year", 0))
	_build_pedestal()
	_build_form()
	_build_plaque()
	_setup_interact()

func _make_mat(col: Color, metallic: float, rough: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.metallic = metallic
	mat.roughness = rough
	return mat

func _add_mesh(mesh: PrimitiveMesh, center: Vector3, parent: Node3D, mat: StandardMaterial3D, rot: Vector3 = Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = center
	mi.rotation_degrees = rot
	parent.add_child(mi)

func _build_pedestal() -> void:
	var stone := _make_mat(Color(0.88, 0.84, 0.78), 0.0, 0.7)
	var top := _make_mat(Color(0.93, 0.9, 0.85), 0.0, 0.55)
	var col := CylinderMesh.new()
	col.top_radius = 0.4
	col.bottom_radius = 0.42
	col.height = 1.0
	_add_mesh(col, Vector3(0, 0.5, 0), $Pedestal, stone)
	var lid := CylinderMesh.new()
	lid.top_radius = 0.47
	lid.bottom_radius = 0.47
	lid.height = 0.08
	_add_mesh(lid, Vector3(0, 1.04, 0), $Pedestal, top)

func _build_form() -> void:
	var bronze := _make_mat(Color(0.55, 0.42, 0.28), 0.85, 0.3)
	var steel := _make_mat(Color(0.72, 0.76, 0.8), 1.0, 0.25)
	var stone := _make_mat(Color(0.82, 0.76, 0.67), 0.0, 0.8)
	var marble := _make_mat(Color(0.93, 0.91, 0.88), 0.05, 0.3)
	match scu_id:
		"scu-01":
			# Abstract human-form suggesting movement and rhythm
			var base_cyl := CylinderMesh.new()
			base_cyl.top_radius = 0.12
			base_cyl.bottom_radius = 0.18
			base_cyl.height = 0.1
			_add_mesh(base_cyl, Vector3(0, 0.05, 0), $Form, bronze)

			var leg1 := CapsuleMesh.new()
			leg1.radius = 0.07
			leg1.height = 0.7
			_add_mesh(leg1, Vector3(-0.05, 0.4, 0.0), $Form, bronze, Vector3(0, 0, -15))

			var leg2_thigh := CapsuleMesh.new()
			leg2_thigh.radius = 0.065
			leg2_thigh.height = 0.45
			_add_mesh(leg2_thigh, Vector3(0.05, 0.65, 0.15), $Form, bronze, Vector3(-40, 20, 30))
			
			var leg2_calf := CapsuleMesh.new()
			leg2_calf.radius = 0.055
			leg2_calf.height = 0.4
			_add_mesh(leg2_calf, Vector3(0.05, 0.5, 0.35), $Form, bronze, Vector3(-80, 0, 0))

			var torso := CapsuleMesh.new()
			torso.radius = 0.08
			torso.height = 0.6
			_add_mesh(torso, Vector3(-0.1, 0.95, -0.05), $Form, bronze, Vector3(20, 30, -10))

			var head := SphereMesh.new()
			head.radius = 0.09
			head.height = 0.16
			_add_mesh(head, Vector3(-0.15, 1.35, -0.15), $Form, bronze, Vector3(45, 15, -20))

			var arm1 := CapsuleMesh.new()
			arm1.radius = 0.045
			arm1.height = 0.65
			_add_mesh(arm1, Vector3(-0.1, 1.3, 0.1), $Form, bronze, Vector3(-20, 0, 45))

			var arm2 := CapsuleMesh.new()
			arm2.radius = 0.045
			arm2.height = 0.6
			_add_mesh(arm2, Vector3(0.15, 0.9, -0.15), $Form, bronze, Vector3(60, -45, 60))

			var ribbon := TorusMesh.new()
			ribbon.inner_radius = 0.45
			ribbon.outer_radius = 0.52
			var mi := MeshInstance3D.new()
			mi.mesh = ribbon
			mi.material_override = bronze
			mi.position = Vector3(-0.05, 0.8, 0.0)
			mi.rotation_degrees = Vector3(-25, 45, 30)
			mi.scale = Vector3(1.0, 0.2, 1.2)
			$Form.add_child(mi)
		"scu-02":
			var orb := SphereMesh.new()
			orb.radius = 0.38
			orb.height = 0.76
			_add_mesh(orb, Vector3(0, 0.85, 0), $Form, steel)
			var orbit := TorusMesh.new()
			orbit.inner_radius = 0.62
			orbit.outer_radius = 0.7
			_add_mesh(orbit, Vector3(0, 0.85, 0), $Form, steel, Vector3(90, 0, 0))
			var rod := CylinderMesh.new()
			rod.top_radius = 0.05
			rod.bottom_radius = 0.05
			rod.height = 0.4
			_add_mesh(rod, Vector3(0, 0.25, 0), $Form, steel)
			var base := CylinderMesh.new()
			base.top_radius = 0.28
			base.bottom_radius = 0.3
			base.height = 0.07
			_add_mesh(base, Vector3(0, 0.035, 0), $Form, steel)
		"scu-03":
			var body := BoxMesh.new()
			body.size = Vector3(1.25, 0.34, 0.62)
			_add_mesh(body, Vector3(0, 0.34, 0), $Form, stone, Vector3(4, 0, 0))
			var head := SphereMesh.new()
			head.radius = 0.2
			head.height = 0.4
			_add_mesh(head, Vector3(0.55, 0.62, 0), $Form, stone)
			var limb := CylinderMesh.new()
			limb.top_radius = 0.09
			limb.bottom_radius = 0.1
			limb.height = 0.5
			_add_mesh(limb, Vector3(-0.48, 0.4, 0.12), $Form, stone, Vector3(15, 0, 0))
		"scu-04":
			var tower := CylinderMesh.new()
			tower.top_radius = 0.14
			tower.bottom_radius = 0.17
			tower.height = 1.15
			_add_mesh(tower, Vector3(0, 0.62, 0), $Form, marble)
			var head := SphereMesh.new()
			head.radius = 0.2
			head.height = 0.4
			_add_mesh(head, Vector3(0, 1.42, 0), $Form, marble)
			var wing := QuadMesh.new()
			wing.size = Vector2(0.85, 0.45)
			_add_mesh(wing, Vector3(0.42, 1.0, 0), $Form, marble, Vector3(-20, 35, 0))
			var wing2 := QuadMesh.new()
			wing2.size = Vector2(0.85, 0.45)
			_add_mesh(wing2, Vector3(-0.42, 1.0, 0), $Form, marble, Vector3(-20, -35, 0))

func _build_plaque() -> void:
	var card := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.orientation = PlaneMesh.FACE_Z
	plane.size = Vector2(0.5, 0.16)
	var card_mat := StandardMaterial3D.new()
	card_mat.albedo_color = Color(0.98, 0.97, 0.94, 1)
	card_mat.roughness = 0.75
	card.mesh = plane
	card.material_override = card_mat
	card.position = Vector3(0, 1.28, 0.45)
	$Plaque.add_child(card)
	var label := Label3D.new()
	label.text = "%s - %s, %d" % [_title, _artist, _year]
	label.position = Vector3(0, 1.28, 0.47)
	label.font_size = 34
	label.pixel_size = 0.004
	label.modulate = Color(0.22, 0.18, 0.15, 1)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	$Plaque.add_child(label)

func _setup_interact() -> void:
	var area: Area3D = $InteractArea
	area.add_to_group("interactable")
	area.set_meta("art_id", scu_id)
	area.set_meta("art_type", "sculpture")
	area.set_meta("art_texture", null)
