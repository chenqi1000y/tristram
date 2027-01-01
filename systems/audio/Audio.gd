extends AudioStreamPlayer






const BUS_MASTER: = "Master"
const BUS_MUSIC: = "Music"
const BUS_AMBIENCE: = "Ambience"
const BUS_UI: = "UI"
const BUS_SOUNDS: = "Sounds"

const AMBIENCE_FADE_TIME: = 1.8

var soundPlayers: = []
var music: = []
var dungeon_tier: = 0

const ui_tutorial: = preload("res://content/sounds/ui/ui_hint.wav")
const ui_hint: = preload("res://content/sounds/ui/field_19.wav")
const ui_hover: = preload("res://content/sounds/ui/field_19.wav")
const ui_popup_open: = preload("res://content/sounds/ui/kloppelklopp_17.wav")
const ui_popup_close: = preload("res://content/sounds/ui/ui_short.wav")
const ui_start_sound: = preload("res://content/sounds/ui/StartGame.wav")

# Preloaded dungeon/party music removes the synchronous load() spike that
# otherwise stutters the frame when the horn/bell fires and the stage swaps.
const dungeon_intro: = preload("res://content/sounds/Music/Dungeon [intro].ogg")
const party_form_intro: = preload("res://content/sounds/Music/Party Form [intro].ogg")

var autoVolumeBattleMusic: = false
var ignoreHover: = false
var currentMineAmbience: AudioStreamPlayer

var musicBaseAmplification: float

var town_music_stop_second: float

func _ready():




	for i in range(0, 8):
		var p = AudioStreamPlayer.new()
		p.bus = BUS_UI
		soundPlayers.append(p)
		add_child(p)
		p.connect("finished", Callable(self, "soundPlayerFinished").bind(i))
	get_viewport().connect("gui_focus_changed", Callable(self, "playUiHoverSound"))

func ignoreNextHover():
	ignoreHover = true

func playUiHoverSound(_v):
	if ignoreHover:
		ignoreHover = false
		return



func sound(soundName: String):


	var s = get(soundName)
	if s:
		var p = getAudioStream()
		p.stream = s
		p.play()
	else:
		print("Sound \"" + soundName + "\" is not defined")

func hover():
	$HoverSound.play()

func getAudioStream() -> AudioStreamPlayer:

	for p in soundPlayers:
		if not p.playing:
			return p

	if soundPlayers.size() < 20:
		var p = AudioStreamPlayer.new()
		p.bus = BUS_UI
		soundPlayers.append(p)
		add_child(p)
		return p

	return soundPlayers.front()

func playSound(soundName: String):
	var s = get(soundName)
	if s:
		stream = s
		play()
	else:
		print("Sound \"" + soundName + "\" is not defined")

func startTownMusic():
	if mt:
		mt.kill()
	var tier = Data.ofOr("game.tier", 1)
	var s
	var fade: = false
	if town_music_stop_second < 14.0:
		s = load("res://content/sounds/Music/Town " + str(tier) + " [intro].ogg")
	else:
		fade = true
		s = load("res://content/sounds/Music/Town " + str(tier) + " [loop].ogg")
	if $Music.stream != s:
		$Music.stream = s
	if not $Music.playing:
		$Music.volume_db = -60.0
		$Music.play(town_music_stop_second)
		create_tween().tween_property($Music, "volume_db", 0, 0.5).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN)

func startDungeonMusic(tier: int):
	if mt:
		mt.kill()
	dungeon_tier = tier
	$Music.stream = dungeon_intro
	$Music.volume_db = 0.0
	$Music.play()

func startPartyFormMusic():
	town_music_stop_second = $Music.get_playback_position()
	if mt:
		mt.kill()
	$Music.stream = party_form_intro
	$Music.volume_db = 0.0
	$Music.play()

func startOutroMusic():
	if mt:
		mt.kill()
	$Music.stream = load("res://content/sounds/Music/End [intro].ogg")
	$Music.volume_db = 0.0
	$Music.play()

var mt: Tween
func stopMusic(delay: = 0.0, fade: = 2.0):
	if mt:
		mt.kill()
	mt = create_tween()
	mt.tween_property($Music, "volume_db", -60, fade).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN)
	mt.tween_callback($Music.stop).set_delay(fade)

func isMusicPlaying() -> bool:
	return $Music.playing and $Music.volume_db > -40

func soundPlayerFinished(i) -> void :
	soundPlayers[i].stop()

func get_bus_volume(busname: String) -> float:
	return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(busname))

func set_bus_volume(busname: String, volume: float):
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(busname), volume)

var MuteSoundTween: Tween
func muteSounds():
	if MuteSoundTween:
		MuteSoundTween.kill()
	MuteSoundTween = create_tween()
	var busIdx = AudioServer.get_bus_index(BUS_SOUNDS)
	var amplify: AudioEffectAmplify = AudioServer.get_bus_effect(busIdx, 0)
	MuteSoundTween.tween_property(amplify, "volume_db", -60, 0.3)

func unmuteSounds():
	if MuteSoundTween:
		MuteSoundTween.kill()
	MuteSoundTween = create_tween()
	var busIdx = AudioServer.get_bus_index(BUS_SOUNDS)
	var amplify: AudioEffectAmplify = AudioServer.get_bus_effect(busIdx, 0)
	MuteSoundTween.tween_property(amplify, "volume_db", 0, 0.3)


func _on_music_finished() -> void :
	match $Music.stream:
		preload("res://content/sounds/Music/Town 1 [intro].ogg"):
			$Music.stream = preload("res://content/sounds/Music/Town 1 [loop].ogg")
			$Music.play()
		preload("res://content/sounds/Music/Town 2 [intro].ogg"):
			$Music.stream = preload("res://content/sounds/Music/Town 2 [loop].ogg")
			$Music.play()
		preload("res://content/sounds/Music/Town 3 [intro].ogg"):
			$Music.stream = preload("res://content/sounds/Music/Town 3 [loop].ogg")
			$Music.play()
		preload("res://content/sounds/Music/Dungeon [intro].ogg"):
			match dungeon_tier:
				1:
					$Music.stream = preload("res://content/sounds/Music/Dungeon 1 [loop].ogg")
					$Music.play()
				2:
					$Music.stream = preload("res://content/sounds/Music/Dungeon 2 [loop].ogg")
					$Music.play()
				3:
					$Music.stream = preload("res://content/sounds/Music/Dungeon 3 [loop].ogg")
					$Music.play()
		preload("res://content/sounds/Music/End [intro].ogg"):
			$Music.stream = preload("res://content/sounds/Music/End [loop].ogg")
			$Music.play()
		preload("res://content/sounds/Music/Party Form [intro].ogg"):
			$Music.stream = preload("res://content/sounds/Music/Party Form [loop].ogg")
			$Music.play()
		_:
			pass
