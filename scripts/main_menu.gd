extends Control

## Main menu entry scene. Start Exploring switches to the gallery scene;
## guide and settings open as in-scene overlays; Exit quits the game.

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/gallery.tscn")

func _on_guide_pressed() -> void:
	%Guide.show_guide()

func _on_settings_pressed() -> void:
	%Settings.show_settings()

func _on_exit_pressed() -> void:
	get_tree().quit()
