extends Node

const REVENGEFUL_LINES: = [
	"I will avenge you!", 
	"I will not surrender!", 
	"Your death will not be in vain!"
]

const UNYIELDING_LINES: = [
	"I will not yield!", 
]

func add_effect(c: Character, t: Trait):
	match t.key:
		"additional_damage":
			c.base_damage_range += t.value
		"additional_health":
			c.max_health += t.value
			c.health += t.value
		"health_regeneration":
			c.health_regeneration += t.value
		"additional_crit_chance":
			c.crit_chance += t.value
		"additional_evasion":
			c.crit_chance += t.value
		"additional_hit_chance":
			c.hit_chance += t.value
		"additional_damage_reduction":
			c.damage_reduction += t.value
		"additional_blockage":
			c.blockage += t.value
		"coward":
			c.morale_damage_multiplyer = 1.333
		"stubborn":
			c.morale_damage_multiplyer = 0.8
	pass

func remove_effect(c: Character, t: Trait):
	match t.key:
		"additional_damage":
			c.base_damage_range -= t.value
		"additional_health":
			c.max_health -= t.value
			c.health -= t.value
		"health_regeneration":
			c.health_regeneration -= t.value
		"additional_crit_chance":
			c.crit_chance -= t.value
		"additional_evasion":
			c.crit_chance -= t.value
		"additional_hit_chance":
			c.hit_chance -= t.value
		"additional_damage_reduction":
			c.damage_reduction -= t.value
		"additional_blockage":
			c.blockage -= t.value
		"coward":
			c.morale_damage_multiplyer = 1
		"stubborn":
			c.morale_damage_multiplyer = 1

func update_traits_new_year(h: Hero):
	h.remove_trait(Trait.new("witnessed_death_now", null), false)
	pass

const GIVE_ALL = false
func roll_initial_traits(h: Hero):
	if randf() < 0.1 || GIVE_ALL:
		h.add_trait(Trait.new("naive", null))

	if randf() < 0.1 || GIVE_ALL:
		h.add_trait(Trait.new("coward", null))

	elif randf() < 0.1 || GIVE_ALL:
		h.add_trait(Trait.new("stubborn", null))

	if randf() < 0.1 || GIVE_ALL:
		h.add_trait(Trait.new("unyielding", null))

	if randf() < 0.1 || GIVE_ALL:
		h.add_trait(Trait.new("curse_no_luck", null))

	if randf() < 0.1 || GIVE_ALL:
		h.add_trait(Trait.new("revengeful", null))
