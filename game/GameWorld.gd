extends Node

const TUTORIAL_STATE_FILE: = "user://tutorials.txt"
const SAVE_META_FILE_TEMPLATE: = "user://metastate.json"


var devMode: bool
var resetBetweenRuns: bool


var version: String
var tutorialStages: = {}
var paused: = false
var lastViewedOptionsCategory: String


var heroes: Array[Hero]
var dead_heroes: Array[Hero]

var village_heroes: Dictionary
var candidate_heroes: Array

var initial_summoning: bool = true
var last_player_village_pos: Vector2 = Vector2.ZERO
var villagers_node
var expedition_tracker: ExpeditionTracker

var speechboxes: SpeechboxManager
var temp_parties: Array
var available_hero_skins: Dictionary
var waiting_to_chat: Array

var game_speed: = 1
var village_move_speed: = 1.0
var combat_walk_speed: = 1.0
var combat_action_delay: = 0.0

var just_loaded_game: = false

func init() -> void :
	randomize()
	loadMetaState()
	loadTutorialStages()
	prepare_clean_data()


func kill_hero(hero):
	heroes.erase(hero)
	hero.create_obituary()
	dead_heroes.append(hero)

func prepare_clean_data():
	paused = false
	Data.load_default_data()
	Data.apply("game.tier", 1)
	Data.apply("game.day", 0)
	Data.apply("village.gold", 8)
	heroes.clear()
	dead_heroes.clear()
	temp_parties.clear()
	available_hero_skins.clear()
	waiting_to_chat.clear()
	game_speed = 1

func regenerate_available_hero_skins():
	if available_hero_skins.is_empty():
		for c in Data.CLASS_IDS_TIER3:
			available_hero_skins[c] = []

	for c in available_hero_skins:
		if available_hero_skins[c].is_empty():
			for i in 5:
				available_hero_skins[c].append(i)
			for hero in heroes:
				if hero.character_class == c:
					available_hero_skins[c].erase(hero.skin_index)
		if available_hero_skins[c].is_empty():
			for i in 5:
				available_hero_skins[c].append(i)

func pop_hero_skin(character_class: String) -> int:
	if available_hero_skins.get(character_class, []).is_empty():
		regenerate_available_hero_skins()
	var si = available_hero_skins[character_class].pick_random()
	available_hero_skins[character_class].erase(si)
	return si

func create_random_hero(character_class = null, tier: = 1) -> Hero:
	var h = Hero.new()
	if not character_class:
		character_class = Data.get("CLASS_IDS_TIER" + str(tier)).pick_random()
	h.skin_index = pop_hero_skin(character_class)
	h.init(Data.get_random_name_by_class(character_class), character_class)
	return h

func loadMetaState():
	if not resetBetweenRuns:
		var save = FileAccess.open(SAVE_META_FILE_TEMPLATE, FileAccess.READ)
		if FileAccess.get_open_error() == OK:
			@warning_ignore("unused_variable")
			var metastate: = {}
			var i = save.get_as_text()
			var test_json_conv = JSON.new()
			test_json_conv.parse(i)
			var parsed = test_json_conv.get_data()
			if parsed.result:
				metastate = parsed.result

			save.close()

func persistMetaState():
	var save = FileAccess.open(SAVE_META_FILE_TEMPLATE, FileAccess.WRITE)
	if FileAccess.get_open_error() == Error.OK:
		var metaState: = {

		}
		save.store_string(JSON.stringify(metaState))
		save.close()
	else:
		Logger.error("GameWorld.persistMetaState", "Failed to save meta state with error code " + str(FileAccess.get_open_error()))

func loadTutorialStages() -> void :
	var save: = FileAccess.open(TUTORIAL_STATE_FILE, FileAccess.READ)
	if FileAccess.get_open_error() == OK:
		var i = save.get_as_text()
		var test_json_conv = JSON.new()
		test_json_conv.parse(i)
		var parsed = test_json_conv.get_data()
		if parsed.result:
			tutorialStages = parsed.result
		save.close()

func resetTutorials():
	tutorialStages.clear()
	persistTutorialStages()


func persistTutorialStages():
	var save = FileAccess.open(TUTORIAL_STATE_FILE, FileAccess.WRITE)
	if FileAccess.get_open_error() == 0:
		save.store_string(JSON.stringify(tutorialStages))
		save.close()
	else:
		Logger.error("GameWorld.persistTutorialStages", "Failed to save tutorials file with error code " + str(FileAccess.get_open_error()))

func pause():
	if paused:
		return
	paused = true
	get_tree().call_group("pause-listener", "pause_changed", true)

func unpause():
	if not paused:
		return
	paused = false
	get_tree().call_group("pause-listener", "pause_changed", false)


func set_game_speed(stage: int):
	game_speed = stage
	StageManager.currentStage.handle_game_speed(stage)
	match stage:
		1:
			combat_action_delay = 0.9
			combat_walk_speed = 1.0
			village_move_speed = 1.0
		2:
			combat_action_delay = 0.4
			combat_walk_speed = 1.0
			village_move_speed = 1.0
		3:
			combat_action_delay = 0.05
			combat_walk_speed = 1.0
			village_move_speed = 1.0

func save_game():
	var save_game = FileAccess.open("user://savegame.save", FileAccess.WRITE)
	if FileAccess.get_open_error() == OK:
		save_game.store_line(JSON.stringify(serialize()))
		save_game.close()
	else:
		Logger.error("GameWorld.save_game", "Failed to save game with error code " + str(FileAccess.get_open_error()))

func load_game():
	just_loaded_game = true


	if not FileAccess.file_exists("user://savegame.save"):
		return
	var json_string = FileAccess.get_file_as_string("user://savegame.save")
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	if not parse_result == OK:
		print("JSON Parse Error: ", json.get_error_message(), " in ", json_string, " at line ", json.get_error_line())
		return
	deserialize(json.get_data())

func has_savegame():

	return FileAccess.file_exists("user://savegame.save")

func serialize() -> Dictionary:
	var save_data: = {
		"data.data": Data.data, 
		"data.tutorials": Data.tutorials, 
		"data.values": Data.values, 
		"heroes": [], 
		"dead_heroes": []
	}
	for hero: Hero in heroes:
		save_data.heroes.append(hero.serialize())
	for hero: Hero in dead_heroes:
		save_data.dead_heroes.append(hero.serialize())
	return save_data

func deserialize(data: Dictionary):
	Data.data = data.get("data.data", {})
	Data.tutorials = data.get("data.tutorials", {})
	Data.values = data.get("data.values", {})
	for hero in data.get("heroes", {}):
		var new_hero: = Hero.new()
		new_hero.deserialize(hero)
		heroes.append(new_hero)
	for hero in data.get("dead_heroes", {}):
		var new_hero: = Hero.new()
		new_hero.deserialize(hero)
		dead_heroes.append(new_hero)
