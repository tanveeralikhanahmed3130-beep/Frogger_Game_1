extends Area2D

var player2_inside = false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.name == "PL2":
		player2_inside = true
		print("Player 2 is on the Altar!")

func _on_body_exited(body):
	if body.name == "PL2":
		player2_inside = false

func _process(delta):
	# If P2 is on the altar, P1 is down, and P2 presses Spacebar
	if player2_inside and Global.p1_is_down:
		if Input.is_action_just_pressed("p2_jump"): # Spacebar or W
			Global.p1_revive()
			print("Player 2 revived Player 1 from a distance!")
