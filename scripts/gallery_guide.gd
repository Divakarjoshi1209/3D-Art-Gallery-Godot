extends Control

## Simple labeled museum map/list overlay. Opened from the main menu or the
## pause menu; the back button simply hides the overlay again.

func show_guide() -> void:
	visible = true

func _on_back_pressed() -> void:
	visible = false
