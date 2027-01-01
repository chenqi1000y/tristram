extends Node2D

class_name Group

enum Phase{WALKING, WAITING, FIGHTING}

var phase: Phase = Phase.WAITING

var avatars_by_characters: = {}
var lane_curve: Curve2D
var progress: = 0.0
var goal_progress: = -1.0
var is_hero_group: bool = false
var coins_for_looting: = []
var group_level: int
var dungeon_lane

var avatars_by_columns: = [[], [], []]

func _ready():
	for avatar in avatars_by_characters.values():
		avatar.position = position
		dungeon_lane.add_ysorted_child(avatar)

func _process(delta):
	match phase:
		Phase.WALKING:
			if goal_progress >= 0:
				var d = goal_progress - progress
				if abs(d) <= 5.0:
					stop_walking()
				else:
					progress = clamp(progress + sign(d) * 90 * delta, 0, max(goal_progress, progress))
					position = lane_curve.sample_baked(progress)
			else:
				progress += min(delta * 40, 4.0)
				position = lane_curve.sample_baked(progress)

			for a in avatars_by_characters.values():
				a.get_visual_character().fixed_direction = false
				a.y_offset = lane_curve.sample_baked(progress + a.position.x).y - position.y
		Phase.FIGHTING:
			for a in avatars_by_characters.values():
				a.get_visual_character().fixed_direction = true

func progressed_to_boss() -> bool:
	return progress >= lane_curve.get_baked_length() - 300

func set_lane_curve(curve: Curve2D):
	self.lane_curve = curve

func add_character(character: Character):
	if avatars_by_characters.has(character):
		return

	var avatar = preload("res://content/avatar/Avatar.tscn").instantiate()
	avatar.group = self
	avatar.set_character(character, is_hero_group)
	avatar.name = "Avatar" + character.name.capitalize()
	avatars_by_characters[character] = avatar
	avatar.connect("died", on_character_died.bind(character))
	avatar.connect("fled", on_character_fled.bind(character))
	avatars_by_columns[character.column].append(avatar)
	sort_characters(true)

func sort_characters(immediate: = false):
	var direction: int = -1 if is_hero_group else 1
	for other_avatar in avatars_by_characters.values():
		var column_offset: = 0
		var individual_offset: = 0
		for j in other_avatar.character.column:
			if avatars_by_columns[j].size() > 0:
				column_offset += 1
				individual_offset += avatars_by_columns[j].size() * 25
		var index_in_column: int = avatars_by_columns[other_avatar.character.column].find(other_avatar)

		var column_spacing = 35 if is_hero_group else 15
		other_avatar.goal_position.x = direction * (column_offset * column_spacing + individual_offset + index_in_column * 25)
		other_avatar.goal_position.y = (index_in_column % 2) * randi_range(20, 27)
	for column in avatars_by_columns:
		if column.size() == 1:
			column[0].goal_position.y = randi_range(8, 16)
		if immediate:
			for avatar in column:
				avatar.immediately_reach_roal_position()

func on_character_died(character):
	if not avatars_by_characters.has(character):
		return

	var avatar = avatars_by_characters[character]
	avatars_by_characters.erase(character)
	avatars_by_columns[character.column].erase(avatar)
	avatar.die()

	if is_hero_group:
		for x in avatars_by_characters:
			x.add_trait(Trait.new("witnessed_death_now", character))
			x.add_trait(Trait.new("witnessed_death", character))

	if character.coins > 0:
		var stack: = preload("res://content/dungeon/gold/CoinExplosion.tscn").instantiate()
		stack.scale = Vector2(2, 2)
		stack.set_value(character.coins)
		character.coins = 0
		coins_for_looting.append(stack)
		dungeon_lane.add_ysorted_child(stack)
		stack.position = round(avatar.position)

	for a in avatars_by_characters.values():
		if a.is_participating():
			a.change_morale(-20)

	sort_characters()

func on_character_fled(character):
	if not avatars_by_characters.has(character):
		return

	var avatar = avatars_by_characters[character]
	avatars_by_characters.erase(character)
	avatars_by_columns[character.column].erase(avatar)
	avatar.flee()

	var remaining: = 0
	for a in avatars_by_characters.values():
		if a.is_participating():
			remaining += 1
	for a in avatars_by_characters.values():
		if a.is_participating():
			match remaining:
				1: a.change_morale(-8)
				2: a.change_morale(-5)
				3: a.change_morale(-3)
				4: a.change_morale(-1)

	sort_characters()

func start_walking():
	phase = Phase.WALKING
	for avatar in avatars_by_characters.values():
		if avatar.is_participating():
			avatar.start_walking()

func stop_walking():
	phase = Phase.WAITING
	for avatar in avatars_by_characters.values():
		if avatar.is_participating():
			avatar.stop_walking()

func get_valid_targets() -> Array:
	var targets: = []
	for avatar in avatars_by_characters.values():
		if avatar.is_participating():
			targets.append(avatar)
	return targets

func walk_to_position(pos: Vector2):
	self.progress = lane_curve.get_closest_offset(position)
	self.goal_progress = lane_curve.get_closest_offset(pos)
	start_walking()

func is_waiting() -> bool:
	return phase == Phase.WAITING

func is_dead() -> bool:
	return avatars_by_characters.is_empty()

func can_attack() -> bool:
	for character in avatars_by_characters:
		if character.attack_type != "heal":
			return true

	return false

func morale_hit(amount: int):
	for avatar in avatars_by_characters.values():
		avatar.change_morale( - amount)

func get_avatars() -> Array:
	var avatars: = []
	for c in avatars_by_characters.values():
		if c.is_participating():
			avatars.append(c)
	return avatars

func size() -> int:
	return get_child_count()

func on_battle_won(boss_killed: bool, current_dungeon_level: int):
	var morale_boost: = 0
	for avatar in avatars_by_characters.values():
		if avatar.is_participating():
			morale_boost += avatar.character.morale_boost_on_win
	for avatar in avatars_by_characters.values():
		if avatar.is_participating():
			avatar.on_battle_won(boss_killed, morale_boost, current_dungeon_level)

func leave():
	for avatar in avatars_by_characters.values():
		if avatar.is_participating():
			avatar.leave()


func kill_all():
	for a in avatars_by_characters.values():
		a.change_health(-999, true)
