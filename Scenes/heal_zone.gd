extends Area2D

var p2_inside = false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.name == "PL_2":
		p2_inside = true
		print("Player 2 entered Heal Zone")

func _on_body_exited(body):
	if body.name == "PL_2":
		p2_inside = false

func _process(delta):
	if p2_inside:
		var p1 = get_tree().get_first_node_in_group("Player1")
		var p2 = get_tree().get_first_node_in_group("Player2")
		
		# Heal both players over time (10 HP per second)
		if p1 and p1.health < 300.0:
			p1.heal(10 * delta)
		if p2 and p2.health < 300.0:
			p2.heal(10 * delta)
