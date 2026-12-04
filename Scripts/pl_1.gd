extends CharacterBody2D

# --- SETTINGS ---
var normal_speed = 80.0
var transformed_speed = 150.0
var health = 100.0
var is_transformed = false

# Scale variables (adjust 0.6 if needed)
var normal_scale = Vector2(1.0, 1.0)
var transformed_scale = Vector2(0.6, 0.6) 

# UI Variable
var health_bar: ProgressBar

func _ready():
	# Automatically finds the health bar in the group
	health_bar = get_tree().get_first_node_in_group("Player1Health")
	if health_bar:
		health_bar.value = health

func _physics_process(delta):
	# 1. TRANSFORMATION INPUT
	if Input.is_action_just_pressed("transform"):
		is_transformed = !is_transformed
		
		# Scale ONLY the sprite
		if is_transformed:
			$AnimatedSprite2D.scale = transformed_scale
		else:
			$AnimatedSprite2D.scale = normal_scale

	# 2. HEALTH DRAIN & DEATH CHECK
	if is_transformed:
		health -= 20.0 * delta 
		if health_bar:
			health_bar.value = health
		
		if health <= 0:
			is_transformed = false
			health = 100.0
			$AnimatedSprite2D.scale = normal_scale
			if health_bar:
				health_bar.value = health

	# 3. MOVEMENT & ANIMATIONS
	var direction = Input.get_vector("left", "right", "up", "down")
	var current_speed = transformed_speed if is_transformed else normal_speed
	
	if direction != Vector2.ZERO:
		velocity = direction * current_speed
		
		if is_transformed:
			$AnimatedSprite2D.play("transformed_walk")
		else:
			$AnimatedSprite2D.play("walk")
			
		if direction.x > 0:
			$AnimatedSprite2D.flip_h = false
		elif direction.x < 0:
			$AnimatedSprite2D.flip_h = true
	else:
		velocity = Vector2.ZERO
		if is_transformed:
			$AnimatedSprite2D.play("transformed_idle")
		else:
			$AnimatedSprite2D.play("idle")
			
	move_and_slide()
