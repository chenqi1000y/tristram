extends PanelContainer

signal closed

func _ready() -> void :
	var heroes = GameWorld.heroes.duplicate()
	heroes.sort_custom(sort_by_xp)
	for hero in heroes:
		var c = preload("res://content/hero/expedition/HeroContainer.tscn").instantiate()
		c.set_hero(hero, hero, false)
		%Heroes.add_child(c)
	Audio.sound("ui_popup_open")

func sort_by_xp(a, b):
	return a.experience > b.experience

func _on_close_button_pressed() -> void :
	closed.emit()
	queue_free()
	Audio.sound("ui_popup_close")
