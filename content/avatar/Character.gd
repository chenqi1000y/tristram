extends RefCounted

class_name Character

var id: String
var character_class: String
var name: String
var attack_type: String
var max_health: int
var health: int
var health_regeneration: int
var column: int
var evasion: float = 0.0
var hit_chance: float = 1.0
var crit_chance: float = 0.0
var damage_reduction: int = 0
var blockage: float = 0.7
var base_damage_range: Vector2i
var age: int
var coins: int
var made_out: String = CONST.BODY_HUMANOID
var guts_amount: = 1
var morale_damage_multiplyer: float = 1.0

var skin_index: int

var traits: Array[Trait]

var last_attacker_name: String

func get_damage_range() -> Vector2i:
	return base_damage_range

func find_first_trait_named(name: String):
	for x in traits:
		if x.key == name:
			return x
	return null

func has_trait(name: String):
	return find_first_trait_named(name) != null

func add_trait(t: Trait):
	traits.append(t)
	TraitEffects.add_effect(self, t)

func remove_trait(remove: Trait, log_not_found = true):
	var t: Trait
	if traits.has(remove):
		t = remove
	else:
		for t2 in traits:
			if t2.key == remove.key and t2.value == remove.value:
				t = t2
				break
	if t:
		traits.erase(t)
		TraitEffects.remove_effect(self, t)
	elif log_not_found:
		Logger.error("cannot remove trait, does not exist", "Character.remove_trait", {"character_class": character_class, "trait_to_remove": remove.key, "traits": var_to_str(traits)})
