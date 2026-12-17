extends Node2D

@export var goblin_scene: PackedScene
@export var spawn_radius: float = 500.0 
@export var max_goblins: int = 5 
@export var spawn_interval: float = 3.0 

var can_spawn = true # <--- THE KILL SWITCH

func _ready():
	# Add to a group so the ExitDoor can find us
	add_to_group("Spawners")
	spawn_loop()

func spawn_loop():
	# The loop stops if can_spawn becomes false
	while can_spawn: 
		await get_tree().create_timer(spawn_interval).timeout
		if can_spawn:
			try_spawn()

func try_spawn():
	var player = get_tree().get_first_node_in_group("Player1")
	if not player: return
	
	var distance = global_position.distance_to(player.global_position)
	if distance > spawn_radius: return
	
	var current_goblins = get_tree().get_nodes_in_group("Enemies").size()
	if current_goblins >= max_goblins: return

	if goblin_scene:
		var goblin = goblin_scene.instantiate()
		var random_offset = Vector2(randf_range(-30, 30), randf_range(-30, 30))
		goblin.global_position = global_position + random_offset
		get_parent().add_child.call_deferred(goblin)
