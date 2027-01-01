extends Node2D

class_name VisualCharacter

@export var walk_wiggle: = 1.0

@export var no_dust: = false
var character: Character
var oldPos: Vector2
var character_class: String
var walking: bool
var idling: = false
var skin_index: int
var is_hero: = false
var in_dungeon: = false
var fixed_direction: = false
@export var default_speed_scale: = 1.0

func init(character: Character, new_frames: SpriteFrames = null, is_hero: bool = true):

	self.is_hero = is_hero
	self.character_class = character.character_class
	self.character = character
	self.skin_index = character.skin_index
	if new_frames:
		%Sprite.frames = new_frames
	if not is_hero:
		%Sprite.offset.y = -21
	idle()
	if get_parent():
		oldPos = get_parent().position

func _process(delta: float) -> void :
	var move_delta = get_parent().position - oldPos

	if move_delta.length() > 0.05:
		if not walking:
			start_walking(true, default_speed_scale)
		elif not fixed_direction:
			%Sprite.flip_h = move_delta.x < 0
	else:
		stop_walking()

	if idling and not walking:
		%Sprite.material.set_shader_parameter("deformation", Vector2(-0.05, 0.0) * sin(oldPos.x * 5.0 + Time.get_ticks_msec() * (0.006 if in_dungeon else 0.003)))

	oldPos = get_parent().position

func idle():
	idling = true
	%Sprite.play(character_class + "_idle")
	%Sprite.frame = skin_index

func say(text: String):
	GameWorld.speechboxes.say(text, self)








func active(tween: Tween = null, delay: = 0.0):
	idling = false
	if not %Sprite.sprite_frames.get_animation_names().has(character_class + "_active"):
		return

	%Sprite.play(character_class + "_active")
	%Sprite.frame = skin_index
	if tween:
		tween.tween_callback(idle).set_delay(delay)

func lunge(dist: float, callback = null, speed: = 1.0) -> Tween:
	emit_dust()
	var t: = create_tween()
	var duration: float = abs(dist) * 0.01 * speed
	t.set_parallel().tween_property( %Sprite, "position:x", %Sprite.position.x + dist, duration * 0.5).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	t.tween_property( %Sprite.material, "shader_parameter/deformation", Vector2(-0.25, (-0.33 if %Sprite.flip_h else 0.33)), duration * 0.5).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	if callback:
		t.set_parallel(false).tween_callback(callback)
	t.set_parallel(false).tween_property( %Sprite, "position:x", %Sprite.position.x, duration).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN).set_delay(0.05)
	t.set_parallel().tween_property( %Sprite.material, "shader_parameter/deformation", Vector2(0.0, 0.0), duration).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	t.set_parallel(false)
	return t

