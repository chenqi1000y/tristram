extends HeroAction
class_name HeroAction_Jump

var count

func _init(count) -> void :
	self.count = count
	pass

func get_action_location(hero: VillageHero):
	return null

func get_action_name():
	return "jump " + str(count)

func start_action(hero: VillageHero):
	hero.visual.jump(count)
	await HeroActionUtils.wait_time(count * 0.2, hero)
	finish_action()

func get_description() -> String:
	return "Jumping"
