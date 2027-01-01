extends Control

func _enter_tree() -> void :
	var par = get_parent()
	var panel_n = StyleBoxLine.new()
	panel_n.color = Color(0, 0, 0, 0)
	par.set_indexed("theme_override_styles/panel", panel_n)
	get_viewport().transparent_bg = true
	par.transparent = true
