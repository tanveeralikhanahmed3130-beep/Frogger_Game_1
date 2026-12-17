extends Node2D

@export var verse_a: Node
@export var verse_b: Node
@export var arena: Node
@export var bg_verse_b: Node
@export var goal_b: Node
@export var exit_door: Node
@export var player1: CharacterBody2D
@export var player2: CharacterBody2D
@export var verse_b_platforms: Array[Node] = []
@export var arena_children: Array[Node] = []

@export var normal_camera_zoom: float = 1.5
@export var arena_camera_zoom: float = 1.6

var is_verse_a: bool = true
var is_arena_phase: bool = false
var boss_spawned: bool = false
var boss_defeated: bool = false

func _ready():
	if player1 == null:
		player1 = get_tree().get_first_node_in_group("Player1") as CharacterBody2D
	if player2 == null:
		player2 = get_tree().get_first_node_in_group("Player2") as CharacterBody2D

	for b in find_children("Boss", "", true, false):
		b.queue_free()

	print("THRESHOLD READY | A:", verse_a != null, " B:", verse_b != null,
		" Arena:", arena != null, " Bg:", bg_verse_b != null,
		" GoalB:", goal_b != null, " Exit:", exit_door != null,
		" P1:", player1 != null, " P2:", player2 != null,
		" Platforms:", verse_b_platforms.size())

	_update_verses()

func set_active(node: Node, active: bool):
	if node == null or not is_instance_valid(node):
		return
	if node is CanvasItem:
		node.visible = active
	if node is CanvasLayer:
		node.visible = active
	if node is TileMapLayer:
		node.collision_enabled = active
	if node is Area2D:
		node.set_deferred("monitoring", active)
		node.set_deferred("monitorable", active)
	for c in node.get_children():
		if c is CollisionShape2D or c is CollisionPolygon2D:
			c.set_deferred("disabled", not active)
		set_active(c, active)

func _input(event):
	if event.is_action_pressed("verse_shift") and not is_arena_phase:
		is_verse_a = !is_verse_a
		_update_verses()

func _get_cam(player: Node) -> Camera2D:
	if player and player.has_node("Camera2D"):
		return player.get_node("Camera2D")
	return null

func _disable_camera(cam: Camera2D):
	if cam:
		cam.enabled = false

func _enable_camera(cam: Camera2D, zoom_value: float, use_limits: bool):
	if cam == null:
		return
	cam.enabled = true
	cam.ignore_rotation = true
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 8.0
	cam.zoom = Vector2(zoom_value, zoom_value)

	if use_limits:
		var r = get_arena_rect_world()
		cam.limit_left = int(r.position.x)
		cam.limit_top = int(r.position.y)
		cam.limit_right = int(r.end.x)
		cam.limit_bottom = int(r.end.y)
		cam.limit_smoothed = true
	else:
		cam.limit_left = -100000
		cam.limit_top = -100000
		cam.limit_right = 100000
		cam.limit_bottom = 100000
		cam.limit_smoothed = false

	cam.reset_smoothing()

func _apply_cameras():
	var cam1 = _get_cam(player1)
	var cam2 = _get_cam(player2)

	if is_arena_phase:
		# Arena: P1 camera with arena zoom + limits
		_enable_camera(cam1, arena_camera_zoom, true)
		_disable_camera(cam2)
	elif is_verse_a:
		# Verse A: P1 camera normal, P2 camera off
		_enable_camera(cam1, normal_camera_zoom, false)
		_disable_camera(cam2)
	else:
		# Verse B: ONLY P2 camera normal, P1 camera off
		_disable_camera(cam1)
		_enable_camera(cam2, normal_camera_zoom, false)

func _update_verses():
	if not is_arena_phase:
		set_active(verse_a, is_verse_a)
		set_active(verse_b, !is_verse_a)
		set_active(arena, false)
		set_active(bg_verse_b, !is_verse_a)
		set_active(goal_b, !is_verse_a)
		set_active(exit_door, is_verse_a)

		for p in verse_b_platforms:
			set_active(p, !is_verse_a)

		if player1:
			player1.visible = is_verse_a
			player1.set_physics_process(is_verse_a)

		if player2:
			player2.visible = !is_verse_a
			player2.set_physics_process(!is_verse_a)

		for e in get_tree().get_nodes_in_group("Enemies"):
			if e.name == "Boss":
				e.visible = false
				e.set_physics_process(false)
			else:
				e.visible = is_verse_a
				e.set_physics_process(is_verse_a)

		_apply_cameras()

	else:
		set_active(verse_a, false)
		set_active(verse_b, false)
		set_active(bg_verse_b, false)
		set_active(goal_b, false)
		set_active(exit_door, false)
		for p in verse_b_platforms:
			set_active(p, false)

		set_active(arena, true)
		for a in arena_children:
			set_active(a, true)

		if player1:
			player1.visible = true
			player1.set_physics_process(true)

		if player2:
			player2.visible = true
			player2.set_physics_process(true)

		for e in get_tree().get_nodes_in_group("Enemies"):
			e.visible = true
			e.set_physics_process(true)

		_apply_cameras()

func get_arena_rect_world() -> Rect2:
	if arena and arena is TileMapLayer:
		var used: Rect2i = arena.get_used_rect()
		if used.size != Vector2i.ZERO:
			var top_left = arena.to_global(arena.map_to_local(used.position))
			var bottom_right = arena.to_global(arena.map_to_local(used.end - Vector2i(1, 1)))
			return Rect2(top_left, bottom_right - top_left)
	return Rect2(Vector2(-300, -200), Vector2(600, 400))

func start_arena_phase():
	if boss_spawned:
		return
	boss_spawned = true

	print("STARTING ARENA PHASE")
	is_arena_phase = true

	for spawner in get_tree().get_nodes_in_group("Spawners"):
		if spawner.get("can_spawn") != null:
			spawner.can_spawn = false

	for e in get_tree().get_nodes_in_group("Enemies"):
		e.queue_free()
	for b in find_children("Boss", "", true, false):
		b.queue_free()

	var rect = get_arena_rect_world()
	var center = rect.get_center()

	if player1:
		player1.global_position = center + Vector2(-rect.size.x * 0.25, 0)
		player1.set("is_escaped", false)
		player1.set("is_dead", false)
		player1.set("is_down", false)
		player1.visible = true
		player1.set_physics_process(true)

	if player2:
		player2.global_position = center + Vector2(rect.size.x * 0.25, 0)
		player2.set("is_in_arena", true)
		player2.visible = true
		player2.set_physics_process(true)

	var boss_scene = load("res://Boss.tscn")
	if boss_scene:
		var boss = boss_scene.instantiate()
		boss.name = "Boss"
		boss.global_position = center
		if boss.has_method("set_arena_bounds"):
			boss.set_arena_bounds(rect)
		add_child.call_deferred(boss)

	_update_verses()

func on_boss_defeated():
	boss_defeated = true
	print("BOSS DEFEATED — arena cleared")
