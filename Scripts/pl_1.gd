extends CharacterBody2D

# --- SETTINGS ---
var normal_speed = 80.0
var transformed_speed = 150.0
var dash_speed = 400.0
var health = 100.0
var is_transformed = false

# --- STATES ---
var is_down = false 
var is_dead = false 
var is_escaped = false # NEW: Tells Goblins to stop chasing
var is_dashing = false
var dash_timer = 0.0

# --- ATTACK STATES ---
var is_attacking = false
var attack_combo = 0
var attack_buffer = false
var hit_enemies = [] 
var hazard_cooldown = 0.0

var normal_scale = Vector2(1.0, 1.0)
var transformed_scale = Vector2(0.6, 0.6) 

var health_bar: ProgressBar
@onready var attack_hitbox = $AttackHitbox
@onready var sprite = $AnimatedSprite2D

func _ready():
	health = Global.p1_health
	is_down = Global.p1_is_down
	
	health_bar = get_tree().get_first_node_in_group("Player1Health")
	if health_bar:
		health_bar.value = health
		
	if not sprite.animation_finished.is_connected(_on_animation_finished):
		sprite.animation_finished.connect(_on_animation_finished)
		
	if not attack_hitbox.body_entered.is_connected(_on_attack_hitbox_body_entered):
		attack_hitbox.body_entered.connect(_on_attack_hitbox_body_entered)
	
	attack_hitbox.set_deferred("monitoring", false)

func _physics_process(delta):
	if is_down or is_dead or is_escaped:
		velocity = Vector2.ZERO
		move_and_slide()
		return 

	# 1. ATTACK INPUT
	if Input.is_action_just_pressed("attack") and not is_attacking:
		start_attack()
	elif Input.is_action_just_pressed("attack") and is_attacking and attack_combo == 1:
		attack_buffer = true 

	# 2. TRANSFORMATION
	if Input.is_action_just_pressed("transform"):
		is_transformed = !is_transformed
		if is_transformed:
			sprite.scale = transformed_scale
			print("Transformed ON (Losing HP)")
		else:
			sprite.scale = normal_scale
			print("Transformed OFF")

	# 3. HEALTH DRAIN (Only if transformed)
	if is_transformed:
		health -= 5.0 * delta 
		if health_bar:
			health_bar.value = health
		if health <= 0:
			die()

	# 4. DASH
	if Input.is_action_just_pressed("dash") and is_transformed and not is_dashing:
		is_dashing = true
		dash_timer = 0.2 
		
	if is_dashing:
		dash_timer -= delta
		velocity = velocity * (dash_speed / 80.0) 
		if dash_timer <= 0:
			is_dashing = false
			velocity = velocity.normalized() * normal_speed

	# 5. MOVEMENT (Allows moving while attacking)
	var direction = Input.get_vector("left", "right", "up", "down")
	var current_speed = transformed_speed if is_transformed else normal_speed
	
	if is_attacking:
		current_speed = current_speed * 0.5 
	
	if direction != Vector2.ZERO and not is_dashing:
		velocity = direction * current_speed
		
		if not is_attacking:
			sprite.play("walk")
			
		if direction.x > 0:
			sprite.flip_h = false
			attack_hitbox.position.x = abs(attack_hitbox.position.x) 
		elif direction.x < 0:
			sprite.flip_h = true
			attack_hitbox.position.x = -abs(attack_hitbox.position.x) 
	elif not is_dashing:
		velocity = Vector2.ZERO
		if not is_attacking:
			sprite.play("idle")
		
	hazard_cooldown -= delta
	check_for_spikes()
	move_and_slide()

# --- ATTACK LOGIC ---
func start_attack():
	is_attacking = true
	attack_combo += 1
	hit_enemies.clear() 
	
	sprite.play("attack" + str(attack_combo))
	attack_hitbox.set_deferred("monitoring", true)

func _on_animation_finished():
	if sprite.animation.begins_with("attack"):
		attack_hitbox.set_deferred("monitoring", false)
		
		if attack_buffer and attack_combo == 1:
			attack_buffer = false
			start_attack() 
		else:
			is_attacking = false
			attack_combo = 0 
			sprite.play("idle")
			
	elif sprite.animation == "death":
		go_down()

func _on_attack_hitbox_body_entered(body):
	if body.has_method("take_damage") and not hit_enemies.has(body):
		hit_enemies.append(body)
		
		var knockback_dir = (body.global_position - global_position).normalized()
		var knockback_force = 300.0 
		
		if attack_combo == 1:
			body.take_damage(10) 
			if body.has_method("apply_knockback"):
				body.apply_knockback(knockback_dir * knockback_force)
		elif attack_combo == 2:
			body.take_damage(30) 
			if body.has_method("apply_knockback"):
				body.apply_knockback(knockback_dir * (knockback_force * 2)) 

# --- DAMAGE & DEATH ---
func take_damage(amount):
	if is_down or is_dead or is_escaped or sprite.animation == "death": return 
	
	if is_attacking and attack_combo == 2:
		attack_hitbox.set_deferred("monitoring", false) # FIXED HERE
		is_attacking = false
		attack_combo = 0
		sprite.play("idle")
	
	Global.p1_take_damage(amount)
	health = Global.p1_health
	
	if health_bar:
		health_bar.value = health
		
	if health <= 0:
		die()

func die():
	is_dead = true 
	is_attacking = false
	is_transformed = false
	sprite.scale = normal_scale
	sprite.play("death")
	velocity = Vector2.ZERO

func go_down():
	is_down = true
	Global.p1_is_down = true
	sprite.modulate = Color(0.5, 0.5, 0.5, 0.5) 
	print("Player 1 is DOWN!")

func revive():
	if is_down:
		is_down = false
		is_dead = false
		Global.p1_is_down = false
		Global.p1_health = 100.0
		health = 100.0
		if health_bar:
			health_bar.value = health
		sprite.modulate = Color(1, 1, 1, 1) 
		sprite.play("idle")
# --- SPIKE HAZARD DETECTION ---
func check_for_spikes():
	if hazard_cooldown > 0: return
	
	var tilemap = get_parent().get_node_or_null("VerseA")
	
	# Safety check: Make sure tilemap exists AND has a TileSet
	if tilemap and tilemap.tile_set != null:
		# Check the position slightly below the player's feet
		var check_pos = global_position + Vector2(0, 15) 
		var map_pos = tilemap.local_to_map(tilemap.to_local(check_pos))
		var tile_data = tilemap.get_cell_tile_data(map_pos)
		
		if tile_data:
			if tile_data.get_custom_data("is_hazard") == true:
				print("Player hit spikes!")
				take_damage(15)
				hazard_cooldown = 1.0 # 1 second invincibility
