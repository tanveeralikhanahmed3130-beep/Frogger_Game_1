extends Node2D
var speed= 10
var direction  := Vector2(1,-1)
func _process(delta: float) -> void:
	$Icon.position += direction * speed
	if $Icon.position.y <= 0 :
		direction.y = 1
	if $Icon.position.y >= 648 :
		direction.y = -1
	if $Icon.position.x <= 0 :
		direction.x = 1
	if $Icon.position.x >= 1152 :
		direction.x = -1
	
