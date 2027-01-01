extends Node2D
class_name Village

const VILLAGE_HERO = preload("res://content/hero/village_hero/village_hero.tscn")
const PARTY_FORMATION_ACTION_MAX_CHARGES = 3

@export var saved_box: = Control

var party_formation_action_charges = PARTY_FORMATION_ACTION_MAX_CHARGES
var ready_to_enter_dungeon = false
signal player_confirmed_dungeon_enter

func _init() -> void :
	add_to_group("village")

func _ready():
	Data.listen(self, "game.phase")
	GameWorld.villagers_node = %YSorted

static func create_village_hero_instance(hero: Hero) -> VillageHero:
	var instance = VILLAGE_HERO.instantiate()
	instance.name = "village_hero:" + hero.name
	hero.health = hero.max_health
	hero.morale = hero.max_morale
	instance.set_data(hero)

	if hero.last_village_position != Vector2.ZERO:
		instance.position = hero.last_village_position
	else:
		instance.position = Data.get_location("dungeon")
	return instance

func gameDataChanged(property: String, old_value, new_value):
	match property:
		"game.phase":
			match new_value:
				CONST.PHASE_FORM_PARTY:
					party_formation_sequence()
				CONST.PHASE_FIGHT:
					for n in get_tree().get_nodes_in_group("remove_on_village_cleanup"):
						n.queue_free()
					GameWorld.village_heroes.clear()
				CONST.PHASE_START:
					on_phase_start()
				CONST.PHASE_ENTER_DUNGEON:
					for h in GameWorld.village_heroes.values():
						h.data.last_village_position = h.position
					GameWorld.village_heroes.clear()
					GameWorld.candidate_heroes.clear()

func on_phase_start():
	GameWorld.waiting_to_chat.clear()
	if Data.ofOr("game.day", 0) == 0:
		$AmbienceIntro.play()
	else:
		$Ambience.play()
		if not GameWorld.just_loaded_game:
			GameWorld.save_game()
			var t: = create_tween()
			t.tween_property(saved_box, "modulate:a", 1, 0.2)
			t.tween_property(saved_box, "modulate:a", 0.8, 0.5)
			t.tween_property(saved_box, "modulate:a", 1.4, 0.5)
			t.tween_property(saved_box, "modulate:a", 0.8, 0.5)
			t.tween_property(saved_box, "modulate:a", 1, 1.2)
			t.tween_property(saved_box, "modulate:a", 0, 1.5)

	Data.changeBy("game.day", 1)

	for hero in GameWorld.heroes.duplicate():
		for t in hero.traits:
			t.fix_witnessed_death()
		if hero.health <= 0:
			GameWorld.kill_hero(hero)
		else:
			hero.age += 1
			var instance = create_village_hero_instance(hero)
			GameWorld.villagers_node.add_child(instance)
			GameWorld.village_heroes[hero] = instance
			instance.actions.auto_pick_next_action = true
			instance.actions.pick_and_start_next_action()
			var tax = ceil(hero.coins * 0.12)
			Data.add_gold(tax)
			hero.gold_in_chest += hero.coins - tax
			hero.coins = 0

	for hero in GameWorld.heroes.duplicate():
		TraitEffects.update_traits_new_year(hero)

	var cemetery = GameWorld.get_tree().get_first_node_in_group("cemetery")
	cemetery.create_tombstones()
	GameWorld.just_loaded_game = false

	if GameWorld.heroes.size() <= 4:

		var gold = Data.ofOr("village.gold", 0)
		Data.apply("village.gold", max(16, gold))

func party_formation_sequence():
	var stage = get_parent() as VillageStage
	var heroes_list = GameWorld.village_heroes.values()

	stage.create_parties()

	Audio.startPartyFormMusic()


	var heroes_not_in_party = heroes_list.duplicate()

	for h in heroes_list:
		h.activity_override = "Approaching the chappel"
		h.actions.auto_pick_next_action = false
		h.actions.override_action(HeroAction_Goto.new("party_meetup", 35))
		h.hurry_stage = 5.0

	await HeroActionUtils.wait_until_all_without_action(heroes_list, self)

	for i in len(GameWorld.temp_parties):
		var keys = GameWorld.temp_parties[i]
		for j in len(keys):
			var hero_data = keys[j]
			var vh = GameWorld.village_heroes[hero_data]
			vh.actions.override_action(HeroAction_Jump.new(1))
			await HeroActionUtils.wait_time(0.4, self)

			var wait_loc = Data.get_location("party" + str(i))
			vh.activity_override = "Ready to fight!"

			wait_loc += degrees_to_point_on_unit_circle(j * 90.0) * 10
			vh.actions.override_action(HeroAction_Goto.new(wait_loc, 0))
			await HeroActionUtils.wait_time(0.1, self)
			heroes_not_in_party.erase(vh)

	for x in heroes_not_in_party:
		heroes_list.erase(x)
		x.hurry_stage = 1.0
		x.actions.override_action(HeroAction_Goto.new("tavern", 0))
		x.actions.auto_pick_next_action = true
		x.activity_override = null
		await HeroActionUtils.wait_time(0.1, self)

	ready_to_enter_dungeon = true

	await player_confirmed_dungeon_enter
	Data.event("event.circle_fade_out")

	for i in len(GameWorld.temp_parties):
		var p = GameWorld.temp_parties[i]
		for hero_data in p:
			GameWorld.village_heroes[hero_data].actions.override_action(HeroAction_Jump.new(1))
		await HeroActionUtils.wait_time(0.5, self)
		for hero_data in p:
			GameWorld.village_heroes[hero_data].actions.override_action(HeroAction_Goto.new("dungeon", 0))
		await HeroActionUtils.wait_time(0.2, self)

	await HeroActionUtils.wait_time(1.0, self)

	Data.apply("game.phase", CONST.PHASE_ENTER_DUNGEON)


func on_hero_changed_party_state(hero):
	var new_party = -1
	for x in len(GameWorld.temp_parties):
		if GameWorld.temp_parties[x].find(hero) >= 0:
			new_party = x

	print(new_party)

	var village_hero = GameWorld.village_heroes[hero]
	if new_party == -1:
		village_hero.hurry_stage = 1.0
		village_hero.actions.override_action(HeroAction_Goto.new("tavern", 0))
		village_hero.actions.auto_pick_next_action = true
		village_hero.activity_override = null
	else:
		village_hero.hurry_stage = 5.0
		village_hero.activity_override = "Ready to fight!"
		var wait_loc = Data.get_location("party" + str(new_party))
		var indx_in_party = GameWorld.temp_parties[new_party].find(hero)
		wait_loc += degrees_to_point_on_unit_circle(indx_in_party * 90.0) * 10
		village_hero.actions.override_action(HeroAction_Goto.new(wait_loc, 0))
		village_hero.actions.auto_pick_next_action = false

func degrees_to_point_on_unit_circle(degrees: float) -> Vector2:
	var x = cos(degrees * PI / 180)
	var y = sin(degrees * PI / 180)
	return Vector2(x, y)
