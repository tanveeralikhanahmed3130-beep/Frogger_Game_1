extends Node2D

var is_verse_a: bool = true

func _ready():
	_update_verses()
func _input(event):
		
		if event.is_action_pressed("verse_shift"):
			is_verse_a = !is_verse_a
			_update_verses()
func _update_verses():
	$VerseA.visible = is_verse_a
	$VerseA.collision_enabled = is_verse_a
	
	$VerseB.visible = !is_verse_a
	$VerseB.collision_enabled = !is_verse_a

	# FIX THE CHARACTERS TO THE VERSE
	if is_verse_a:
		# Show and activate Player 1
		$Player1.visible = true
		$Player1.set_physics_process(true) 
		
		# Hide and freeze Player 2
		$Pl_2.visible = false
		$Pl_2.set_physics_process(false)
	else:
		# Hide and freeze Player 1
		$Player1.visible = false
		$Player1.set_physics_process(false)
		
		# Show and activate Player 2
		$Pl_2.visible = true
		$Pl_2.set_physics_process(true)
