extends CharacterBody2D

var speed = 60.0
var target: Node2D = null
var damage_cooldown = 0.0

# This grabs the NavigationAgent2D we just added
@onready var nav_agent = $NavigationAgent2D

func _ready():
	# Find Player 1
	target = get_tree().get_first_node_in_group("Player1")
	if target == null:
		print("🚨 Goblin ERROR: Player 1 is NOT in the group 'Player1'!")

func _physics_process(delta):
	if target != null and is_instance_valid(target):
		
		# 1. Stop if Player 1 is down
		if target.get("is_down") == true:
			velocity = Vector2.ZERO
			move_and_slide()
			return 
			
		# 2. Tell the Navigation Agent where the player is
		nav_agent.target_position = target.global_position
		
		# 3. Get the next coordinate to walk towards
		var next_path_position = nav_agent.get_next_path_position()
		var direction = global_position.direction_to(next_path_position)
		
		# 4. Move the Goblin
		velocity = direction * speed
		move_and_slide()
		
		# 5. Flip the sprite so it faces the player
		if direction.x > 0:
			$AnimatedSprite2D.flip_h = false
		elif direction.x < 0:
			$AnimatedSprite2D.flip_h = true
			
		# 6. Damage Player 1
		damage_cooldown -= delta
		var distance = global_position.distance_to(target.global_position)
		if distance < 50 and damage_cooldown <= 0:
			if target.has_method("take_damage"):
				target.take_damage(10)
				damage_cooldown = 1.0
