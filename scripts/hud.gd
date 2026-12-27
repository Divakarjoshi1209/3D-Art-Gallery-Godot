extends CanvasLayer

## In-game HUD: crosshair, controls hint and the interaction prompt shown
## and hidden by the player's interaction raycast.

@onready var prompt_label: Label = $Root/PromptLabel

func set_prompt(text: String) -> void:
	prompt_label.text = text
	prompt_label.visible = not text.is_empty()
