extends Marker2D

var popup

func canFocusUse() -> bool:
	return popup == null

func use():
	if popup:
		return

	popup = preload("res://content/village/buildings/BuildingBoardPopup.tscn").instantiate()
	StageManager.currentStage.add_popup(popup)
	popup.connect("closed", on_popup_closed)

	return true

func on_popup_closed():
	popup = null
