extends RigidBody2D

var target_height: = 0
var made_out: = CONST.BODY_HUMANOID

func _ready():
	$Sprite.frame_coords = Vector2(randi_range(0, 5), CONST.VFX[made_out].guts)
	apply_central_impulse(Vector2.UP.rotated(randf_range(-0.4, 0.4)) * randf_range(250, 450))
	apply_torque(randf_range(-12000, 12000))

func _physics_process(_delta):
	if not freeze and position.y >= target_height:
		freeze = true
		var t: = create_tween()
		t.tween_property(self, "modulate", Color(CONST.VFX[made_out].color, 0.0), 5.0).set_delay(3.0)
		t.tween_callback(queue_free)
