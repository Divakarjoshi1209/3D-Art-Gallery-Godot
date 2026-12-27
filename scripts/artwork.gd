extends Node3D

## Reusable framed painting. Sizes the canvas, builds a professional frame,
## places a museum plaque and wires the interact trigger. Metadata always
## comes from GalleryData (single source of truth); canvas_size is a
## per-slot override that wins when the metadata default does not match.

@export var art_id := ""
@export var canvas_size := Vector2(1.0, 1.4)
@export var art_texture: Texture2D

const FRAME_MATERIAL: Material = preload("res://assets/materials/frame.tres")

var _title := ""
var _artist := ""
var _year := 0
var _art_texture: Texture2D

func _ready() -> void:
	var meta: Dictionary = GalleryData.ARTWORKS.get(art_id, {})
	if meta.has("canvas"):
		canvas_size = meta["canvas"]
	_title = str(meta.get("title", "Untitled"))
	_artist = str(meta.get("artist", "Unknown"))
	_year = int(meta.get("year", 0))
	_art_texture = art_texture if art_texture != null else _make_painting_texture()
	_build_canvas()
	_build_frame()
	_build_plaque()
	_setup_interact()

func _build_canvas() -> void:
	var mesh := PlaneMesh.new()
	mesh.size = canvas_size
	mesh.orientation = PlaneMesh.FACE_Z
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = _art_texture
	mat.roughness = 0.9
	mat.emission_enabled = true
	mat.emission_texture = _art_texture
	mat.emission_energy_multiplier = 0.85
	var mi: MeshInstance3D = $Canvas/Mesh
	mi.mesh = mesh
	mi.material_override = mat

func _make_painting_texture() -> Texture2D:
	var w := clampi(int(canvas_size.x * 220.0), 96, 528)
	var h := clampi(int(canvas_size.y * 220.0), 96, 528)
	var img := PaintingTextures.paint(art_id, w, h)
	return ImageTexture.create_from_image(img)

func _add_frame_bar(center: Vector3, size: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = FRAME_MATERIAL
	mi.position = center
	$Frame.add_child(mi)

func _build_frame() -> void:
	var w := canvas_size.x
	var h := canvas_size.y
	var t := 0.07
	var d := 0.07
	_add_frame_bar(Vector3(0, h / 2.0 + t / 2.0, 0.02), Vector3(w + t * 2.0, t, d))
	_add_frame_bar(Vector3(0, -h / 2.0 - t / 2.0, 0.02), Vector3(w + t * 2.0, t, d))
	_add_frame_bar(Vector3(-w / 2.0 - t / 2.0, 0, 0.02), Vector3(t, h + t * 2.0, d))
	_add_frame_bar(Vector3(w / 2.0 + t / 2.0, 0, 0.02), Vector3(t, h + t * 2.0, d))
	_add_frame_bar(Vector3(0, 0, -0.06), Vector3(w + t * 2.0, h + t * 2.0, 0.06))

func _build_plaque() -> void:
	var h := canvas_size.y
	var card := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.orientation = PlaneMesh.FACE_Z
	plane.size = Vector2(0.66, 0.26)
	var card_mat := StandardMaterial3D.new()
	card_mat.albedo_color = Color(0.98, 0.97, 0.94, 1)
	card_mat.roughness = 0.75
	card.mesh = plane
	card.material_override = card_mat
	card.position = Vector3(0, -h / 2.0 - 0.22, 0.01)
	$Plaque.add_child(card)
	var label := Label3D.new()
	label.text = "%s - %s, %d" % [_title, _artist, _year]
	label.position = Vector3(0, -h / 2.0 - 0.22, 0.03)
	label.font_size = 38
	label.pixel_size = 0.004
	label.modulate = Color(0.22, 0.18, 0.15, 1)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	$Plaque.add_child(label)

func _setup_interact() -> void:
	var area: Area3D = $InteractArea
	area.add_to_group("interactable")
	area.set_meta("art_id", art_id)
	area.set_meta("art_type", "painting")
	area.set_meta("art_texture", _art_texture)
