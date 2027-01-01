extends Marker2D

var node: Node

func _ready() -> void :
	Data.listen(self, "event.tooltip_show")
	Data.listen(self, "event.tooltip_hide")

func gameDataChanged(property: String, old_value, new_value):
	match property:
		"event.tooltip_show":
			show_tooltip(old_value)
		"event.tooltip_hide":
			hide_tooltip()


func show_tooltip(data):
	if not data.has("node") or data.node == null:
		return
	if data.connect_node and data.button_text != "":
		node = data.connect_node
		%Button.text = data.button_text
		%Button.show()
	else:
		node = null
		%Button.hide()
	if data.has("title"):
		%Title.show()
		%Title.text = data.title
	else:
		%Title.hide()
	if data.has("text"):
		%Text.show()
		%Text.text = data.text
	else:
		%Text.hide()
	position = data.node.get_global_transform_with_canvas().origin
	show()

func hide_tooltip():
	if node:
		Audio.sound("ui_popup_close")
	hide()
	node = null
	var conns = %Button.get_incoming_connections();
	for cur_conn in conns:
		cur_conn.signal .disconnect(cur_conn.callable)


func _on_button_pressed() -> void :
	if node:
		node.on_pressed_tooltip_button()
