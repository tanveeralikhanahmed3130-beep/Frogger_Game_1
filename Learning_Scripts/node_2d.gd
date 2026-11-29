extends Node2D
func ready():
	position.x=600

func _process(delta: float):
	$Sprite2D.rotate(0.1)
	$Sprite2D.position.x +=9
	$Sprite2D.position.y +=5
	$Sprite2D.scale.y *= 1.005
	$Sprite2D.scale.x *= 1.005
	
	
