extends RefCounted
class_name HeroActionManager

var all_actions: Array[HeroAction]

var currentAction: HeroAction = null

var moving_to_target: bool = false
var hero: VillageHero = null

var auto_pick_next_action: bool = false

func has_action() -> bool:
	return currentAction != null

func setup(hero: VillageHero) -> void :
	self.hero = hero
	all_actions = create_actions()

func remove_current_action():
	if currentAction == null:
		return

	if currentAction != null:
		currentAction.abort(hero)

	if currentAction.actionFinished.is_connected(on_action_finished):
		currentAction.actionFinished.disconnect(on_action_finished)
	currentAction = null

func on_action_finished():
	remove_current_action()

	if auto_pick_next_action:
		pick_and_start_next_action()
	pass


func start_action(action: HeroAction):

	currentAction = action
	var action_location = action.get_action_location(hero)

	if action_location == null:
		moving_to_target = false
		start_current_action()

	else:
		var pos = Vector2.ZERO
		if action_location is Vector2:
			pos = action_location
		moving_to_target = true
		hero.nav.target_position = pos
		if not hero.target_reached.is_connected(on_target_reached):
			hero.target_reached.connect(on_target_reached)

func pick_and_start_next_action_no_idle():
	pick_and_start_next_action(true)

func pick_and_start_next_action(no_idle = false):
	all_actions.sort_custom(sortf)

	for a in all_actions:
		if !a.is_action_possible(hero):
			continue
		if no_idle and (a is HeroAction_Idle or a is HeroAction_Chat):
			continue

		start_action(a)

		return

	Logger.error("Hero found no possible action")

func get_action_sort_score(a):
	if a is HeroAction_PurchaseUpgrade:
		return 2.0
	return randf()

func sortf(a, b):
	return get_action_sort_score(a) > get_action_sort_score(b)

func on_target_reached():
	hero.target_reached.disconnect(on_target_reached)
	moving_to_target = false
	start_current_action()

func start_current_action():

	if currentAction == null:
		if auto_pick_next_action:
			pick_and_start_next_action()
		return

	currentAction.actionFinished.connect(on_action_finished)
	currentAction.start(hero)

func override_action(action: HeroAction):
	if currentAction != null:
		currentAction.abort(hero)
	remove_current_action()
	if action != null:
		start_action(action)

static func create_actions() -> Array[HeroAction]:
	return [
		HeroAction_Idle.new(), 
		HeroAction_PurchaseUpgrade.new("weapon"), 
		HeroAction_PurchaseUpgrade.new("armor"), 
		HeroAction_PurchaseUpgrade.new("ring"), 
		HeroAction_GotoRnd.new(15), 
		HeroAction_VisitSpa.new(), 
		HeroAction_VisitTomb.new(), 
		HeroAction_Chat.new()
	]
