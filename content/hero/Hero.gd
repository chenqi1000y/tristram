extends Character

class_name Hero

var title: String
var tomb_obituary: String

var sanity: int = 50
var max_morale: int
var morale: int
var experience: int
var rank: int
var maximum_cleared_level: int = -1
var gold_in_chest: int = 0
var morale_boost_on_win: int = 0
var hiring_cost: int = 5

var weapon_id: String
var armor_id: String
var ring_id: String
var consumable_id: String

# Mir 2 consumables: red potion (HP) and blue potion (morale). Counts decrement
# on auto-drink during combat.
var red_potions: int = 0
var blue_potions: int = 0

# Mir 2 skill book mastery: each book read adds +0.1 to skill proc chance.
var skill_mastery: float = 0.0

# Mir 2 equipment: 10-slot dict keyed by slot name (see Data.EQUIP_SLOTS).
# Each entry: {"item_id": String, "quality": int (index into Data.EQUIP_QUALITIES),
#              "upgrade": int (0..9), "luck": int, "affixes": Array[String]}
var equipment: Dictionary = {}

var last_village_position: Vector2
var retreated: bool = false

func init(name: String, character_class: String):
	self.id = str(randi())
	self.name = name.substr(0, 1).to_upper() + name.substr(1)
	self.character_class = character_class
	rank = 0
	guts_amount = 3
	self.title = HeroTitleGenerator.create_title()
	traits = []
	TraitEffects.roll_initial_traits(self)
	age = 18

	hiring_cost = 8

	match character_class:
		"tank":
			base_damage_range = Vector2i(1, 1)
			max_health = randi_range(23, 28)
			max_morale = randi_range(10, 15)
			evasion = 0.0
			hit_chance = 0.9
			crit_chance = 0.0
			blockage = 0.7
			damage_reduction = 0
			column = 0
			attack_type = "melee"
		"captain":
			base_damage_range = Vector2i(1, 2)
			max_health = randi_range(12, 15)
			max_morale = randi_range(15, 18)
			evasion = 0.0
			hit_chance = 0.9
			crit_chance = 0.0
			blockage = 0.6
			damage_reduction = 0
			column = 1
			morale_boost_on_win = 2
			attack_type = "melee"
		"ranger":
			base_damage_range = Vector2i(2, 3)
			max_health = randi_range(9, 12)
			max_morale = randi_range(7, 10)
			evasion = 0.1
			hit_chance = 0.8
			crit_chance = 0.1
			column = 1
			attack_type = "ranged"
		"barbarian":
			base_damage_range = Vector2i(2, 2)
			max_health = randi_range(15, 18)
			max_morale = randi_range(15, 20)
			evasion = 0.3
			hit_chance = 0.75
			crit_chance = 0.2
			column = 0
			attack_type = "melee"
		"mage":
			base_damage_range = Vector2i(1, 1)
			max_health = randi_range(7, 10)
			max_morale = randi_range(5, 6)
			evasion = 0.0
			hit_chance = 1.0
			crit_chance = 0.0
			column = 2
			attack_type = "area"
		"healer":
			base_damage_range = Vector2i(0, 2)
			max_health = randi_range(12, 15)
			max_morale = randi_range(12, 15)
			evasion = 0.15
			hit_chance = 1.0
			crit_chance = 0.0
			column = 2
			attack_type = "heal"
		_:
			base_damage_range = Vector2i(1, 2)

	health = max_health
	morale = max_morale
	rank = 0

func add_coins(amount: int):
	coins += amount
	experience += amount
	var old_rank = rank
	for i in Data.RANKS.size():
		if experience < Data.EXPERIENCE_LEVELS[i]:
			break
		rank = max(0, i)

	if rank > old_rank:
		for i in range(old_rank, rank):
			var _gained_rank = i + 1
			max_morale += rank + 1
			morale += rank + 1
			match character_class:
				"tank":
					max_health += 5
					health += 5
					hit_chance += 0.02
					blockage += 0.02
				"captain":
					max_health += 3
					health += 3
					max_morale += 1
					morale += 1
					base_damage_range.x += 1
					morale_boost_on_win += rank
					hit_chance += 0.02
				"ranger":
					max_health += 2
					health += 2
					base_damage_range.y += 1
					evasion += 0.05
					hit_chance += 0.1
				"barbarian":
					max_health += 3
					health += 3
					base_damage_range.y += 1
					crit_chance += 0.08
					evasion += 0.02
				"mage":
					max_health += 2
					health += 2
					evasion += 0.02
					if rank % 2 == 0:
						base_damage_range.y += 1
				"healer":
					max_health += 2
					health += 2
					base_damage_range.y += 1
					hit_chance += 0.05

