extends TextureRect

@export var fadeDuration = 2.5
@export var fadeAmount = 0.0

var targetPosition = Vector2(0.0, 0.0)

var aspect = float(1.0)
var tiling = Vector2(1.0, 1.0)
var offset = Vector2(0.0, 0.0)
var hypotenuse = float(1.0)

func _ready():
	_calculateAspect()
	_calculateOffset()
	_calculateHypotenuse()
	Data.listen(self, "event.circle_fade_out")
	await create_tween().tween_interval(0.5).finished
	set_process(false)

func _process(delta):
	_setShaderParameters()

func gameDataChanged(property: String, old_value, new_value):
	match property:
		"event.circle_fade_out":
			targetPosition = get_tree().get_first_node_in_group("circle-fade-goal").get_global_transform_with_canvas().origin
			targetPosition = _getNormalizedScreenPosition(targetPosition)
			_fadeOut()

func _getNormalizedScreenPosition(screenPos):
	screenPos.x /= get_window().size.x
	screenPos.y /= get_window().size.y
	return screenPos

func _fadeOut():
	_calculateAspect()
	_calculateOffset()
	_calculateHypotenuse()
	var tween: = create_tween()
	tween.tween_callback(set_process.bind(true))
	tween.tween_property(self, "fadeAmount", 1, fadeDuration).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC).from(0)
	tween.tween_callback(set_process.bind(false))

func _fadeIn():
	var tween: = create_tween()
	tween.tween_callback(set_process.bind(true))
	tween.tween_property(self, "fadeAmount", 0, fadeDuration)
	tween.tween_callback(_fadeIn).set_delay(0.1)

func _calculateAspect():
	var wsize = get_window().size
	if (wsize.x > wsize.y):
		aspect = wsize.x / wsize.y
		tiling.x = aspect
		tiling.y = 1
	else:
		aspect = wsize.y / wsize.x
		tiling.y = aspect
		tiling.x = 1
	pass

func _calculateOffset():
	offset = targetPosition

	if (get_window().size.x > get_window().size.y):
		offset.x *= aspect
	else:
		offset.y *= aspect

	pass

func _calculateHypotenuse():
	var x = offset.x
	var y = offset.y

	var screenCenterNormalized = Vector2(0.5, 0.5)
	if (get_window().size.x > get_window().size.y):
		screenCenterNormalized.x *= aspect
	else:
		screenCenterNormalized.y *= aspect


	if (x < screenCenterNormalized.x):
		x = screenCenterNormalized.x * 2 - x

	if (y < screenCenterNormalized.y):
		y = screenCenterNormalized.y * 2 - y

	hypotenuse = sqrt(x * x + y * y)

func _setShaderParameters():
	material.set_shader_parameter("fadeAmount", fadeAmount)
	material.set_shader_parameter("hypotenuse", hypotenuse)
	material.set_shader_parameter("offset", offset)
	material.set_shader_parameter("tiling", tiling)
