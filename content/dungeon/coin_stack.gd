extends Node2D
class_name CoinStack

var value: int

@onready var stacks: = get_children()

func _ready():
	for s in stacks:
		s.modulate.r = randf()

func reset_stack():
	value = 0
	for s in stacks:
		s.hide()
		s.frame = 0

func set_value(v: int):
	var diff = v - value
	value = v

	var abort: = 120
	while diff > 0 and abort > 0:
		var stack = stacks.pick_random()
		if stack.frame <= 3:
			stack.show()
			stack.frame += 1
			diff -= 1
			abort -= 1
		elif stack.frame <= 5:
			stack.frame += 1
			diff -= 2
			abort -= 2
		elif stack.frame <= 7:
			stack.frame += 1
			diff -= 3
			abort -= 3
		elif stack.frame <= 8:
			stack.frame += 1
			diff -= 5
			abort -= 5
