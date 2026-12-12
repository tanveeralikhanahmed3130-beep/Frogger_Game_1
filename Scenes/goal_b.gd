extends Area2D

var is_completed = false
var is_animating = false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.name == "Pl_2" and not is_completed and not is_animating:
		
		# Look for the ExitDoor in the main scene
		var exit_door = get_parent().get_node_or_null("ExitDoor")
		
		# Check if Player 1 has already opened the door
		if exit_door and exit_door.p1_at_door:
			is_animating = true
			
			# 1. Freeze Player 2
			body.velocity = Vector2.ZERO
			body.set_physics_process(false)
			print("✨ Player 2 reached the goal! Playing animation...")
			
			# 2. Play the goal animation
			if has_node("AnimatedSprite2D"):
				# Make sure you have an animation named "activate"!
				$AnimatedSprite2D.play("activate")
				
				# 3. WAIT for the animation to finish
				await $AnimatedSprite2D.animation_finished
			
			# 4. Complete the level
			is_completed = true
			print("🚨 LEVEL COMPLETE! BOTH PLAYERS ESCAPED!")
			show_win_screen()
			
		else:
			# Player 2 got here first
			print("🔒 Goal is locked. Player 1 must reach the Exit Door first!")
			
			# Optional: If you want to show they can't finish yet, play idle animation
			if has_node("AnimatedSprite2D"):
				$AnimatedSprite2D.play("idle")

func show_win_screen():
	print("==============")
	print("JAIL MODE COMPLETE")
	print("==============")
