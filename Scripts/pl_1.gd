extends CharacterBody2D

# --- SETTINGS ---
var normal_speed = 80.0
var transformed_speed = 150.0
var dash_speed = 400.0
var health = 100.0
var is_transformed = false

# --- STATES ---
var is_down = false 
var is_dashing = false
var dash_timer = 0.0

var normal_scale = Vector2(1.0, 1.0)
var transformed_scale = Vector2(0.6, 0.6) 

var health_bar: ProgressBar

func _ready():
	# Sync health with the Global manager
	health = Global.p1_health
	is_down = Global.p1_is_down
	
	health_bar = get_tree().get_first_node_in_group("Player1Health")
	if health_bar:
		health_bar.value = health

func _physics_process(delta):
	if is_down:
		velocity = Vector2.ZERO
		move_and_slide()
		return 

	# 1. TRANSFORMATION
	if Input.is_action_just_pressed("transform"):
		is_transformed = !is_transformed
		if is_transformed:
			$AnimatedSprite2D.scale = transformed_scale
		else:
			$AnimatedSprite2D.scale = normal_scale

	# 2. HEALTH DRAIN (While Transformed)
	if is_transformed:
		health -= 5.0 * delta 
		if health_bar:
			health_bar.value = health
		
		if health <= 0:
			go_down()

	# 3. DASH
	if Input.is_action_just_pressed("dash") and is_transformed and not is_dashing:
		is_dashing = true
		dash_timer = 0.2 
		
	if is_dashing:
		dash_timer -= delta
		velocity = velocity * (dash_speed / 80.0) 
		if dash_timer <= 0:
			is_dashing = false
			velocity = velocity.normalized() * normal_speed

	# 4. MOVEMENT & ANIMATIONS
	var direction = Input.get_vector("left", "right", "up", "down")
	var current_speed = transformed_speed if is_transformed else normal_speed
	
	if direction != Vector2.ZERO and not is_dashing:
		velocity = direction * current_speed
		
		if is_transformed:
			$AnimatedSprite2D.play("transformed_walk")
		else:
			$AnimatedSprite2D.play("walk")
			
		if direction.x > 0:
			$AnimatedSprite2D.flip_h = false
		elif direction.x < 0:
			$AnimatedSprite2D.flip_h = true
	elif not is_dashing:
		velocity = Vector2.ZERO
		if is_transformed:
			$AnimatedSprite2D.play("transformed_idle")
		else:
			$AnimatedSprite2D.play("idle")
			
	move_and_slide()

# --- DAMAGE & DEATH ---
func take_damage(amount):
	if is_down: return 
	
	Global.p1_take_damage(amount)
	health = Global.p1_health
	
	if health_bar:
		health_bar.value = health
		
	if health <= 0:
		go_down()

func go_down():
	is_down = true
	is_transformed = false
	$AnimatedSprite2D.scale = normal_scale
	$AnimatedSprite2D.modulate = Color(0.5, 0.5, 0.5, 0.5) 
	print("Player 1 is DOWN!")

# --- REVIVE (Called by the Altar) ---
func revive():
	if is_down:
		is_down = false
		Global.p1_revive() # Resets Global health to 100
		health = 100.0
		
		if health_bar:
			health_bar.value = health
			
		$AnimatedSprite2D.modulate = Color(1, 1, 1, 1) 
		print("Player 1 REVIVED!")
