extends HeroAction
class_name HeroAction_VisitSpa

func _init() -> void :
	pass

func get_action_location(hero: VillageHero):
	return Data.get_location("spa")

func is_action_possible(hero: VillageHero) -> bool:
	if hero.data.sanity < 50:
		return true

	return randf() < 0.1

func get_action_name():
	return "visit spa"

func start_action(hero: VillageHero):
	hero.lock_in_place = true
	var random_position: Vector2 = random_inside_unit_circle() * 7
	random_position.x *= 1.3
	hero.position = Data.get_location("spa_inside") + random_position
	hero.set_in_water(true)
	hero.play_spa_sfx()
	var wandering = randi_range(6, 20)
	hero.visual.spa_wander(wandering)
	await HeroActionUtils.wait_time(wandering * 2.0, hero)
	if aborted: return
	hero.data.sanity = min(100, hero.data.sanity + wandering)

	hero.position = Data.get_location("spa")
	hero.lock_in_place = false

	finish_action()

func get_description() -> String:
	return "Relaxing"

func on_abort(hero: VillageHero):
	hero.set_in_water(false)
	hero.visual.cancel_spa_wander()
	hero.lock_in_place = false
