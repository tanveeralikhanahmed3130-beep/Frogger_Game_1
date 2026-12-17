extends Node2D

var p1: CharacterBody2D
var p2: CharacterBody2D
var knife_holder: int = 0 # 0 none, 1 P1, 2 P2
var knife_picked: bool = false
var exit_unlocked: bool = false
var unlock_progress: float = 0.0
var unlock_time: float = 3.0
var game_over: bool = false

var plate1: Area2D
var plate2: Area2D
var exit_door: Area2D
var knife_spawn: Marker2D
var status_label: Label
var prompt_label: Label
var end_panel: Control
var result_label: Label

var p1_on_plate: bool = false
var p2_on_plate: bool = false
var p1_at_exit: bool = false
var p2_at_exit: bool = false

var knife_node: Area2D = null
var knife_near_p1: bool = false
var knife_near_p2: bool = false

func _input(event):
	# Restart with R even after game over
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			print("Restarting Betrayal Mode...")
			Global.p1_health = 300.0
			Global.p1_is_down = false
			get_tree().reload_current_scene()

func _ready():
	p1 = get_tree().get_first_node_in_group("Player1")
	if p1 == null: p1 = find_child("Player1", true, false)
	p2 = get_tree().get_first_node_in_group("Player2")
	if p2 == null: p2 = find_child("PL_2", true, false)

	plate1 = find_child("Plate1", true, false)
	plate2 = find_child("Plate2", true, false)
	exit_door = find_child("ExitDoor", true, false)
	knife_spawn = find_child("KnifeSpawn", true, false)

	status_label = find_child("StatusLabel", true, false)
	prompt_label = find_child("PromptLabel", true, false)
	end_panel = find_child("EndPanel", true, false)
	result_label = find_child("ResultLabel", true, false)

	print("BETRAYAL READY | P1:", p1 != null, " P2:", p2 != null, " Plate1:", plate1 != null, " Plate2:", plate2 != null, " Exit:", exit_door != null, " KnifeSpawn:", knife_spawn != null)

	# Reset Global
	Global.p1_health = 300.0
	Global.p1_is_down = false

	# Reset Player 1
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

	# Reset Player 2
	if p2:
		p2.velocity = Vector2.ZERO
		p2.visible = true
		p2.set_physics_process(true)
		p2.is_in_arena = true # Top-down movement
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

	if exit_door: exit_door.modulate = Color(1, 0.3, 0.3, 1)
	if plate1: plate1.modulate = Color(0.4, 0.4, 0.4, 1)
	if plate2: plate2.modulate = Color(0.4, 0.4, 0.4, 1)
	if end_panel: end_panel.visible = false

	# Connect signals safely
	if plate1:
		if not plate1.body_entered.is_connected(_on_plate1_enter): plate1.body_entered.connect(_on_plate1_enter)
		if not plate1.body_exited.is_connected(_on_plate1_exit): plate1.body_exited.connect(_on_plate1_exit)
	if plate2:
		if not plate2.body_entered.is_connected(_on_plate2_enter): plate2.body_entered.connect(_on_plate2_enter)
		if not plate2.body_exited.is_connected(_on_plate2_exit): plate2.body_exited.connect(_on_plate2_exit)
	if exit_door:
		if not exit_door.body_entered.is_connected(_on_exit_enter): exit_door.body_entered.connect(_on_exit_enter)
		if not exit_door.body_exited.is_connected(_on_exit_exit): exit_door.body_exited.connect(_on_exit_exit)

	if status_label:
		status_label.text = "Hold BOTH pressure plates for 3s to unlock the Exit"
	if prompt_label:
		prompt_label.text = "P1: Arrows | P2: WASD | Interact: P1=F, P2=E | R=Restart"

func _process(delta):
	# InputMap fallback restart (also handled in _input)
	if InputMap.has_action("restart_mode") and Input.is_action_just_pressed("restart_mode"):
		Global.p1_health = 300.0
		Global.p1_is_down = false
		get_tree().reload_current_scene()
		return

	if game_over: return

	if not exit_unlocked:
		if plate1: plate1.modulate = Color(0.2, 1, 0.2, 1) if p1_on_plate else Color(0.4, 0.4, 0.4, 1)
		if plate2: plate2.modulate = Color(0.2, 1, 0.2, 1) if p2_on_plate else Color(0.4, 0.4, 0.4, 1)

		if p1_on_plate and p2_on_plate:
			unlock_progress += delta
			if status_label:
				status_label.text = "Unlocking Exit: %d%%" % int((unlock_progress / unlock_time) * 100.0)
			if unlock_progress >= unlock_time:
				unlock_exit()
		else:
			unlock_progress = 0.0
			if status_label:
				status_label.text = "Hold BOTH pressure plates for 3s to unlock the Exit"
	else:
		if not knife_picked and knife_node and is_instance_valid(knife_node):
			if knife_near_p1 and Input.is_action_just_pressed("p1_interact"):
				pick_knife(1)
			elif knife_near_p2 and Input.is_action_just_pressed("p2_interact"):
				pick_knife(2)

		if knife_picked:
			handle_knife_choice()

		if p1_at_exit and p2_at_exit and knife_holder == 0:
			end_game("TANDEM VICTORY!\nYou spared each other and escaped together.", Color(0.4, 1, 0.4))

