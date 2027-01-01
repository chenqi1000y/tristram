extends Node

signal update_graphic_settings

enum MouseLookMode{PUSH, PULL}

var fixedLocale: String

var masterVolume: float
var musicVolume: float
var ambienceVolume: float
var soundVolume: float

var fullscreen: = false
var borderless: = false
var vsync: = false
var targetfps: int
var fsr_enabled: = true
var render_scale: = 1.0
var graphics_quality = 2
var volumetric_fog: = true

var mouse_look_mode: = MouseLookMode.PUSH
var freelook_sensitivity: = 0.0015

var shakeIntensity: = 1.0

const optionsPath: = "user://options.txt"
const KEY_BINDINGS = "user://keybindings.cfg"

func init():
	loadOptions()

func setActionIcons(node):
	if node.name.begins_with("Action") and node.has_method("updateGlyph"):
		node.updateGlyph()
	for c in node.get_children():
		setActionIcons(c)

func saveOptions():

	updateAudioBusses()
	updateGraphicSettings()

	var save = FileAccess.open(optionsPath, FileAccess.WRITE)
	if FileAccess.get_open_error() == 0:
		var d = {
			"fullscreen": fullscreen, 
			"borderless": borderless, 
			"vsync": vsync, 
			"fsr_enabled": fsr_enabled, 
			"render_scale": render_scale, 
			"graphics_quality": graphics_quality, 
			"volumetric_fog": volumetric_fog, 
			"masterVolume": masterVolume, 
			"musicVolume": musicVolume, 
			"ambienceVolume": ambienceVolume, 
			"soundVolume": soundVolume, 
			"shakeIntensity": shakeIntensity, 
			"locale": TranslationServer.get_locale()
			}
		save.store_string(JSON.stringify(d))
		save.close()


func updateGraphicSettings():
	print(fullscreen)
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)


	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if (vsync) else DisplayServer.VSYNC_DISABLED)

	var positional_soft_shadow_filter_quality: = 3
	var directional_soft_shadow_filter_quality: = 4
	var ssao_quality: = 3
	var ssao_half_size: = false
	var ssil_quality: = 3
	var ssil_half_size: = false
	var directional_shadow_size: = 4096
	var screen_space_reflection_roughness_quality: = 2
	var glow_upscale_mode = 1

	match graphics_quality:
		0:
			positional_soft_shadow_filter_quality = 1
			directional_soft_shadow_filter_quality = 1
			ssao_quality = 1
			ssao_half_size = true
			ssil_quality = 1
			ssil_half_size = true
			directional_shadow_size = 1024
			screen_space_reflection_roughness_quality = 0
			glow_upscale_mode = 0
		1:
			positional_soft_shadow_filter_quality = 2
			directional_soft_shadow_filter_quality = 2
			ssao_quality = 1
			ssao_half_size = false
			ssil_quality = 1
			ssil_half_size = false
			directional_shadow_size = 2048
			screen_space_reflection_roughness_quality = 1
		3:
			positional_soft_shadow_filter_quality = 4
			directional_soft_shadow_filter_quality = 5
			ssao_quality = 4
			ssao_half_size = false
			ssil_quality = 4
			ssil_half_size = false
			directional_shadow_size = 4096
			screen_space_reflection_roughness_quality = 3

	RenderingServer.directional_soft_shadow_filter_set_quality(directional_soft_shadow_filter_quality)
	RenderingServer.directional_shadow_atlas_set_size(directional_shadow_size, false)
	RenderingServer.positional_soft_shadow_filter_set_quality(positional_soft_shadow_filter_quality)



	ProjectSettings.set_setting("rendering/environment/ssao/quality", ssao_quality)
	ProjectSettings.set_setting("rendering/environment/ssao/half_size", ssao_half_size)
	ProjectSettings.set_setting("rendering/environment/ssil/quality", ssil_quality)
	ProjectSettings.set_setting("rendering/environment/ssil/half_size", ssil_half_size)
	ProjectSettings.set_setting("rendering/environment/screen_space_reflection/roughness_quality", screen_space_reflection_roughness_quality)
	RenderingServer.environment_glow_set_use_bicubic_upscale(glow_upscale_mode)
	update_graphic_settings.emit()


