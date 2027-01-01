extends Node


var data: Dictionary
var upgrades: Dictionary
var default_properties: Array[PropertyChange]


var tutorials: = {}
var locations: Dictionary


var values: Dictionary
var listeners: = {}
var invalids: = []


const NAME_VOCAL: = ["a", "e", "i", "o", "u", "au", "io", "ea", "ae", "ai", "ia"]
const NAME_KONSONANT: = ["bert", "w", "r", "t", "z", "p", "s", "d", "f", "g", "h", "j", "k", "l", "b", "n", "v", "m", "ch", "sch", "mm", "rt", "st"]

const NAME_LENGTHS: = [
	[0, 0, 0, 1, 1], 
	[0, 0, 1], 
	[0, 1], 
	[0, 1, 1], 
	[0, 0, 1, 1, 1], 
	[0, 1, 1], 
	[0, 0, 1], 
	]

const NAME_PREFIX_PER_CLASS: = [
	["and", "for", "gro", "har", "jorg", "k", "bre", ], 
	["arj", "prin", "ind", "ni", "ja", "aiv", "io"], 
	["hra", "Ra", "Ro", "Ke", "Fe", "Ko", "Gro", "Kho", "kro", "kra", "kre", "vo", "var", "Schry"], 
	["ay", "i", "a", "ey", "o", "u", "e", "oy"], 
	["kleo", "the", "ale", "mag", "arka", "deim", "ero", "kall"], 
	["vor", "luc", "ver", "jul", "flav", "cor", "vale", "viv", "van", "caer"], 
	["dex", "gliss", "tin", "hex", "glan", "glax", "shim", "wisp"], ]
const NAME_MIDDLE_PER_CLASS: = [
	["om", "arl", "erg", "ans", "ik", "ek", "er", "ir", "an"], 
	["hye", "n", "he", "so", "wok", "ed", "el", "e", "en", "er", ], 
	["ky", "nef", "k", "se", "an", "rau", "mut", "kuf", "fuk", "grim", "hok", "onk"], 
	["m", "n", "h", "l", "w", "b"], 
	["the", "rhea", "phi", "phyl", "cle", "then", "eph", "mag"], 
	["a", "i", "an", "en", "el", "ar", "or", "in", "er"], 
	["alu", "alz", "avu", "cha", "hra", "tha", "igg", "obb"]]
const NAME_SUFIX_PER_CLASS: = [
	["son", "en", "ik", "off", "iger", "oger", "arl", "eik", "arst", "erg"], 
	["esh", "a", "it", "an", "ika", "mani", "ak", "ak", "end"], 
	["orn", "und", "uh", "o", "or", "ok", "ug", "ulf", "arn"], 
	["ay", "i", "a", "y", "o", "u", "e", "oy", "il", "ol", "el", "in"], 
	["os", "phos", "ora", "tos", "mos", "phio", "dos", "idos"], 
	["ius", "ias", "cia", "cic", "dor", "ene", "lia"], 
	["anel", "arel", "asti", "efer", "ifer", "inel", "erel", "el"]]
const FALLBACK_NAMES: = ["Uwe", "Ulf"]










const CLASS_IDS_TIER1: = ["tank", "ranger", "barbarian", "healer", "mage", "captain"]
const CLASS_IDS_TIER2: = ["tank", "ranger", "barbarian", "healer", "mage", "captain"]
const CLASS_IDS_TIER3: = ["tank", "ranger", "barbarian", "healer", "mage", "captain"]

const RANKS: = [
	"E", 
	"D", 
	"C", 
	"B", 
	"A", 
	"S"
]

const RANK_ICONS: = [
	preload("res://content/icons/rank_e.png"), 
	preload("res://content/icons/rank_d.png"), 
	preload("res://content/icons/rank_c.png"), 
	preload("res://content/icons/rank_b.png"), 
	preload("res://content/icons/rank_a.png"), 
	preload("res://content/icons/rank_s.png"), 
]

const CLASS_ICONS: = {
	"tank": preload("res://content/icons/knight.png"), 
	"ranger": preload("res://content/icons/warden.png"), 
	"barbarian": preload("res://content/icons/wildling.png"), 
	"mage": preload("res://content/icons/savant.png"), 
	"healer": preload("res://content/icons/mender.png"), 
	"captain": preload("res://content/icons/captain.png"), 
}

