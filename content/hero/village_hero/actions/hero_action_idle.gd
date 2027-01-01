extends HeroAction

class_name HeroAction_Idle

func get_action_name():
	return "idle"

func start_action(hero: VillageHero):
	await HeroActionUtils.wait_time(randf_range(5, 15), hero)
	finish_action()

func get_description() -> String:
	return "Waiting around"
