extends Node2D

var p1: CharacterBody2D
var p2: CharacterBody2D
var hunter: CharacterBody2D

var exit_door: Area2D
var power_switch: Area2D
var status_label: Label
var prompt_label: Label
var end_panel: Control
var result_label: Label

var p1_hidden: bool = false
var bush_overlap_count: int = 0
var exit_unlocked: bool = false
var game_over: bool = false

var p2_near_switch: bool = false
var switch_cooldown: float = 0.0
var switch_cooldown_max: float = 8.0

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			Global.p1_health = 300.0
			Global.p1_is_down = false
			get_tree().reload_current_scene()

func _ready():
	p1 = get_tree().get_first_node_in_group("Player1")
	if p1 == null: p1 = find_child("Player1", true, false)

	p2 = get_tree().get_first_node_in_group("Player2")
	if p2 == null: p2 = find_child("PL_2", true, false)

	hunter = get_tree().get_first_node_in_group("Hunter")
	if hunter == null: hunter = find_child("Hunter", true, false)

	exit_door = find_child("ExitDoor", true, false)
	power_switch = find_child("PowerSwitch", true, false)
	status_label = find_child("StatusLabel", true, false)
	prompt_label = find_child("PromptLabel", true, false)
	end_panel = find_child("EndPanel", true, false)
	result_label = find_child("ResultLabel", true, false)

	# Reset state
	game_over = false
	p1_hidden = false
	bush_overlap_count = 0
	exit_unlocked = false
	p2_near_switch = false
	switch_cooldown = 0.0

	Global.p1_health = 300.0
	Global.p1_is_down = false

	# Setup Player 1
	if p1:
		p1.velocity = Vector2.ZERO
		p1.visible = true
		p1.set_physics_process(true)
		p1.health = 300.0
		p1.is_down = false
		p1.is_dead = false
		p1.is_escaped = false
		p1.is_attacking = false
		p1.is_transformed = false
		var sp1 = find_child("P1_Spawn", true, false)
		if sp1: p1.global_position = sp1.global_position
		var spr1 = p1.get_node_or_null("AnimatedSprite2D")
		if spr1:
			spr1.modulate = Color(1, 1, 1, 1)
			spr1.scale = Vector2(1, 1)
			spr1.play("idle")
		if p1.has_node("Camera2D"):
			p1.get_node("Camera2D").enabled = true
			p1.get_node("Camera2D").zoom = Vector2(1, 1)

	# Setup Player 2 top-down
	if p2:
		p2.velocity = Vector2.ZERO
		p2.visible = true
		p2.set_physics_process(true)
		p2.is_in_arena = true
		p2.allow_respawn = false
		p2.is_eliminated = false
		p2.is_respawning = false
		p2.health = 300.0
		var sp2 = find_child("P2_Spawn", true, false)
		if sp2: p2.global_position = sp2.global_position
		var spr2 = p2.get_node_or_null("AnimatedSprite2D")
		if spr2:
			spr2.modulate = Color(1, 1, 1, 1)
			spr2.scale = Vector2(0.6, 0.6)
		if p2.has_node("Camera2D"):
			p2.get_node("Camera2D").enabled = false

	# Hide old maps if present
	for n_name in ["VerseA", "VerseB", "Verse_Arena"]:
		var n = find_child(n_name, true, false)
		if n:
			if n is CanvasItem: n.visible = false
			if n is TileMapLayer: n.collision_enabled = false

	if exit_door:
		exit_door.modulate = Color(1, 0.3, 0.3, 1)
		exit_door.set_deferred("monitoring", true)
	if power_switch:
		power_switch.modulate = Color(0, 1, 1, 1)
		power_switch.set_deferred("monitoring", true)
	if end_panel:
		end_panel.visible = false

	# Bushes
	for b in get_tree().get_nodes_in_group("Bush"):
		if b is Area2D:
			if not b.body_entered.is_connected(_on_bush_enter):
				b.body_entered.connect(_on_bush_enter)
			if not b.body_exited.is_connected(_on_bush_exit):
				b.body_exited.connect(_on_bush_exit)

	# Exit & Switch
	if exit_door and not exit_door.body_entered.is_connected(_on_exit_enter):
		exit_door.body_entered.connect(_on_exit_enter)
	if power_switch:
		if not power_switch.body_entered.is_connected(_on_switch_enter):
			power_switch.body_entered.connect(_on_switch_enter)
		if not power_switch.body_exited.is_connected(_on_switch_exit):
			power_switch.body_exited.connect(_on_switch_exit)

	if status_label:
		status_label.text = "Avoid the Hunter. Hide in bushes. P2: press [E] at switch to unlock Exit."
	if prompt_label:
		prompt_label.text = "P1: Arrows | P2: WASD | P2 Switch: E | R: Restart"

