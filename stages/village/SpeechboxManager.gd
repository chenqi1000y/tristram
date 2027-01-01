extends Node2D
class_name SpeechboxManager

const SPEECHBUBBLE = preload("res://content/hero/village_hero/speechbubble.tscn")

func _enter_tree():
	GameWorld.speechboxes = self

func say(text: String, node: Node2D):
	var new_bubble: = SPEECHBUBBLE.instantiate()
	new_bubble.text = text
	new_bubble.node = node
	add_child(new_bubble)
