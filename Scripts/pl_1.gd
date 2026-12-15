extends CharacterBody2D

var normal_speed = 100.0
var transformed_speed = 130.0
var dash_speed = 160.0
var health = 300.0
var is_transformed = false

var is_down = false 
var is_dead = false 
var is_escaped = false 
var is_dashing = false
var dash_timer = 0.0
var hazard_cooldown = 0.0

var is_attacking = false
var attack_combo = 0
var attack_buffer = false
var hit_enemies = [] 

var normal_scale = Vector2(1.0, 1.0)
var transformed_scale = Vector2(0.6, 0.6) 

var health_bar: ProgressBar
@onready var attack_hitbox = $AttackHitbox
@onready var sprite = $AnimatedSprite2D

func _ready():
	add_to_group("Player1")
	health = Global.p1_health
	is_down = Global.p1_is_down
	health_bar = get_tree().get_first_node_in_group("Player1Health")
	if health_bar: health_bar.value = health
		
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

	if Input.is_action_just_pressed("attack") and not is_attacking:
		start_attack()
	elif Input.is_action_just_pressed("attack") and is_attacking and attack_combo == 1:
		attack_buffer = true 

	if Input.is_action_just_pressed("transform"):
		is_transformed = !is_transformed
		if is_transformed: sprite.scale = transformed_scale
		else: sprite.scale = normal_scale

	if is_transformed:
		health -= 5.0 * delta 
		if health_bar: health_bar.value = health
		if health <= 0: die()

	if Input.is_action_just_pressed("dash") and is_transformed and not is_dashing:
		is_dashing = true
		dash_timer = 0.2 
		
	if is_dashing:
		dash_timer -= delta
		velocity = velocity * (dash_speed / 80.0) 
		if dash_timer <= 0:
			is_dashing = false
			velocity = velocity.normalized() * normal_speed

	var direction = Input.get_vector("left", "right", "up", "down")
	var current_speed = transformed_speed if is_transformed else normal_speed
	
	if is_attacking: current_speed = current_speed * 0.5 
	
	if direction != Vector2.ZERO and not is_dashing:
		velocity = direction * current_speed
		if not is_attacking: sprite.play("walk")
		if direction.x > 0:
			sprite.flip_h = false
			attack_hitbox.position.x = abs(attack_hitbox.position.x) 
		elif direction.x < 0:
			sprite.flip_h = true
			attack_hitbox.position.x = -abs(attack_hitbox.position.x) 
	elif not is_dashing:
		velocity = Vector2.ZERO
		if not is_attacking: sprite.play("idle")
			
	move_and_slide()

	hazard_cooldown -= delta
	check_for_spikes()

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

func _on_attack_hitbox_body_entered(body):
	if body.has_method("take_damage") and not hit_enemies.has(body):
		hit_enemies.append(body)
		var knockback_dir = (body.global_position - global_position).normalized()
		var knockback_force = 300.0 
		if attack_combo == 1:
			body.take_damage(10) 
			if body.has_method("apply_knockback"): body.apply_knockback(knockback_dir * knockback_force)
		elif attack_combo == 2:
			body.take_damage(30) 
			if body.has_method("apply_knockback"): body.apply_knockback(knockback_dir * (knockback_force * 2)) 

# --- THE FUNCTION THAT WAS MISSING ---
func take_damage(amount):
	if is_down or is_dead or is_escaped or sprite.animation == "death": return 
	if is_attacking and attack_combo == 2:
		attack_hitbox.set_deferred("monitoring", false)
		is_attacking = false
		attack_combo = 0
		sprite.play("idle")
	
	Global.p1_take_damage(amount)
	health = Global.p1_health
	if health_bar: health_bar.value = health
	if health <= 0: die()

func heal(amount):
	if is_down or is_dead: return
	health += amount
	if health > 100.0: health = 100.0
	Global.p1_health = health
	if health_bar: health_bar.value = health

func die():
	is_dead = true 
	is_down = true 
	Global.p1_is_down = true
	is_attacking = false
	is_transformed = false
	sprite.scale = normal_scale
	sprite.play("death")
	sprite.modulate = Color(0.5, 0.5, 0.5, 0.5) 
	velocity = Vector2.ZERO

func revive():
	if is_down:
		is_down = false
		is_dead = false
		Global.p1_is_down = false
		Global.p1_health = 100.0
		health = 100.0
		if health_bar: health_bar.value = health
		sprite.modulate = Color(1, 1, 1, 1) 
		sprite.play("idle")

func check_for_spikes():
	if hazard_cooldown > 0: return
	var tilemap = get_parent().get_node_or_null("VerseA")
	if tilemap and tilemap.tile_set != null:
		var check_pos = global_position + Vector2(0, 15) 
		var map_pos = tilemap.local_to_map(tilemap.to_local(check_pos))
		var tile_data = tilemap.get_cell_tile_data(map_pos)
		if tile_data and tile_data.get_custom_data("is_hazard") == true:
			take_damage(15)
			hazard_cooldown = 1.0
