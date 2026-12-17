extends CharacterBody2D

@export var speed: float = 90.0
@export var health: float = 25.0
@export var damage: int = 10
@export var attack_range: float = 45.0
@export var attack_cooldown_time: float = 0.9

var damage_cooldown: float = 0.0
var scan_timer: float = 0.0
var target: Node2D = null
var arena_rect: Rect2 = Rect2()
var arena_inset: float = 25.0

@onready var sprite = get_node_or_null("AnimatedSprite2D")

func _ready():
	add_to_group("Enemies")

func set_arena_bounds(rect: Rect2):
	arena_rect = rect

func find_nearest_player() -> Node2D:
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
	scan_timer -= delta
	if scan_timer <= 0:
		target = find_nearest_player()
		scan_timer = 0.2

	if target != null and is_instance_valid(target):
		var dist = global_position.distance_to(target.global_position)
		if dist > attack_range:
			var dir = global_position.direction_to(target.global_position)
			velocity = dir * speed
			move_and_slide()
			if sprite:
				if dir.x > 0:
					sprite.flip_h = false
				elif dir.x < 0:
					sprite.flip_h = true
		else:
			velocity = Vector2.ZERO
			move_and_slide()
			damage_cooldown -= delta
			if damage_cooldown <= 0:
				if target.has_method("take_damage"):
					target.take_damage(damage)
					damage_cooldown = attack_cooldown_time
	else:
		velocity = Vector2.ZERO
		move_and_slide()

	if arena_rect.size != Vector2.ZERO:
		global_position.x = clamp(global_position.x, arena_rect.position.x + arena_inset, arena_rect.end.x - arena_inset)
		global_position.y = clamp(global_position.y, arena_rect.position.y + arena_inset, arena_rect.end.y - arena_inset)

func take_damage(amount):
	health -= amount
	if sprite:
		sprite.modulate = Color(1, 0, 0)
		await get_tree().create_timer(0.08).timeout
		if is_instance_valid(self) and sprite:
			sprite.modulate = Color(1, 1, 1)
	if health <= 0:
		queue_free()
