extends Node2D

var is_verse_a: bool = true

func _ready():
	_update_verses()

func _input(event):
	if event.is_action_pressed("verse_shift"):
		is_verse_a = !is_verse_a
		_update_verses()

func _update_verses():
	if is_verse_a:
		# --- VERSE A ACTIVE ---
		$VerseA.visible = true
		$VerseA.collision_enabled = true
		$VerseB.visible = false
		$VerseB.collision_enabled = false
		
		# Player 1 ON, Mage OFF
		$Player1.visible = true
		$Player1.set_physics_process(true)
		$Pl_2.visible = false
		$Pl_2.set_physics_process(false)
		
		# Cameras
		if $Player1.has_node("Camera2D"): 
			$Player1/Camera2D.enabled = true
		if $Pl_2.has_node("Camera2D"): 
			$Pl_2/Camera2D.enabled = false
			
		# Physics
		toggle_platforms($VerseA, true)
		toggle_platforms($VerseB, false)
		
	else:
		# --- VERSE B ACTIVE ---
		$VerseA.visible = false
		$VerseA.collision_enabled = false
		$VerseB.visible = true
		$VerseB.collision_enabled = true
		
		# Player 1 OFF, Mage ON
		$Player1.visible = false
		$Player1.set_physics_process(false)
		$Pl_2.visible = true
		$Pl_2.set_physics_process(true)
		
		# Cameras
		if $Player1.has_node("Camera2D"): 
			$Player1/Camera2D.enabled = false
		if $Pl_2.has_node("Camera2D"): 
			$Pl_2/Camera2D.enabled = true
			
		# Physics
		toggle_platforms($VerseA, false)
		toggle_platforms($VerseB, true)

# This function loops through and turns platform collisions on/off
func toggle_platforms(node, enabled: bool):
	if node is CollisionObject2D:
		node.set_collision_layer_value(1, enabled)
		node.set_collision_mask_value(1, enabled)
	for child in node.get_children():
		toggle_platforms(child, enabled)
