class_name DiscrepancyCheck
extends Node


signal checked(a: Clue, b: Clue)

@export var toggle_key: Key = KEY_SPACE
@export var hover_color: Color = Color(1.0, 1.0, 1.0, 0.6)
@export var selected_color: Color = Color(0.9, 0.2, 0.2, 1.0)
@export var tint_color: Color = Color(0.6, 1.0, 0.6, 0.15)
@export var tint_fade_duration: float = 0.15

var is_active: bool = false

var _enabled: bool = false
var _tint: ColorRect
var _tint_tween: Tween
var _desk_clues: Array[Clue] = []
var _selected: Clue
var _hovered: Clue
var _selected_rect: ReferenceRect
var _hover_rect: ReferenceRect


func set_enabled(enabled: bool) -> void:
	_enabled = enabled
	if not enabled:
		_set_active(false)


func set_desk_clues(clues: Array[Clue]) -> void:
	_desk_clues = clues


func _ready() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	_tint = ColorRect.new()
	_tint.color = tint_color
	_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tint.modulate.a = 0.0
	_tint.visible = false
	layer.add_child(_tint)
	_tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _exit_tree() -> void:
	if is_active:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _input(event: InputEvent) -> void:
	if not _enabled:
		return
	var key_event: InputEventKey = event as InputEventKey
	if key_event and key_event.pressed and not key_event.echo and key_event.keycode == toggle_key:
		if ControllerPointer.primary_held or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			return
		_set_active(not is_active)
		get_viewport().set_input_as_handled()
		return
	if not is_active:
		return

	if event is InputEventMouseMotion:
		_set_hovered(_find_clue_at(_get_canvas_mouse_position()))
		return
	var button_event: InputEventMouseButton = event as InputEventMouseButton
	if not button_event or button_event.button_index not in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		return
	get_viewport().set_input_as_handled()
	if not button_event.pressed:
		return
	match button_event.button_index:
		MOUSE_BUTTON_LEFT:
			_select(_find_clue_at(_get_canvas_mouse_position()))
		MOUSE_BUTTON_RIGHT:
			if _selected:
				_set_selected(null)
			else:
				_set_active(false)


func _set_active(active: bool) -> void:
	var was_active: bool = is_active
	is_active = active
	Input.set_default_cursor_shape(Input.CURSOR_HELP if active else Input.CURSOR_ARROW)
	if not active:
		_set_selected(null)
		_set_hovered(null)
	if active != was_active:
		_fade_tint(active)


func _fade_tint(fade_in: bool) -> void:
	if _tint_tween and _tint_tween.is_valid():
		_tint_tween.kill()
	_tint.visible = true
	_tint_tween = create_tween()
	_tint_tween.tween_property(_tint, "modulate:a", 1.0 if fade_in else 0.0, tint_fade_duration)
	if not fade_in:
		_tint_tween.tween_callback(_tint.hide)


func _select(clue: Clue) -> void:
	if not clue:
		return
	if not _selected:
		_set_selected(clue)
		return
	if clue.control == _selected.control:
		_set_selected(null)
		return
	var first: Clue = _selected
	_set_active(false)
	checked.emit(first, clue)


func _set_selected(clue: Clue) -> void:
	_selected = clue
	_selected_rect = _move_highlight(_selected_rect, clue, selected_color)


func _set_hovered(clue: Clue) -> void:
	if clue and _selected and clue.control == _selected.control:
		clue = null
	var hovered_control: Control = _hovered.control if _hovered else null
	if (clue.control if clue else null) == hovered_control and is_instance_valid(_hover_rect):
		return
	_hovered = clue
	_hover_rect = _move_highlight(_hover_rect, clue, hover_color)


func _move_highlight(rect: ReferenceRect, clue: Clue, color: Color) -> ReferenceRect:
	if is_instance_valid(rect):
		rect.queue_free()
	if not clue or not is_instance_valid(clue.control):
		return null
	var highlight: ReferenceRect = ReferenceRect.new()
	highlight.editor_only = false
	highlight.border_color = color
	highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clue.control.add_child(highlight)
	highlight.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return highlight


func _find_clue_at(point: Vector2) -> Clue:
	var item: DraggableItem = _find_item(get_viewport().gui_get_hovered_control())
	if item:
		for node: Node in item.find_children("*", "Control", true, false):
			var control: Control = node as Control
			if Clue.is_tagged(control) and _contains(control, point):
				return Clue.from_control(control)
		return null
	for clue in _desk_clues:
		if is_instance_valid(clue.control) and _contains(clue.control, point):
			return clue
	return null


func _get_canvas_mouse_position() -> Vector2:
	var viewport: Viewport = get_viewport()
	return viewport.get_canvas_transform().affine_inverse() * ControllerPointer.viewport_position(viewport)


func _contains(control: Control, point: Vector2) -> bool:
	return control.is_visible_in_tree() and control.get_global_rect().has_point(point)


func _find_item(control: Control) -> DraggableItem:
	var node: Node = control
	while node and node is not DraggableItem:
		node = node.get_parent()
	return node as DraggableItem
