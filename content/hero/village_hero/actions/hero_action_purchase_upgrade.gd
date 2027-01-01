extends HeroAction

class_name HeroAction_PurchaseUpgrade

var equipment

const HURRY_STATE = 3.0

func _init(equipment_type) -> void :
	equipment = equipment_type

func is_action_possible(hero: VillageHero) -> bool:
	return building_usable_to_buy(get_location_name(hero), get_upgrade(hero))

func building_usable_to_buy(building_name, equip):
	if equip == null:
		return false

	var level = Data.ofOr("village." + building_name + ".level", 0)

	if level == 0:
		return false

	if equipment == "ring":
		return true

	var item_tier = 0

	match (equipment):

		"weapon":
			item_tier = int(equip.substr(equip.length() - 1))
		"armor":
			item_tier = int(equip.substr(equip.length() - 1))
		"ring":
			item_tier = Data.RINGS[equip].tier

	return item_tier <= level


func get_upgrade_can_afford(hero, equipmentMap, equipId, class_based):
	var equipmap = equipmentMap
	if class_based:
		equipmap = equipmentMap[hero.data.character_class]

	var current_price = 0
	if equipmap.has(equipId):
		current_price = equipmap[equipId].price

	var keys = equipmap.keys()
	keys.shuffle()
	var target = null
	for x in keys:
		var config = equipmap[x]
		if (config.price > current_price && config.price <= hero.data.gold_in_chest):
			target = x
			current_price = config.price
			break

	return target

func get_upgrade(hero: VillageHero):
	match equipment:
		"weapon":
			return get_upgrade_can_afford(hero, Data.WEAPONS, hero.data.weapon_id, true)
		"armor":
			return get_upgrade_can_afford(hero, Data.ARMOR, hero.data.armor_id, true)
		"ring":
			return get_upgrade_can_afford(hero, Data.RINGS, hero.data.ring_id, false)
	return null

func get_action_location(hero: VillageHero):
	hero.hurry_stage = HURRY_STATE

	var locn = get_location_name(hero)
	if locn:
		return Data.get_location(locn)
	return null

func get_location_name(hero: VillageHero):
	match equipment:
		"weapon":
			return Data.CLASS_TO_WEAPON_SHOP[hero.data.character_class]
		"armor":
			return "smith"
		"ring":
			return "alchimist"
	return null

func get_action_name():
	return "purchase " + equipment + " upgrade"

func start_action(hero: VillageHero):

	var upgrade = get_upgrade(hero)
	var conf = null
	hero.show_attack()

	match (equipment):
		"weapon":
			hero.data.set_weapon(upgrade)
			conf = Data.WEAPONS[hero.data.character_class][upgrade]
		"armor":
			hero.data.set_armor(upgrade)
			conf = Data.ARMOR[hero.data.character_class][upgrade]
		"ring":
			hero.data.set_ring(upgrade)
			conf = Data.RINGS[upgrade]

	Data.add_gold(ceil(conf.price * 0.1))
	hero.data.gold_in_chest -= conf.price
	hero.say("Purchased " + conf.name + " (" + str(conf.price) + " Gold)")

	await HeroActionUtils.wait_time(randf_range(1, 4), hero)
	if aborted: return
	hero.idle()
	hero.hurry_stage = 1.0
	finish_action()

func on_abort(hero: VillageHero):
	if hero.hurry_stage == HURRY_STATE:
		hero.hurry_stage = 1.0
	pass

func get_description() -> String:
	return "Shopping"