const EXPERIENCE_LEVELS: = [
	0, 
	10, 
	40, 
	80, 
	150, 
	330, 
]

const NAMES_BY_CLASS_ID: = {
	"tank": "Knight", 
	"captain": "Captain", 
	"ranger": "Warden", 
	"mage": "Savant", 
	"barbarian": "Wildling", 
	"healer": "Mender", 
	"mushroom": "Mushroom", 
	"wolf": "Wolf", 
	"wendigo": "Wendigo", 
	"skeleton": "Skeleton Warrior", 
	"skeletonarcher": "Skeleton Archer", 
	"skeletonmage": "Skeleton Priest", 
	"skeletonking": "Skeleton King", 
	"brute": "Brute", 
	"succubus": "Succubus", 
	"demon": "Demon", 
	"beholder": "Cacodemon", 
}

const WEAPONS: = {
	"tank": {
		"sword_t1": {
			"name": "Iron Sword", 
			"damage": "1-2", 
			"price": 5
		}, 
		"sword_t2": {
			"name": "Steel Sword", 
			"damage": "2-4", 
			"price": 30
		}, 
		"sword_t3": {
			"name": "Damascene Sword", 
			"damage": "3-5", 
			"price": 75
		}, 
	}, 
	"captain": {
		"halberd_t1": {
			"name": "Pitchfork", 
			"damage": "0-2", 
			"price": 5
		}, 
		"halberd_t2": {
			"name": "Greatspear", 
			"damage": "1-3", 
			"price": 30
		}, 
		"halberd_t3": {
			"name": "Grand Halberd", 
			"damage": "1-4", 
			"price": 75
		}, 
	}, 
	"barbarian": {
		"axe_t1": {
			"name": "Woodcutter Axe", 
			"damage": "2-4", 
			"price": 5
		}, 
		"axe_t2": {
			"name": "Battleaxe", 
			"damage": "3-8", 
			"price": 30
		}, 
		"axe_t3": {
			"name": "Champion's Axe", 
			"damage": "4-12", 
			"price": 75
		}, 
	}, 
	"ranger": {
		"crossbow_t1": {
			"name": "Old Crossbow", 
			"damage": "1-3", 
			"price": 5
		}, 
		"crossbow_t2": {
			"name": "Steel Crossbow", 
			"damage": "3-6", 
			"price": 30
		}, 
		"crossbow_t3": {
			"name": "Battle Crossbow", 
			"damage": "5-10", 
			"price": 75
		}, 
	}, 
	"mage": {
		"staff_t1": {
			"name": "Ash Staff", 
			"damage": "0-2", 
			"price": 5
		}, 
		"staff_t2": {
			"name": "Cherry Staff", 
			"damage": "1-4", 
			"price": 30
		}, 
		"staff_t3": {
			"name": "Ebony Staff", 
			"damage": "2-6", 
			"price": 75
		}, 
	}, 
	"healer": {
		"medicine_t1": {
			"name": "Stale Medicine", 
			"damage": "0-2", 
			"price": 5
		}, 
		"medicine_t2": {
			"name": "Field Medicine", 
			"damage": "0-4", 
			"price": 30
		}, 
		"medicine_t3": {
			"name": "Exotic Medicine", 
			"damage": "2-6", 
			"price": 75
		}, 
	}, 
}

