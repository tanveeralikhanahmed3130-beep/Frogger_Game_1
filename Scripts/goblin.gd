extends CharacterBody2D

var speed = 60.0
var health = 30.0
var target: Node2D = null
var damage_cooldown = 0.0

# --- KNOCKBACK VARIABLES ---
var knockback_velocity = Vector2.ZERO
var knockback_timer = 0.0

@onready var nav_agent = $NavigationAgent2D
@onready var sprite = $AnimatedSprite2D

func _ready():
    target = get_tree().get_first_node_in_group("Player1")

func _physics_process(delta):
    # 1. HANDLE KNOCKBACK FIRST
    if knockback_timer > 0:
        knockback_timer -= delta
        velocity = knockback_velocity
        move_and_slide()
        return # Skip the AI logic while flying backward

    # 2. NORMAL AI LOGIC
    if target != null and is_instance_valid(target):
        
        # Stop if player is down or escaped
        if target.get("is_down") == true or target.get("is_escaped") == true:
            velocity = Vector2.ZERO
            move_and_slide()
            sprite.modulate = Color(1, 1, 1, 0.5) # Turn into a ghost
            return 
            
        nav_agent.target_position = target.global_position
        var next_path_position = nav_agent.get_next_path_position()
        var direction = global_position.direction_to(next_path_position)
        
        velocity = direction * speed
        move_and_slide()
        
        if direction.x > 0:
            sprite.flip_h = false
        elif direction.x < 0:
            sprite.flip_h = true
            
        damage_cooldown -= delta
        var distance = global_position.distance_to(target.global_position)
        if distance < 50 and damage_cooldown <= 0:
            if target.has_method("take_damage"):
                print("Goblin hit Player!")
                target.take_damage(10)
                damage_cooldown = 1.0

# --- TAKE DAMAGE & KNOCKBACK ---
func take_damage(amount):
    health -= amount
    print("Goblin HP: ", health)
    
    # Flash red
    sprite.modulate = Color(1, 0, 0)
    await get_tree().create_timer(0.1).timeout
    
    # If health > 0, return to normal color. Otherwise, it will be freed.
    if health > 0:
        sprite.modulate = Color(1, 1, 1)
    
    if health <= 0:
        print("Goblin Died!")
        queue_free() 

func apply_knockback(force: Vector2):
    knockback_velocity = force
    knockback_timer = 0.2 # Knockback lasts for 0.2 seconds
