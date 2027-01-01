extends Node2D

func _ready():
	for c in get_children():
		if c is GPUParticles2D:
			c.restart()
