extends Node2D
#Verse Shifting Ig it should work tho i spet hours on this single feature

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

	# FiX ThE ChArACTeRS tO THE VERSE!!! GO To YOur OWn BAse
	#if is_verse_a:
 
		#$Player1.visible = true
		#$Player1.set_physics_process(true) 
		
		#$Pl_2.visible = false
		#$Pl_2.set_physics_process(false)
	#else:
		#$Player1.visible = false
		#$Player1.set_physics_process(false)
		
		#$Pl_2.visible = true
		#$Pl_2.set_physics_process(true)
