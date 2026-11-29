extends Node2D
var go := 10
var direction := 1
func _process(delta: float) -> void:
	$Sprite2D.position.x += go * direction
	if $Sprite2D.position.x >= 1152:
		direction=-1
	if $Sprite2D.position.x <= 0:
		direction=1
		
 	
	 
