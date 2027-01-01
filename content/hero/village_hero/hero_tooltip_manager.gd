extends Node2D

const HERO_TOOLTIP = preload("res://content/hero/village_hero/hero_tooltip.tscn")
const tooltip_range = 40

var player: Node2D
var tooltips = {}
var lclick_used = false
var rclick_used = false
var focused = null
var clicked = null

func _ready() -> void :
	player = get_tree().get_first_node_in_group("player")

func get_closest_hero_to_cursor() -> VillageHero:
	var p: Vector2 = GameWorld.villagers_node.get_local_mouse_position()

	var closest = null
	var closest_distance = 300

	var coll = GameWorld.village_heroes.values().duplicate()
	coll.append_array(GameWorld.candidate_heroes)

	for h in coll:
		if h == null or !is_instance_valid(h):
			continue

		var dist = (h.position - p).length_squared()
		if dist < closest_distance:
			closest_distance = dist
			closest = h

	return closest

func get_heroes_around_player() -> Array:


	var close = []
	return close














func _process(delta: float) -> void :
	var targets: Array = get_heroes_around_player()


	for x in tooltips:
		if x == focused or x == clicked:
			continue
		if targets.find(x) < 0:
			tooltips[x].queue_free()
			tooltips.erase(x)


	for t in targets:
		if tooltips.has(t):
			continue
		else:
			var _tp = create_tooltip_for(t)

	update_highlight()

func update_highlight():


	var closest = get_closest_hero_to_cursor()

	if focused != closest and focused and tooltips.has(focused):
		tooltips[focused].set_focused(false)

	focused = closest

	if closest:
		var tp
		if tooltips.has(closest):
			tp = tooltips[closest]
		else:
			tp = create_tooltip_for(closest)
		tp.set_focused(true)

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if lclick_used:
			return
		lclick_used = true
		if closest:
			if closest != clicked:
				deselect_clicked()
			var tp = tooltips[closest]
			if tp.highlighted:
				deselect_clicked()
			else:
				closest.play_bark()
				clicked = closest
				tp.set_highlighted(true)
		else:
			deselect_clicked()
	else:
		lclick_used = false

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		if rclick_used:
			return
		rclick_used = true
		deselect_clicked()
	else:
		rclick_used = false

func deselect_clicked():
	if clicked != null:
		tooltips[clicked].set_highlighted(false)
		clicked = null

func create_tooltip_for(hero):
	var instance = HERO_TOOLTIP.instantiate()
	instance.attach(hero.data, hero)
	add_child(instance)
	tooltips[hero] = instance
	return instance