func handle_knife_choice():
	if p1 == null or p2 == null: return
	var dist = p1.global_position.distance_to(p2.global_position)

	if knife_holder == 1:
		if dist < 70.0 and Input.is_action_just_pressed("p1_interact"):
			if p2.has_method("eliminate"): p2.eliminate()
			end_game("BETRAYAL VICTORY!\nPlayer 1 killed Player 2 and escaped alone.", Color(1, 0.4, 0.4))
		elif dist < 70.0 and prompt_label:
			prompt_label.text = "P1 has the knife! Press [F] to BETRAY — or spare and reach Exit together"
	elif knife_holder == 2:
		if dist < 70.0 and Input.is_action_just_pressed("p2_interact"):
			if p1.has_method("take_damage"): p1.take_damage(999.0)
			end_game("BETRAYAL VICTORY!\nPlayer 2 killed Player 1 and escaped alone.", Color(1, 0.4, 0.4))
		elif dist < 70.0 and prompt_label:
			prompt_label.text = "P2 has the knife! Press [E] to BETRAY — or spare and reach Exit together"

func unlock_exit():
	exit_unlocked = true
	if exit_door: exit_door.modulate = Color(0.4, 1, 0.4, 1)
	if status_label: status_label.text = "Exit UNLOCKED! Knife spawned at center..."
	print("EXIT UNLOCKED - spawning knife at: ", knife_spawn.global_position if knife_spawn else Vector2.ZERO)
	spawn_knife()

func spawn_knife():
	if knife_node != null: return
	if knife_spawn == null:
		print("ERROR: KnifeSpawn marker missing!")
		return

	knife_node = Area2D.new()
	knife_node.name = "KnifePickup"
	knife_node.global_position = knife_spawn.global_position
	knife_node.z_index = 10
	knife_node.monitoring = true
	knife_node.collision_layer = 1
	knife_node.collision_mask = 1

	var cs = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 45.0
	cs.shape = shape
	knife_node.add_child(cs)

	var glow = Polygon2D.new()
	glow.polygon = PackedVector2Array([
		Vector2(0, -28), Vector2(18, 0), Vector2(0, 28), Vector2(-18, 0)
	])
	glow.color = Color(1.0, 0.9, 0.2, 1.0)
	knife_node.add_child(glow)

	var shine = Polygon2D.new()
	shine.polygon = PackedVector2Array([
		Vector2(0, -16), Vector2(8, 0), Vector2(0, 16), Vector2(-8, 0)
	])
	shine.color = Color(1, 1, 1, 1)
	knife_node.add_child(shine)

	var lbl = Label.new()
	lbl.text = "KNIFE (P1:F / P2:E)"
	lbl.position = Vector2(-80, -55)
	knife_node.add_child(lbl)

	add_child(knife_node)
	knife_node.body_entered.connect(_on_knife_body_enter)
	knife_node.body_exited.connect(_on_knife_body_exit)
	print("Knife spawned at ", knife_node.global_position)

func pick_knife(who: int):
	knife_picked = true
	knife_holder = who
	if prompt_label: prompt_label.text = "Knife picked up by Player %d!" % who
	print("Knife picked by P", who)
	if knife_node and is_instance_valid(knife_node):
		knife_node.queue_free()
		knife_node = null

func _on_knife_body_enter(body):
	if body.is_in_group("Player1") or body.name == "Player1": knife_near_p1 = true
	elif body.is_in_group("Player2") or body.name == "PL_2": knife_near_p2 = true

func _on_knife_body_exit(body):
	if body.is_in_group("Player1") or body.name == "Player1": knife_near_p1 = false
	elif body.is_in_group("Player2") or body.name == "PL_2": knife_near_p2 = false

func _on_plate1_enter(body):
	if body.is_in_group("Player1") or body.name == "Player1":
		p1_on_plate = true
		print("P1 on Plate1")

func _on_plate1_exit(body):
	if body.is_in_group("Player1") or body.name == "Player1":
		p1_on_plate = false

func _on_plate2_enter(body):
	if body.is_in_group("Player2") or body.name == "PL_2":
		p2_on_plate = true
		print("P2 on Plate2")

func _on_plate2_exit(body):
	if body.is_in_group("Player2") or body.name == "PL_2":
		p2_on_plate = false

func _on_exit_enter(body):
	if body.is_in_group("Player1") or body.name == "Player1": p1_at_exit = true
	if body.is_in_group("Player2") or body.name == "PL_2": p2_at_exit = true

func _on_exit_exit(body):
	if body.is_in_group("Player1") or body.name == "Player1": p1_at_exit = false
	if body.is_in_group("Player2") or body.name == "PL_2": p2_at_exit = false

func end_game(title: String, color: Color):
	if game_over: return
	game_over = true
	if result_label:
		result_label.text = title + "\n\nPress [R] to restart"
		result_label.modulate = color
	if end_panel: end_panel.visible = true
	if prompt_label: prompt_label.text = ""
	if status_label: status_label.text = "GAME OVER"
