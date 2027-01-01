extends Node2D

var time: = 0.0
var bell_swing: = 0.0

func ring():
	bell_swing = 1.0
	time = 0.0


func _process(delta: float) -> void :
	if bell_swing <= 0.0:
		return
	time += delta * (14.0 + abs(1.0 - bell_swing) * 12.0)
	$Bell.rotation = sin(time) * 0.7 * bell_swing
	bell_swing = clamp(bell_swing - delta, 0.0, 1.0)
	$Bell / Line.rotation = - sin(time) * 0.7 * bell_swing

	for i in $Bell / Line.get_point_count():
		$Bell / Line.points[i].x = sin((float(i) * 0.6) + time * 0.5) * float(i) * bell_swing