func _process(delta):
	if InputMap.has_action("restart_mode") and Input.is_action_pressed("restart_mode"):
		Global.p1_health = 300.0
		Global.p1_is_down = false
		get_tree().reload_current_scene()
		return

	if game_over:
		return

	switch_cooldown -= delta

	if p2_near_switch and Input.is_action_just_pressed("p2_interact") and switch_cooldown <= 0:
		use_power_switch()

	if prompt_label and p2_near_switch and switch_cooldown <= 0 and not exit_unlocked:
		prompt_label.text = "Press [E] to unlock Exit & scramble Hunter vision!"
	elif prompt_label and p2_near_switch and switch_cooldown > 0:
		prompt_label.text = "Switch recharging... %ds" % int(ceil(switch_cooldown))

func use_power_switch():
	switch_cooldown = switch_cooldown_max
	if power_switch:
		power_switch.modulate = Color(0.2, 0.6, 0.6, 1)

	if not exit_unlocked:
		exit_unlocked = true
		if exit_door:
			exit_door.modulate = Color(0.3, 1, 0.3, 1)
		if status_label:
			status_label.text = "Exit UNLOCKED! Hunter vision disrupted for 6s!"
	else:
		if status_label:
			status_label.text = "Switch used: Hunter vision disrupted for 6s!"

	if hunter and hunter.has_method("set_vision"):
		hunter.set_vision(120.0, 6.0)

func _on_switch_enter(body):
	if body.is_in_group("Player2") or body.name == "PL_2":
		p2_near_switch = true

func _on_switch_exit(body):
	if body.is_in_group("Player2") or body.name == "PL_2":
		p2_near_switch = false

func _on_bush_enter(body):
	if game_over: return
	if body.is_in_group("Player1") or body.name == "Player1":
		bush_overlap_count += 1
		p1_hidden = true
		if p1 and p1.has_node("AnimatedSprite2D"):
			p1.get_node("AnimatedSprite2D").modulate = Color(0.6, 0.8, 0.6, 0.5)
		if status_label:
			status_label.text = "You are HIDDEN in the bush..."

func _on_bush_exit(body):
	if body.is_in_group("Player1") or body.name == "Player1":
		bush_overlap_count = max(0, bush_overlap_count - 1)
		if bush_overlap_count == 0:
			p1_hidden = false
			if p1 and p1.has_node("AnimatedSprite2D"):
				p1.get_node("AnimatedSprite2D").modulate = Color(1, 1, 1, 1)
			if status_label:
				status_label.text = "You left the bush. Hunter can see you!"

func _on_exit_enter(body):
	if game_over:
		return
	if body.is_in_group("Player1") or body.name == "Player1":
		if exit_unlocked:
			end_game("HIDE & SEEK VICTORY!\nYou escaped the Hunter.", Color(0.4, 1, 0.4))
		else:
			if status_label:
				status_label.text = "Exit locked! P2 must press [E] at the switch."

func hunter_caught():
	if game_over:
		return
	if p1_hidden:
		return
	end_game("CAUGHT BY THE HUNTER!\nPress [R] to try again.", Color(1, 0.4, 0.4))

func end_game(title: String, color: Color):
	if game_over:
		return
	game_over = true

	p1_hidden = false
	bush_overlap_count = 0

	if result_label:
		result_label.text = title + "\n\nPress [R] to restart"
		result_label.modulate = color
	if end_panel:
		end_panel.visible = true

	if p1:
		p1.velocity = Vector2.ZERO
		p1.set_physics_process(false)
	if p2:
		p2.velocity = Vector2.ZERO
		p2.set_physics_process(false)
	if hunter:
		hunter.velocity = Vector2.ZERO
		hunter.set_physics_process(false)

	if exit_door:
		exit_door.set_deferred("monitoring", false)
	if power_switch:
		power_switch.set_deferred("monitoring", false)

	if status_label:
		status_label.text = "GAME OVER"
	if prompt_label:
		prompt_label.text = ""
