extends PanelContainer

var containers: = []

var left = 0
var all_parties_finished: = false

signal party_finished

func init():
	%TitleLabel.text = "Expedition Summary Year " + str(Data.ofOr("game.day", 1) - 1)

	for n in %Parties.get_children():
		n.queue_free()

	for i in GameWorld.expedition_tracker.parties.size():
		var party = GameWorld.expedition_tracker.parties[i]
		var party_container: = preload("res://content/hero/expedition/PartyContainer.tscn").instantiate()
		%Parties.add_child(party_container)
		containers.append(party_container)
		party_container.set_level(GameWorld.expedition_tracker.parties_level[i])
		for character in party:
			party_container.add_hero(character)
	start_tween()

func _ready():
	GameWorld.paused = true
	$InitSound.play()

func start_tween():
	await HeroActionUtils.wait_time(1, self)

	for i in GameWorld.expedition_tracker.parties.size():
		var party: Array = GameWorld.expedition_tracker.parties[i]
		left = len(party)
		var all_died: = true
		for character in party:
			if character.health > 0:
				all_died = false
			var s = containers[i].play_seq(character)
			s.finished.connect(notify_finished)
		await party_finished
		if all_died:
			$GroupDiedSound.play()
		else:
			$GroupDoneSound.play()
		await HeroActionUtils.wait_time(0.5, self)

	all_parties_finished = true

func notify_finished():
	left -= 1
	if left <= 0:
		party_finished.emit()


func _on_close_button_pressed() -> void :
	queue_free()
	if all_parties_finished:
		Audio.sound("ui_popup_close")
	else:
		$SkipScoreSound.play()
	GameWorld.paused = false

	var won_count = Data.ofOr("game.won", 0)
	if won_count >= 1 and won_count < 10:
		Data.apply("game.won", 10)
		GameWorld.expedition_tracker = null
		StageManager.startStage("stages/outro/outro")