var jump_tween: Tween
func jump(times: = 1) -> Tween:
	idling = false
	if jump_tween:
		jump_tween.kill()
	jump_tween = create_tween()
	for _i in times:
		emit_dust()
		jump_tween.tween_callback(play_jump_sound)
		jump_tween.set_parallel().tween_property( %Sprite.material, "shader_parameter/deformation", Vector2(0, -0.25), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		jump_tween.tween_property( %Sprite, "position:y", %Sprite.position.y - 20, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).set_delay(0.1)
		jump_tween.tween_property( %Sprite.material, "shader_parameter/deformation", Vector2(0.225, 0.0), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).set_delay(0.1)
		jump_tween.set_parallel(false).tween_property( %Sprite, "position:y", %Sprite.position.y, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		jump_tween.set_parallel().tween_property( %Sprite.material, "shader_parameter/deformation", Vector2(0, 0), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		if $Ripples.emitting:
			jump_tween.tween_callback(water_splash).set_delay(0.1)
		jump_tween.set_parallel(false).tween_interval(0.15)
		jump_tween.tween_callback( func(): idling = true)
	return jump_tween

func play_jump_sound():
	$jumpSound.play()

func cancel_jumps():
	if jump_tween:
		jump_tween.kill()
	jump_tween = create_tween()
	jump_tween.set_parallel().tween_property( %Sprite, "position:y", 45, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	jump_tween.tween_property( %Sprite.material, "shader_parameter/deformation", Vector2(0, 0), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	jump_tween.tween_callback( func(): idling = true)

var spa_wander_tween: Tween
func spa_wander(times: = 1) -> Tween:
	if spa_wander_tween:
		spa_wander_tween.kill()
	spa_wander_tween = create_tween()
	for _i in times:
		spa_wander_tween.tween_callback(water_splash)
		spa_wander_tween.tween_property(self, "position:x", position.x - 5, 1.5).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
		spa_wander_tween.tween_property(self, "position:x", position.x + 5, 3).set_delay(0.5).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
		spa_wander_tween.tween_property(self, "position:x", position.x, 1.5).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
		spa_wander_tween.set_parallel(false).tween_interval(randf_range(0.5, 3.0))
	return spa_wander_tween

func cancel_spa_wander():
	if spa_wander_tween:
		spa_wander_tween.kill()
	position.x = 0.0

func lie_down():
	var t: = create_tween()
	t.tween_property( %Sprite, "rotation", PI, 0.1)
	t.tween_property( %Sprite, "rotation", TAU, 0.1)

func got_hit(dist: int):
	modulate.r = 3.0
	modulate.g = 2.0
	modulate.b = 2.0
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.2)
	var t: = create_tween()
	t.tween_property( %Sprite, "position:x", %Sprite.position.x + dist, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property( %Sprite, "position:x", %Sprite.position.x, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func start_walking(start: = true, speed_scale: = 1.0):
	var t: = create_tween()
	t.set_speed_scale(speed_scale)
	if start:
		walking = true
		t.tween_interval(randf_range(0.0, 0.2))
		t.set_speed_scale(randf_range(0.9, 1.1))
		t.tween_property( %Sprite, "rotation", 0.15, 0.01).set_trans(Tween.TRANS_QUAD)
		t.tween_callback(start_walking.bind(false, speed_scale))
	elif walking:
		emit_dust(0.4)
		var target_rotation: float = - sign( %Sprite.rotation) * 0.15 * walk_wiggle
		t.set_parallel().tween_property( %Sprite, "rotation", target_rotation, 0.2).set_trans(Tween.TRANS_QUAD)
		t.tween_property( %Sprite.material, "shader_parameter/deformation", Vector2(0.0, target_rotation * 0.8 * walk_wiggle), 0.2).set_trans(Tween.TRANS_QUAD)
		t.tween_callback(start_walking.bind(false, speed_scale)).set_delay(0.2)
	else:
		t.set_parallel().tween_property( %Sprite, "rotation", 0, 0.15).set_trans(Tween.TRANS_QUAD)
		t.tween_property( %Sprite.material, "shader_parameter/deformation", Vector2(0.0, 0.0), 0.15).set_trans(Tween.TRANS_QUAD)

func emit_dust(amount: = 1.0):
	if no_dust:
		return
	var dust
	if is_hero and [CONST.PHASE_START, CONST.PHASE_ENTER_DUNGEON, CONST.PHASE_FORM_PARTY].has(Data.ofOr("game.phase", CONST.PHASE_START)):
		dust = preload("res://content/combat/effects/Dust.tscn").instantiate()
	else:
		dust = preload("res://content/combat/effects/DustBig.tscn").instantiate()
	dust.amount_ratio = amount
	get_parent().add_child(dust)


func stop_walking():
	if not walking:
		return
	walking = false
	var t: = create_tween()
	t.tween_property( %Sprite.material, "shader_parameter/deformation", Vector2(0.0, 0.0), 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func die():
	idling = false
	var t: = create_tween()
	t.tween_property( %Sprite, "rotation", - PI * 0.5, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	%Sprite.self_modulate.r *= 0.8
	%Sprite.self_modulate.g *= 0.5
	%Sprite.self_modulate.b *= 0.5
	set_process(false)

func crumble():
	idling = false
	var t: = create_tween()
	var target_alpha = 1.0 if is_hero else 0.0
	t.tween_property( %Sprite, "modulate", Color(0.4, 0.4, 0.4, target_alpha), 0.1).set_trans(Tween.TRANS_LINEAR)
	t.parallel().tween_property(self, "scale:y", 0.5, 0.1)
	t.parallel().tween_property(self, "position:y", position.y + 5, 0.1)
	t.tween_property(self, "z_index", -1, 0.01)

func get_orientation() -> float:
	return -1.0 if %Sprite.flip_h else 1.0

func water_splash():
	if $Ripples.emitting:
		$Splash.amount_ratio = randf_range(0.5, 1.0)
		$Splash.restart()
		$SplashSound.play()

func set_in_water(in_water: bool):
	if in_water:
		%Sprite.play(character_class + "_spa")
		%Sprite.frame = skin_index
		$Waterclip.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
		$Waterclip.self_modulate.a = 1.0
		$Ripples.emitting = true
	else:
		%Sprite.play(character_class + "_idle")
		$Waterclip.clip_children = CanvasItem.CLIP_CHILDREN_DISABLED
		$Waterclip.self_modulate.a = 0.0
		$Ripples.emitting = false
