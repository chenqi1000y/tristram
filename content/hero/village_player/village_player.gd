extends Node2D

@export var speed: float = 10
@export var disable_controls: = false
@onready var nav: NavigationAgent2D = $NavigationAgent2D

var currentUsable: Usable2D = null
var currentUnusable: Usable2D = null

var active = true

func _ready() -> void :
	Data.listen(self, "game.phase")
	var c = Hero.new()
	c.character_class = "player"
	$VisualHero.init(c)

	if (GameWorld.last_player_village_pos != Vector2.ZERO):
		position = GameWorld.last_player_village_pos


func _process(delta: float) -> void :
	if !active or GameWorld.paused:
		return

	$VisualHero / Waterclip / Sprite / Glow.global_rotation = 0.0
	$VisualHero / Waterclip / Sprite / Glow.position.x = 8 if $VisualHero.get_orientation() == 1 else -6

	$Shadow.position.x = -2 * $VisualHero.get_orientation()

	var planned_move = Vector2.ZERO

	if Input.is_action_pressed("move_forward"):
		planned_move.y = -1
	if Input.is_action_pressed("move_back"):
		planned_move.y = 1
	if Input.is_action_pressed("move_right"):
		planned_move.x = 1
	if Input.is_action_pressed("move_left"):
		planned_move.x = -1

	if disable_controls:
		planned_move = Vector2.ZERO

	if planned_move.length_squared() > 0:
		var offset = planned_move * speed * delta * GameWorld.village_move_speed
		nav.target_position = position + offset
		position = nav.get_next_path_position()

	if currentUsable != null && !currentUsable.canFocusUse():
		currentUsable.unfocusUse()
		currentUsable = null

	if currentUnusable != null && currentUnusable.canFocusUse():
		switch_to_usable(currentUnusable)

func _input(event: InputEvent) -> void :
	if !active:
		return

	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			nav.target_position = get_global_mouse_position()

	if not disable_controls and event.is_action_pressed("use"):
		try_use()

func try_use():
	if currentUsable != null:
		currentUsable.use()

func _on_usable_area_entered(area: Area2D) -> void :
	var usable = area as Usable2D
	if !usable:
		return
	if usable.canFocusUse():
		switch_to_usable(usable)
	else:
		currentUnusable = usable

func switch_to_usable(usable):
	if currentUsable != null:
		currentUsable.unfocusUse()

	currentUsable = usable
	currentUnusable = null
	usable.focusUse()

func _on_usable_area_exited(area: Area2D) -> void :
	var usable = area as Usable2D
	if !usable:
		return
	if usable == currentUsable:
		currentUsable.unfocusUse()
		currentUsable = null
	if usable == currentUnusable:
		currentUnusable = null

func gameDataChanged(property: String, old_value, new_value):
	match property:
		"game.phase":
			match new_value:
				CONST.PHASE_ENTER_DUNGEON:
					GameWorld.last_player_village_pos = position
					active = false
				CONST.PHASE_RETURN_HOME:
					active = true
					pass
