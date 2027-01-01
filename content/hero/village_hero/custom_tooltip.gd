extends TextureRect

func _make_custom_tooltip(for_text):
	var tooltip = preload("res://gui/Hint.tscn").instantiate()
	tooltip.get_node("ToolTip/Label").text = for_text
	return tooltip
