extends MarginContainer

func _ready() -> void :
	StageManager.currentStage.handle_game_speed(GameWorld.game_speed)

func _process(delta: float) -> void :
	%ButtonSpeed1.button_pressed = GameWorld.game_speed == 1
	%ButtonSpeed2.button_pressed = GameWorld.game_speed == 2
	%ButtonSpeed3.button_pressed = GameWorld.game_speed == 3

	if Input.is_action_just_pressed("speed_1"):
		GameWorld.set_game_speed(1)
	if Input.is_action_just_pressed("speed_2"):
		GameWorld.set_game_speed(2)
	if Input.is_action_just_pressed("speed_3"):
		GameWorld.set_game_speed(3)

func _on_button_speed_1_pressed() -> void :
	GameWorld.set_game_speed(1)

func _on_button_speed_2_pressed() -> void :
	GameWorld.set_game_speed(2)

func _on_button_speed_3_pressed() -> void :
	GameWorld.set_game_speed(3)

func _on_button_options_pressed() -> void :
	StageManager.currentStage.open_pause_menu()