const ARMOR: = {
	"tank": {
		"armor_t1": {
			"name": "Chainmail", 
			"health": "10", 
			"evasion": "0", 
			"damage_reduction": "1", 
			"blockage": "5", 
			"price": 5
		}, 
		"armor_t2": {
			"name": "Brigandine", 
			"health": "20", 
			"evasion": "-0.1", 
			"damage_reduction": "3", 
			"blockage": "10", 
			"price": 30
		}, 
		"armor_t3": {
			"name": "Plate Armor", 
			"health": "40", 
			"evasion": "-0.2", 
			"damage_reduction": "5", 
			"blockage": "0.2", 
			"price": 75
		}, 
	}, 
	"captain": {
		"armor_t1": {
			"name": "Chain Mail", 
			"health": "8", 
			"evasion": "0", 
			"damage_reduction": "1", 
			"blockage": "0", 
			"price": 5
		}, 
		"armor_t2": {
			"name": "Ring Armor", 
			"health": "15", 
			"evasion": "0", 
			"damage_reduction": "2", 
			"blockage": "0.05", 
			"price": 30
		}, 
		"armor_t3": {
			"name": "Mail and Plate", 
			"health": "25", 
			"evasion": "0", 
			"damage_reduction": "3", 
			"blockage": "0.1", 
			"price": 75
		}, 
	}, 
	"barbarian": {
		"armor_t1": {
			"name": "Leather Braces", 
			"health": "5", 
			"evasion": "0.1", 
			"damage_reduction": "0", 
			"blockage": "0", 
			"price": 5
		}, 
		"armor_t2": {
			"name": "Leather Breastplate", 
			"health": "10", 
			"evasion": "0.2", 
			"damage_reduction": "0", 
			"blockage": "-0.05", 
			"price": 30
		}, 
		"armor_t3": {
			"name": "Wildling Cuirass", 
			"health": "15", 
			"evasion": "0.3", 
			"damage_reduction": "0", 
			"blockage": "-0.1", 
			"price": 75
		}, 
	}, 
	"ranger": {
		"armor_t1": {
			"name": "Leather Cuirass", 
			"health": "5", 
			"evasion": "0.1", 
			"damage_reduction": "0", 
			"blockage": "0", 
			"price": 5
		}, 
		"armor_t2": {
			"name": "Hardened Leather", 
			"health": "10", 
			"evasion": "0.2", 
			"damage_reduction": "1", 
			"blockage": "0", 
			"price": 30
		}, 
		"armor_t3": {
			"name": "Mail and Leather", 
			"health": "15", 
			"evasion": "0.3", 
			"damage_reduction": "2", 
			"blockage": "0", 
			"price": 75
		}, 
	}, 
	"mage": {
		"armor_t1": {
			"name": "Long Robe", 
			"health": "4", 
			"evasion": "0.1", 
			"damage_reduction": "0", 
			"blockage": "0", 
			"price": 5
		}, 
		"armor_t2": {
			"name": "Ornate Robe", 
			"health": "8", 
			"evasion": "0.2", 
			"damage_reduction": "0", 
			"blockage": "0", 
			"price": 30
		}, 
		"armor_t3": {
			"name": "Camouflaged Robe", 
			"health": "13", 
			"evasion": "0.3", 
			"damage_reduction": "0", 
			"blockage": "0", 
			"price": 75
		}, 
	}, 
	"healer": {
		"armor_t1": {
			"name": "Gambeson", 
			"health": "6", 
			"evasion": "0", 
			"damage_reduction": "1", 
			"blockage": "0", 
			"price": 5
		}, 
		"armor_t2": {
			"name": "Plate Bracers", 
			"health": "14", 
			"evasion": "0", 
			"damage_reduction": "0", 
			"blockage": "0", 
			"price": 30
		}, 
		"armor_t3": {
			"name": "Banded Robe", 
			"health": "20", 
			"evasion": "0.1", 
			"damage_reduction": "1", 
			"blockage": "0", 
			"price": 75
		}, 
	}, 
}

var RINGS: = {
	"damage1": {
		"name": "Ring of Power", 
		"effect": "additional_damage:1-1", 
		"price": 20, 
		"tier": 1
	}, 
	"health1": {
		"name": "Ring of Vigor", 
		"effect": "additional_health:15", 
		"price": 20, 
		"tier": 1
	}, 
	"health_regen1": {
		"name": "Ring of Regeneration", 
		"effect": "health_regeneration:1", 
		"price": 20, 
		"tier": 1
	}, 
	"crit1": {
		"name": "Ring of Vulnerability", 
		"effect": "additional_crit_chance:0.2", 
		"price": 20, 
		"tier": 1
	}, 
	"evasion1": {
		"name": "Ring of Evasion", 
		"effect": "additional_evasion:0.2", 
		"price": 20, 
		"tier": 1
	}, 
	"hit_chance1": {
		"name": "Ring of Accuracy", 
		"effect": "additional_hit_chance:0.2", 
		"price": 20, 
		"tier": 1
	}, 
	"damage_reduction": {
		"name": "Ring of Protection", 
		"effect": "additional_damage_reduction:2", 
		"price": 20, 
		"tier": 1
	}, 
	"blocking": {
		"name": "The Guardians Ring", 
		"effect": "additional_blockage:0.2", 
		"price": 20, 
		"tier": 1
	}, 
	"sauron": {
		"name": "The One Ring", 
		"effect": "additional_health:100", 
		"price": 1000, 
		"tier": 3
	}, 
}

