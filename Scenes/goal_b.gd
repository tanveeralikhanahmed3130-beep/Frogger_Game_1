extends Area2D
var is_completed = false
func _ready():
	body_entered.connect(_on_body_entered)
func _on_body_entered(body):
	if body.name == "Pl_2" and not is_completed:
		is_completed = true
		body.velocity = Vector2.ZERO
		body.set_physics_process(false)
		if has_node("AnimatedSprite2D"):
			$AnimatedSprite2D.play("activate") 
			await $AnimatedSprite2D.animation_finished
		var p1 = get_tree().get_first_node_in_group("Player1")
		var spawn_p1 = get_parent().get_node_or_null("P1_ArenaSpawn")
		if p1 and spawn_p1: p1.global_position = spawn_p1.global_position
		var spawn_p2 = get_parent().get_node_or_null("P2_ArenaSpawn")
		if spawn_p2: body.global_position = spawn_p2.global_position
		var main_scene = get_tree().current_scene
		if main_scene.has_method("start_arena_phase"): main_scene.start_arena_phase()
