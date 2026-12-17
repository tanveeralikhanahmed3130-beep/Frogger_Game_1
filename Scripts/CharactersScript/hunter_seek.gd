extends CharacterBody2D

var patrol_points: Array = []
var patrol_index: int = 0
var patrol_speed: float = 70.0
var chase_speed: float = 135.0
var vision_radius: float = 260.0
var base_vision_radius: float = 260.0
var catch_distance: float = 55.0
var is_chasing: bool = false
var lost_timer: float = 0.0
var target: Node2D = null
var mode_node: Node = null

func _ready():
	add_to_group("Hunter")
	mode_node = get_parent()
	if mode_node == null or not mode_node.has_method("hunter_caught"):
		mode_node = get_tree().current_scene

	target = get_tree().get_first_node_in_group("Player1")
	if target == null:
		target = get_parent().find_child("Player1", true, false)

	# Allow Hunter to overlap Player1 so catch distance can reach 0
	if target != null:
		add_collision_exception_with(target)
		target.add_collision_exception_with(self)

	var pp = get_parent().get_node_or_null("PatrolPoints")
	if pp:
		for c in pp.get_children():
			if c is Marker2D:
				patrol_points.append(c.global_position)

	if patrol_points.is_empty():
		patrol_points.append(global_position + Vector2(120, 0))
		patrol_points.append(global_position + Vector2(-120, 0))

func _physics_process(delta):
	if mode_node and mode_node.get("game_over") == true:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if target == null or not is_instance_valid(target):
		return

	var hidden = false
	if mode_node and mode_node.get("p1_hidden") == true:
		hidden = true

	var dist = global_position.distance_to(target.global_position)

	# Catch on touch distance, unless hidden in bush
	if not hidden and dist <= catch_distance:
		if mode_node and mode_node.has_method("hunter_caught"):
			mode_node.hunter_caught()
		velocity = Vector2.ZERO
		return

	var can_see = _can_see_player(hidden)

	if can_see:
		is_chasing = true
		lost_timer = 0.0
	else:
		if is_chasing:
			lost_timer += delta
			if lost_timer > 2.0:
				is_chasing = false

	if is_chasing:
		var dir = global_position.direction_to(target.global_position)
		velocity = dir * chase_speed
	else:
		if patrol_points.is_empty():
			return
		var target_pos = patrol_points[patrol_index]
		if global_position.distance_to(target_pos) < 12.0:
			patrol_index = (patrol_index + 1) % patrol_points.size()
			target_pos = patrol_points[patrol_index]
		var dir = global_position.direction_to(target_pos)
		velocity = dir * patrol_speed

	move_and_slide()

func _can_see_player(hidden: bool) -> bool:
	if target == null:
		return false
	if hidden:
		return false
	var dist = global_position.distance_to(target.global_position)
	if dist > vision_radius:
		return false

	var space = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(global_position, target.global_position, 1)
	query.exclude = [self.get_rid(), target.get_rid()]
	var hit = space.intersect_ray(query)
	if hit.is_empty():
		return true
	return false

func set_vision(radius: float, duration: float):
	vision_radius = radius
	await get_tree().create_timer(duration).timeout
	if is_inside_tree():
		vision_radius = base_vision_radius
