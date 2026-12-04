extends CharacterBody2D

var speed = 60.0
var target: Node2D = null

func _ready():
	# Huh wonder what it does find player automatically
	target = get_tree().get_first_node_in_group("Player1")

func _physics_process(delta):
	if target != null and is_instance_valid(target):
		
		var direction = global_position.direction_to(target.global_position)
		
		velocity = direction * speed
		move_and_slide()
		
		# Oh yeah u can't escape wait lemme flip first
		if direction.x > 0:
			$AnimatedSprite2D.flip_h = false
		elif direction.x < 0:
			$AnimatedSprite2D.flip_h = true
