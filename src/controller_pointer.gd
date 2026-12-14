extends Node

const CURSOR_SPEED: float = 340.0
const DEAD_ZONE: float = 0.2
const VIRTUAL_DEVICE: int = -8

var primary_held: bool = false

var _device: int = -1
var _stick: Vector2 = Vector2.ZERO
var _active: bool = false
var _position: Vector2
var _cursor: Polygon2D


func _ready() -> void:
	var overlay := CanvasLayer.new()
	overlay.layer = 100
	add_child(overlay)
	var outline := Polygon2D.new()
	outline.polygon = PackedVector2Array([
		Vector2(-1, -1), Vector2(-1, 14), Vector2(4, 10),
		Vector2(11, 10),
	])
	outline.color = Color.BLACK
	_cursor = outline
	overlay.add_child(_cursor)
	var fill := Polygon2D.new()
	fill.polygon = PackedVector2Array([
		Vector2.ZERO, Vector2(0, 11), Vector2(4, 8), Vector2(8, 8),
	])
	fill.color = Color.WHITE
	_cursor.add_child(fill)
	_cursor.hide()
	Input.joy_connection_changed.connect(_on_connection_changed)


func _process(delta: float) -> void:
	var strength := minf(_stick.length(), 1.0)
	if strength <= DEAD_ZONE:
		return
	_activate()
	var movement := _stick.normalized() * inverse_lerp(DEAD_ZONE, 1.0, strength)
	_move_pointer(_position + movement * CURSOR_SPEED * delta)


func _input(event: InputEvent) -> void:
	if event is InputEventMouse and event.device != VIRTUAL_DEVICE:
		if _active and primary_held:
			_set_primary(false)
		_active = false
		_cursor.hide()
		return
	if event is InputEventJoypadMotion:
		if event.axis not in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
			return
		if event.device != _device:
			if primary_held or absf(event.axis_value) <= DEAD_ZONE:
				return
			_select_device(event.device)
		if event.axis == JOY_AXIS_LEFT_X:
			_stick.x = event.axis_value
		else:
			_stick.y = event.axis_value
		return
	if event is not InputEventJoypadButton:
		return
	if primary_held and event.device != _device:
		return
	if event.button_index not in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X,
			JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_LEFT_SHOULDER,
			JOY_BUTTON_RIGHT_SHOULDER]:
		return

	_select_device(event.device)
	if not event.pressed and event.button_index != JOY_BUTTON_A:
		return
	_activate()
	match event.button_index:
		JOY_BUTTON_A:
			if event.pressed and get_tree().has_group(&"controller_story_dialogue"):
				var advance := InputEventAction.new()
				advance.action = &"ui_accept"
				advance.pressed = true
				get_viewport().push_input(advance, true)
			else:
				_set_primary(event.pressed)
		JOY_BUTTON_B:
			_click(MOUSE_BUTTON_RIGHT)
		JOY_BUTTON_X:
			var key := InputEventKey.new()
			key.device = VIRTUAL_DEVICE
			key.keycode = KEY_SPACE
			key.pressed = true
			get_viewport().push_input(key, true)
		JOY_BUTTON_DPAD_UP, JOY_BUTTON_LEFT_SHOULDER:
			_click(MOUSE_BUTTON_WHEEL_UP)
		JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_RIGHT_SHOULDER:
			_click(MOUSE_BUTTON_WHEEL_DOWN)
	get_viewport().set_input_as_handled()


func _select_device(device: int) -> void:
	if device != _device:
		_device = device
		_stick = Vector2.ZERO


func viewport_position(viewport: Viewport) -> Vector2:
	if _active and viewport == get_viewport():
		return _position
	return viewport.get_mouse_position()


func local_position(item: CanvasItem) -> Vector2:
	if not _active or item.get_viewport() != get_viewport():
		return item.get_local_mouse_position()
	return item.get_global_transform_with_canvas().affine_inverse() * _position


func global_position(item: CanvasItem) -> Vector2:
	if not _active or item.get_viewport() != get_viewport():
		return item.get_global_mouse_position()
	return item.get_global_transform() * local_position(item)


func _activate() -> void:
	if _active:
		return
	_active = true
	_cursor.show()
	var bounds := get_viewport().get_visible_rect()
	var mouse := get_viewport().get_mouse_position()
	_position = mouse if bounds.has_point(mouse) else bounds.get_center()
	_move_pointer(_position)


func _move_pointer(target: Vector2) -> void:
	var previous := _position
	var bounds := get_viewport().get_visible_rect()
	_position = target.clamp(bounds.position, bounds.end - Vector2.ONE)
	_cursor.position = _position
	var motion := InputEventMouseMotion.new()
	motion.relative = _position - previous
	_dispatch_mouse(motion)


func _set_primary(pressed: bool) -> void:
	if primary_held == pressed:
		return
	primary_held = pressed
	_send_mouse_button(MOUSE_BUTTON_LEFT, pressed)


func _click(button: MouseButton) -> void:
	_send_mouse_button(button, true)
	_send_mouse_button(button, false)


func _send_mouse_button(button: MouseButton, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = pressed
	_dispatch_mouse(event)


func _dispatch_mouse(event: InputEventMouse) -> void:
	event.device = VIRTUAL_DEVICE
	event.position = _position
	event.global_position = _position
	if primary_held:
		event.button_mask = MOUSE_BUTTON_MASK_LEFT
	get_viewport().push_input(event, true)


func _on_connection_changed(device: int, connected: bool) -> void:
	if device != _device or connected:
		return
	_set_primary(false)
	_select_device(-1)
	_active = false
	_cursor.hide()
