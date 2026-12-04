extends CharacterBody2D

# Holy i ,made a lotta changes guess player isn"t gonna be same script then 
var normal_speed = 80.0
var transformed_speed = 150.0
var health = 100.0
var is_transformed = false

# (adjust 0.6 imp)
var normal_scale = Vector2(1.0, 1.0)
var transformed_scale = Vector2(0.6, 0.6) 

# health don't remove!
var health_bar: ProgressBar

func _ready():

	health_bar = get_tree().get_first_node_in_group("Player1Health")
	if health_bar:
		health_bar.value = health
# Transformation
func _physics_process(delta):

	if Input.is_action_just_pressed("transform"):
		is_transformed = !is_transformed
		

		if is_transformed:
			$AnimatedSprite2D.scale = transformed_scale
		else:
			$AnimatedSprite2D.scale = normal_scale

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
