extends Marker2D
class_name VillageLocation

func _ready() -> void :
	var n = name.replace("loc_", "")
	if !n.is_empty():
		Data.locations[n] = position
