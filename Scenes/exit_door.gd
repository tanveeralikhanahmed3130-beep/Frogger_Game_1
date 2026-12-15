extends Area2D
var p1_at_door = false
func _ready():
	add_to_group("ExitDoor")
	body_entered.connect(_on_body_entered)
func _on_body_entered(body):
	if body.name == "Player1" and not p1_at_door:
		p1_at_door = true
		body.is_escaped = true 
		body.velocity = Vector2.ZERO
		body.set_physics_process(false)
		if body.has_node("AnimatedSprite2D"): body.get_node("AnimatedSprite2D").play("idle")
		for spawner in get_tree().get_nodes_in_group("Spawners"): spawner.can_spawn = false