const BUILDINGS: = {
	"smith": {
		"price": [10, 40, 100, 200]
	}, 

	"alchimist": {
		"price": [10, 40, 100, 200]
	}

}

# --- Mir 2 equipment system ---
# Quality tiers (white/green/blue/purple/gold/dark-gold), each with a stat
# multiplier and a display color. Higher tiers roll stronger "legendary"
# affixes on drop.
const EQUIP_QUALITIES: = [
	{"key": "white", "name": "普通", "mult": 1.0, "color": Color("#c8c8c8")}, 
	{"key": "green", "name": "优秀", "mult": 1.2, "color": Color("#3dff3d")}, 
	{"key": "blue", "name": "精良", "mult": 1.5, "color": Color("#3d7dff")}, 
	{"key": "purple", "name": "稀有", "mult": 1.8, "color": Color("#b03dff")}, 
	{"key": "gold", "name": "传说", "mult": 2.2, "color": Color("#ffb03d")}, 
	{"key": "darkgold", "name": "暗金", "mult": 3.0, "color": Color("#ff6a00")}, 
]

# Classic 10-slot Mir 2 equipment layout. Order matters for UI iteration.
const EQUIP_SLOTS: = [
	"weapon", "armor", "helmet", "necklace", 
	"bracelet_l", "bracelet_r", "ring_l", "ring_r", 
	"belt", "shoes", 
]

# Affix pool rolled onto dropped equipment. Each entry is "stat:min-max".
const EQUIP_AFFIXES: = [
	"damage:1-3", "damage:1-5", "damage:2-6", 
	"health:10-30", "health:20-50", 
	"crit:0.02-0.08", "evasion:0.02-0.10", 
	"hit:0.02-0.10", "blockage:0.02-0.08", 
	"damage_reduction:1-2", "health_regen:1-1", 
]

# Max upgrade level (+1..+9), each +N adds N flat damage and N*2 max health.
const EQUIP_MAX_UPGRADE: = 9

# Mir 2 homage: classic landmark names used as item prefixes and easter eggs.
const MIR_LOCATIONS: = [
	"比奇省", "盟重土城", "沙巴克", "白日门", "苍月岛", 
	"沃玛", "祖玛", "赤月", "蜈蚣洞", "猪洞", 
]

# Mir 2 gold-rimmed UI accent color (icon glow for high-tier equipment).
const MIR_GOLD_ACCENT: = Color("#ffd54f")

const CLASS_TO_WEAPON_SHOP: = {
	"tank": "smith", 
	"ranger": "smith", 
	"barbarian": "smith", 
	"healer": "alchimist", 
	"mage": "alchimist", 
	"captain": "smith"
}

const CLASS_TO_CLASS_DESCRIPTION: = {
	"tank": "A sturdy Knight, great at protecting the companions behind him.\nLimited monster slaying capabilities.", 
	"ranger": "A deadly Warden, well trained in disposing all kinds of creatures from a distance.", 
	"barbarian": "A furious Wildling swinging a huge weapon for maximum devastation.\nShe lives for the battle and is ready to die in it.", 
	"healer": "A Mender, able to heal the wounds of her allies. Stays far in the back.", 
	"mage": "A Savant capable of unleashing fireballs that set ablaze whole rooms.\nThey are fragile and know it.", 
	"captain": "A Captain pushing his allies to their best, rousing spritis with his horn.\nSkillfully wields his halberd from the second row."
}

const DEATH_PHRASES = [
	"Murdered by a %s.", 
	"Killed by a %s.", 
	"Devastated by a %s.", 
	"Annihilated by a %s.", 
	"Felled by a %s.", 
	"Obliterated by a %s.", 
	"Gutted by a %s."]

