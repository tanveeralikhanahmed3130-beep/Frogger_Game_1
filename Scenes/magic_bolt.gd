extends Area2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 420.0
var damage: float = 14.0
var life: float = 0.9
var hostile: bool = false

func _ready():
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	global_position += direction * speed * delta
	life -= delta
	if life <= 0:
		queue_free()

func _on_body_entered(body):
	if hostile:
		if body.is_in_group("Player1") or body.is_in_group("Player2"):
			if body.has_method("take_damage"):
				body.take_damage(damage)
			queue_free()
	else:
		if body.is_in_group("Enemies"):
			if body.has_method("take_damage"):
				body.take_damage(damage)
			queue_free()
