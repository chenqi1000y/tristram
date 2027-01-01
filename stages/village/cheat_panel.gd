extends PanelContainer


func _ready() -> void :
	Data.listen(self, "game.phase")

func gameDataChanged(property: String, old_value, new_value):
	match property:
		"game.phase":
			match new_value:
				CONST.PHASE_START:
					$HBoxContainer / PhaseBox / Button1.button_pressed = true
				CONST.PHASE_FORM_PARTY:
					$HBoxContainer / PhaseBox / Button2.button_pressed = true
				CONST.PHASE_ENTER_DUNGEON:
					$HBoxContainer / PhaseBox / Button3.button_pressed = true
				CONST.PHASE_FIGHT:
					$HBoxContainer / PhaseBox / Button4.button_pressed = true
				CONST.PHASE_RETURN_HOME:
					$HBoxContainer / PhaseBox / Button5.button_pressed = true

func _on_button_1_pressed() -> void :
	Data.apply("game.phase", CONST.PHASE_START)

func _on_button_2_pressed() -> void :
	Data.apply("game.phase", CONST.PHASE_FORM_PARTY)

func _on_button_3_pressed() -> void :
	Data.apply("game.phase", CONST.PHASE_ENTER_DUNGEON)

func _on_button_4_pressed() -> void :
	Data.apply("game.phase", CONST.PHASE_FIGHT)

func _on_button_5_pressed() -> void :
	Data.apply("game.phase", CONST.PHASE_RETURN_HOME)

func _on_speed_1_pressed() -> void :
	Engine.time_scale = 0.5

func _on_speed_2_pressed() -> void :
	Engine.time_scale = 1.0

func _on_speed_3_pressed() -> void :
	Engine.time_scale = 2.0

func _on_speed_4_pressed() -> void :
	Engine.time_scale = 4.0

func _on_speed_5_pressed() -> void :
	Engine.time_scale = 8.0

func _on_speed_6_pressed() -> void :
	Engine.time_scale = 16.0


func _on_money_1_pressed() -> void :
	Data.add_gold(100)

func _on_money_2_pressed() -> void :
	for x in GameWorld.heroes:
		x.gold_in_chest += 100

func _on_button_strong_pressed() -> void :
	for hero in GameWorld.heroes:
		hero.max_health += 50
		hero.health += 50
		hero.base_damage_range = Vector2i(50, 100)

func _on_button_heroes_pressed() -> void :
	for c in Data.CLASS_IDS_TIER3:
		var hero = GameWorld.create_random_hero(c)
		var instance = Village.create_village_hero_instance(hero)
		GameWorld.heroes.append(hero)
		GameWorld.villagers_node.add_child(instance)
		GameWorld.village_heroes[hero] = instance
		instance.actions.auto_pick_next_action = true
		instance.actions.pick_and_start_next_action()

func _on_button_insta_start_pressed():
	for _i in 3:
		for c in Data.CLASS_IDS_TIER3:
			var hero = GameWorld.create_random_hero(c)
			var instance = Village.create_village_hero_instance(hero)
			GameWorld.heroes.append(hero)
			GameWorld.villagers_node.add_child(instance)
			GameWorld.village_heroes[hero] = instance
			instance.actions.auto_pick_next_action = true
			instance.actions.pick_and_start_next_action()
	await (get_tree().physics_frame)
	Data.apply("game.phase", CONST.PHASE_ENTER_DUNGEON)

func _on_button_kill_all_pressed():
	get_tree().call_group("enemy-mobs", "kill_all")

func _on_button_dead_pressed() -> void :
	var hero = GameWorld.create_random_hero(Data.CLASS_IDS_TIER3.pick_random())
	var _instance = Village.create_village_hero_instance(hero)
	GameWorld.kill_hero(hero)
