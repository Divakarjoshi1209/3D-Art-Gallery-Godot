extends Control

## Mouse sensitivity settings overlay. Persists to GalleryState (session)
## and to a small user:// settings.cfg file (next launch).

const CONFIG_PATH := "user://settings.cfg"

@onready var slider: HSlider = $Root/Center/Panel/Margin/VBox/SensitivitySlider
@onready var value_label: Label = $Root/Center/Panel/Margin/VBox/ValueLabel

func _ready() -> void:
	_load_config()
	_on_sensitivity_changed(slider.value)

func show_settings() -> void:
	visible = true

func _on_sensitivity_changed(value: float) -> void:
	GalleryState.sensitivity_scale = value
	value_label.text = "%d%%" % int(round(value * 100.0))

func _on_back_pressed() -> void:
	_save_config()
	visible = false

func _load_config() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CONFIG_PATH) == OK:
		var v: float = cfg.get_value("settings", "sensitivity", 1.0)
		slider.value = clampf(v, 0.25, 3.0)

func _save_config() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("settings", "sensitivity", slider.value)
	cfg.save(CONFIG_PATH)
