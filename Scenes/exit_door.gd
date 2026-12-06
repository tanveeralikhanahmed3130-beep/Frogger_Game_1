extends Area2D

func _ready():
	# Connect the signal automatically
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.name == "Player1":
		print("🚨 PLAYER 1 ESCAPED THE JAIL!")