func get_damage_range() -> Vector2i:
	var damage_range = base_damage_range
	var weapon_data: Dictionary = Data.WEAPONS.get(character_class, {}).get(weapon_id, {})
	if weapon_data:
		var weapon_damage_raw = weapon_data.get("damage", null)
		if weapon_damage_raw:
			var split = weapon_damage_raw.split("-")
			damage_range.x += int(split[0])
			damage_range.y += int(split[1])
	# Mir 2 equipment: flat damage from affixes + upgrade levels.
	var eq_bonus: int = get_equipment_damage_bonus()
	damage_range.x += eq_bonus
	damage_range.y += eq_bonus
	return damage_range

func set_weapon(id: String):
	weapon_id = id

func set_armor(id: String):
	if armor_id:
		var old_armor_data: Dictionary = Data.ARMOR.get(character_class, {}).get(armor_id, {})
		max_health -= int(old_armor_data.get("health", 0))
		health = max(1, health - int(old_armor_data.get("health", 0)))
		evasion -= float(old_armor_data.get("evasion", 0))
		damage_reduction -= int(old_armor_data.get("damage_reduction", 0))
		blockage -= float(old_armor_data.get("blockage", 0))

	armor_id = id
	var armor_data: Dictionary = Data.ARMOR.get(character_class, {}).get(armor_id, {})
	max_health += int(armor_data.get("health", 0))
	health += int(armor_data.get("health", 0))
	evasion += float(armor_data.get("evasion", 0))
	damage_reduction += int(armor_data.get("damage_reduction", 0))
	blockage += float(armor_data.get("blockage", 0))

func set_ring(id: String):
	if ring_id:
		remove_ring()
	ring_id = id
	var ring_data: Dictionary = Data.RINGS.get(ring_id)
	var trt = Data.get_trait(ring_data.get("effect"))
	if trt:
		add_trait(trt)

func remove_ring():
	var ring_data: Dictionary = Data.RINGS.get(ring_id)
	var trt = Data.get_trait(ring_data.get("effect"))
	if trt:
		remove_trait(trt)

func set_consumable():
	pass

func create_obituary():
	var s = ""
	s += "Here lies %s %s." % [Data.NAMES_BY_CLASS_ID[character_class], name]
	s += "\n"
	if last_attacker_name:
		s += Data.DEATH_PHRASES.pick_random() % last_attacker_name
	else:
		s += "Perished fighting for our home."
	s += "\n"
	s += Data.DEATH_SENTIMENTAL_ADDENDUM.pick_random()
	tomb_obituary = s

func duplicate() -> Hero:
	var hero = Hero.new()
	hero.id = self.id
	hero.tomb_obituary = self.tomb_obituary
	hero.character_class = self.character_class
	hero.name = self.name
	hero.attack_type = self.attack_type
	hero.max_health = self.max_health
	hero.health = self.health
	hero.health_regeneration = self.health_regeneration
	hero.column = self.column
	hero.evasion = self.evasion
	hero.hit_chance = self.hit_chance
	hero.crit_chance = self.crit_chance
	hero.damage_reduction = self.damage_reduction
	hero.blockage = self.blockage
	hero.base_damage_range = self.base_damage_range
	hero.age = self.age
	hero.coins = self.coins
	hero.skin_index = self.skin_index
	hero.traits = self.traits.duplicate()
	hero.title = self.title
	hero.sanity = self.sanity
	hero.max_morale = self.max_morale
	hero.morale = self.morale
	hero.experience = self.experience
	hero.rank = self.rank
	hero.maximum_cleared_level = self.maximum_cleared_level
	hero.gold_in_chest = self.gold_in_chest
	hero.morale_boost_on_win = self.morale_boost_on_win
	hero.hiring_cost = self.hiring_cost
	hero.weapon_id = self.weapon_id
	hero.armor_id = self.armor_id
	hero.ring_id = self.ring_id
	hero.consumable_id = self.consumable_id
	hero.equipment = self.equipment.duplicate(true)
	hero.red_potions = self.red_potions
	hero.blue_potions = self.blue_potions
	hero.skill_mastery = self.skill_mastery
	hero.last_attacker_name = self.last_attacker_name
	hero.morale_damage_multiplyer = self.morale_damage_multiplyer
	hero.retreated = self.retreated

	for t in hero.traits:
		t.fix_witnessed_death()
	return hero


