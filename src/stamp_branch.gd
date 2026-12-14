class_name StampBranch
extends Control


signal wax_pressed
signal stamped(approved: bool, global_point: Vector2)

@export var leaf_rect: Rect2 = Rect2(0, 20, 135, 68)
@export var leaf_tip: Vector2 = Vector2(4, 78)
@export var hover_distance: float = 24.0
@export var peek_offset: Vector2 = Vector2(-20, 0)
@export var slide_duration: float = 01.0
@export var return_delay: float = 15.0

@export_group("Stamping")
@export var press_duration: float = 0.08
@export var lift_duration: float = 0.15
@export var press_offset: float = 0.0

var _rest_position: Vector2
var _grab_offset: Vector2 = Vector2.ZERO
var _tween: Tween
var _bit_maps: Dictionary[TextureRect, BitMap] = {}
var _stamp_rest_y: Dictionary[TextureRect, float] = {}
var _pressing: Dictionary[TextureRect, bool] = {}

@onready var branch: TextureRect = $Branch
@onready var wax: TextureRect = $Wax
@onready var approve_stamp: TextureRect = $ApproveStamp/Stamp
@onready var approve_shadow: TextureRect = $ApproveStamp/Shadow
@onready var deny_stamp: TextureRect = $DenyStamp/Stamp
@onready var deny_shadow: TextureRect = $DenyStamp/Shadow
@onready var state_chart: StateChart = %StateChart
@onready var resting_state: StateChartState = %Resting
@onready var peeking_state: StateChartState = %Peeking
@onready var dragging_state: StateChartState = %Dragging
@onready var out_state: StateChartState = %Out
@onready var returning_state: StateChartState = %Returning
@onready var auto_return: Transition = %AutoReturn


func _ready() -> void:
	_rest_position = position
	for child in find_children("*", "Control", true, false):
		(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		var texture_rect: TextureRect = child as TextureRect
		if texture_rect and texture_rect.texture:
			var bit_map: BitMap = BitMap.new()
			bit_map.create_from_image_alpha(texture_rect.texture.get_image())
			_bit_maps[texture_rect] = bit_map

	for stamp: TextureRect in [approve_stamp, deny_stamp]:
		_stamp_rest_y[stamp] = stamp.position.y
		_pressing[stamp] = false

	auto_return.delay_in_seconds = str(return_delay)
	resting_state.state_entered.connect(_on_resting_entered)
	peeking_state.state_entered.connect(_on_peeking_entered)
	dragging_state.state_entered.connect(_kill_tween)
	returning_state.state_entered.connect(_on_returning_entered)


func _has_point(point: Vector2) -> bool:
	for texture_rect: TextureRect in [wax, approve_stamp, deny_stamp]:
		if _is_point_on(texture_rect, point):
			return true
	var branch_point: Vector2 = point - branch.position
	if not leaf_rect.has_point(branch_point):
		return false
	return _is_opaque(branch, branch_point)


func _gui_input(event: InputEvent) -> void:
	var button_event: InputEventMouseButton = event as InputEventMouseButton
	if button_event and button_event.button_index == MOUSE_BUTTON_LEFT:
		if button_event.pressed:
			if out_state.active and _is_mouse_on(wax):
				wax_pressed.emit()
				accept_event()
				return
			for stamp: TextureRect in [approve_stamp, deny_stamp]:
				if _is_mouse_on(stamp):
					if out_state.active:
						_press_stamp(stamp)
					accept_event()
					return
			_grab_offset = ControllerPointer.local_position(self)
			state_chart.send_event("grab")
			if dragging_state.active:
				_drag_to_mouse()
		else:
			state_chart.send_event("drop")
		accept_event()
	elif event is InputEventMouseMotion and dragging_state.active:
		_drag_to_mouse()
		accept_event()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_update_peek()
		return

	var button_event: InputEventMouseButton = event as InputEventMouseButton
	if not button_event or not button_event.pressed:
		return
	match button_event.button_index:
		MOUSE_BUTTON_LEFT:
			if out_state.active and _is_mouse_on_branch():
				state_chart.send_event("touched")
		MOUSE_BUTTON_RIGHT:
			if resting_state.active or returning_state.active:
				return
			put_away()
			get_viewport().set_input_as_handled()


func put_away() -> void:
	state_chart.send_event("put_away")


func _on_resting_entered() -> void:
	if position != _rest_position:
		_slide_to(_rest_position)
	_update_peek()


func _on_peeking_entered() -> void:
	_slide_to(_rest_position + peek_offset)


func _on_returning_entered() -> void:
	_slide_to(_rest_position).finished.connect(state_chart.send_event.bind("returned"))


func _press_stamp(stamp: TextureRect) -> void:
	if _pressing[stamp]:
		return
	_pressing[stamp] = true
	var approved: bool = stamp == approve_stamp
	var shadow: TextureRect = approve_shadow if approved else deny_shadow
	var rest_y: float = _stamp_rest_y[stamp]
	var press_y: float = shadow.get_rect().end.y - stamp.size.y + press_offset

	var tween: Tween = create_tween()
	tween.tween_property(stamp, "position:y", press_y, press_duration) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(_on_stamp_impact.bind(approved, shadow))
	tween.tween_property(stamp, "position:y", rest_y, lift_duration) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_on_stamp_lifted.bind(stamp))


