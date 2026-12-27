extends CanvasLayer

## Pause overlay toggled by the player's ui_cancel (Esc). Opening the pause
## menu always frees the mouse; closing it restores mouse capture through
## the player. Also hosts the Guide and Settings overlays.

@onready var guide: Control = $Root/Guide
@onready var settings: Control = $Root/Settings

func toggle_pause() -> void:
	if visible:
		_close()
	else:
		show()
		GalleryState.paused = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _close() -> void:
	hide()
	guide.visible = false
	settings.visible = false
	GalleryState.paused = false
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("resume_input"):
		player.resume_input()

func _on_resume_pressed() -> void:
	_close()

func _on_guide_pressed() -> void:
	guide.show_guide()

func _on_settings_pressed() -> void:
	settings.show_settings()

func _on_menu_pressed() -> void:
	hide()
	GalleryState.paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
