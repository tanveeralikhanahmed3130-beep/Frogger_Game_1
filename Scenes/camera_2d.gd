extends Camera2D
#I didn"t know such kind of thing exists ho.ly if it works imma have a ease at 
#player direction

@export var player1 : CharacterBody2D
@export var player2 : CharacterBody2D
@export var max_distance : float = 200.0


func _physics_process(delta: float) -> void:
	var midpoint = (player1.global_position + player2.global_position) / 2
	global_position = global_position.lerp(midpoint,0.1)
	
	var distance = player1.global_position.distance_to(player2.global_position)
	
	if distance > max_distance:
		var direction = (player2.global_position - player1.global_position).normalized()
		player2.global_position = player1.global_position + (direction * max_distance)
