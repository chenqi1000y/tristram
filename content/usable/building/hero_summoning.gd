extends Node2D

class_name HeroSummoning

var is_summoning: bool = false
var ready_to_pick: bool = false

signal picked_candidate
signal summoned


func _init() -> void :
	add_to_group("summoning")

func _ready() -> void :
	Data.listen(self, "game.phase")


func gameDataChanged(property: String, old_value, new_value):
	match property:
		"game.phase":
			match new_value:
				CONST.PHASE_RETURN_HOME:

					is_summoning = false
					ready_to_pick = false
					pass

func canFocusUse() -> bool:
	return !is_summoning

func use():
	Data.event("event.screenshake", [4.2, 12.0, 5.0])
	$SummonParticles.emitting = true
	var t: = create_tween()
	t.tween_property($SummonParticles, "amount_ratio", 0.0, 4.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_callback($SummonParticles.set_emitting.bind(false))
	if GameWorld.initial_summoning:
		GameWorld.initial_summoning = false

		is_summoning = true
		spawn_initial_heroes()
		$FirstHornSound.play()
		return true
	else:
		$HornSound.play()

	is_summoning = true

	spawn_candidates()
	summoning_sequence()

	return true

func initial_summoning_sequence():
	await HeroActionUtils.wait_time(0.2, self)

	for i in 3:
		var h = GameWorld.candidate_heroes[i]
		h.actions.auto_pick_next_action = false
		h.actions.override_action(HeroAction_Goto.new("newhero" + str(i), 0))
		await HeroActionUtils.wait_time(0.8, self)
	pass

func summoning_sequence():
	await HeroActionUtils.wait_time(0.2, self)

	for i in 3:
		var h = GameWorld.candidate_heroes[i]
		h.activity_override = "Looking for work"
		h.actions.auto_pick_next_action = false
		h.actions.override_action(HeroAction_Goto.new("newhero" + str(i), 0))
		await HeroActionUtils.wait_time(0.8, self)

	await HeroActionUtils.wait_until_all_without_action(GameWorld.candidate_heroes, self)

	summoned.emit()
	ready_to_pick = true

	for i in 3:
		var h = GameWorld.candidate_heroes[i]
		if h != null:
			h.actions.override_action(HeroAction_Jump.new(1))
			await HeroActionUtils.wait_time(0.5, self)

	await picked_candidate

	await HeroActionUtils.wait_time(30, self)

	for h in GameWorld.candidate_heroes:
		if h == null:
			continue
		h.say("meh..")
		h.actions.override_action(HeroAction_Goto.new("entrance", 0))
		h.activity_override = "Leaving the village"
		await HeroActionUtils.wait_time(0.5, self)

	await HeroActionUtils.wait_until_all_without_action(GameWorld.candidate_heroes, self)

	for h in GameWorld.candidate_heroes:
		if h != null:
			h.queue_free()

func can_hire(hero):
	return get_hero_candidate_index(hero) >= 0

func get_hero_candidate_index(hero):
	for x in len(GameWorld.candidate_heroes):
		var c = GameWorld.candidate_heroes[x]
		if c && c.data == hero:
			return x
	return -1

func try_hire(hero):
	var money = Data.ofOr("village.gold", 0)
	var index = get_hero_candidate_index(hero)
	if index == -1:
		return false

	var cost = GameWorld.candidate_heroes[index].data.hiring_cost
	if money < cost:
		return false

	Data.remove_gold(cost)
	$PurchaseSound.play()
	GameWorld.candidate_heroes[index].data.gold_in_chest += cost
	pick_candidate(index)

func pick_candidate(index):
	var h = GameWorld.candidate_heroes[index]

	if (h == null):
		return

	GameWorld.heroes.append(h.data)
	GameWorld.village_heroes[h.data] = h
	GameWorld.candidate_heroes[index] = null
	h.actions.auto_pick_next_action = true
	h.activity_override = null
	h.actions.pick_and_start_next_action_no_idle()
	h.say("Thank you.")

	picked_candidate.emit()

func spawn_candidates():
	var classes = Data.get("CLASS_IDS_TIER" + str(Data.of("game.tier"))).duplicate()
	for i in 3:
		var c = classes.pick_random()
		classes.erase(c)
		var data = GameWorld.create_random_hero(c)
		var inst = Village.create_village_hero_instance(data)
		inst.hurry_stage = 3.0
		GameWorld.villagers_node.add_child(inst)

		inst.position = Data.get_location("entrance")
		GameWorld.candidate_heroes.append(inst)

func spawn_initial_heroes():
	await HeroActionUtils.wait_time(2, self)

	var heroes: = []
	for c in Data.CLASS_IDS_TIER1:
		var h = GameWorld.create_random_hero(c)
		heroes.append(h)
	while heroes.size() < 7:
		var h = GameWorld.create_random_hero()
		heroes.append(h)

	for hero in heroes:
		var inst = Village.create_village_hero_instance(hero)
		inst.hurry_stage = 2.0
		GameWorld.villagers_node.add_child(inst)

		inst.position = Data.get_location("entrance")
		GameWorld.heroes.append(hero)
		GameWorld.village_heroes[hero] = inst
		inst.actions.auto_pick_next_action = true
		inst.actions.pick_and_start_next_action_no_idle()
		await HeroActionUtils.wait_time(0.6, self)


func _on_usable_hint_pressed_tooltip_button() -> void :
	use()
