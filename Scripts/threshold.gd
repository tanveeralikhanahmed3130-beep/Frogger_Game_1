extends Node2D

var is_verse_a: bool = true

func _ready():
	_update_verses()

func _input(event):
	if event.is_action_pressed("verse_shift"):
		is_verse_a = !is_verse_a
		_update_verses()

func _update_verses():
	# Safely toggle the maps
	if has_node("VerseA"):
		$VerseA.visible = is_verse_a
		$VerseA.collision_enabled = is_verse_a
		
	if has_node("VerseB"):
		$VerseB.visible = !is_verse_a
		$VerseB.collision_enabled = !is_verse_a
