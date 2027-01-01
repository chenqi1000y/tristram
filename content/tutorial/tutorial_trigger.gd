extends Area2D

@export
var tutorial: TutorialData

@export
var not_on_day_1: bool = false

@export
var only_with_heroes_summoned: bool = false

func _ready() -> void :
	area_entered.connect(on_area_entered)

func on_area_entered(other):

	if !other.get_parent().is_in_group("player"):
		return

	if not_on_day_1 && Data.ofOr("game.day", 1) == 1:
		return

	if only_with_heroes_summoned && len(GameWorld.heroes) == 0:
		return

	VillageStage.open_tutorial_first_time(tutorial)
