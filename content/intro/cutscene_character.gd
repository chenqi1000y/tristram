extends Node2D

@export var class_id: = "demon"
@export var is_hero: = false
@export var random_walk_in_circle: = false
@export var random_walk_radius: = 5.0
@onready var orig_pos: = position

func _enter_tree():
	if not is_hero:
		var character: = Monster.new()
		character.init(class_id)

		$VisualCharacter.init(character, preload("res://content/monster/sprite_frames.tres"), false)
	else:
		var character: = GameWorld.create_random_hero()
		$VisualCharacter.init(character, preload("res://content/hero/visual/hero_frames.tres"), true)


func _ready():
	if random_walk_in_circle:
		walk_to_random()


func walk_to_random():
	var new_pos: Vector2 = orig_pos + HeroAction.random_inside_unit_circle(random_walk_radius)
	var t: = create_tween()
	t.tween_property(self, "position", new_pos, position.distance_to(new_pos) * 0.05)
	t.tween_callback(walk_to_random).set_delay(randf_range(1.5, 3.0))
