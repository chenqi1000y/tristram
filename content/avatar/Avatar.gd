extends Node2D

signal attack_finished
signal died
signal fled
signal changed_health
signal changed_morale

var character: Character
var fleeing: = false
var is_hero: bool
var max_bar_size: = 35
var character_speed_modifier: = randf_range(1.0, 0.8)
var group

var goal_position: Vector2
var y_offset: = 0.0
var attacks_performed: = 0

var morale_hit_tween: Tween
var health_hit_tween: Tween
var ui_tween: Tween

var sounds
var vfx

func _ready():
	$VisualCharacter.in_dungeon = true
	sounds.approach()

func _process(delta: float) -> void :
	if not fleeing and character.health > 0:
		var target_position: Vector2 = group.position + goal_position + Vector2(0.0, y_offset)
		position = position.move_toward(target_position, delta * 100.0 * character_speed_modifier * GameWorld.combat_walk_speed)

func set_character(character: Character, is_hero: bool):
	self.character = character
	self.is_hero = is_hero
	if is_hero:
		$VisualCharacter.init(character, preload("res://content/hero/visual/hero_frames.tres"), true)
	else:
		%RankIconS.visible = false
		$VisualCharacter.init(character, preload("res://content/monster/sprite_frames.tres"), false)

	add_sfx()
	add_vfx()

	update()

func add_sfx():
	var p: = "res://content/audio/" + character.character_class + "_sounds.tscn"
	if ResourceLoader.exists(p):
		sounds = load(p).instantiate()
	elif is_hero:
		sounds = preload("res://content/audio/default_hero_sounds.tscn").instantiate()
	else:
		if character.character_class == "wendigo" or character.character_class == "skeletonking" or character.character_class == "beholder":
			sounds = preload("res://content/audio/big_monster_sounds.tscn").instantiate()
		else:
			sounds = preload("res://content/audio/default_monster_sounds.tscn").instantiate()
	add_child(sounds)

func add_vfx():
	var p: = "res://content/combat/impacts/" + character.character_class + "_attack_vfx.tscn"
	if ResourceLoader.exists(p):
		vfx = load(p).instantiate()
	else:
		vfx = preload("res://content/combat/impacts/default_attack_vfx.tscn").instantiate()
	if not is_hero:
		vfx.scale.x = -1.0
	add_child(vfx)

func update():
	find_child("LabelName").text = character.name
	%HealthCurrent.scale.x = get_relative_health()
	if is_hero:
		%MoraleCurrent.scale.x = float(character.morale) / float(character.max_morale)
		%RankIconS.texture = load("res://content/icons/rank_" + Data.RANKS[character.rank].to_lower() + "_small.png")
	else:
		%Morale.hide()
		%Healthbar.texture = preload("res://content/combat/visuals/healthbar_simple.png")

	if fleeing or character.health <= 0:
		$UI.visible = false
	if is_hero and character.health <= 0:
		$LabelName.visible = true

func start_walking(start: = true, speed_scale: = 1.0):
	$VisualCharacter.start_walking(start, speed_scale)
	hide_ui()