func _on_stamp_impact(approved: bool, shadow: TextureRect) -> void:
	Audio.play(&"stamp")
	stamped.emit(approved, shadow.get_global_rect().get_center())


func _on_stamp_lifted(stamp: TextureRect) -> void:
	_pressing[stamp] = false


func _update_peek() -> void:
	if not resting_state.active and not peeking_state.active:
		return
	var near: bool = _get_leaf_parent_rect().grow(hover_distance).has_point(
			_get_parent_mouse_position())
	if near != peeking_state.active:
		state_chart.send_event("near" if near else "far")


func _drag_to_mouse() -> void:
	var target: Vector2 = _get_parent_mouse_position() - _grab_offset
	var bounds: Rect2 = _get_visible_rect()
	var tip_offset: Vector2 = branch.position + leaf_tip
	position = target.clamp(bounds.position - tip_offset, bounds.end - tip_offset)
	position.x = minf(position.x, _rest_position.x)


func _slide_to(target: Vector2) -> Tween:
	_kill_tween()
	_tween = create_tween()
	_tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	_tween.tween_property(self, "position", target, slide_duration)
	return _tween


func _kill_tween() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()


func _is_mouse_on_branch() -> bool:
	for texture_rect: TextureRect in _bit_maps:
		if _is_mouse_on(texture_rect):
			return true
	return false


func _is_mouse_on(texture_rect: TextureRect) -> bool:
	return _is_point_on(texture_rect, ControllerPointer.local_position(self))


func _is_point_on(texture_rect: TextureRect, point: Vector2) -> bool:
	if not texture_rect.is_visible_in_tree():
		return false
	var local_point: Vector2 = (texture_rect.get_global_transform().affine_inverse()
			* get_global_transform() * point)
	return Rect2(Vector2.ZERO, texture_rect.size).has_point(local_point) \
			and _is_opaque(texture_rect, local_point)


func _is_opaque(texture_rect: TextureRect, point: Vector2) -> bool:
	var bit_map: BitMap = _bit_maps[texture_rect]
	var bit_map_size: Vector2i = bit_map.get_size()
	var pixel: Vector2i = Vector2i(point / texture_rect.size * Vector2(bit_map_size))
	pixel = pixel.clamp(Vector2i.ZERO, bit_map_size - Vector2i.ONE)
	return bit_map.get_bitv(pixel)


func _get_leaf_parent_rect() -> Rect2:
	return Rect2(_rest_position + branch.position + leaf_rect.position, leaf_rect.size)


func _get_parent_mouse_position() -> Vector2:
	var parent: CanvasItem = get_parent() as CanvasItem
	return ControllerPointer.local_position(parent) if parent else ControllerPointer.global_position(self)


func _get_visible_rect() -> Rect2:
	var viewport_size: Vector2 = get_viewport_rect().size
	var camera: Camera2D = get_parent() as Camera2D
	if not camera:
		return Rect2(Vector2.ZERO, viewport_size)
	var visible_size: Vector2 = viewport_size / camera.zoom
	return Rect2(camera.offset - visible_size / 2.0, visible_size)
