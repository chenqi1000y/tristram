extends Character

class_name Monster

var xp: int

func init(character_class: String):
	self.name = Data.NAMES_BY_CLASS_ID.get(character_class, character_class)
	self.character_class = character_class

	match character_class:
		"mushroom":
			attack_type = "melee"
			base_damage_range = Vector2i(1, 1)
			max_health = 3
			evasion = 0.0
			hit_chance = 0.9
			crit_chance = 0.0
			column = 0
			age = 25
			coins = 2
		"wolf":
			attack_type = "melee"
			base_damage_range = Vector2i(2, 3)
			max_health = 6
			evasion = 0.2
			hit_chance = 0.8
			crit_chance = 0.0
			column = 0
			age = 20
			coins = 3
			guts_amount = 5
		"wendigo":
			attack_type = "melee"
			base_damage_range = Vector2i(3, 8)
			max_health = 40
			evasion = 0.1
			hit_chance = 0.8
			crit_chance = 0.1
			column = 0
			age = 50
			coins = 50
			guts_amount = 8
		"skeleton":
			attack_type = "melee"
			base_damage_range = Vector2i(2, 3)
			max_health = 15
			evasion = 0.0
			damage_reduction = 1
			hit_chance = 0.8
			crit_chance = 0.0
			blockage = 0.7
			column = 0
			age = 100
			coins = 6
			made_out = CONST.BODY_BONES
			guts_amount = 2
		"skeletonarcher":
			attack_type = "ranged"
			base_damage_range = Vector2i(3, 6)
			max_health = 6
			damage_reduction = 0
			evasion = 0.2
			hit_chance = 0.8
			crit_chance = 0.0
			blockage = 0.5
			column = 1
			age = 99
			coins = 6
			made_out = CONST.BODY_BONES
			guts_amount = 2
		"skeletonmage":
			attack_type = "heal"
			base_damage_range = Vector2i(4, 4)
			max_health = 8
			damage_reduction = 1
			evasion = 0.3
			hit_chance = 1.0
			crit_chance = 0.0
			column = 2
			age = 101
			coins = 14
			made_out = CONST.BODY_BONES
			guts_amount = 2
		"skeletonking":
			attack_type = "ranged"
			base_damage_range = Vector2i(5, 7)
			max_health = 50
			evasion = 0.0
			hit_chance = 1.0
			crit_chance = 0.2
			blockage = 0.7
			column = 0
			age = 100
			coins = 120
			made_out = CONST.BODY_BONES
			guts_amount = 10
		"brute":
			attack_type = "melee"
			base_damage_range = Vector2i(3, 5)
			max_health = 40
			evasion = 0.0
			hit_chance = 0.9
			crit_chance = 0.1
			blockage = 0.8
			column = 0
			age = 40
			coins = 20
			made_out = CONST.BODY_DEMON
		"succubus":
			attack_type = "area"
			base_damage_range = Vector2i(3, 6)
			max_health = 15
			evasion = 0.5
			hit_chance = 1.0
			crit_chance = 0.0
			blockage = 0.5
			column = 2
			age = 30
			coins = 20
			made_out = CONST.BODY_DEMON
			guts_amount = 2
		"demon":
			attack_type = "ranged"
			base_damage_range = Vector2i(4, 6)
			max_health = 6
			evasion = 0.3
			hit_chance = 1.4
			crit_chance = 0.1
			blockage = 0.5
			column = 1
			age = 20
			coins = 20
			made_out = CONST.BODY_DEMON
			guts_amount = 3
		"beholder":
			attack_type = "area"
			base_damage_range = Vector2i(5, 10)
			max_health = 100
			evasion = 0.0
			hit_chance = 1.1
			crit_chance = 0.0
			blockage = 0.5
			column = 0
			age = 70
			coins = 500
			made_out = CONST.BODY_DEMON
			guts_amount = 10

	health = max_health
