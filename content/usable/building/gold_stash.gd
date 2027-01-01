extends Node2D

@export var stacks: Array[Node2D]

func _ready() -> void :
	Data.listen(self, "village.gold")
	var gold = Data.ofOr("village.gold", 0)
	$Usable / UsableHint.title = str(gold) + " Gold"
	set_stacks(gold)

func canFocusUse() -> bool:
	return true

func use():
	return true

func gameDataChanged(property: String, old_value, new_value):
	match property:
		"village.gold":
			$Usable / UsableHint.title = str(new_value) + " Gold"
			set_stacks(new_value)
			$Usable.updateFocus()

func set_stacks(value):
	for x in stacks.size():
		var st = stacks[x]
		if not st:
			continue
		var am = clamp(value - x * 60, 0, 60)

		st.reset_stack()
		st.set_value(am)
