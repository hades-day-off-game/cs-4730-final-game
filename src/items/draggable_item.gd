@abstract
class_name DraggableItem
extends Control


const FALL_GRAVITY: float = 1800.0
const DESK_LANDING_DECEL: float = 4800.0

@export var drop_sound: StringName = &"item_drop"

var texture: TextureRect
var texture_bit_map: BitMap
var is_on_desk: bool = false
var is_dragging: bool = false
var grab_uv: Vector2 = Vector2.ZERO
var velocity: float = 0.0


func _ready() -> void:
	set_process(false)
	for child in find_children("*", "Control", true, false):
		(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if is_dragging:
		_drag_to(_get_drag_point())
		return
	_fall_step(delta)


func _has_point(point: Vector2) -> bool:
	if not Rect2(Vector2.ZERO, texture.size).has_point(point):
		return false
	var pixel: Vector2i = Vector2i(point / texture.size * Vector2(texture_bit_map.get_size()))
	pixel = pixel.clamp(Vector2i.ZERO, texture_bit_map.get_size() - Vector2i.ONE)
	return texture_bit_map.get_bitv(pixel)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.is_pressed():
				_start_drag()
			elif is_dragging and event.is_released():
				_stop_drag()
			accept_event()
	elif event is InputEventMouseMotion and is_dragging:
		_drag_to(_get_drag_point())
		accept_event()


func _start_drag() -> void:
	_stop_falling()
	move_to_front()
	grab_uv = ControllerPointer.local_position(self) / size
	is_dragging = true
	set_process(true)
	_drag_to(_get_drag_point())


func _drag_to(point: Vector2) -> void:
	_set_on_desk(GameManager.is_on_desk(point))
	var position_bounds: Rect2 = _get_position_bounds()
	var item_size: Vector2 = get_global_rect().size
	global_position = (point - grab_uv * item_size).clamp(
			position_bounds.position, position_bounds.end)


func _get_position_bounds() -> Rect2:
	var bounds: Rect2 = GameManager.desk_bounds
	return Rect2(bounds.position - get_global_rect().size / 2.0, bounds.size)


func _get_drag_point() -> Vector2:
	var bounds: Rect2 = GameManager.desk_bounds
	return ControllerPointer.global_position(self).clamp(bounds.position, bounds.end)


func _stop_drag() -> void:
	is_dragging = false
	if not is_on_desk:
		_start_falling()
	else:
		set_process(false)
		_play_drop_sound()


func _set_on_desk(on_desk: bool) -> void:
	is_on_desk = on_desk


func _start_falling() -> void:
	velocity = 0.0
	set_process(true)


func _stop_falling() -> void:
	velocity = 0.0
	set_process(false)


func _fall_step(delta: float) -> void:
	if not is_on_desk:
		velocity += FALL_GRAVITY * delta
		global_position.y += velocity * delta
		if GameManager.is_on_desk(get_global_rect().get_center()):
			_land_on_desk()
		return
	velocity = maxf(velocity - DESK_LANDING_DECEL * delta, 0.0)
	global_position.y += velocity * delta
	var bottom: float = _get_position_bounds().end.y
	if global_position.y >= bottom:
		global_position.y = bottom
		velocity = 0.0
	if velocity <= 0.0:
		_stop_falling()


func _land_on_desk() -> void:
	var center_x: float = get_global_rect().get_center().x
	_set_on_desk(true)
	var position_bounds: Rect2 = _get_position_bounds()
	var item_width: float = get_global_rect().size.x
	global_position = Vector2(
			clampf(center_x - item_width / 2.0, position_bounds.position.x, position_bounds.end.x),
			GameManager.desk_y)
	_play_drop_sound()


func _play_drop_sound() -> void:
	if not drop_sound.is_empty():
		Audio.play(drop_sound)
