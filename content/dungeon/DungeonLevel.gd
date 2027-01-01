extends Control
class_name DungeonLane

@export var level: int
var fight_index: = 0
var initial_fog_of_war_position_x: int
var party: Group
var mob: Group
var cooldown: = 0.0
var boss_spawned: = false

enum Phase{EMPTY, BEGIN, WALKING, APPROACHING, FIGHTING, LOOTING, FINISHED}
var phase: Phase = Phase.EMPTY

var remaining_actors: = []

@onready var y_sort_node: = %Groups

func _ready():
	modulate = Color.BLACK
	var t: = create_tween()
	%CharacterInfoPanel.modulate = Color(0.4, 0.4, 0.4, 0.0)
	t.tween_property(self, "modulate", Color.WHITE, 1.3).set_delay(1.5)
	t.set_parallel().tween_property( %CharacterInfoPanel, "modulate", Color.WHITE, 1.5).set_delay(6.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	t.set_parallel().tween_property( %CharacterInfoPanel, "position:x", %CharacterInfoPanel.position.x, 1.5).set_delay(6.5).from( %CharacterInfoPanel.position.x - 100.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	var delay: = 0.0
	for char_card in %CharacterInfo.get_children():
		char_card.modulate.a = 0.0
		t.tween_property(char_card, "modulate:a", 1.0, 0.6).set_delay(6.5 + delay).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
		delay += 0.25
	initial_fog_of_war_position_x = %FogOfWar.position.x
	%VisualsBG.scroll_offset.x = (960.0 / 3.0) * float(get_index()) + randf_range(-30, 30)

func _process(delta):
	if party:
		%FogOfWar.position.x = party.position.x + 180

	if Data.of("game.phase") != CONST.PHASE_FIGHT:
		return

	if cooldown > 0.0:
		cooldown -= delta
		return

	%DungeonBase.position.x = - party.position.x * 1.1
	%VisualsFG.scroll_offset.x = %VisualsBG.scroll_offset.x - party.position.x * 0.2
	%VisualsBBG.scroll_offset.x = %VisualsBG.scroll_offset.x + party.position.x * 0.5

	match phase:
		Phase.BEGIN:
			prints("fight:", fight_index, "on level", level)
			party.walk_to_position(party.position + Vector2((260 if fight_index > 0 else 500), 0))
			phase = Phase.WALKING
		Phase.WALKING:
			if party.is_waiting():
				if party.progressed_to_boss():
					spawnMonsters(true)
				else:
					spawnMonsters(false)
				phase = Phase.APPROACHING
				party.stop_walking()
		Phase.APPROACHING:
			if mob.is_waiting():
				phase = Phase.FIGHTING
				cooldown = 0.5
		Phase.FIGHTING:
			if mob.is_dead():
				phase = Phase.LOOTING
				remaining_actors.clear()
				party.on_battle_won(boss_spawned, level)
				$WinFightSound.play()
				if boss_spawned:
					cooldown = 2.2
				return
			else:
				mob.phase = mob.Phase.FIGHTING

			if party.is_dead():
				for avatar in mob.avatars_by_characters.values():
					avatar.hide_ui()
				phase = Phase.FINISHED
				remaining_actors.clear()
				$FailSound.play()
				return
			else:
				mob.phase = mob.Phase.FIGHTING

			if not party.can_attack():
				party.morale_hit(5)

			if remaining_actors.is_empty():
				calculate_actors()

			var actor = remaining_actors.pop_front()
			if not actor or not actor.is_participating():
				return

			var mob_targets = mob.get_valid_targets()
			var party_targets = party.get_valid_targets()
			if actor.is_hero:
				actor.try_attack(mob_targets, party_targets)
			else:
				actor.try_attack(party_targets, mob_targets)

			cooldown = 5.0
			await actor.attack_finished
			if cooldown < 1.0:
				push_error("Actor did not emit attack_finished after attacking:", actor.name, ". Left cooldown: " + str(cooldown))
			cooldown = GameWorld.combat_action_delay
		Phase.LOOTING:
			cooldown = randf_range(1.0, 1.5)
			var d: = create_tween()
			await d.tween_interval(randf_range(0.4, 0.8)).finished
			var t: = create_tween()
			var amount: = 0
			for coins in mob.coins_for_looting:
				amount += coins.value
				var target = party.get_valid_targets().pick_random()
				if target:
					t.set_parallel().tween_method(coin_move_to.bind(coins, target), 0.0, 1.0, 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CIRC)
					t.tween_property(coins, "scale", Vector2.ONE * 0.3, 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CIRC)
				t.tween_callback(pickup_coins.bind(coins)).set_delay(0.3)
			t.tween_callback(mob.coins_for_looting.clear)
			while amount > 0:
				var take = clamp(round(amount * 0.1), 1, amount)
				var party_member = party.get_valid_targets().pick_random()
				if party_member:
					party_member.character.add_coins(take)
					var floating_text_data: = FloatingText.new(party_member, "%+d" % take, 24, Color("#a47c37"), false)
					floating_text_data.icon = preload("res://content/icons/gold_icon_x2.png")
					Data.event("event.pop_number", floating_text_data)
					amount -= take
				else:
					break

			roll_equipment_drop()

			if boss_spawned:
				$WinBossSound.play()
				phase = Phase.FINISHED
				fight_index = 0
				var current_tier = Data.ofOr("game.tier", 1)
				if level + 2 > current_tier:
					Data.apply("game.tier", min(level + 2, 3))
					if level + 2 >= 4:
						Data.apply("game.won", 1 + Data.ofOr("game.won", 0))

				t.tween_interval(3.0)
				t.tween_callback(party.leave)
			else:
				fight_index += 1
				phase = Phase.BEGIN


func pickup_coins(coins):
	$coinSound.play()
	coins.queue_free()

func roll_equipment_drop():
	# Mir 2 loot: boss always drops a high-tier item; normal mobs have a small
	# chance to drop blue/green. The item goes to a random surviving hero and
	# is applied immediately (flat stats only, no UI rebuild required).
	var quality_tier: int = -1
	if boss_spawned:
		quality_tier = 5 if randf() < 0.3 else 4  # dark-gold or gold
	elif randf() < 0.12:
		quality_tier = 2 if randf() < 0.5 else 1  # blue or green
	else:
		return

	var hero: Hero = null
	var hero_avatar = null
	for member in party.get_valid_targets():
		if member.character is Hero:
			hero = member.character
			hero_avatar = member
			break
	if hero == null:
		return

	var slot: String = Data.EQUIP_SLOTS.pick_random()
	var item: Dictionary = hero.roll_equipment(slot, quality_tier)
	hero.equip_item(item)

	var qname: String = Data.EQUIP_QUALITIES[quality_tier]["name"]
	var qcolor: Color = Data.EQUIP_QUALITIES[quality_tier]["color"]
	# High-tier items get a Mir-2 landmark prefix (e.g. "沙巴克·暗金 武器").
	var prefix: String = ""
	if quality_tier >= 4:
		prefix = Data.MIR_LOCATIONS.pick_random() + "·"
	var hero_ft: = FloatingText.new(hero_avatar, "+%s%s %s" % [prefix, qname, slot], 26, qcolor, false)
	Data.event("event.pop_number", hero_ft)

	# Boss has a 40% chance to also drop a skill book, permanently raising the
	# hero's skill proc rate.
	if boss_spawned and randf() < 0.4:
		hero.skill_mastery += 0.1
		var book_ft: = FloatingText.new(hero_avatar, "技能书 +10%", 26, Color("#ffd54f"), false)
		Data.event("event.pop_number", book_ft)

func coin_move_to(v, coin, target):
	coin.global_position = lerp(coin.global_position, target.global_position + Vector2(0.0, -40.0), v)

func is_finished() -> bool:
	return phase == Phase.FINISHED

func calculate_actors():
	remaining_actors.clear()
	remaining_actors.append_array(party.get_avatars())
	remaining_actors.append_array(mob.get_avatars())
	remaining_actors.sort_custom(sort_by_age)

func sort_by_age(avatar1, avatar2):
	return avatar1.character.age > avatar2.character.age

func add_party(party: Group):
	if party:
		%FogOfWar.position.x = initial_fog_of_war_position_x
		self.party = party
		party.set_lane_curve( %Lane.curve)
		%Groups.add_child(party)
		cooldown = randf_range(0.4, 1.2)
		phase = Phase.BEGIN
		setup_party_display()
	else:
		$FogOfWar.position.x = 0

func setup_party_display():
	var i: = 1
	for character: Character in party.avatars_by_characters:
		var char_display_node = %CharacterInfo.get_node_or_null("Hero%s" % i)
		if char_display_node:
			char_display_node.set_avatar(party.avatars_by_characters[character])
			char_display_node.show()
		i += 1

func spawnMonsters(spawn_boss: bool):
	boss_spawned = spawn_boss
	mob = preload("res://content/avatar/Group.tscn").instantiate()
	mob.name = "EnemyGroup"
	mob.add_to_group("enemy-mobs")
	mob.dungeon_lane = self
	mob.position = round(party.position + Vector2(200, 0))
	match level:
		0:
			if spawn_boss:
				var monster: = Monster.new()
				monster.init("wendigo")
				mob.add_character(monster)
			elif fight_index == 0:
				for _i in randi_range(2, 3):
					var monster: = Monster.new()
					monster.init("mushroom")
					mob.add_character(monster)
			elif fight_index == 1:
				for _i in randi_range(3, 4):
					var monster: = Monster.new()
					monster.init("mushroom")
					mob.add_character(monster)
			elif fight_index == 2:
				for _i in randi_range(2, 3):
					var monster_small: = Monster.new()
					monster_small.init("mushroom")
					mob.add_character(monster_small)
				var monster: = Monster.new()
				monster.init("wolf")
				mob.add_character(monster)
			elif fight_index == 3:
				for _i in randi_range(3, 3):
					var monster: = Monster.new()
					monster.init("wolf")
					mob.add_character(monster)
			else:
				for _i in 1:
					var monster: = Monster.new()
					monster.init("wolf")
					mob.add_character(monster)
		1:
			if spawn_boss:
				var monster: = Monster.new()
				monster.init("skeletonking")
				mob.add_character(monster)
				for _i in 3:
					monster = Monster.new()
					monster.init("skeletonmage")
					mob.add_character(monster)
			elif fight_index == 0:
				var monster: = Monster.new()
				monster.init("skeleton")
				mob.add_character(monster)
				monster = Monster.new()
				monster.init("skeletonarcher")
				mob.add_character(monster)
			elif fight_index == 1:
				for i in 4:
					var monster: = Monster.new()
					monster.init("skeleton" if (i % 2 == 0) else "skeletonarcher")
					mob.add_character(monster)
			elif fight_index == 2:
				var monster = Monster.new()
				monster.init("skeleton")
				mob.add_character(monster)
				monster = Monster.new()
				monster.init("skeletonarcher")
				mob.add_character(monster)
				monster = Monster.new()
				monster.init("skeletonmage")
				mob.add_character(monster)
			elif fight_index == 3:
				var monster = Monster.new()
				monster.init("skeleton")
				mob.add_character(monster)
				for _i in 2:
					monster = Monster.new()
					monster.init("skeletonarcher")
					mob.add_character(monster)
				monster = Monster.new()
				monster.init("skeletonmage")
				mob.add_character(monster)
			else:
				var monster = Monster.new()
				monster.init("skeletonmage")
				mob.add_character(monster)
		2:
			if spawn_boss:
				var monster: = Monster.new()
				monster.init("beholder")
				mob.add_character(monster)
				for _i in 2:
					monster = Monster.new()
					monster.init("brute")
					mob.add_character(monster)
			elif fight_index == 0:
				var monster = Monster.new()
				monster.init("brute")
				mob.add_character(monster)
				monster = Monster.new()
				monster.init("demon")
				mob.add_character(monster)
			elif fight_index == 1:
				var monster = Monster.new()
				monster.init("brute")
				mob.add_character(monster)
				for _i in randf_range(1, 3):
					monster = Monster.new()
					monster.init("demon")
					mob.add_character(monster)
			elif fight_index == 2:
				for _i in 2:
					var monster_small = Monster.new()
					monster_small.init("brute")
					mob.add_character(monster_small)
				var monster: = Monster.new()
				monster.init("succubus")
				mob.add_character(monster)
			elif fight_index == 3:
				for _i in 2:
					var monster_small = Monster.new()
					monster_small.init("succubus")
					mob.add_character(monster_small)
				var monster = Monster.new()
				monster.init("brute")
				mob.add_character(monster)
			else:
				var monster: = Monster.new()
				monster.init("brute")
				mob.add_character(monster)

	mob.set_lane_curve( %Lane.curve)
	add_ysorted_child(mob)
	mob.walk_to_position(party.position + Vector2(80, 0))


func add_ysorted_child(node: Node):
	y_sort_node.add_child(node)
