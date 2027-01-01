extends "res://systems/input/InputProcessor.gd"

signal is_stopping
signal ui_accept

var popup
var blockAllKeys: = false
var animated: = false
var animationTime: = 0.3

var stopping: = false
var explicitName: = false
var canClose: = true
var tween: Tween

func _ready():
	if not explicitName:
		name = "PopupInput"
	if animated:
		tween = create_tween()
		popup.initAnimation()

func setName(n: String):
	explicitName = true
	name = n

func handleStart():
	if animated:
		popup.fadeIn(animationTime)
	var cb = popup.find_child("CancelButton")
	if cb:
		cb.connect("pressed", Callable(self, "cancel"))
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func cancel():
	desintegrate()

func handleStop():
	emit_signal("is_stopping")

func right_click(event) -> bool:
	close()
	return true

func left_click(event) -> bool:
	close()
	return false

func keyEvent(event) -> bool:
	if canClose and justPressed(event, "ui_cancel"):
		close()
		return true
	elif justPressed(event, "ui_accept"):
		emit_signal("ui_accept")
		return true
	return true

func close():
	if animated:
		if not stopping:
			stopping = true
			popup.fadeOut(animationTime)
			tween.interpolate_callback(self, animationTime, "desintegrate")
			tween.start()
	else:
		desintegrate()
