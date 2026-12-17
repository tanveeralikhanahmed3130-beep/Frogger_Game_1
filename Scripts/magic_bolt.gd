extends Area2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 420.0
var damage: float = 14.0
var life: float = 1.2
var hostile: bool = false

func _ready():
	collision_layer = 0
	collision_mask = 3
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	global_position += direction * speed * delta
	life -= delta
	if life <= 0:
		queue_free()

func _on_body_entered(body):
	if hostile:
		# Boss orbs damage players only, not enemies
		if body.is_in_group("Enemies"):
			return
		if body.has_method("take_damage"):
			body.take_damage(damage)
			queue_free()
	else:
		# Player 2 bolts damage enemies only
		if body.is_in_group("Enemies") and body.has_method("take_damage"):
			body.take_damage(damage)
			queue_free()
