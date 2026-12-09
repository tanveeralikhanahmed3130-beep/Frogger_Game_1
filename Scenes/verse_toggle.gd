extends CheckButton

func _ready():
	button_pressed = Global.verse_shifting_enabled
	toggled.connect(_on_toggled)

func _on_toggled(toggled_on: bool):
	Global.verse_shifting_enabled = toggled_on
	var main_scene = get_tree().current_scene
	if main_scene and main_scene.has_method("_update_verses"):
		main_scene.is_verse_a = toggled_on
		main_scene._update_verses()
