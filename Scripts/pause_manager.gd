extends Node

var pause_layer: CanvasLayer
var pause_panel: ColorRect
var is_paused: bool = false

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()

func _build_ui():
	pause_layer = CanvasLayer.new()
	pause_layer.layer = 100
	pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(pause_layer)

	pause_panel = ColorRect.new()
	pause_panel.color = Color(0, 0, 0, 0.65)
	pause_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_layer.add_child(pause_panel)

	var vbox = VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 18)
	pause_panel.add_child(vbox)

	var title = Label.new()
	title.text = "PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	vbox.add_child(title)

	var resume_btn = Button.new()
	resume_btn.text = "Resume"
	resume_btn.custom_minimum_size = Vector2(220, 48)
	resume_btn.pressed.connect(_toggle_pause)
	vbox.add_child(resume_btn)

	var restart_btn = Button.new()
	restart_btn.text = "Restart Mode"
	restart_btn.custom_minimum_size = Vector2(220, 48)
	restart_btn.pressed.connect(_restart)
	vbox.add_child(restart_btn)

	var menu_btn = Button.new()
	menu_btn.text = "Main Menu"
	menu_btn.custom_minimum_size = Vector2(220, 48)
	menu_btn.pressed.connect(_to_menu)
	vbox.add_child(menu_btn)

	pause_panel.visible = false

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			var current = get_tree().current_scene
			if current and current.name == "MainMenu":
				return
			_toggle_pause()

func _toggle_pause():
	is_paused = !is_paused
	get_tree().paused = is_paused
	pause_panel.visible = is_paused

func _restart():
	is_paused = false
	get_tree().paused = false
	pause_panel.visible = false
	Global.p1_health = 300.0
	Global.p1_is_down = false
	get_tree().reload_current_scene()

func _to_menu():
	is_paused = false
	get_tree().paused = false
	pause_panel.visible = false
	Global.p1_health = 300.0
	Global.p1_is_down = false
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
