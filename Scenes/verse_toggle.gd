extends CheckButton

func _ready():
	# Match the button to the current global setting on startup
	button_pressed = Global.verse_shifting_enabled
	# Connect the signal via code so you don't have to use the Node tab
	toggled.connect(_on_toggled)

func _on_toggled(toggled_on: bool):
	# Update the global setting
	Global.verse_shifting_enabled = toggled_on
	
	# Find the main scene script and tell it to update immediately
	var main_node = get_parent().get_parent()
	if main_node.has_method("_update_verses"):
		main_node._update_verses()
