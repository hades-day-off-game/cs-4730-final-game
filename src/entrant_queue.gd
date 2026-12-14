class_name EntrantQueue
extends Control


signal entrant_arrived(entrant: Entrant)
signal entrant_left(entrant: Entrant)

@export_group("Front")
@export var front_position: Vector2 = Vector2(320, 150)
@export var front_scale: float = 1.0

@export_group("Waiting line")
@export var back_scale: float = 0.6
@export var stack_scale_step: float = 0.03

@export_group("Walk")
@export var walk_duration: float = 1.5
@export var walk_up_delay: float = 1.0
@export var step_count: int = 4
@export var bob_height: float = 6.0
@export var shuffle_duration: float = 0.4

@export_group("Exit")
@export var back_up_scale: float = 0.90
@export var back_up_duration: float = 0.45
@export var back_up_step_count: int = 1
@export var exit_duration: float = 1.5
@export var exit_step_count: int = 4

var _entrants_queue: Array[Entrant] = []
var _current_entrant: Entrant
var _walk_tween: Tween
var _leaving_entrant: Entrant


func setup_queue(entrants_data: Array[EntrantData]) -> void:
	if _walk_tween:
		_walk_tween.kill()
		_walk_tween = null
	if _current_entrant:
		_current_entrant.queue_free()
		_current_entrant = null
	for entrant in _entrants_queue:
		entrant.queue_free()
	_entrants_queue.clear()
	
	for data in entrants_data:
		var entrant: Entrant = Entrant.new()
		entrant.apply_entrant_data(data)
		_entrants_queue.append(entrant)
	
	for i in range(_entrants_queue.size() - 1, -1, -1):
		var entrant: Entrant = _entrants_queue[i]
		add_child(entrant)
		entrant.set_base_position(front_position)
		entrant.scale = Vector2.ONE * _get_slot_scale(i)


func place_front_at(top_left: Vector2) -> void:
	if _entrants_queue.is_empty():
		return
	front_position = top_left + _entrants_queue.front().pivot_offset
	for entrant in _entrants_queue:
		entrant.set_base_position(front_position)


func get_current_entrant() -> Entrant:
	return _current_entrant


func has_waiting_entrants() -> bool:
	return not _entrants_queue.is_empty()


func call_next_entrant() -> void:
	if _entrants_queue.is_empty():
		push_error("EntrantQueue: call_next_entrant() with no one waiting.")
		return

	var previous_entrant: Entrant = _current_entrant
	_current_entrant = _entrants_queue.pop_front()
	_walk_to_front(_current_entrant, walk_up_delay if previous_entrant else 0.0)
	_shuffle_line_forward()
	if previous_entrant:
		_dismiss(previous_entrant)


func dismiss_current_entrant() -> void:
	if not _current_entrant:
		push_error("EntrantQueue: dismiss_current_entrant() with no current entrant.")
		return
	
	_dismiss(_current_entrant)
	_current_entrant = null


func _walk_to_front(entrant: Entrant, delay: float = 0.0) -> void:
	var from_position: Vector2 = entrant.get_base_position()
	var from_scale: float = entrant.scale.x
	var to_position: Vector2 = front_position
	
	move_child(entrant, -1)
	
	_walk_tween = create_tween()
	if delay > 0.0:
		_walk_tween.tween_interval(delay)
	_walk_tween.tween_method(
		_update_walk.bind(entrant, from_position, to_position, from_scale),
		0.0, 1.0, walk_duration
	)
	_walk_tween.finished.connect(_on_walk_up_finished)


func _update_walk(
	t: float, entrant: Entrant, from_position: Vector2, to_position: Vector2, from_scale: float
) -> void:
	var approach: float = ease(t, -1.6)
	var bob: float = _get_bob(t, step_count)
	var light: float = ease(t, 2.0)
	
	entrant.set_base_position(from_position.lerp(to_position, approach) + Vector2(0, bob))
	entrant.scale = Vector2.ONE * lerpf(from_scale, front_scale, approach)
	entrant.modulate = Entrant.SILHOUETTE_COLOR.lerp(Entrant.FULL_COLOR, light)


func _shuffle_line_forward() -> void:
	for i in _entrants_queue.size():
		var entrant: Entrant = _entrants_queue[i]
		var tween: Tween = entrant.create_tween().set_parallel()
		tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(
			entrant, "position", front_position - entrant.pivot_offset, shuffle_duration
		)
		tween.tween_property(entrant, "scale", Vector2.ONE * _get_slot_scale(i), shuffle_duration)


func _dismiss(entrant: Entrant) -> void:
	move_child(entrant, -1)
	_leaving_entrant = entrant
	
	var from_position: Vector2 = entrant.get_base_position()
	var from_scale: float = entrant.scale.x
	var backed_up_scale: float = from_scale * back_up_scale
	
	var viewport_right: float = (
		get_global_transform().affine_inverse() * Vector2(get_viewport_rect().size.x, 0)
	).x
	var half_width: float = entrant.size.x * backed_up_scale / 2.0
	var to_position := Vector2(viewport_right + half_width, from_position.y)
	
	var tween: Tween = entrant.create_tween()
	tween.tween_method(
		_update_back_up.bind(entrant, from_position, from_scale, backed_up_scale),
		0.0, 1.0, back_up_duration
	)
	tween.tween_method(
		_update_exit.bind(entrant, from_position, to_position), 0.0, 1.0, exit_duration
	)
	tween.tween_callback(_on_entrant_left.bind(entrant))


func _update_back_up(
	t: float, entrant: Entrant, base_position: Vector2, from_scale: float, to_scale: float
) -> void:
	var retreat: float = ease(t, -1.6)
	var bob: float = _get_bob(t, back_up_step_count)
	
	entrant.set_base_position(base_position + Vector2(0, bob))
	entrant.scale = Vector2.ONE * lerpf(from_scale, to_scale, retreat)


func _update_exit(t: float, entrant: Entrant, from_position: Vector2, to_position: Vector2) -> void:
	var travel: float = ease(t, 1.6)
	var bob: float = _get_bob(t, exit_step_count)
	var shadow: float = ease(t, 0.5)
	
	entrant.set_base_position(from_position.lerp(to_position, travel) + Vector2(0, bob))
	entrant.modulate = Entrant.FULL_COLOR.lerp(Entrant.SILHOUETTE_COLOR, shadow)


func _on_walk_up_finished() -> void:
	_walk_tween = null
	_try_emit_arrived()


func _on_entrant_left(entrant: Entrant) -> void:
	entrant.queue_free()
	_leaving_entrant = null
	entrant_left.emit(entrant)
	_try_emit_arrived()


func _try_emit_arrived() -> void:
	if _current_entrant and _walk_tween == null and _leaving_entrant == null:
		entrant_arrived.emit(_current_entrant)


func _get_bob(t: float, steps: int) -> float:
	return absf(sin(t * PI * steps)) * bob_height


func _get_slot_scale(index: int) -> float:
	return maxf(back_scale - stack_scale_step * index, 0.05)
