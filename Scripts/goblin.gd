extends CharacterBody2D

var speed = 60.0
var health = 20.0
var target: Node2D = null
var damage_cooldown = 1.0

var knockback_velocity = Vector2.ZERO
var knockback_timer = 0.0

# --- DESPAWN VARIABLES ---
@export var despawn_distance: float = 1200.0  
var time_out_of_sight = 0.0
var max_time_out_of_sight = 5.0 

@onready var nav_agent = $NavigationAgent2D
@onready var sprite = $AnimatedSprite2D

func _ready():
	add_to_group("Enemies") 
	target = get_tree().get_first_node_in_group("Player1")

func _physics_process(delta):
	if knockback_timer > 0:
		knockback_timer -= delta
		velocity = knockback_velocity
		move_and_slide()
		return 

	if target != null and is_instance_valid(target):
		
		var distance_to_player = global_position.distance_to(target.global_position)
		
		# DESPAWN LOGIC
		if distance_to_player > despawn_distance:
			time_out_of_sight += delta
			if time_out_of_sight > max_time_out_of_sight:
				queue_free() # Deletes the goblin
				return
		else:
			time_out_of_sight = 0.0 

		if target.get("is_down") == true or target.get("is_escaped") == true:
			velocity = Vector2.ZERO
			move_and_slide()
			sprite.modulate = Color(0.5, 0.5, 0.5, 0.7) 
			return 
			
		sprite.modulate = Color(1, 1, 1, 1)
		
		nav_agent.target_position = target.global_position
		var next_path_position = nav_agent.get_next_path_position()
		var direction = global_position.direction_to(next_path_position)
		
		velocity = direction * speed
		move_and_slide()
		
		if direction.x > 0:
			sprite.flip_h = false
		elif direction.x < 0:
			sprite.flip_h = true
			
		damage_cooldown -= delta
		if distance_to_player < 50 and damage_cooldown <= 0:
			if target.has_method("take_damage") and not target.is_down and not target.is_escaped:
				target.take_damage(10)
				damage_cooldown = 1.0

func take_damage(amount):
	health -= amount
	sprite.modulate = Color(1, 0, 0)
	await get_tree().create_timer(0.1).timeout
	
	if health <= 0:
		queue_free() 
	else:
		if target != null and (target.is_down or target.is_escaped):
			sprite.modulate = Color(0.5, 0.5, 0.5, 0.7)
		else:
			sprite.modulate = Color(1, 1, 1, 1)

func apply_knockback(force: Vector2):
	knockback_velocity = force
	knockback_timer = 0.2
