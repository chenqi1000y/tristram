extends Marker2D

var hero: Hero
var highlighted = false
var focused = false

var attachp: Node2D
var last_attachp: Node2D
var fade_tween: Tween
var fade_away_tween: Tween
var fade_out: = false


func attach(data: Hero, attach: Node2D):
	if data == null:
		attachp = null
	else:
		attachp = attach
		last_attachp = attach

	hero = data
	set_highlighted(false)
	set_focused(false)
	refresh()

var refresh_cooldown: = 0.0
func _process(delta: float) -> void :
	if refresh_cooldown <= 0.0:
		refresh()
		refresh_cooldown = 0.3
	refresh_cooldown -= delta

	if last_attachp:
		global_position = last_attachp.get_global_transform_with_canvas().origin
	if attachp != null:
		if not visible or fade_out:
			fade_out = false
			if fade_away_tween:
				fade_away_tween.kill()
			modulate = Color(0.5, 0.5, 0.5, 0)
			show()
			if fade_tween:
				fade_tween.kill()
			fade_tween = create_tween()
			fade_tween.tween_property(self, "modulate", Color.WHITE, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CIRC)
	else:
		if visible and not fade_out:
			fade_out = true
			if fade_away_tween:
				fade_away_tween.kill()
			fade_away_tween = create_tween()
			fade_away_tween.tween_property(self, "modulate", Color(0.5, 0.5, 0.5, 0), 0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC).set_delay(0.1)
			fade_away_tween.tween_callback(hide)


func set_highlighted(highlight):
	highlighted = highlight
	$hero_hud / VBoxContainer / fold_parent.visible = highlight
	%FullBoxSpacer.visible = highlight
	%FoldActivity.visible = !highlight
	%Icons.visible = highlight
	refresh_party()
	refresh_hire()

	if highlight:
		Audio.sound("ui_hint")
	else:
		Audio.hover()

func set_focused(value):
	focused = value
	$rank_preview.visible = value


func refresh():
	if hero == null:
		return

	refresh_party()
	refresh_hire()
	$hero_hud / VBoxContainer / HBoxContainer / name.text = hero.name.capitalize()
	$hero_hud / VBoxContainer / fold_parent / title.text = hero.title
	%GoldAmount.text = str(hero.gold_in_chest)
	%HPAmount.text = str(hero.max_health)
	%DmgAmount.text = "%s-%s" % [hero.get_damage_range().x, hero.get_damage_range().y]
	%BlockageAmount.text = "%s%%" % str(hero.blockage * 100.0)
	%DmgRedAmount.text = str(hero.damage_reduction)
	%HealthRegenAmount.text = str(hero.health_regeneration)
	%EvasionAmount.text = "%s%%" % str(hero.evasion * 100.0)
	%AgeAmount.text = "%sy" % str(hero.age)
	%CritAmount.text = "%s%%" % str(hero.crit_chance * 100.0)
	%HitAmount.text = "%s%%" % str(hero.hit_chance * 100.0)

	%Class.texture = Data.CLASS_ICONS[hero.character_class]
	%Class.tooltip_text = Data.NAMES_BY_CLASS_ID[hero.character_class] + "\n" + Data.CLASS_TO_CLASS_DESCRIPTION[hero.character_class]
	%Rank.texture = Data.RANK_ICONS[hero.rank]


	var has_items: = false
	var d1 = Data.WEAPONS[hero.character_class]
	var wpnName = "MISMATCH " + hero.weapon_id
	if hero.weapon_id.is_empty():
		wpnName = ""
	elif (d1.has(hero.weapon_id)):
		has_items = true
		var d2 = d1[hero.weapon_id]
		wpnName = d2.name
	$hero_hud / VBoxContainer / fold_parent / wpn_parent.visible = !wpnName.is_empty()
	$hero_hud / VBoxContainer / fold_parent / wpn_parent / wpn.text = wpnName

	d1 = Data.ARMOR[hero.character_class]
	var armorName = "MISMATCH " + hero.armor_id
	if hero.armor_id.is_empty():
		armorName = ""
	elif d1.has(hero.armor_id):
		has_items = true
		armorName = d1[hero.armor_id].name
	$hero_hud / VBoxContainer / fold_parent / armor_parent.visible = !armorName.is_empty()
	$hero_hud / VBoxContainer / fold_parent / armor_parent / armor.text = armorName

	var ringName = ""
	if Data.RINGS.has(hero.ring_id):
		has_items = true
		ringName = Data.RINGS[hero.ring_id].name
	$hero_hud / VBoxContainer / fold_parent / ring_parent.visible = !ringName.is_empty()
	$hero_hud / VBoxContainer / fold_parent / ring_parent / ring.text = ringName

	%NoItems.visible = !has_items


	var activityText = ""
	if attachp is VillageHero:
		var vh = attachp as VillageHero
		activityText = vh.get_current_activity()

	$hero_hud / VBoxContainer / fold_parent / activity.text = activityText
	%FoldActivity.text = activityText


