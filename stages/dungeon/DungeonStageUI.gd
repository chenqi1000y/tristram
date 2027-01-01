extends CanvasLayer


func _ready() -> void :
	Data.listen(self, "event.pop_number")

func gameDataChanged(property: String, old_value, new_value):
	match property:
		"event.pop_number":
			var new_pop_number: = preload("res://content/combat/effects/PopNumber.tscn").instantiate()
			new_pop_number.floating_text = old_value
			add_child(new_pop_number)
