extends Node2D

@onready
var village = get_tree().get_first_node_in_group("village")
var entering_dungeon: = false

func canFocusUse() -> bool:
	return Data.ofOr("game.phase", "not_ready") == CONST.PHASE_FORM_PARTY && village.ready_to_enter_dungeon && not entering_dungeon

const TUT_04_THE_DUNGEON = preload("res://content/tutorial/tut_04_the_dungeon.tres")
func use():
	entering_dungeon = true
	await_tutorial()
	Audio.stopMusic()
	return true

func await_tutorial():
	await VillageStage.open_tutorial_first_time(TUT_04_THE_DUNGEON)
	village.player_confirmed_dungeon_enter.emit()
	$Usable / enterSound.play()


func _on_usable_hint_pressed_tooltip_button() -> void :
	use()
