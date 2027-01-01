extends Node2D

func attack():
	$AttackSound.play()

func miss():
	if $MissSound.stream:
		$MissSound.play()
	else:
		$AttackSound.play()

func evade():
	if $EvadeSound.stream:
		$EvadeSound.play()

func block():
	if $BlockSound.stream:
		$BlockSound.play()

func crit():
	var miss = find_child("CritSound")
	if miss:
		miss.play()
	else:
		$CritSound.play()

func die():
	$DieSound.play()


func flee():
	$FleeSound.play()

func approach():
	var s = find_child("ApproachSound")
	if s:
		s.play()
