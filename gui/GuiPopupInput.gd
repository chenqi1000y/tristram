extends "res://input/InputProcessor.gd"

var popup

func _ready():
	name = "PopupInput"

func handleStart():
	get_parent().gui().setPopup(popup)
	popup.connect("close", Callable(self, "stop"))

func handleStop():
	popup.get_parent().remove_child(popup)
	popup.queue_free()

func right_click(event) -> bool:
	stop()
	return true
