extends Node2D

@export
var building_name: String

@export var building_name_label: String
@export var building_hint_destroyed: String
@export var building_hint_upgrade: String

const MAX_LVL: int = 3

func _ready() -> void :
	update_labels()

func canFocusUse() -> bool:
	return !is_maxed_out()

func is_maxed_out() -> bool:
	return Data.ofOr(get_building_level_key(), 0) >= MAX_LVL

func get_building_level_key():
	return "village." + building_name + ".level"

func get_upgrade_cost():
	var level = get_current_level()

	if level >= MAX_LVL:
		return 0

	var building_conf = Data.BUILDINGS[building_name]
	var upgrade_cost = building_conf.price[level]
	return upgrade_cost

func get_current_level():
	var key = get_building_level_key()
	var level = Data.ofOr(key, 0)
	return level

func use():
	var gold = Data.ofOr("village.gold", 0)
	var upgrade_cost = get_upgrade_cost()

	if gold < upgrade_cost:
		return false

	var key = get_building_level_key()
	$Upgrade.restart()
	$Usable.collision_layer = 0
	$Usable.collision_mask = 0
	var t: = create_tween()
	t.tween_callback(upgrade_building.bind(key, upgrade_cost)).set_delay(0.15)

	update_labels()

	$PurchaseSound.play()
	return true

func upgrade_building(key, upgrade_cost):
	Data.apply(key, Data.ofOr(key, 0) + 1)
	Data.remove_gold(upgrade_cost)
	update_labels()
	await create_tween().tween_interval(0.5).finished
	$Usable.collision_layer = 134217728
	$Usable.collision_mask = 134217728

func update_labels():
	$Usable / UsableHint.title = "Rebuild " + building_name_label if get_current_level() == 0 else "Upgrade " + building_name_label
	$Usable / UsableHint.text = building_hint_destroyed if get_current_level() == 0 else building_hint_upgrade
	$Usable / UsableHint.button_text = str(get_upgrade_cost()) + " Gold"
	set_level(get_current_level())

func set_level(level: int):
	for c in get_children():
		if (c.name.contains("Level")):
			c.hide()


	level = min(3, level)
	var visuals: = find_child("Level%s" % level)
	if visuals:
		visuals.show()


func _on_usable_hint_pressed_tooltip_button() -> void :
	use()
