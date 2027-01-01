extends Node2D

signal pressed_tooltip_button

@export var tooltip_pos: Node2D

var time: = randf() * TAU
var highlight: = false
@export var title: = ""
@export var button_text: = ""
@export_multiline var text: = ""

func _process(delta: float) -> void :
	visible = get_parent().canFocusUse()
	time += delta * 5.0
	$Hint.modulate.a = 0.45 + (sin(time) * 0.1) + (0.6 if highlight else 0.0)
	if highlight:
		Data.event("event.tooltip_show", {"node": tooltip_pos, "title": title, "text": text, "button_text": button_text, "connect_node": self})


func start_highlight():
	if not highlight:
		Data.event("event.tooltip_show", {"node": tooltip_pos, "title": title, "text": text, "button_text": button_text, "connect_node": self})
		Audio.sound("ui_popup_open")
		highlight = true
		if text:
			$HoverSound.play()


func stop_highlight():
	if highlight:
		Data.event("event.tooltip_hide")
		highlight = false


func on_pressed_tooltip_button():
	pressed_tooltip_button.emit()
	start_highlight()
