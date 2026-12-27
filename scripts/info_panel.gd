extends CanvasLayer

## Museum information card shown when the player inspects an artwork or
## sculpture. Reads metadata from GalleryData and displays an image when a
## real artwork texture is assigned; otherwise it shows a title monogram.
## While open, gameplay input is frozen and the mouse is visible.

@onready var art_image: TextureRect = $Root/Card/Margin/VBox/ImageBox/ArtImage
@onready var art_monogram: Label = $Root/Card/Margin/VBox/ImageBox/ArtMonogram
@onready var title_label: Label = $Root/Card/Margin/VBox/TitleLabel
@onready var subtitle_label: Label = $Root/Card/Margin/VBox/SubtitleLabel
@onready var desc_label: Label = $Root/Card/Margin/VBox/DescLabel

func show_panel(data: Dictionary) -> void:
	GalleryState.panel_open = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var meta: Dictionary = {}
	var id: String = str(data.get("id", ""))
	if data.get("type", "painting") == "sculpture":
		meta = GalleryData.SCULPTURES.get(id, {})
	else:
		meta = GalleryData.ARTWORKS.get(id, {})
	title_label.text = str(meta.get("title", "Untitled"))
	var year: int = int(meta.get("year", 0))
	subtitle_label.text = "Artist: %s  -  Year: %d" % [str(meta.get("artist", "Unknown")), year]
	desc_label.text = str(meta.get("description", ""))
	var tex: Variant = data.get("texture", null)
	if tex is Texture2D:
		art_image.texture = tex
		art_image.visible = true
		art_monogram.visible = false
	else:
		art_image.texture = null
		art_image.visible = false
		art_monogram.visible = true
		art_monogram.text = _monogram(title_label.text)
	$Root.visible = true
	visible = true

func close_panel() -> void:
	$Root.visible = false
	visible = false
	GalleryState.panel_open = false
	if not GalleryState.paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _unhandled_input(event: InputEvent) -> void:
	if GalleryState.panel_open and event.is_action_pressed("ui_cancel"):
		close_panel()
		get_viewport().set_input_as_handled()

func _on_close_pressed() -> void:
	close_panel()

func _monogram(title: String) -> String:
	var words := title.split(" ", false)
	var out := ""
	for w in words:
		if w.length() > 0:
			out += w.substr(0, 1).to_upper()
	return out