func hide_ui():
	if ui_tween:
		ui_tween.kill()
	ui_tween = create_tween()
	ui_tween.set_parallel().tween_property($UI, "position:y", 0, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	ui_tween.tween_property($UI, "modulate:a", 0.0, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

func stop_walking():
	$VisualCharacter.stop_walking()
	if ui_tween:
		ui_tween.kill()
	ui_tween = create_tween()
	$UI.position.y = 0
	var show_delay: = randf_range(0.0, 0.22)
	ui_tween.set_parallel().tween_property($UI, "position:y", 8, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC).set_delay(show_delay)
	ui_tween.tween_property($UI, "modulate:a", 1.0, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC).set_delay(show_delay)

func try_attack(enemy_targets: Array, ally_targets: Array):
	attacks_performed += 1
	var moral_degradation_chance = (attacks_performed - 10) * 0.04
	if randf() < moral_degradation_chance:
		if randf() < moral_degradation_chance:
			change_morale(-4)
		else:
			change_morale(-2)

	if character.health_regeneration > 0:
		change_health(character.health_regeneration)







	match character.attack_type:
		"heal":
			var weakest_character = null
			var lowest_health = 1.0
			for ally in ally_targets:
				if ally.get_relative_health() < lowest_health:
					weakest_character = ally
					lowest_health = ally.get_relative_health()
			if weakest_character and lowest_health < 1.0:
				var damage_range: = character.get_damage_range()
				var heal_amount: int = randi_range(damage_range.x, damage_range.y)
				var heal_skill: = _roll_skill()
				if heal_skill.get("kind") == "heal":
					heal_amount = int(round(heal_amount * float(heal_skill.get("multiplier", 1.0))) + int(heal_skill.get("extra", 0)))
				var t = create_tween()
				t.tween_callback(weakest_character.change_health.bind(heal_amount)).set_delay(0.2)
				t.tween_interval(0.2)
				t.tween_callback(attack_finished.emit)
				$VisualCharacter.active(t)
				sounds.attack()
				if heal_amount <= 0:
					var floating_text_heal_fail: = FloatingText.new(weakest_character, "0", 20, Color.GREEN_YELLOW.darkened(0.2), false)
					Data.event("event.pop_number", floating_text_heal_fail)
					vfx.miss(weakest_character)
				else:
					vfx.attack(weakest_character)
				return
			elif enemy_targets.size() > 0:
				# No ally to heal (or everyone at full health): fall back to a basic
				# attack so a lone healer can still finish the fight instead of
				# looping forever.
				enemy_targets.shuffle()
				attack(enemy_targets.pick_random())
				return
			else:
				create_tween().tween_callback(attack_finished.emit).set_delay(0.1)
		"area":
			if enemy_targets.size() > 0:
				var damage_range: = character.get_damage_range()
				var dist = 10 if is_hero else -10
				var t = $VisualCharacter.lunge(dist)
				$VisualCharacter.active(t)
				sounds.attack()
				vfx.impacted.connect(attack_all.bind(enemy_targets, - randi_range(damage_range.x, damage_range.y)), CONNECT_ONE_SHOT)
				vfx.attack(enemy_targets)
				return
			else:
				create_tween().tween_callback(attack_finished.emit).set_delay(0.1)
		"melee":
			if enemy_targets.size() > 0:
				enemy_targets.shuffle()
				for column in range(0, 3):
					for t in enemy_targets:
						if t.character.column == column and randf() < t.character.blockage:
							attack(t)
							return

				attack(enemy_targets.pick_random())
				return
			else:
				create_tween().tween_callback(attack_finished.emit).set_delay(0.1)
		"ranged":

			if enemy_targets.size() > 0:
				enemy_targets.shuffle()
				for column in range(0, 3):
					for t in enemy_targets:
						if t.character.column == column and randf() < t.character.blockage * 0.4:
							attack(t)
							return

				attack(enemy_targets.pick_random())
				return
			else:
				create_tween().tween_callback(attack_finished.emit).set_delay(0.1)
		_:
			if enemy_targets.size() > 0:
				attack(enemy_targets.pick_random())
				return
			else:
				create_tween().tween_callback(attack_finished.emit).set_delay(0.1)


	$VisualCharacter.lie_down()

func attack_all(targets: Array, damage: int):
	var skill: = _roll_skill()
	var effective_damage: int = damage
	if skill.get("kind") == "aoe":
		# Mage 雷电术 / 火墙 / 冰咆哮: apply multiplier + flat bonus to every target.
		effective_damage = int(round((damage + int(skill.get("extra", 0))) * float(skill.get("multiplier", 1.0))))
	for target in targets:
		var r: = randf()
		if r < 1.0 - (character.hit_chance - target.character.evasion):
			if r < 1.0 - character.hit_chance:
				target.miss()
			else:
				target.evade()
		else:
			target.character.last_attacker_name = character.name
			target.change_health(effective_damage)
			if skill.get("slow", false):
				# 冰咆哮: chill the target, reducing its hit chance for this fight.
				target.character.hit_chance = max(0.0, target.character.hit_chance - 0.05)
			if not skill.is_empty():
				_skill_popup(target, skill, effective_damage)
	create_tween().tween_callback(attack_finished.emit).set_delay(0.1)

func _roll_skill() -> Dictionary:
	# Roll the character's Mir-2 skill table (CONST.SKILLS) by proc chance.
	# Returns the winning skill dict, or {} if nothing procs this attack.
	var skills: Dictionary = CONST.SKILLS.get(character.character_class, {})
	var mastery: float = 0.0
	if character is Hero:
		mastery = float(character.skill_mastery)
	for skill_key in skills:
		var skill: Dictionary = skills[skill_key]
		var chance: float = float(skill.get("chance", 0.0)) * (1.0 + mastery)
		if randf() < chance:
			skill["_key"] = skill_key
			return skill
	return {}

func _skill_popup(target, skill: Dictionary, amount: int):
	var text: String = "%s %d" % [skill.get("name", ""), abs(amount)]
	var ft: = FloatingText.new(target, text, 30, Color("#ffd54f"), false)
	Data.event("event.pop_number", ft)

func attack(target):
	var skill: = _roll_skill()
	var damage_range: = character.get_damage_range()
	var c: Callable
	var r: = randf()
	if r < 1.0 - (character.hit_chance - target.character.evasion):
		if r < 1.0 - character.hit_chance:
			c = target.miss
		else:
			c = target.evade
		change_morale(-1)
		sounds.miss()
		vfx.miss(target)
	elif skill.get("kind") == "dot":
		# Taoist 施毒术: base damage + poison tick, ignores crit on the dot hit.
		var dot: int = randi_range(damage_range.x, damage_range.y) + int(skill.get("extra", 0))
		c = target.change_health.bind(-dot)
		target.character.last_attacker_name = character.name
		change_morale(1)
		sounds.attack()
		vfx.attack(target)
		_skill_popup(target, skill, dot)
	elif randf() < character.crit_chance + float(skill.get("crit_bonus", 0.0)) && !character.has_trait("curse_no_luck"):
		var dmg: int = int(round((2 * damage_range.y + int(skill.get("extra", 0))) * float(skill.get("multiplier", 1.0))))
		c = target.change_health.bind(-dmg, true)
		target.character.last_attacker_name = character.name
		change_morale(2)
		sounds.crit()
		vfx.crit(target)
		if not skill.is_empty():
			_skill_popup(target, skill, dmg)
	else:
		var base: int = randi_range(damage_range.x, damage_range.y)
		var dmg: int = int(round((base + int(skill.get("extra", 0))) * float(skill.get("multiplier", 1.0))))
		c = target.change_health.bind(-dmg)
		target.character.last_attacker_name = character.name
		change_morale(1)
		sounds.attack()
		vfx.attack(target)
		if not skill.is_empty():
			_skill_popup(target, skill, dmg)

	if not vfx.has_signal("impacted"):
		var dist = 20 if is_hero else -20
		var t = $VisualCharacter.lunge(dist, c)
		$VisualCharacter.active(t)
		t.tween_callback(attack_finished.emit)
	else:
		var dist = 20 if is_hero else -20
		var t = $VisualCharacter.lunge(dist)
		$VisualCharacter.active(t)
		t.tween_callback(attack_finished.emit)
		vfx.impacted.connect(c, CONNECT_ONE_SHOT)


func on_battle_won(boss_killed: bool, morale_boost: int, current_dungeon_level: int):
	if boss_killed:
		var t = $VisualCharacter.jump(4)
		character.maximum_cleared_level = max(character.maximum_cleared_level, current_dungeon_level)
	else:
		change_morale(morale_boost)
		$VisualCharacter.jump(1)
	attacks_performed = 0

func leave():
	var dist = 1000
	fleeing = true
	create_tween().tween_property(self, "position:x", position.x + dist, randf_range(0.9, 1.1) * dist * 0.018).set_ease(Tween.EASE_IN)

func is_participating() -> bool:
	return character.health > 0 and not fleeing

func change_health(change: int, critical: = false):
	if change == 0:
		return

	if change < 0:
		change = min(0, change + character.damage_reduction)

	# Mir 2 red potion: auto-drink when a hero drops below 30% HP and has stock.
	if change < 0 and is_hero and character is Hero and character.red_potions > 0:
		if character.health + change < character.max_health * 0.3:
			character.red_potions -= 1
			var heal: int = int(character.max_health * 0.3)
			change += heal
			var pot_ft: = FloatingText.new(self, "+%d 红药" % heal, 24, Color("#ff5b5b"), false)
			Data.event("event.pop_number", pot_ft)

	if change < 0:
		$VisualCharacter.got_hit(-3 if is_hero else 3)
	else:
		var dist = -4 if is_hero else 4
		$VisualCharacter.lunge(dist)


	if change < 0 && - change >= character.health && character.health != 1:
		if character.has_trait("unyielding"):
			$VisualCharacter.say(TraitEffects.UNYIELDING_LINES.pick_random())
			change = - character.health + 1

	var health_compare_value = character.health if change > 0 else character.health + change
	character.health = clamp(character.health + change, 0, character.max_health)
	if health_hit_tween:
		health_hit_tween.kill()
	health_hit_tween = create_tween()
	health_hit_tween.tween_property( %HealthLoss, "scale:x", get_relative_health(), 0.4).set_delay(0.2)
	changed_health.emit()
	if character.health <= 0:
		died.emit()
	elif change == 0:
		var floating_text_data_block: = FloatingText.new(self, "blocked", 20, Color.DIM_GRAY, false)
		sounds.block()
		Data.event("event.pop_number", floating_text_data_block)
		return
	elif is_hero:
		var morale_hit: = 0

		if critical:
			morale_hit += 4

		if health_compare_value <= character.max_health * 0.15:
			morale_hit += 10
		elif health_compare_value <= character.max_health * 0.28:
			morale_hit += 6
		elif health_compare_value <= character.max_health * 0.5:
			morale_hit += 4
		elif health_compare_value <= character.max_health * 0.7:
			morale_hit += 2
		elif health_compare_value <= character.max_health * 0.85:
			morale_hit += 1

		if change < 0:
			change_morale( - morale_hit)
		else:
			change_morale(floor(morale_hit * 0.8))
	var color = (Color.BROWN if is_hero else Color.CORNSILK) if change < 0 else Color.GREEN_YELLOW
	if critical:
		color = Color.DARK_ORANGE
	var size: int = 28 if not critical else 34
	var number_string
	if not is_hero and change < 0:
		number_string = "%d" % abs(change)
	else:
		number_string = "%+d" % change
	var floating_text_data: = FloatingText.new(self, number_string, size, color, critical)
	Data.event("event.pop_number", floating_text_data)
	update()


func miss():
	var floating_text_data: = FloatingText.new(self, "missed", 20, Color.LIGHT_SLATE_GRAY, false)
	Data.event("event.pop_number", floating_text_data)

func evade():
	var floating_text_data: = FloatingText.new(self, "evaded", 20, Color.LIGHT_SLATE_GRAY, false)
	Data.event("event.pop_number", floating_text_data)
	sounds.evade()
	$VisualCharacter.lunge(-10)
	change_morale(1)

func change_morale(change: int):
	change = int(round(character.morale_damage_multiplyer * change))
	if change == 0 or not is_hero or fleeing:
		return

	# Mir 2 blue potion: auto-drink when morale drops below 30% and has stock.
	if change < 0 and character is Hero and character.blue_potions > 0:
		if character.morale + change < character.max_morale * 0.3:
			character.blue_potions -= 1
			var boost: int = int(character.max_morale * 0.3)
			change += boost
			var pot_ft: = FloatingText.new(self, "+%d 蓝药" % boost, 24, Color("#5b8bff"), false)
			Data.event("event.pop_number", pot_ft)

	character.morale = clamp(character.morale + change, 0, character.max_morale)
	if morale_hit_tween:
		morale_hit_tween.kill()
	morale_hit_tween = create_tween()
	morale_hit_tween.tween_property( %MoraleLoss, "scale:x", float(character.morale) / float(character.max_morale), 0.4).set_delay(0.2)
	changed_morale.emit()
	if character.morale <= 0:
		if character.has_trait("revengeful") && character.has_trait("witnessed_death_now"):
			$VisualCharacter.say(TraitEffects.REVENGEFUL_LINES.pick_random())
		else:
			fled.emit()




	update()

func die():
	sounds.die()
	var guts_explosion: = preload("res://content/combat/effects/GutsExplosion.tscn").instantiate()
	guts_explosion.made_out = character.made_out
	guts_explosion.position = position
	guts_explosion.amount = character.guts_amount
	get_parent().add_child(guts_explosion)
	var t: = create_tween()
	if is_hero:
		$VisualCharacter.die()
		var parent = get_parent()
		var pos = position + parent.position
		parent.remove_child(self)
		parent.get_parent().add_child(self)
		position = pos
	else:
		$VisualCharacter.crumble()
		t.tween_property($VisualCharacter, "modulate:a", 0.0, 0.3).set_delay(3.0)
		t.tween_callback(queue_free)

func flee():
	sounds.flee()
	$VisualCharacter.start_walking(true, 3.0)

	fleeing = true
	var parent = get_parent()
	var pos = position + parent.position
	parent.remove_child(self)
	parent.get_parent().add_child(self)
	position = pos
	$VisualCharacter.modulate.r *= 0.6
	$VisualCharacter.modulate.g *= 0.6
	$VisualCharacter.modulate.b *= 0.9

	var t: = create_tween()
	t.tween_property(self, "position:x", 15, position.x * 0.007).set_ease(Tween.EASE_IN)
	t.tween_property(self, "modulate:a", 0, 0.3)

func get_relative_health() -> float:
	return character.health / float(character.max_health)

func get_relative_morale() -> float:
	return character.morale / float(character.max_morale)

func immediately_reach_roal_position():
	position = group.position + goal_position + Vector2(0.0, y_offset)

func get_visual_character():
	return $VisualCharacter
