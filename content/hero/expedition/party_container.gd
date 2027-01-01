extends PanelContainer

var map = {}
var dungeon_level: = 0


func set_level(level):
	dungeon_level = level

func _ready():
	$DungeonHeader.texture = load("res://content/hero/expedition/dungeon_header_%s.png" % (dungeon_level + 1))

func add_hero(hero: Hero):
	var hc = preload("res://content/hero/expedition/HeroContainer.tscn").instantiate()
	var old = GameWorld.expedition_tracker.heroes_at_start[hero.id]
	var new = GameWorld.expedition_tracker.heroes_at_end[hero.id]
	hc.party_container = self
	hc.set_hero(old, new)
	%HeroList.add_child(hc)
	map[hero] = hc
	hc.modulate = Color(1, 1, 1, 0.5)

func play_seq(hero: Hero):
	return map[hero].play_sequence()

var playing_xp_sounds: = 0
func play_xp_sound():
	playing_xp_sounds += 1
	$XpLoopSound.pitch_scale = 1.05 - float(playing_xp_sounds) * 0.05
	$XpLoopSound.volume_db = -8.5 + float(playing_xp_sounds) * 1.0
	$XpLoopSound.play()


func stop_xp_sound():
	playing_xp_sounds -= 1
	$XpLoopSound.pitch_scale = 1.05 - float(playing_xp_sounds) * 0.05
	$XpLoopSound.volume_db = -2.5 + float(playing_xp_sounds) * 1.0
	if playing_xp_sounds == 0:
		$XpLoopSound.stop()

func play_levelup_sound():
	$LevelUpSound.play()
