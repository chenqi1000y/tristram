extends Stage
class_name VillageStage

@onready var vignette_dark: TextureRect = $VignetteEffect / VignetteDark
@onready var vignette: TextureRect = $VignetteEffect / Vignette

func beforeStart():
	Data.apply("game.phase", CONST.PHASE_START)
	Data.listen(self, "game.phase")
	create_tween().tween_callback(Audio.startTownMusic).set_delay(2.3)

	$Canvas / CheatPanel.visible = false

	if GameWorld.expedition_tracker:
		var summary = preload("res://content/hero/expedition/ExpeditionSummary.tscn").instantiate()
		summary.init()
		add_popup(summary)

func _ready():
	%BlackFade.show()
	var t: = create_tween()
	t.tween_property( %BlackFade, "modulate:a", 0, 1.2).set_delay(0.1)

const TUTORIAL = preload("res://content/tutorial/Tutorial.tscn")
func open_tutorial_internal(tut_data: TutorialData):
	var inst = TUTORIAL.instantiate()
	%PopupContainer.add_child(inst)
	await inst.open(tut_data)

func add_popup(p):
	%PopupContainer.add_child(p)

static func open_tutorial_first_time(tut_data: TutorialData):
	if Data.tutorials.has(tut_data.tutorial_id):
		return
	var vs = StageManager.get_node("/root/StageManager/CurrentStage/VillageStage")
	if vs:
		Data.tutorials[tut_data.tutorial_id] = true
		await vs.open_tutorial_internal(tut_data)

func create_parties():
	var parties = []
	var heroes: = GameWorld.heroes.duplicate()
	var party_buckets: = [[], [], []]
	var party_max_sizes: = [3, 3, 3]

	heroes.sort_custom(sort_by_rank)

	for _i in 10:
		for index in 3:
			for hero in party_buckets[index]:
				party_max_sizes[index] = max(hero.rank, party_max_sizes[index])
		for hero in heroes.duplicate():
			if randf() > 0.9:
				continue
			var index = randi_range(0, 2)
			if party_buckets[index].size() < party_max_sizes[index]:
				var is_duplicate: = false
				for hero2 in party_buckets[index]:
					if hero2.character_class == hero.character_class:
						is_duplicate = true
						break
				if not is_duplicate or randf() > 0.75:
					party_buckets[index].append(hero)
					heroes.erase(hero)


	for _i in 5:
		for hero in heroes.duplicate():
			if randf() > 0.9:
				continue
			for index in 3:
				if party_buckets[index].size() < party_max_sizes[index]:
					party_buckets[index].append(hero)
					heroes.erase(hero)

	var solo_party_characters: = []
	for bucket in party_buckets:
		if bucket.size() == 1:
			solo_party_characters.append(bucket[0])
			continue
		if bucket.is_empty():
			continue
		var party: = []
		for hero in bucket:
			party.append(hero)
		parties.append(party)

	for i in parties.size():
		if not solo_party_characters.is_empty() and parties[i].size() <= 2 and not parties[i].is_empty():
			parties[i].append(solo_party_characters.pop_front())

	GameWorld.temp_parties = parties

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

func sort_by_rank(a, b):
	return a.experience > b.experience

func gameDataChanged(property: String, old_value, new_value):
	match property:
		"game.phase":
			match new_value:
				CONST.PHASE_ENTER_DUNGEON:

					if GameWorld.temp_parties == null or GameWorld.temp_parties.is_empty():
						create_parties()
					StageManager.startStage("stages/dungeon/dungeon")


func _process(delta: float) -> void :
	if Input.is_action_just_pressed("cheats") and OS.has_feature("editor"):
		$Canvas / CheatPanel.visible = not $Canvas / CheatPanel.visible

func open_pause_menu():
	var options = preload("res://systems/options/OptionsPanel.tscn").instantiate()
	$UI.add_child(options)

func handle_game_speed(stage: int):
	match stage:
		1: Engine.time_scale = 1.0
		2: Engine.time_scale = 2.0
		3: Engine.time_scale = 4.0
