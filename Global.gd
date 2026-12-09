extends Node

var verse_shifting_enabled = true 
var p1_health = 100.0
var p1_is_down = false

func p1_take_damage(amount):
	p1_health -= amount
	if p1_health <= 0:
		p1_health = 0
		p1_is_down = true

func p1_revive():
	p1_health = 100.0
	p1_is_down = false
