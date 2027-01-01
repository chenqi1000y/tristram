extends RefCounted

class_name ExpeditionTracker

var heroes_at_start: Dictionary
var heroes_at_end: Dictionary
var damage_dealt: Dictionary
var damage_received: Dictionary
var heal_received: Dictionary
var parties: Array
var parties_level: Array

func init(initial_parties: Array[Group]):
	for hero in GameWorld.heroes:
		heroes_at_start[hero.id] = hero.duplicate()

	for party in initial_parties:
		var heroes: = []
		for hero in party.avatars_by_characters:
			heroes.append(hero)
		self.parties.append(heroes)
		parties_level.append(party.group_level)

func finish():
	for hero in GameWorld.heroes:
		heroes_at_end[hero.id] = hero.duplicate()
