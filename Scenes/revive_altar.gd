extends Area2D

var player2_inside = false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.name == "Pl_2":
		player2_inside = true
		print("Player 2 is on the Altar!")

func _on_body_exited(body):
	if body.name == "Pl_2":
		player2_inside = false
		print("Player 2 left the Altar.")

func _process(delta):
	if player2_inside and Global.p1_is_down:
		if Input.is_action_just_pressed("p2_revive"):
			var p1 = get_tree().get_first_node_in_group("Player1")
			if p1:
				p1.revive()
				print("Altar successfully revived Player 1!")
