extends Node2D
var a
var b

func _ready():
	print( calculate( 5 , 6 , 'into' ))


func calculate(a : int,b : int,operator : String) -> int:
	var result: int 
	if operator == "plus":
		result = a+b
	elif operator == "minus":
		result = a-b
	elif operator == 'into':
		result= a*b
	elif operator == 'divide':
		result = a/b
	return result
