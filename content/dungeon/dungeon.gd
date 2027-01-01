extends Control

var transitioning: = false

func _ready():
	Data.listen(self, "game.phase")
	var parties = create_groups_from_temp_parties(GameWorld.temp_parties)
	add_parties(parties)
	GameWorld.expedition_tracker = ExpeditionTracker.new()
	GameWorld.expedition_tracker.init(parties)
	GameWorld.temp_parties.clear()


func create_groups_from_temp_parties(parties) -> Array[Group]:
	var out: Array[Group] = []
	for x in parties:
		if len(x) == 0:
			continue
		var party: = preload("res://content/avatar/Group.tscn").instantiate() as Group
		party.is_hero_group = true
		for hero in x:
			party.add_character(hero)
		out.append(party)
	return out


func add_parties(parties: Array[Group]):
	for c in %DungenLevels.get_children():
		c.queue_free()

	for party in parties:
		var total_rank: = 0
		var total_xp: = 0
		var maximum_cleared_level: = 0
		for character in party.avatars_by_characters:
			total_rank += character.rank
			total_xp += character.experience
			maximum_cleared_level = max(character.maximum_cleared_level + 1, maximum_cleared_level)
			if (character.has_trait("naive")):
				prints("Naive affected group level")
				total_rank += 2

		party.group_level = 0
		if total_rank >= 8:
			party.group_level = 2
		elif total_rank >= 3:
			party.group_level = 1
		party.group_level = min(party.group_level, maximum_cleared_level)
		prints("Group level calculation:", total_rank, maximum_cleared_level, total_xp, party.group_level)

	parties.sort_custom(sort_by_group_level)

	var max_level: = 1
	var lane: = 1
	var SPACER: = preload("res://content/dungeon/DungeonSpacer.tscn")
	%DungenLevels.add_child(SPACER.instantiate())
	for party in parties:
		max_level = max(max_level, party.group_level + 1)
		var dungeon_level = load("res://content/dungeon/DungeonLevel" + str(party.group_level + 1) + ".tscn").instantiate()
		dungeon_level.name = "DungeonLane" + str(lane)
		%DungenLevels.add_child(dungeon_level)
		%DungenLevels.add_child(SPACER.instantiate())
		party.dungeon_lane = dungeon_level
		dungeon_level.add_party(party)
		lane += 1
	Audio.startDungeonMusic(max_level)

	create_tween().tween_callback(Data.apply.bind("game.phase", CONST.PHASE_FIGHT)).set_delay(0.3)
	transitioning = false

func sort_by_group_level(a, b) -> int:
	return a.group_level < b.group_level

func _process(delta: float) -> void :
	if transitioning or Data.of("game.phase") != CONST.PHASE_FIGHT:
		return

	for level in %DungenLevels.get_children():
		if level.has_method("is_finished") and not level.is_finished():
			return

	Audio.stopMusic()

	transitioning = true
	create_tween().tween_callback(Data.apply.bind("game.phase", CONST.PHASE_RETURN_HOME)).set_delay(5.0)

func gameDataChanged(property: String, old_value, new_value):
	match property:
		"game.phase":
			match new_value:
				CONST.PHASE_START:
					for n in get_tree().get_nodes_in_group("remove_on_dungeon_cleanup"):
						n.queue_free()

func retreat_all():
	# Manual retreat: mark every surviving hero as retreated so the expedition
	# summary reports them as "fled" (alive, keeping looted gold) instead of dead.
	for level in %DungenLevels.get_children():
		if level.has_method("add_party"):
			var party: Group = level.party
			if party:
				for character in party.avatars_by_characters.keys():
					if character.health > 0:
						character.retreated = true
	Audio.stopMusic()
	transitioning = true
	Data.apply("game.phase", CONST.PHASE_RETURN_HOME)
