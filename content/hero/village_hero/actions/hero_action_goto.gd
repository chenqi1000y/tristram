extends HeroAction
class_name HeroAction_Goto

var loc
var rnd_offset

func _init(location, rnd_offset) -> void :
	loc = location
	self.rnd_offset = rnd_offset
	pass

func get_action_location(hero: VillageHero):
	var rnd = random_inside_unit_circle() * rnd_offset
	if loc is Vector2:
		return loc + rnd
	return Data.get_location(loc) + rnd

func get_action_name():
	return "goto " + str(loc)

func start_action(hero: VillageHero):
	finish_action()

func get_description() -> String:
	return "Strolling Around"
