extends Node2D

var tombstones = []

func _ready() -> void :
	add_to_group("cemetery")
	collect_tombstones()

func collect_tombstones():
	var i = 0
	tombstones = []
	while (true):
		var tomb = "Tombstone" + str(i + 1)
		var node = get_node_or_null(tomb)

		if node == null:
			break

		tombstones.append(node)
		node.visible = false
		i += 1

func get_mourning_location_for(hero: Hero):
	for x in tombstones:
		if x && x.hero == hero:
			return x.global_position + Vector2(-1, 2)

	return Data.get_location("cemetary")

func create_tombstones():
	var dead_heroes = GameWorld.dead_heroes
	for x in len(tombstones):
		var tomb = tombstones[x]
		if x >= len(dead_heroes):
			tomb.queue_free()
		else:
			tomb.visible = true
			tomb.assign_hero(dead_heroes[x])
