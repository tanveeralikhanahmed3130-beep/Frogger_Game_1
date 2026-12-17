extends CharacterBody2D

var speed: float = 48.0
var health: float = 600.0
var damage_cooldown: float = 0.0
var is_dead: bool = false
var is_phase_2: bool = false
var spawn_timer: float = 5.0
var orb_timer: float = 2.6

var arena_rect: Rect2 = Rect2(-300, -200, 600, 400)
var arena_inset: float = 60.0

@export var minion_scene: PackedScene
@export var max_minions: int = 4
@export var orb_speed: float = 220.0
@export var orb_damage: float = 10.0
@export var melee_damage: float = 12.0

@onready var health_bar = get_node_or_null("HealthBar")
@onready var sprite = get_node_or_null("AnimatedSprite2D")

func set_arena_bounds(rect: Rect2):
	arena_rect = rect

func _ready():
	add_to_group("Enemies")
	add_to_group("Boss")
	if sprite:
		sprite.scale = Vector2(2.0, 2.0)
	if health_bar:
		health_bar.max_value = health
		health_bar.value = health

func nearest_player() -> Node2D:
	var best: Node2D = null
	var best_d := 999999.0
	var players = get_tree().get_nodes_in_group("Player1") + get_tree().get_nodes_in_group("Player2")
	for p in players:
		if not is_instance_valid(p):
			continue
		if not p.visible:
			continue
		if p.get("is_down") == true or p.get("is_escaped") == true:
			continue
		if p.get("is_respawning") == true:
			continue
		if p.name == "PL_2" and p.get("is_in_arena") != true:
			continue
		var d = global_position.distance_to(p.global_position)
		if d < best_d:
			best_d = d
			best = p
	return best

func _physics_process(delta):
	var main_scene = get_tree().current_scene
	if main_scene and main_scene.get("is_arena_phase") == false:
		visible = false
		set_physics_process(false)
		return

	if is_dead:
		return

	var target = nearest_player()
	if target:
		var dir = global_position.direction_to(target.global_position)
		velocity = dir * speed
		move_and_slide()

		damage_cooldown -= delta
		if global_position.distance_to(target.global_position) < 120 and damage_cooldown <= 0:
			if target.has_method("take_damage"):
				target.take_damage(melee_damage)
				damage_cooldown = 0.9
	else:
		velocity = Vector2.ZERO
		move_and_slide()

	if arena_rect.size != Vector2.ZERO:
		global_position.x = clamp(global_position.x, arena_rect.position.x + arena_inset, arena_rect.end.x - arena_inset)
		global_position.y = clamp(global_position.y, arena_rect.position.y + arena_inset, arena_rect.end.y - arena_inset)

	spawn_timer -= delta
	if spawn_timer <= 0:
		spawn_timer = 5.0
		var count = 0
		for e in get_tree().get_nodes_in_group("Enemies"):
			if e != self and e.name.begins_with("Minion"):
				count += 1
		if count < max_minions:
			spawn_minion()

	orb_timer -= delta
	if orb_timer <= 0 and target:
		orb_timer = 2.6
		fire_orb(target)

func fire_orb(target):
	var bolt = Area2D.new()
	bolt.set_script(load("res://magic_bolt.gd"))
	bolt.global_position = global_position
	var dir = global_position.direction_to(target.global_position)
	bolt.set("direction", dir)
	bolt.set("speed", orb_speed)
	bolt.set("damage", orb_damage)
	bolt.set("hostile", true)

	var shape = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = 12
	shape.shape = circle
	bolt.add_child(shape)

	var rect = ColorRect.new()
	rect.size = Vector2(16, 16)
	rect.position = Vector2(-8, -8)
	rect.color = Color(1.0, 0.3, 0.6)
	bolt.add_child(rect)

	get_parent().add_child.call_deferred(bolt)

func spawn_minion():
	if minion_scene == null:
		return
	var m = minion_scene.instantiate()
	m.name = "Minion"

	var angle = randf_range(0, TAU)
	var spawn_pos = global_position + Vector2(cos(angle), sin(angle)) * 90.0

	if arena_rect.size != Vector2.ZERO:
		spawn_pos.x = clamp(spawn_pos.x, arena_rect.position.x + arena_inset, arena_rect.end.x - arena_inset)
		spawn_pos.y = clamp(spawn_pos.y, arena_rect.position.y + arena_inset, arena_rect.end.y - arena_inset)

	m.global_position = spawn_pos
	if m.has_method("set_arena_bounds"):
		m.set_arena_bounds(arena_rect)
	get_parent().add_child.call_deferred(m)

func take_damage(amount):
	if is_dead:
		return
	health -= amount
	if health_bar:
		health_bar.value = health
	if sprite:
		sprite.modulate = Color(1, 0, 0)
		await get_tree().create_timer(0.08).timeout
		if is_instance_valid(self) and sprite:
			if health > 0:
				sprite.modulate = Color(0.7, 0.2, 1.0) if is_phase_2 else Color(1, 1, 1)

	var half = health_bar.max_value / 2.0 if health_bar else 300.0
	if health <= half and not is_phase_2 and health > 0:
		is_phase_2 = true
		speed = 60.0
		spawn_timer = 0.5
		orb_timer = 0.8

	if health <= 0:
		is_dead = true
		var parent = get_parent()
		if parent and parent.has_method("on_boss_defeated"):
			parent.on_boss_defeated()
		queue_free()
