extends HeroAction

class_name HeroAction_GotoRnd

var rnd
var rnd_offset

func _init(rnd_offset) -> void :
	rnd = randi_range(0, 6)
	self.rnd_offset = rnd_offset
	pass

func get_action_location(hero: VillageHero):
	return Data.get_location("rnd" + str(rnd)) + random_inside_unit_circle() * rnd_offset

func get_action_name():
	return "goto rnd" + str(rnd)

func start_action(hero: VillageHero):
	finish_action()

func get_description() -> String:
	return "Strolling Around"
