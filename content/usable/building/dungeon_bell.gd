extends Node2D

func canFocusUse() -> bool:
	return Data.ofOr("game.phase", "not_ready") == CONST.PHASE_START && len(GameWorld.heroes) > 0

func use():
	owner.ring()
	Data.apply("game.phase", CONST.PHASE_FORM_PARTY)
	$BellSound.play()
	return true


func _on_usable_hint_pressed_tooltip_button() -> void :
	use()