func serialize() -> Dictionary:
	var hero_as_dict: = {}
	hero_as_dict["hero.id"] = self.id
	hero_as_dict["hero.tomb_obituary"] = self.tomb_obituary
	hero_as_dict["hero.character_class"] = self.character_class
	hero_as_dict["hero.name"] = self.name
	hero_as_dict["hero.attack_type"] = self.attack_type
	hero_as_dict["hero.max_health"] = self.max_health
	hero_as_dict["hero.health"] = self.health
	hero_as_dict["hero.health_regeneration"] = self.health_regeneration
	hero_as_dict["hero.column"] = self.column
	hero_as_dict["hero.evasion"] = self.evasion
	hero_as_dict["hero.hit_chance"] = self.hit_chance
	hero_as_dict["hero.crit_chance"] = self.crit_chance
	hero_as_dict["hero.damage_reduction"] = self.damage_reduction
	hero_as_dict["hero.blockage"] = self.blockage
	hero_as_dict["hero.base_damage_range"] = var_to_str(self.base_damage_range)
	hero_as_dict["hero.age"] = self.age
	hero_as_dict["hero.coins"] = self.coins
	hero_as_dict["hero.skin_index"] = self.skin_index
	hero_as_dict["hero.traits"] = []
	hero_as_dict["hero.title"] = self.title
	hero_as_dict["hero.sanity"] = self.sanity
	hero_as_dict["hero.max_morale"] = self.max_morale
	hero_as_dict["hero.morale"] = self.morale
	hero_as_dict["hero.experience"] = self.experience
	hero_as_dict["hero.rank"] = self.rank
	hero_as_dict["hero.maximum_cleared_level"] = self.maximum_cleared_level
	hero_as_dict["hero.gold_in_chest"] = self.gold_in_chest
	hero_as_dict["hero.morale_boost_on_win"] = self.morale_boost_on_win
	hero_as_dict["hero.hiring_cost"] = self.hiring_cost
	hero_as_dict["hero.weapon_id"] = self.weapon_id
	hero_as_dict["hero.armor_id"] = self.armor_id
	hero_as_dict["hero.ring_id"] = self.ring_id
	hero_as_dict["hero.consumable_id"] = self.consumable_id
	hero_as_dict["hero.equipment"] = self.equipment.duplicate(true)
	hero_as_dict["hero.red_potions"] = self.red_potions
	hero_as_dict["hero.blue_potions"] = self.blue_potions
	hero_as_dict["hero.skill_mastery"] = self.skill_mastery
	hero_as_dict["hero.last_attacker_name"] = self.last_attacker_name
	hero_as_dict["hero.morale_damage_multiplyer"] = self.morale_damage_multiplyer
	hero_as_dict["hero.retreated"] = self.retreated
	for t in traits:
		hero_as_dict["hero.traits"].append(t.serialize())
	return hero_as_dict

