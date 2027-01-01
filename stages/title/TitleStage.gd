extends Stage

var fastEntry: = false

func _ready():
	%BlackFade.show()
	var t: = create_tween()
	t.tween_property( %BlackFade, "modulate:a", 0, 1.2).set_delay(0.1)
	if GameWorld.has_savegame():
		%ContinueGameButton.show()
		%ContinueSeparator.show()
	else:
		%ContinueGameButton.hide()
		%ContinueSeparator.hide()

func build(data: Array):
	Data.apply("game.phase", CONST.PHASE_START)
	if data.size() > 0:
		fastEntry = data[0]

func beforeStart():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	find_child("VersionLabel").text = GameWorld.version

func _process(delta):

	$Camera2D.position = lerp($Camera2D.position, $Camera2D.get_local_mouse_position() * Vector2(0.15, 0.3) + Vector2(440, 270), delta * 1.5)

func _on_NewGameButton_pressed() -> void :
	var t: = create_tween()
	GameWorld.prepare_clean_data()
	Audio.sound("ui_start_sound")
	%MainMenu.hide()
	t.tween_property( %BlackFade, "modulate:a", 1, 1.0).set_delay(0.1)
	await create_tween().tween_interval(1.0).finished
	StageManager.startStage("stages/cinematic/cinematic")


func _on_OptionsButton_pressed() -> void :
	find_child("MainMenu").hide()
	Audio.sound("gui_title_options")
	var i = preload("res://gui/PopupInput.gd").new()
	i.blockAllKeys = true
	i.popup = preload("res://systems/options/OptionsPanel.tscn").instantiate()
	$Canvas.add_child(i.popup)
	i.popup.setFromOptions()
	i.integrate(self)
	i.connect("onStop", Callable(self, "optionsClosed").bind(i.popup))
	i.popup.connect("close", Callable(i, "desintegrate"))

func optionsClosed(popup):
	find_child("MainMenu").show()
	find_child("OptionsButton").grab_focus()



func _on_QuitButton_pressed() -> void :
	Audio.sound("gui_quit_confirm")
	get_tree().quit()

func _on_DiscordButton_pressed() -> void :
	Audio.sound("gui_select")
	OS.shell_open("https://discord.gg/AxYpX7AaFP")

func _on_ClosePatchNotesButton_pressed() -> void :
	Audio.sound("gui_select")
	find_child("PatchNotesPanel").visible = false
	find_child("WhatsNewButton").grab_focus()

func _on_CreditsButton_pressed():
	find_child("MainMenu").hide()
	Audio.sound("gui_title_credits")
	find_child("CreditsPanel").visible = true
	find_child("CreditsPanel").find_child("CancelButton").grab_focus()

	var i = preload("res://gui/PopupInput.gd").new()
	i.popup = find_child("CreditsPanel")
	i.integrate(self)
	i.connect("onStop", Callable(self, "_on_CloseCreditsButton_pressed"))

func _on_close_credits_pressed() -> void :
	find_child("MainMenu").show()
	Audio.sound("gui_select")
	find_child("CreditsPanel").visible = false
	find_child("CreditsButton").grab_focus()

func _on_continue_game_button_pressed():
	GameWorld.prepare_clean_data()
	await get_tree().physics_frame
	GameWorld.load_game()
	await get_tree().physics_frame
	await get_tree().physics_frame
	Audio.sound("ui_start_sound")
	%MainMenu.hide()
	var t: = create_tween()
	t.tween_property( %BlackFade, "modulate:a", 1, 1.0).set_delay(0.1)
	await create_tween().tween_interval(1.0).finished
	StageManager.startStage("stages/village/village")
