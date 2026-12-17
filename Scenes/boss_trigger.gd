extends Area2D

var has_triggered = false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.name == "Player1" and not has_triggered:
		has_triggered = true
		print("🚪 Entering Boss Arena...")
		
		# Load the Boss scene and spawn it
		var boss_scene = load("res://Boss.tscn") # Make sure this path is correct
		if boss_scene:
			var boss = boss_scene.instantiate()
			# Find the BossSpawner Marker2D in your scene and place boss there
			var spawn_point = get_parent().get_node_or_null("BossSpawner")
			if spawn_point:
				boss.global_position = spawn_point.global_position
			get_parent().add_child.call_deferred(boss)
