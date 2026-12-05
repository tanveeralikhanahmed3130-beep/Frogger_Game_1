extends CharacterBody2D

var speed = 60.0
var target: Node2D = null
var damage_cooldown = 0.0

func _ready():
	target = get_tree().get_first_node_in_group("Player1")
	if target == null:
		target = get_node_or_null("../Player1")

func _physics_process(delta):
	if target != null and is_instance_valid(target):
		
		# 1. Stop attacking if Player 1 is down
		if target.is_down:
			velocity = Vector2.ZERO
			move_and_slide() # Still need this so it doesn't slide forever
			# Optional: $AnimatedSprite2D.play("idle") 
			return
			
		# 2. Chase the player
		var direction = global_position.direction_to(target.global_position)
		velocity = direction * speed
		move_and_slide()
		
		# 3. Flip sprite (Only flip if not exactly on top of player, to stop ugly jitter)
		var distance = global_position.distance_to(target.global_position)
		if distance > 10:
			if direction.x > 0:
				$AnimatedSprite2D.flip_h = false
			elif direction.x < 0:
				$AnimatedSprite2D.flip_h = true
			
		# 4. Damage the player if close
		damage_cooldown -= delta
		if distance < 50: 
			if damage_cooldown <= 0: 
				if target.has_method("take_damage"):
					target.take_damage(10)
					damage_cooldown = 1.0
