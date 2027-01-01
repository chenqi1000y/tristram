extends Node

var max_screenshake_range: = 800.0
var rumble_small: = 0.0
var rumble_big: = 0.0

@onready var camera = get_parent() as Camera2D
var amp_tween: Tween
var shake_tween: Tween
@onready var dur_timer: Timer = $Duration as Timer
@onready var freq_timer: Timer = $Frequency as Timer

var amplitude: = 0.0

func _ready():
	dur_timer.timeout.connect(_on_Duration_timeout)
	freq_timer.timeout.connect(_on_Frequency_timeout)
	Data.listen(self, "event.screenshake")

func gameDataChanged(property: String, old_value, new_value):
	match property:
		"event.screenshake":
			start(old_value[0], old_value[1], old_value[2])

func start(new_duration: = 0.2, new_frequency: = 15.0, new_amplitude: = 16.0) -> void :
	if Options.shakeIntensity <= 0.0:
		return
	var modded_amp: float = new_amplitude * Options.shakeIntensity

	if modded_amp > amplitude:
		amplitude = modded_amp
		if amp_tween:
			amp_tween.kill()
		amplitude = modded_amp
		amp_tween = create_tween()
		amp_tween.tween_property(self, "amplitude", 0, new_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

		dur_timer.wait_time = new_duration
		freq_timer.wait_time = 1 / float(new_frequency)

		dur_timer.start()
		freq_timer.start()

		_new_shake()


func _new_shake() -> void :
	var rand = Vector2(randf_range( - amplitude, amplitude), randf_range( - amplitude, amplitude))
	if shake_tween:
		shake_tween.kill()
	shake_tween = create_tween()
	shake_tween.tween_property(camera, "offset", rand, freq_timer.wait_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func stop_all_shakes():
	if shake_tween:
		shake_tween.kill()
	if amp_tween:
		amp_tween.kill()
	freq_timer.stop()
	dur_timer.stop()
	camera.offset = Vector2.ZERO
	camera.rotation = 0


func _reset() -> void :
	if shake_tween:
		shake_tween.kill()
	shake_tween = create_tween()
	shake_tween.tween_property(camera, "offset", Vector2.ZERO, freq_timer.wait_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _on_Duration_timeout() -> void :
	_reset()
	freq_timer.stop()


func _on_Frequency_timeout() -> void :
	_new_shake()
