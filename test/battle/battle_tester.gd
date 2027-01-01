extends Control


func _ready() -> void :
	GameWorld.init()
	Data.apply("game.phase", CONST.PHASE_FIGHT)


	for i in 3:
		var party = preload("res://content/avatar/Group.tscn").instantiate()
		for j in 3:
			var hero = GameWorld.create_random_hero()
			party.add_character(hero)
			var avatar = preload("res://content/avatar/Avatar.tscn").instantiate()
			avatar.group = party
			avatar.set_character(hero, true)


		var dungeon_level = find_child("DungeonLevel" + str(i + 1))
		party.dungeon_lane = dungeon_level
		dungeon_level.add_party(party)
