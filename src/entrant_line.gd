class_name EntrantLine
extends Control

@export var placeholder_sprite: Texture2D
@export var queue_scale: float = 0.6
@export var queue_offset: Vector2 = Vector2.ZERO
@export var walk_up_delay: float = 0.5
@export var walk_up_duration: float = 1.0
@export var exit_duration: float = 0.9

var _waiting: Array[EntrantView] = []
var _current: EntrantView
var _exit_tween: Tween


func setup(entrants: Array[EntrantData]) -> void:
	for view in _waiting:
		view.queue_free()
	_waiting.clear()
	for entrant in entrants:
		var view := EntrantView.new()
		view.setup(entrant, placeholder_sprite)
		view.position = view.position_for_stand_point(_stand_point()) + queue_offset
		view.scale = Vector2.ONE * queue_scale
		_waiting.append(view)
	for i in range(_waiting.size() - 1, -1, -1):
		add_child(_waiting[i])


func walk_up_next() -> void:
	if _exit_tween and _exit_tween.is_valid() and _exit_tween.is_running():
		await _exit_tween.finished
	if _waiting.is_empty():
		return
	_current = _waiting.pop_front()
	await get_tree().create_timer(walk_up_delay).timeout
	var tween: Tween = _current.create_tween().set_parallel() \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(_current, "scale", Vector2.ONE, walk_up_duration)
	tween.tween_property(_current, "modulate", EntrantView.FULL_COLOR, walk_up_duration)
	tween.tween_property(_current, "position",
			_current.position_for_stand_point(_stand_point()), walk_up_duration)
	await tween.finished


func send_off_current() -> void:
	if _current == null:
		return
	var view: EntrantView = _current
	_current = null
	_exit_tween = view.create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	var off_screen_x: float = get_viewport_rect().size.x - global_position.x
	_exit_tween.tween_property(view, "position:x", off_screen_x, exit_duration)
	_exit_tween.tween_callback(view.queue_free)


func _stand_point() -> Vector2:
	return Vector2(size.x / 2.0, size.y)
