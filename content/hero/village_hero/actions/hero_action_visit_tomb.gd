extends HeroAction
class_name HeroAction_VisitTomb

func _init() -> void :
	pass

func get_action_location(hero: VillageHero):
	var cemetery = GameWorld.get_tree().get_first_node_in_group("cemetery")
	var target = hero.data.find_first_trait_named("witnessed_death").value
	return cemetery.get_mourning_location_for(target)

func is_action_possible(hero: VillageHero) -> bool:
	if hero.data.find_first_trait_named("witnessed_death"):
		return randf() < 0.25

	return false

func get_action_name():
	return "visit tomb"

const LINES: = [
	"I miss you %s.", 
	"I'm sorry %s.", 
	"it's not the same without you %s.", 
	"%s, i'll avenge you."
]

func start_action(hero: VillageHero):
	var hero_trait = hero.data.find_first_trait_named("witnessed_death")
	await HeroActionUtils.wait_time(randf_range(3, 15), hero)
	if aborted: return
	hero.say(LINES.pick_random() % hero_trait.value.name)
	await HeroActionUtils.wait_time(randf_range(3, 15), hero)

	finish_action()

func get_description() -> String:
	return "Visiting a friend"

func on_abort(hero: VillageHero):
	hero.lock_in_place = false
