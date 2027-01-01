extends CenterContainer

@warning_ignore("unused_signal")
signal close

var fullscreen: = false
var render_scale: = 1.0

var stretchmode: int

var readied: = false

func setFromOptions():
	find_child("MasterVolumeSlider").value = Options.masterVolume
	find_child("SoundVolumeSlider").value = Options.soundVolume
	find_child("AmbienceVolumeSlider").value = Options.ambienceVolume
	find_child("MusicVolumeSlider").value = Options.musicVolume

	fullscreen = Options.fullscreen
	if fullscreen:
		%ButtonFullscreen.button_pressed = true
		%ButtonWindowed.button_pressed = false
	else:
		%ButtonFullscreen.button_pressed = false
		%ButtonWindowed.button_pressed = true

	%ButtonVsync.button_pressed = Options.vsync

	find_child("ShakeIntensitySlider").value = Options.shakeIntensity
	readied = true

func _ready():
	GameWorld.paused = true
	setFromOptions()

func _on_ButtonApply_pressed() -> void :
	GameWorld.paused = false
	Options.fullscreen = %ButtonFullscreen.button_pressed
	Options.vsync = %ButtonVsync.button_pressed
	Options.masterVolume = find_child("MasterVolumeSlider").value
	Options.soundVolume = find_child("SoundVolumeSlider").value
	Options.ambienceVolume = find_child("AmbienceVolumeSlider").value
	Options.musicVolume = find_child("MusicVolumeSlider").value
	Options.shakeIntensity = find_child("ShakeIntensitySlider").value

	Options.saveOptions()
	Audio.sound("gui_select")
	emit_signal("close")
	queue_free()

func _on_ButtonCancel_pressed() -> void :
	GameWorld.paused = false
	Options.updateAudioBusses()
	Audio.sound("gui_select")
	queue_free()

func _on_MasterVolumeSlider_value_changed(value: float) -> void :
	if readied:
		Audio.sound("gui_slider")
	find_child("MasterVolumeLabel").text = "%.0f" % (10 * value)
	if value == 0:
		Audio.set_bus_volume(Audio.BUS_MASTER, -90)
	else:
		Audio.set_bus_volume(Audio.BUS_MASTER, (value * 24) - 24)

func _on_ShakeIntensitySlider_value_changed(value: float) -> void :
	find_child("ShakeIntensityLabel").text = "%0.f%%" % (100 * value)

func _on_MusicVolumeSlider_value_changed(value: float) -> void :
	if readied:
		Audio.sound("gui_slider")
	find_child("MusicVolumeLabel").text = "%.0f" % (10 * value)
	if value == 0:
		Audio.set_bus_volume(Audio.BUS_MUSIC, -90)
	else:
		Audio.set_bus_volume(Audio.BUS_MUSIC, (value * 24) - 24)

func _on_SoundVolumeSlider_value_changed(value: float) -> void :
	if readied:
		Audio.sound("gui_slider")
	find_child("SoundVolumeLabel").text = "%.0f" % (10 * value)
	if value == 0:
		Audio.set_bus_volume(Audio.BUS_SOUNDS, -90)
	else:
		Audio.set_bus_volume(Audio.BUS_SOUNDS, (value * 24) - 24)

	if readied:
		$SoundExample.play()

func _on_AmbienceVolumeSlider_value_changed(value):
	if readied:
		Audio.sound("gui_slider")
	find_child("AmbienceVolumeLabel").text = "%.0f" % (10 * value)
	if value == 0:
		Audio.set_bus_volume(Audio.BUS_AMBIENCE, -90)
	else:
		Audio.set_bus_volume(Audio.BUS_AMBIENCE, (value * 24) - 24)

func toggleButtonSound(button_pressed):
	Audio.sound("gui_toggle")

func playButtonSound():
	Audio.sound("gui_select")


func _on_button_fullscreen_pressed():
	%ButtonWindowed.button_pressed = false


func _on_button_windowed_pressed():
	%ButtonFullscreen.button_pressed = false
