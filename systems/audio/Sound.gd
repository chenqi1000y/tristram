extends AudioStreamPlayer

@export_range(0, 6, 0.1) var randomVolume: = 3.0
@export_range(0.0, 1.0, 0.01) var randomPitch: = 0.1
@export var maxAudibleDistance: = 0.0
@export var minAudibleDistance: = 0.0
@export var fadeInTime: = 0.0
@export var fadeOutTime: = 0.0
@export var streams: Array[AudioStream]
@export var removeAfterPlaying: = false
@export var loop: = false

var basePitch: float
var baseVolume: float
var fadeVolume: float = 0
var additionalVolume: float = 0
var additionalPitch: float = 0
var initialized: = false
var shouldPlay: = false
var attenuate: = false
var FadeTween: Tween
var simulatedPosition: Vector2 = Vector2.INF

func _ready():
	if not initialized:
		baseVolume = volume_db
		basePitch = pitch_scale
		initialized = true
		if maxAudibleDistance == 0:

			set_process(false)
			attenuate = false
		else:
			attenuate = true

		if fadeInTime > 0.0 or fadeOutTime > 0.0:
			FadeTween = create_tween()
	if autoplay:
		sound()

func sound(from_position: float = 0.0):
	var goalVolume = baseVolume + additionalVolume

	updatePitch()


	if randomVolume > 0.0:
		goalVolume += - randomVolume + 2 * randomVolume * randf()


	if streams.size() > 0:
		stream = streams[randi() % streams.size()]


	if fadeInTime > 0.0 and not shouldPlay:
		FadeTween.stop_all()
		FadeTween.remove_all()
		if attenuate:
			fadeVolume = -50
			FadeTween.interpolate_property(self, "fadeVolume", -50, goalVolume, fadeInTime)
		else:
			volume_db = -50
			FadeTween.interpolate_property(self, "volume_db", -50, goalVolume, fadeInTime)
		FadeTween.start()
	else:
		volume_db = goalVolume

	if not attenuate:

		super.play(from_position)

	shouldPlay = true
	for c in get_children():
		if c is AudioStreamPlayer:
			c.sound()

func updatePitch():
	if randomPitch > 0.0:
		pitch_scale = basePitch + additionalPitch + - randomPitch + 2 * randomPitch * randf()
	else:
		pitch_scale = basePitch + additionalPitch

func updateVolume() -> float:
	if attenuate:
		var attenuation = getAttenuation()
		volume_db = baseVolume - 30 * (attenuation) + fadeVolume + additionalVolume
		return attenuation
	else:
		volume_db = baseVolume + fadeVolume + additionalVolume
		if randomVolume > 0.0:
			volume_db += - randomVolume + 2 * randomVolume * randf()
		return 0.0


func _process(delta):
	if not shouldPlay:
		return

	var attenuation = updateVolume()

	if attenuation == 0 and playing:
		super.stop()
		super.seek(-1)
		return
	elif attenuation > 0 and not playing and shouldPlay:
		super.play()


func getAttenuation() -> float:
	var pos: Vector2
	if simulatedPosition == Vector2.INF:
		var parentNode2D = get_parent()
		for _i in 5:
			if parentNode2D is Node2D:
				break
			else:
				parentNode2D = parentNode2D.get_parent()
		pos = parentNode2D.global_position
	else:
		pos = simulatedPosition


	return 0.0

func end(noFade: = false):
	if fadeOutTime == 0.0 or noFade:
		super.stop()
		super.seek(-1)
		if removeAfterPlaying:
			queue_free()
	else:
		FadeTween.stop_all()
		FadeTween.remove_all()
		if attenuate:
			fadeVolume = -50
			FadeTween.interpolate_property(self, "fadeVolume", fadeVolume, -50, fadeOutTime)
		else:
			FadeTween.interpolate_property(self, "volume_db", volume_db, -50, fadeOutTime)
		FadeTween.interpolate_callback(self, fadeOutTime, "stop", true)
		FadeTween.start()
	shouldPlay = false

	for c in get_children():
		if c is AudioStreamPlayer:
			c.stop()

func _on_Sound_finished():
	if removeAfterPlaying:
		queue_free()
		shouldPlay = false
	elif not loop:
		shouldPlay = false
	else:
		updatePitch()

func playDelayed(delay: float):
	if delay > 0.0:
		var timer = Timer.new()
		timer.wait_time = delay
		add_child(timer)
		timer.start()
		timer.connect("timeout", Callable(self, "play"))
		timer.connect("timeout", Callable(timer, "queue_free"))
	else:
		sound()

func setSimulatedPosition(pos: Vector2):
	simulatedPosition = pos
	for c in get_children():
		if c is AudioStreamPlayer:
			c.setSimulatedPosition(pos)

func setAdditionalPitch(p: float):
	if p == additionalPitch:
		return

	additionalPitch = p
	updatePitch()

func setAdditionalVolume(v: float):
	if v == additionalVolume:
		return

	additionalVolume = v
	updateVolume()
	for c in get_children():
		if c is AudioStreamPlayer:
			c.setAdditionalVolume(v)