func refresh_party():
	var right_phase = Data.of("game.phase") == CONST.PHASE_FORM_PARTY
	$hero_hud / VBoxContainer / party_parent.visible = right_phase && highlighted
	if !right_phase && highlighted:
		return

	var my_party = my_party_id()
	if (my_party == -1):
		$hero_hud / VBoxContainer / party_parent.visible = false

	var village = find_village()
	var txt = "%s/%s Actions Today" % [village.party_formation_action_charges, village.PARTY_FORMATION_ACTION_MAX_CHARGES]
	$hero_hud / VBoxContainer / party_parent / HBoxContainer2 / charges.text = txt

func refresh_hire():
	var can_hire = find_summoning().can_hire(hero)
	$hero_hud / VBoxContainer / hire_parent.visible = highlighted && can_hire

	if !can_hire:
		return

	% class_name .text = Data.NAMES_BY_CLASS_ID[hero.character_class]
	%class_descr.text = Data.CLASS_TO_CLASS_DESCRIPTION[hero.character_class]
	%btn_hire.text = "Hire (%s Gold)" % hero.hiring_cost
	%btn_hire.disabled = hero.hiring_cost > Data.ofOr("village.gold", 0)
	%btn_hire2.text = "Hire and\nSponsor (%s Gold)" % (hero.hiring_cost * 4)
	%btn_hire2.disabled = hero.hiring_cost * 4 > Data.ofOr("village.gold", 0)

func my_party_id():
	var parties = GameWorld.temp_parties
	var my_party = -1
	for x in len(parties):
		if parties[x].find(hero) >= 0:
			my_party = x
			break
	return my_party

func out_of_charges():
	var vlg = find_village()
	return vlg.party_formation_action_charges <= 0

func remove_from_party(character):
	for x in GameWorld.temp_parties:
		x.erase(character)

func find_village() -> Village:
	return GameWorld.get_tree().get_first_node_in_group("village") as Village

func notify_village_of_party_change(target):
	find_village().on_hero_changed_party_state(target)

func add_to_party(target, indx):


	if len(GameWorld.temp_parties) <= indx:
		GameWorld.temp_parties.append([])

	GameWorld.temp_parties[indx].append(target)
	notify_village_of_party_change(target)
	pass

func _on_btn_hire_button_down() -> void :
	find_summoning().try_hire(hero)

func _on_btn_hire_2_button_down() -> void :
	hero.hiring_cost *= 4
	find_summoning().try_hire(hero)

func find_summoning() -> HeroSummoning:
	return GameWorld.get_tree().get_first_node_in_group("summoning") as HeroSummoning

func get_random_hero_not_in_party():
	var heroes = GameWorld.heroes.duplicate()
	for x in GameWorld.temp_parties:
		for h in x:
			heroes.erase(h)

	if len(heroes) == 0:
		return null
	return heroes.pick_random()

func _on_btn_kick_button_down() -> void :
	if out_of_charges():
		return
	var party = my_party_id()

	var target = get_random_hero_not_in_party()

	if !target:
		return

	remove_from_party(hero)
	add_to_party(target, party)
	notify_village_of_party_change(hero)


	for x in GameWorld.temp_parties[party]:
		notify_village_of_party_change(x)

	find_village().party_formation_action_charges -= 1

func _on_btn_swap_button_down() -> void :
	if out_of_charges():
		return

	var my_party = my_party_id()

	var count_with_members = 0
	for x in len(GameWorld.temp_parties):
		if my_party == x:
			continue

		if len(GameWorld.temp_parties[x]) > 0:
			count_with_members += 1

	var target = randi_range(0, count_with_members - 1)

	var target_party = -1

	for x in len(GameWorld.temp_parties):
		if my_party == x:
			continue
		if target == 0:
			target_party = x
			break
		target -= 1

	if target_party == -1:
		return

	var swapIdx = randi_range(0, len(GameWorld.temp_parties[target_party]) - 1)

	var swapee = GameWorld.temp_parties[target_party][swapIdx]

	remove_from_party(hero)
	remove_from_party(swapee)
	add_to_party(hero, target_party)
	add_to_party(swapee, my_party)


	for x in GameWorld.temp_parties[my_party]:
		notify_village_of_party_change(x)
	for x in GameWorld.temp_parties[target_party]:
		notify_village_of_party_change(x)

	find_village().party_formation_action_charges -= 1
