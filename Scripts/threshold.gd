extends Node2D

var is_verse_a: bool = true

func _ready():
	_update_verses()

func _input(event):
	if event.is_action_pressed("verse_shift"):
		is_verse_a = !is_verse_a
		_update_verses()

func _update_verses():
	# Toggle Maps
	$VerseA.visible = is_verse_a
	$VerseA.collision_enabled = is_verse_a
	
	$VerseB.visible = !is_verse_a
	$VerseB.collision_enabled = !is_verse_a
	
	# Toggle Player 1
	$Player1.visible = is_verse_a
	$Player1.set_physics_process(is_verse_a)
	$Player1/Camera2D.enabled = is_verse_a
	
	# Toggle Player 2
	$Pl_2.visible = !is_verse_a
	$Pl_2.set_physics_process(!is_verse_a)
	$Pl_2/Camera2D.enabled = !is_verse_a