const DEATH_SENTIMENTAL_ADDENDUM = [
	"A Friend to many and a Hero to all.", 
	"Guardian, Savior, Champion.", 
	"Forever in our hearts.", 
	"A beacon of bravery.", 
	"Your courage inspires.", 
	"Rest in peace, noble one.", 
	"In valor, in memory.", 
	"Your sacrifice, our salvation.", 
	"Forever remembered, never forgotten.", 
	"Thank you for your service.", 
	"Heroic legacy endures.", 
	"In honor we stand.", 
	"Bravely defending till the end.", 
	"Courage personified.", 
	"Village's protector, forevermore.", 
	"Your spirit lives on.", 
	"Grateful for your bravery.", 
	"Defender of our home.", 
	"A true hero's farewell.", 
	"May your light guide us.", 
	"In sacrifice, in unity.", 
	"Eternal gratitude, eternal peace.", 
	"Your legacy shines bright.", 
	"Forever a hero in our hearts.", 
	"In valor, in eternity.", 
	"Rest easy, noble guardian."
]

const PACIFIST_LINES = [
	"Violence is not the answer.", 
	"I cannot fight.", 
	"We shouldn't fight.", 
	"Violence solves nothing.", 
	"Let's retreat."
]

const DOG_LOVER_LINES = [
	"What a cute puppy!", 
	"Look at that pupper!", 
	"Who's a good boy?!", 
	"I cannot attack that!"
]

func _enter_tree() -> void :
	get_tree().node_added.connect(on_node_added)

func on_node_added(node: Node) -> void :
	var pp: = node as PopupPanel
	if pp and pp.theme_type_variation == "TooltipPanel":
		pp.transparent_bg = true

func get_trait(raw_trait: String) -> Trait:
	var split = raw_trait.split(":")
	if split.size() != 2:
		return null
	var value = null
	if split[1].find("-") > 0:
		var v_split = split[1].split("-")
		value = Vector2i(int(v_split[0]), int(v_split[1]))
	else:
		value = str_to_var(split[1])
		if not value:
			value = split[1]
	var t: = Trait.new(split[0], value)
	return t

func add_gold(amount):
	Data.apply("village.gold", Data.ofOr("village.gold", 0) + amount)

func remove_gold(amount):
	Data.apply("village.gold", Data.ofOr("village.gold", 0) - amount)

func get_location(l_name: String) -> Vector2:
	return locations[l_name]

func get_random_name() -> String:
	var hero_name: String = NAME_VOCAL.pick_random().capitalize()
	var source = NAME_VOCAL
	var i: = 2
	while i > 0:
		i -= 1
		source = NAME_VOCAL if source == NAME_KONSONANT else NAME_KONSONANT
		hero_name += source.pick_random()
		if randf() > 0.5 + 0.05 * hero_name.length():
			i += 1
	return hero_name

func get_random_name_by_class(desired_class: String) -> String:
	var hero_name: String = ""
	var source: Array = []
	var source_index: int = CLASS_IDS_TIER3.find(desired_class)
	if source_index < 0:
		print("invalid class name, picking from fallback cases name")
		hero_name = FALLBACK_NAMES.pick_random()
		return hero_name


	source = NAME_PREFIX_PER_CLASS[source_index]
	var length = NAME_LENGTHS[source_index].pick_random()
	hero_name += source.pick_random()

	source = NAME_MIDDLE_PER_CLASS[source_index]
	var picked_last: String
	var picked_item: String
	for obj in range(length + 1):
		source = NAME_MIDDLE_PER_CLASS[source_index] if obj % 2 == 0 else NAME_SUFIX_PER_CLASS[source_index]
		picked_item = source.pick_random()
		while picked_item == picked_last:
			picked_item = source.pick_random()
		picked_last = picked_item
		hero_name += picked_item

	return hero_name

func load_default_data():
	data.clear()
	upgrades.clear()
	default_properties.clear()
	tutorials.clear()
	listeners.clear()
	values.clear()


