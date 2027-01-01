extends Node

@export var devMode: = false
@export var version: = "."

var screenshotIndex = 0

func _ready():
	if OS.get_name() == "Web":
		Engine.max_fps = 60

	GameWorld.devMode = devMode
	GameWorld.version = "v" + str(version)

	var dir = DirAccess.open("../screenshots")
	if dir:
		dir.list_dir_begin()
		while true:
			var file = dir.get_next()
			if file == "":
				break
			if not file.begins_with("."):
				screenshotIndex += 1

	GameWorld.init()
	Options.init()

	if devMode:

		print("RUNNING IN DEV MODE")
		StageManager.startStage("stages/village/village")
	else:
		StageManager.startStage("stages/title/title")


func _process(delta):
	if Input.is_action_just_pressed("screenshot"):
		var image = get_viewport().get_texture().get_image()
		image.save_png("../screenshots/s_" + str(screenshotIndex) + ".png")
		screenshotIndex += 1

	if Input.is_action_just_pressed("toggle_dev_mode"):
		GameWorld.devMode = true

	if Input.is_action_just_pressed("photomode"):
		get_window().size = Vector2i(960, 540)