func deserialize(hero_as_dict: Dictionary):
	self.id = hero_as_dict["hero.id"]
	self.tomb_obituary = hero_as_dict["hero.tomb_obituary"]
	self.character_class = hero_as_dict["hero.character_class"]
	self.name = hero_as_dict["hero.name"]
	self.attack_type = hero_as_dict["hero.attack_type"]
	self.max_health = hero_as_dict["hero.max_health"]
	self.health = hero_as_dict["hero.health"]
	self.health_regeneration = hero_as_dict["hero.health_regeneration"]
	self.column = hero_as_dict["hero.column"]
	self.evasion = hero_as_dict["hero.evasion"]
	self.hit_chance = hero_as_dict["hero.hit_chance"]
	self.crit_chance = hero_as_dict["hero.crit_chance"]
	self.damage_reduction = hero_as_dict["hero.damage_reduction"]
	self.blockage = hero_as_dict["hero.blockage"]
	self.base_damage_range = str_to_var(hero_as_dict["hero.base_damage_range"])
	self.age = hero_as_dict["hero.age"]
	self.coins = hero_as_dict["hero.coins"]
	self.skin_index = hero_as_dict["hero.skin_index"]
	self.title = hero_as_dict["hero.title"]
	self.sanity = hero_as_dict["hero.sanity"]
	self.max_morale = hero_as_dict["hero.max_morale"]
	self.morale = hero_as_dict["hero.morale"]
	self.experience = hero_as_dict["hero.experience"]
	self.rank = hero_as_dict["hero.rank"]
	self.maximum_cleared_level = hero_as_dict["hero.maximum_cleared_level"]
	self.gold_in_chest = hero_as_dict["hero.gold_in_chest"]
	self.morale_boost_on_win = hero_as_dict["hero.morale_boost_on_win"]
	self.hiring_cost = hero_as_dict["hero.hiring_cost"]
	self.weapon_id = hero_as_dict["hero.weapon_id"]
	self.armor_id = hero_as_dict["hero.armor_id"]
	self.ring_id = hero_as_dict["hero.ring_id"]
	self.consumable_id = hero_as_dict["hero.consumable_id"]
	self.equipment = hero_as_dict.get("hero.equipment", {}).duplicate(true)
	self.red_potions = hero_as_dict.get("hero.red_potions", 0)
	self.blue_potions = hero_as_dict.get("hero.blue_potions", 0)
	self.skill_mastery = hero_as_dict.get("hero.skill_mastery", 0.0)
	self.last_attacker_name = hero_as_dict["hero.last_attacker_name"]
	self.morale_damage_multiplyer = hero_as_dict["hero.morale_damage_multiplyer"]
	self.retreated = hero_as_dict.get("hero.retreated", false)
	self.traits = []
	for t in hero_as_dict["hero.traits"]:
		var new_trait = Trait.new("")
		new_trait.deserialize(t)
		traits.append(new_trait)


# --- Mir 2 equipment methods ---

func roll_equipment(slot: String, quality_tier: int) -> Dictionary:
	# Generate a piece of dropped equipment for the given slot at the given
	# quality tier (index into Data.EQUIP_QUALITIES). Higher tiers get more
	# affixes and a higher luck chance. Returns a fully-formed item dict.
	var quality: Dictionary = Data.EQUIP_QUALITIES[clamp(quality_tier, 0, Data.EQUIP_QUALITIES.size() - 1)]
	var item: Dictionary = {
		"slot": slot, 
		"quality": quality_tier, 
		"upgrade": 0, 
		"luck": 0, 
		"affixes": [], 
	}

	# Affix count scales with quality tier: white=0, green=1, blue=1, purple=2,
	# gold=2, darkgold=3.
	var affix_count: int = [0, 1, 1, 2, 2, 3][quality_tier]
	var pool: Array = Data.EQUIP_AFFIXES.duplicate()
	for i in affix_count:
		if pool.is_empty():
			break
		item["affixes"].append(pool.pick_random())

	# Luck / curse roll (Mir 2 luck affects max-damage rolls and crit).
	if randf() < 0.15:
		item["luck"] = randi_range(1, 7)
	elif randf() < 0.05:
		item["luck"] = randi_range(-7, -1)

	return item

func equip_item(item: Dictionary) -> void :
	# Place an item into its slot. Returns without error on an invalid slot.
	var slot: String = item.get("slot", "")
	if not slot in Data.EQUIP_SLOTS:
		return
	equipment[slot] = item

func get_equipment_damage_bonus() -> int:
	# Sum flat damage from every equipped item's affixes + upgrade level.
	var total: int = 0
	for slot in equipment:
		var item: Dictionary = equipment[slot]
		total += int(item.get("upgrade", 0))
		for affix in item.get("affixes", []):
			if affix.begins_with("damage:"):
				total += int(affix.split(":")[1].split("-")[0])
	return total

func get_equipment_health_bonus() -> int:
	var total: int = 0
	for slot in equipment:
		var item: Dictionary = equipment[slot]
		total += int(item.get("upgrade", 0)) * 2
		for affix in item.get("affixes", []):
			if affix.begins_with("health:"):
				total += int(affix.split(":")[1].split("-")[0])
	return total

func get_equipment_luck() -> int:
	var total: int = 0
	for slot in equipment:
		total += int(equipment[slot].get("luck", 0))
	return total

func upgrade_equipment(slot: String) -> bool:
	# +1..+9 enhancement. Fails (and returns false) at max upgrade or on a
	# missed slot. Each +N adds N damage and N*2 health (see the getters).
	if not equipment.has(slot):
		return false
	var item: Dictionary = equipment[slot]
	if int(item.get("upgrade", 0)) >= Data.EQUIP_MAX_UPGRADE:
		return false
	item["upgrade"] = int(item.get("upgrade", 0)) + 1
	return true
