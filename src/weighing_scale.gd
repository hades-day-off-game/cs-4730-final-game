@tool
class_name WeighingScale
extends Control

const BOWL_REST_Y: float = 18.0
const DROP_AREA: Rect2 = Rect2(-18, -4, 36, 28)

@export var tip_degrees: float = 12.0
@export var wiggle_duration: float = 1.2
@export var wiggle_degrees: float = 4.0
@export var wiggles_per_second: float = 3.0
@export_range(-15.0, 15.0, 0.5, "degrees") var tilt_degrees: float = 0.0:
	set(value):
		tilt_degrees = value
		if is_node_ready():
			_apply_tilt(deg_to_rad(value))

var tilt_tween: Tween
var weighed_item: DraggableItem
var _on_weighed_item_exiting: Callable

@onready var bar: TextureRect = $ScaleBar
@onready var left_hook: Control = $ScaleBar/LeftHook
@onready var right_hook: Control = $ScaleBar/RightHook


func _ready() -> void:
	set_process(false)
	if Engine.is_editor_hint():
		_apply_tilt(deg_to_rad(tilt_degrees))
		return
	tilt_degrees = -tip_degrees


func _process(_delta: float) -> void:
	if weighed_item:
		_follow_bowl()


func accepts_drop(point: Vector2) -> bool:
	if weighed_item != null:
		return false
	var world_scale: Vector2 = get_global_transform().get_scale()
	var area := Rect2(right_hook.global_position + DROP_AREA.position * world_scale,
			DROP_AREA.size * world_scale)
	return area.has_point(point)


func place(item: DraggableItem, weight: CoinData.Weight) -> bool:
	if weighed_item != null:
		return false
	weighed_item = item
	_on_weighed_item_exiting = remove.bind(item)
	item.tree_exiting.connect(_on_weighed_item_exiting)
	_follow_bowl()
	set_process(true)
	_weigh(weight)
	return true


func remove(item: DraggableItem) -> void:
	if item != weighed_item:
		return
	if item.tree_exiting.is_connected(_on_weighed_item_exiting):
		item.tree_exiting.disconnect(_on_weighed_item_exiting)
	weighed_item = null
	set_process(false)
	_new_tilt_tween().tween_property(self, "tilt_degrees", -tip_degrees, 0.4) \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


func _weigh(weight: CoinData.Weight) -> void:
	var tween: Tween = _new_tilt_tween()
	tween.tween_method(_wiggle.bind(tilt_degrees), 0.0, wiggle_duration, wiggle_duration)
	tween.tween_property(self, "tilt_degrees", _tilt_for(weight), 0.4) \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


func _wiggle(time: float, start_degrees: float) -> void:
	var settle: float = minf(time / 0.2, 1.0)
	tilt_degrees = lerpf(start_degrees, 0.0, settle) \
			+ wiggle_degrees * sin(time * wiggles_per_second * TAU)


func _tilt_for(weight: CoinData.Weight) -> float:
	match weight:
		CoinData.Weight.LIGHT:
			return -tip_degrees
		CoinData.Weight.HEAVY:
			return tip_degrees
	return 0.0


func _new_tilt_tween() -> Tween:
	if tilt_tween:
		tilt_tween.kill()
	tilt_tween = create_tween()
	return tilt_tween


func _follow_bowl() -> void:
	var item_size: Vector2 = weighed_item.get_global_rect().size
	var rest_y: float = BOWL_REST_Y * get_global_transform().get_scale().y
	weighed_item.global_position = right_hook.global_position \
			+ Vector2(-item_size.x / 2.0, rest_y - item_size.y)


func _apply_tilt(radians: float) -> void:
	bar.rotation = radians
	# Counter-rotate the hooks so the bowls hanging from them stay upright.
	left_hook.rotation = -radians
	right_hook.rotation = -radians
