extends Node2D

var hero: Hero = null

func _ready():
	$visuals / Tombstone1.hide()
	$visuals.get_children().pick_random().show()


func assign_hero(hero: Hero):
	self.hero = hero
	$Usable / UsableHint.title = hero.name
	$Usable / UsableHint.text = hero.tomb_obituary
