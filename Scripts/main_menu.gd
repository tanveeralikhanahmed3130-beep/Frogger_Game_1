extends Control

@onready var threshold_btn =  $"Holder/Threshold"
@onready var betrayal_btn = $"Holder/Betrayal"
@onready var hide_seek_btn = $"Holder/Hide&Seek"

@onready var lan_btn =  $Holder/LanMultiplyer
@onready var quit_btn = $Holder/Quit
 

func _ready():
	threshold_btn.pressed.connect(_on_jail)
	betrayal_btn.pressed.connect(_on_betrayal)
	hide_seek_btn.pressed.connect(_on_hide_seek)
	lan_btn.pressed.connect(_on_lan)
	quit_btn.pressed.connect(_on_quit)

	if lan_btn:
		lan_btn.disabled = true

func _on_jail():
	print("Loading Jail & Boss Mode...")
	get_tree().change_scene_to_file("res://Scenes/threshold.tscn")

func _on_betrayal():
	print("Loading Betrayal Mode...")
	get_tree().change_scene_to_file("res://Scenes/betrayal.tscn")

func _on_hide_seek():
	print("Loading Hide & Seek Mode...")
	get_tree().change_scene_to_file("res://Scenes/hide_seek_mode.tscn")

func _on_tag():
	print("Loading Tag Duel Mode...")
	get_tree().change_scene_to_file("res://Scenes/TagDuel.tscn")

func _on_lan():
	print("LAN Multiplayer coming soon!")

func _on_quit():
	get_tree().quit()
