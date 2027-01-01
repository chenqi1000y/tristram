extends Node2D
class_name VillageHero

@export var speed: float = 10

@onready var visual: VisualCharacter = $visual
@onready var nav: NavigationAgent2D = $NavigationAgent2D

signal target_reached

var actions: HeroActionManager = null
var data: Hero
var lock_in_place = false
var hurry_stage = 1.0
var activity_override = null

func set_data(hero: Hero):
	data = hero
	actions = HeroActionManager.new()
	actions.setup(self)

func on_target_reached():
	target_reached.emit()

func _ready() -> void :
	visual.character = data
	visual.init(data)

func get_current_activity():
	if activity_override:
		return activity_override

	if actions.has_action():
		return actions.currentAction.get_description()
	return ""

func _process(delta: float) -> void :
	if GameWorld.paused:
		return

	if !lock_in_place:
		process_move(delta)

func process_move(delta: float):
	var nexp = nav.get_next_path_position()
	var offset: Vector2 = nexp - position

	var offset_length = offset.length()
	if offset_length > 1.0:
		var move: Vector2 = offset.normalized() * speed * hurry_stage * delta * GameWorld.village_move_speed
		position = position + move.limit_length(offset_length)
	else:
		position = nexp

	var final_target = nav.get_final_position()
	if is_equal_approx((final_target - position).length_squared(), 0):
		on_target_reached()

func play_bark():
	match data.character_class:
		"tank":
			$barkTank.play()
		"captain":
			$barkCaptain.play()
		"ranger":
			$barkRanger.play()
		"barbarian":
			$barkBarbarian.play()
		"mage":
			$barkMage.play()
		"healer":
			$barkHealer.play()
		_:
			$barkSound.play()

func play_spa_sfx():
	$sfxHotsprint.play()

func say(text):
	visual.say(text)

func show_attack():
	$visual.active()

func idle():
	$visual.idle()

func set_in_water(in_water: bool):
	$Shadow.visible = !in_water
	$visual.set_in_water(in_water)
