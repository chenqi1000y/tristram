extends CanvasLayer

signal fade_finished

var black_fade_tween: Tween

func _ready():
	var d: = create_tween()
	d.tween_callback(fade_in.bind(1.5)).set_delay(0.3)


func fade_in(duration: = 0.5):
	if black_fade_tween:
		black_fade_tween.kill()
	black_fade_tween = create_tween()
	black_fade_tween.tween_property($BlackFade, "modulate:a", 0.0, duration)
	black_fade_tween.tween_callback( func(): fade_finished.emit())

func fade_out(duration: = 0.5):
	if black_fade_tween:
		black_fade_tween.kill()
	black_fade_tween = create_tween()
	black_fade_tween.tween_property($BlackFade, "modulate:a", 1.0, duration)
	black_fade_tween.tween_callback( func(): fade_finished.emit())
