extends CharacterBody2D

var direction: Vector2 = Vector2(1,0)
var speed : int = 200

#func _ready():
#	$AnimatedSprite2D.play("left")


func _physics_process(_delta: float) -> void:

	direction = Input.get_vector("left","right","up","down")
	velocity = direction * speed

	animation()
	move_and_slide()
	if Input.is_action_just_pressed("confirm"):
		print("Confirm")


func animation():
	if direction:
		$AnimatedSprite2D.flip_h = direction.x > 0
		if direction.x != 0 :
			$AnimatedSprite2D.animation = "left"
		else:
			if direction.y < 0:
				$AnimatedSprite2D.animation = "up"
			if direction.y > 0:
				$AnimatedSprite2D.animation = "down"
	else:
		$AnimatedSprite2D.frame = 0
  
