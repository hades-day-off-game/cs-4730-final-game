class_name IntakeItemTray
extends Control


signal all_items_returned

@export var spread_x: float = 20.0

@export_group("Lift")
@export var lift_min: float = 8.0
@export var lift_max: float = 20.0
@export var lift_duration: float = 0.5
@export var max_stagger: float = 0.25

var _items: Array[IntakeItem] = []
var _return_area: Control


func present_items(items_data: Array[IntakeItemData]) -> void:
	if items_data.is_empty():
		return

	var desk_local_y: float = _get_desk_local_y()
	var tween: Tween = create_tween().set_parallel()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	for data in items_data:
		var item: IntakeItem = data.get_item_scene().instantiate()
		add_child(item)
		item.apply_item_data(data)
		item.returned.connect(_on_item_returned.bind(item))
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
		item.return_area = _return_area
		item.position = Vector2(
			size.x / 2.0 + randf_range(-spread_x, spread_x) - item.size.x / 2.0, desk_local_y
		)
		_items.append(item)

		var target_y: float = desk_local_y - item.size.y - randf_range(lift_min, lift_max)
		var delay: float = randf() * max_stagger
		tween.tween_callback(Audio.play.bind(item.present_sound)).set_delay(delay)
		tween.tween_property(item, "position:y", target_y, lift_duration).set_delay(delay)
		tween.tween_callback(_on_item_lifted.bind(item)).set_delay(delay + lift_duration)

	await tween.finished


func has_all_items_returned() -> bool:
	return _items.is_empty()


func enable_returns(return_area: Control) -> void:
	_return_area = return_area
	for item in _items:
		item.return_area = return_area


func disable_returns() -> void:
	enable_returns(null)


func _get_desk_local_y() -> float:
	return GameManager.desk_y - global_position.y


func _on_item_lifted(item: IntakeItem) -> void:
	item.mouse_filter = Control.MOUSE_FILTER_STOP


func _on_item_returned(item: IntakeItem) -> void:
	_items.erase(item)
	if _items.is_empty():
		all_items_returned.emit()
