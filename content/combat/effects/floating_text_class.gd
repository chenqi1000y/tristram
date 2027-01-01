extends Node
class_name FloatingText

var node: Node2D
var text: = ""
var text_size: = 30
var color: = Color.WHITE
var is_critical: = false
var offset: = Vector2(0, -100.0)
var icon: Texture = null

func _init(node, text, text_size, color, is_critical, offset: = self.offset, icon: Texture = null) -> void :
	self.node = node
	self.text = text
	self.text_size = text_size
	self.color = color
	self.is_critical = is_critical
	self.offset = offset
	self.icon = icon