func parseDataYaml(path: String):
	var f = FileAccess.open(path, FileAccess.READ)
	if FileAccess.get_open_error():
		Logger.error("failed to find yaml file to parse", "Data.parseDataYaml", FileAccess.get_open_error())
		return

	var currentIds: Array[String] = []
	var line_count: = 0
	while true:
		var line: String = f.get_line()
		if line.strip_edges().begins_with("#"):
			continue

		var cleaned_line = line.strip_edges()
		if cleaned_line.begins_with("-"):
			var array = _get_array(currentIds)
			var v = cleaned_line.substr(1, cleaned_line.length() - 1)
			array.append(v.strip_edges())
			continue

		var parts: Array = line.split(":", false, 1)
		while parts.size() > 0 and parts.back().strip_edges().length() == 0:
			parts.pop_back()

		if parts.is_empty():
			continue

		var indentation: int = parts[0].count("\t")
		var indent_offset = indentation - currentIds.size()
		var cleaned_key = parts[0].strip_edges()
		if indent_offset > 0:
			Logger.error("error parsing line " + str(line_count) + ": unexpected indentation", "Data.parseDataYaml", line)
			continue

		while indent_offset < 0:
			indent_offset += 1
			currentIds.pop_back()

		match parts.size():
			1:
				if indent_offset == 0:
					currentIds.append(cleaned_key)
				else:
					Logger.error("error parsing line " + str(line_count) + ": unexpected indentation", "Data.parseDataYaml", line)
					continue
			2:
				var key: String = parts[0].strip_edges().to_lower()
				var value: String = parts[1].strip_edges()
				var dict: = _get_dictionary(currentIds)
				dict[key] = value

		if f.get_position() >= f.get_length() or f.eof_reached():
			break
		line_count += 1
	f.close()


	var raw_properties = data.get("properties", [])
	for raw_property: String in raw_properties:
		var property = PropertyChange.new(raw_property)
		property.apply()
		default_properties.append(property)














func apply_default_properties():
	for property_change: PropertyChange in default_properties:
		property_change.apply()

func _get_dictionary(keys: Array[String]) -> Dictionary:
	var dict = data
	for k in keys:
		if not dict.has(k):
			dict[k] = {}
		dict = dict.get(k)
	return dict

func _get_array(keys: Array[String]) -> Array:
	var dict = data
	for i in keys.size() - 1:
		var key = keys[i]
		if not dict.has(key):
			dict[key] = {}
		dict = dict.get(key)
	var a = dict.get(keys.back(), [])
	dict[keys.back()] = a
	return a

func has(property: String) -> bool:
	return values.has(property)

func of(property_key: String):
	property_key = property_key.to_lower()
	if not values.has(property_key):
		Logger.error("Tried to access unknown data " + property_key)
		return null
	return values[property_key]

func ofOr(property: String, default):
	property = property.to_lower()
	return values.get(property, default)

func apply(property: String, newValue):
	property = property.to_lower()
	var oldValue = values.get(property, null)
	values[property] = newValue
	invalids.clear()
	for l in listeners.get(property, []):
		if is_instance_valid(l) and l.is_inside_tree():
			l.gameDataChanged(property, oldValue, newValue)
		else:
			invalids.append(l)
	for i in invalids:
		unlistenAll(i)

func clear(property: String):
	values.erase(property)
	listeners.erase(property)

func event(eventId: String, oldValue = null, newValue = null):
	invalids.clear()
	for l in listeners.get(eventId, []):
		if is_instance_valid(l) and l.is_inside_tree():
			l.gameDataChanged(eventId, oldValue, newValue)
		else:
			invalids.append(l)
	for i in invalids:
		unlistenAll(i)






func listen(listener, property: String, immediateCallback: = false):


	property = property.to_lower()
	var list: Array
	if listeners.has(property):
		list = listeners[property]
	else:
		list = []
		listeners[property] = list

	if list.has(listener):
		Logger.error("adding listener who is already listening", "Data.listen", {"listener": listener, "property": property})
		return
	list.append(listener)
	if immediateCallback and values.has(property):
		listener.gameDataChanged(property, null, of(property))


	if not listener.tree_exiting.is_connected(unlistenAllDeferred):
		listener.tree_exiting.connect(unlistenAllDeferred.bind(listener))

func unlistenAllDeferred(listener):
	for prop in listeners:
		call_deferred("removeListener", listeners[prop], listener)

func unlistenAll(listener):
	for prop in listeners:
		removeListener(listeners[prop], listener)

func unlisten(listener, property: String):

	property = property.to_lower()
	var list: Array = listeners.get(property, [])
	if not list.has(listener):
		Logger.error("removing listener who is not listening", "Data.unlisten", {"listener": listener, "property": property})
		return
	list.erase(listener)

func removeListener(list, listener):
	list.erase(listener)

func clearListeners():
	listeners.clear()

func changeBy(property: String, change):
	return apply(property, change + of(property))

func startCaptialized(s: String):
	return s.substr(0, 1).to_upper() + s.substr(1, s.length() - 1)

func serialize() -> Dictionary:
	return values.duplicate()

func deserialize(data: Dictionary):
	for d in data:
		values[d] = data[d]
