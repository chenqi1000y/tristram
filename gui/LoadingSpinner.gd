extends HBoxContainer

var tex: = [
	preload("res://icon.svg"), 
	preload("res://icon.svg"), 
	preload("res://icon.svg"), 
	preload("res://icon.svg")
]

var index: = 0

func _ready():
	spin()

func spin():
	visible = true
	$Timer.start(0.125)

func stop():
	visible = false
	$Timer.stop()

func _on_Timer_timeout() -> void :
	index = (index + 1) % 4
	$TextureRect1.texture = tex[index]
	$TextureRect2.texture = tex[index]
	$TextureRect3.texture = tex[index]
	$Timer.start(0.125)
