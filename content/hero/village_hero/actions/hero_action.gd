extends RefCounted
class_name HeroAction

signal actionFinished

var aborted = false

func get_action_name():
	return "UNNAMED"

func is_action_possible(hero: VillageHero) -> bool:
	return true

func get_action_location(hero: VillageHero):
	return null

func start(hero: VillageHero):
	aborted = false
	start_action(hero)

func start_action(hero: VillageHero):
	pass

func abort(hero: VillageHero):
	aborted = true
	on_abort(hero)

func on_abort(hero: VillageHero):
	pass

func finish_action():
	actionFinished.emit()

static func random_inside_unit_circle(radius: = 1.0) -> Vector2:
	return Vector2.ONE.rotated(randf() * TAU) * randf() * radius

func get_description() -> String:
	return ""
