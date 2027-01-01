extends RefCounted
class_name Trait

func _init(key: String, value = null) -> void :
	self.key = key
	self.value = value

var key: String
var value

func serialize() -> Dictionary:
	if value is Character:
		value = value.serialize()
	return {"key": key, "value": value}

func deserialize(save_data: Dictionary):
	key = save_data.key
	value = save_data.value
	fix_witnessed_death()

func fix_witnessed_death():
	if ["witnessed_death", "witnessed_death_now"].has(key) and typeof(value) == TYPE_DICTIONARY:
		var new_hero: = Hero.new()
		new_hero.deserialize(value)
		value = new_hero
