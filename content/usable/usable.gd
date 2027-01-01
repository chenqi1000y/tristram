extends Area2D

class_name Usable2D

@export_node_path()
var modulateOnFocus

@export_node_path()
var visibleOnFocus

var inFocusArea: bool
var focussed: = false
var modulationNode: Node
@export var usableHintNode: Node2D
var visibilityNode: Node









func _ready():
	if visibleOnFocus:
		visibilityNode = get_node(visibleOnFocus)
		visibilityNode.visible = false
		visibilityNode.material = preload("res://content/usable/highlight.gdshader")
	elif modulateOnFocus:
		modulationNode = get_node(modulateOnFocus)
	else:
		modulationNode = get_parent()

	get_parent().add_to_group("usables")
	get_parent().set_meta("usable", self)

func _input_event(viewport: Viewport, event: InputEvent, shape_idx: int) -> void :
	if !inFocusArea:
		return

	if shape_idx == 0:
		return

	if !(event is InputEventMouseButton):
		return

	if event.button_index == MOUSE_BUTTON_LEFT && event.pressed:
		use()

func updateFocus():
	if inFocusArea:
		if usableHintNode:
			usableHintNode.start_highlight()
		if visibilityNode:
			visibilityNode.visible = true
		else:
			modulationNode.modulate = Color.YELLOW
		focussed = true
	else:
		if usableHintNode:
			usableHintNode.stop_highlight()
		if visibilityNode:
			visibilityNode.visible = false
		else:
			modulationNode.modulate = Color.WHITE
		focussed = false

func unfocusUse():
	inFocusArea = false
	updateFocus()


func focusUse():
	inFocusArea = true
	updateFocus()

func canFocusUse() -> bool:
	var par = get_parent()
	if !par.has_method("canFocusUse"):
		return true
	return get_parent().canFocusUse()

func getTooltipNode() -> Node2D:
	if get_node_or_null("ToolTipPosition"):
		return $ToolTipPosition
	else:
		return self

func use() -> bool:
	if focussed:
		var par = get_parent()
		if !par.has_method("use"):
			Logger.error("Usable parent with no Use method: " + str(par.get_path()))
			return false

		var handled = par.use()
		if handled:
			updateFocus()
		return handled
	else:
		return false

func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void :
	if inFocusArea && event is InputEventMouseButton && event.button_index == 0:
		use()