func loadOptions():
	var save = FileAccess.open(optionsPath, FileAccess.READ)
	var options = {}
	if FileAccess.get_open_error() == OK:
		var i = save.get_as_text()
		var test_json_conv = JSON.new()
		test_json_conv.parse(i)
		options = test_json_conv.get_data()

	fullscreen = options.get("fullscreen", false)
	borderless = options.get("borderless", false)
	borderless = false
	vsync = options.get("vsync", true)
	fsr_enabled = options.get("fsr_enabled", true)
	render_scale = options.get("render_scale", 1.0)
	graphics_quality = options.get("graphics_quality", 2)
	volumetric_fog = options.get("volumetric_fog", true)
	masterVolume = options.get("masterVolume", 1.0)
	soundVolume = options.get("soundVolume", 1.0)
	ambienceVolume = options.get("ambienceVolume", 1.0)
	musicVolume = options.get("musicVolume", 0.9)
	shakeIntensity = options.get("shakeIntensity", 1.0)
	targetfps = options.get("targetfps", 250)
	Logger.info("setting target fps to " + str(targetfps))
	if OS.get_name() == "Web":
		Engine.max_fps = 60
	else:
		Engine.max_fps = targetfps

	updateAudioBusses()
	get_window().mode = Window.MODE_EXCLUSIVE_FULLSCREEN if fullscreen else Window.MODE_WINDOWED
	if OS.get_name() != "OSX":
		get_window().borderless = borderless
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)

	var locale: String
	if fixedLocale:
		locale = fixedLocale
	else:
		locale = options.get("locale", OS.get_locale())
	if locale != TranslationServer.get_locale():
		Logger.info("current locale is " + str(TranslationServer.get_locale()) + ", changing to " + locale)
		TranslationServer.set_locale(locale)
	else:
		Logger.info("leaving locale at " + locale)

func loadKeyBindings():
	var config = ConfigFile.new()
	var err = config.load(KEY_BINDINGS)
	if err:
		config.save(KEY_BINDINGS)
	else:
		for section in config.get_sections():
			for action_name in config.get_section_keys(section):
				InputMap.action_erase_events(action_name)
				var allBindings = config.get_value(section, action_name)
				for binding in allBindings:
					if binding and binding.find(":") != -1:
						var split = binding.split(":")
						var event: InputEvent
						match split[0]:
							"keyboard":
								event = InputEventKey.new()
								event.keycode = int(split[1])
							"gamepadbutton":
								event = InputEventJoypadButton.new()
								event.button_index = int(split[1])
							"gamepad":

								event = InputEventJoypadButton.new()
								event.button_index = int(split[1])
							"gamepadaxis":
								event = InputEventJoypadMotion.new()
								event.axis = int(split[1])
								event.axis_value = int(split[2])
						InputMap.action_add_event(action_name, event)

func updateAudioBusses():
	if masterVolume == 0:
		Audio.set_bus_volume(Audio.BUS_MASTER, -90)
	else:
		Audio.set_bus_volume(Audio.BUS_MASTER, (masterVolume * 30) - 30)
	if soundVolume == 0:
		Audio.set_bus_volume(Audio.BUS_SOUNDS, -90)
	else:
		Audio.set_bus_volume(Audio.BUS_SOUNDS, (soundVolume * 30) - 30)
	if musicVolume == 0:
		Audio.set_bus_volume(Audio.BUS_MUSIC, -90)
	else:
		Audio.set_bus_volume(Audio.BUS_MUSIC, (musicVolume * 30) - 30)
	if ambienceVolume == 0:
		Audio.set_bus_volume(Audio.BUS_AMBIENCE, -90)
	else:
		Audio.set_bus_volume(Audio.BUS_AMBIENCE, (ambienceVolume * 30) - 30)

func eventToKeyConfig(event: InputEvent):
	if event is InputEventKey:
		return "keyboard:" + str(event.keycode)
	elif event is InputEventJoypadButton:
		return "gamepadbutton:" + str(event.button_index)
	elif event is InputEventJoypadMotion:
		return "gamepadaxis:" + str(event.axis) + ":" + str(event.axis_value)

func remapInputEvent(from: String, to: String):
	Logger.info("remapping input action '" + from + "' to " + str(to))








	var config = ConfigFile.new()
	var err = config.load(KEY_BINDINGS)
	if err:
		return
	var hasChanges: = false
	for section in config.get_sections():
		for action_name in config.get_section_keys(section):
			if action_name == from:
				config.set_value(section, to, config.get_value(section, action_name))
				config.erase_section_key(section, from)
				hasChanges = true

	if hasChanges:
		config.save(Options.KEY_BINDINGS)
