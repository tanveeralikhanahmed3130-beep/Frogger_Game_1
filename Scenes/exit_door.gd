extends Area2D

var p1_at_door = false
var is_opening = false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.name == "Player1" and not p1_at_door and not is_opening:
		is_opening = true
		p1_at_door = true
		
		# 1. Make Player 1 invincible and safe from Goblins
		body.is_escaped = true 
		
		# 2. Freeze Player 1 at the door
		body.velocity = Vector2.ZERO
		body.set_physics_process(false)
		
		print("🚪 Player 1 is safe at the exit! Waiting for Player 2 to finish the parkour...")
