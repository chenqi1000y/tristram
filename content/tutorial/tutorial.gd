extends PanelContainer

signal closed

func _ready() -> void :
	GameWorld.paused = true
	Audio.sound("ui_tutorial")

func _on_close_button_pressed() -> void :
	queue_free()
	GameWorld.paused = false
	closed.emit()

func open(tut_data: TutorialData):
	%tutorial_name.text = tut_data.title
	%tutorial_desc.text = tut_data.content
	$MarginContainer / VBoxContainer / tutorial_tex.texture = tut_data.texture
	await closed
