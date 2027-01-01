extends Control

enum Outcome{Death, Fled, Cleared, Unknown}

const TINT_PROGRESS_DEFAULT = Color("#374963")
const TINT_PROGRESS_RUNNING = Color("#4AADD2")

var vis: VisualCharacter
var old: Hero
var new: Hero
var party_container

func tween_xp(t: Tween, startxp, endxp, min, max):
	var dur = (float(endxp - startxp) / (max - min)) * 2
	t.tween_callback(party_container.play_xp_sound)
	t.tween_callback( func():
		%ExpBar.min_value = min
		%ExpBar.max_value = max
		%ExpBar.value = startxp
	)
	t.tween_property( %ExpBar, "tint_progress", TINT_PROGRESS_RUNNING, 0.05)
	t.tween_property( %ExpBar, "value", endxp, dur)
	t.tween_property( %ExpBar, "tint_progress", TINT_PROGRESS_DEFAULT, 0.05)
	t.tween_callback(party_container.stop_xp_sound)

func glow_rank_icons(v: float):
	%FutureRankTexture.modulate = lerp(Color(0.65, 0.65, 0.65, 1.0), Color(1.8, 1.8, 1.8, 1.0), v)
	%FutureRankTexture.scale = Vector2.ONE * (1.0 + v)
	%RankTexture.modulate = lerp(Color.WHITE, Color(1.8, 1.8, 1.8, 1.0), v)
	%RankTexture.scale = Vector2.ONE * (1.0 + v)

func tween_rankup(t: Tween, newrank):
	t.tween_callback(vis.jump)
	t.tween_callback(party_container.play_levelup_sound)
	t.tween_method(glow_rank_icons, 0.0, 1.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_callback( func():
		%RankTexture.texture = get_icon_for_rank(newrank)
		%FutureRankTexture.texture = get_icon_for_rank(newrank + 1)
		%PortraitBorder.texture = get_border_for_rank(newrank)
		)
	t.tween_method(glow_rank_icons, 1.0, 0.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)











func tween_gold(t, old, new):
	t.tween_callback($CoinSound.play)
	t.tween_callback( func():
		var stack: = preload("res://content/dungeon/gold/CoinExplosion.tscn").instantiate()
		stack.set_value(new.coins, Vector2(-0.06, 0.06))
		%GoldSource.add_child(stack)
		)
	t.tween_method(( func(x): %Gold.text = "%s" % str(x)), new.gold_in_chest, new.gold_in_chest + new.coins, 1)

func on_finish():
	var outcome = get_outcome(old, new)
	var changetext = get_change_text(outcome, old, new)
	%EventLabel.text = changetext

	match outcome:
		Outcome.Death:
			$DieSound.play()
			vis.die()
			%XP.visible = false
			%GoldParent.visible = false
		Outcome.Fled:
			vis.emit_dust()
		Outcome.Cleared:
			vis.lunge(2)

func tween_rank_progression(t: Tween, old: Hero, new: Hero):

	var rank_ups = new.rank - old.rank
	var rank = old.rank
	for x in (rank_ups + 1):
		var start = get_xplvl(rank)
		var end = get_xplvl(rank + 1)
		var exp_lim = min(new.experience, end)
		tween_xp(t, start, exp_lim, start, end)

		if rank_ups > 0:
			tween_rankup(t, rank + 1)
			rank_ups -= 1
		rank += 1

func play_sequence():
	var t = create_tween()
	t.tween_callback( func():
		self.modulate = Color(1, 1, 1, 1)
		)
	tween_rank_progression(t, old, new)
	t.tween_callback(on_finish)
	tween_gold(t, old, new)
	return t

func get_icon_for_rank(rank):
	if rank >= len(Data.RANKS):
		return null
	return load("res://content/icons/rank_" + Data.RANKS[rank].to_lower() + ".png")

func get_border_for_rank(rank):
	if rank >= len(Data.RANKS):
		return null
	return load("res://content/icons/rank_" + Data.RANKS[rank].to_lower() + "_backdrop.png")

func get_xplvl(rank):
	if rank >= len(Data.EXPERIENCE_LEVELS):
		return Data.EXPERIENCE_LEVELS.back()
	return Data.EXPERIENCE_LEVELS[rank]

func set_hero(old: Hero, new: Hero, show_change: = true):
	self.old = old
	self.new = new
	vis = preload("res://content/hero/visual/visual_hero.tscn").instantiate()
	vis.init(old)
	vis.scale *= 3
	%SpriteContainer.add_child(vis)

	%NameLabel.text = new.name
	%TitleLabel.text = new.title

	%ExpBar.min_value = get_xplvl(old.rank)
	%ExpBar.max_value = get_xplvl(old.rank + 1)
	%ExpBar.value = old.experience
	%Gold.text = "%sg" % str(old.gold_in_chest + old.coins)

	%RankTexture.texture = get_icon_for_rank(old.rank)
	%PortraitBorder.texture = get_border_for_rank(old.rank)
	%FutureRankTexture.texture = get_icon_for_rank(old.rank + 1)

	%EventLabel.text = ""

func get_change_text(outcome: Outcome, old: Hero, new: Hero):
	match (outcome):
		Outcome.Death:
			if new.last_attacker_name:
				return Data.DEATH_PHRASES.pick_random() % new.last_attacker_name
			else:
				return "Perished in battle"
		Outcome.Fled:
			return "fled"
		Outcome.Cleared:
			return "Heroically cleared the way to level " + str(new.maximum_cleared_level + 2)
		Outcome.Unknown:
			return "ERROR"

func get_outcome(old: Hero, new: Hero) -> Outcome:
	if new.retreated:
		return Outcome.Fled
	if new.health <= 0:
		return Outcome.Death
	elif new.morale <= 0:
		return Outcome.Fled

	return Outcome.Cleared
