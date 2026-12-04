class_name DraggableItem
extends Control

signal returned_to_visitor(item: DraggableItem)

const ZONE_CLIP_SHADER: Shader = preload("res://assets/zone_clip.gdshader")
const DESK_LIFT_OFFSET: Vector2 = Vector2(-2, -2)
const DESK_DROP_DURATION: float = 0.09
const FALL_GRAVITY: float = 900.0
const DESK_LANDING_DECEL: float = 2400.0
const RAISED_Z_INDEX: int = 1
const NO_CLIP: Rect2 = Rect2(-100000, -100000, 200000, 200000)

@export var title: String = "[Unnamed Draggable Item]"
@export var visitor_texture: TextureRect
@export var desk_texture: TextureRect
@export var desk_shadow_texture: TextureRect

var office: Office
var data: IntakeItemData
var zone: Office.Zone = Office.Zone.VISITOR
var is_dragging: bool = false
var grab_uv: Vector2 = Vector2.ZERO
var snap_tween: Tween
var hit_masks: Dictionary[TextureRect, BitMap] = {}
var is_falling: bool = false
var velocity: float = 0.0
var landing_speed: float = 0.0


func _ready() -> void:
	_assertions()
	set_process(false)
	
	desk_shadow_texture.visible = false
	desk_shadow_texture.position = -DESK_LIFT_OFFSET
	for child in find_children("*", "Control", true, false):
		(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_clip_material(visitor_texture)
	_add_clip_material(desk_texture)
	_build_hit_mask(visitor_texture)
	_build_hit_mask(desk_texture)


func _process(delta: float) -> void:
	if is_falling:
		_fall_step(delta)


func _has_point(point: Vector2) -> bool:
	var view: TextureRect = _get_texture_for(zone)
	if not Rect2(Vector2.ZERO, view.size).has_point(point):
		return false
	var mask: BitMap = hit_masks.get(view)
	if mask == null:
		return true
	var pixel := Vector2i(point / view.size * Vector2(mask.get_size()))
	pixel = pixel.clamp(Vector2i.ZERO, mask.get_size() - Vector2i.ONE)
	return mask.get_bitv(pixel)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_start_drag()
			elif is_dragging:
				_end_drag()
			accept_event()
	elif event is InputEventMouseMotion and is_dragging:
		_drag_to(get_global_mouse_position())
		accept_event()


func apply_data(item_data: IntakeItemData) -> void:
	data = item_data
	if not item_data.title.is_empty():
		title = item_data.title
	_apply_data()


func is_returned() -> bool:
	return not is_dragging and not is_falling and office.is_in_hands(self)


func can_be_handed_over() -> bool:
	return true


func return_to_drawer(home: Vector2) -> void:
	if snap_tween:
		snap_tween.kill()
	_stop_falling()
	is_dragging = false
	z_index = 0
	set_zone(Office.Zone.DRAWER)
	if get_parent() != office.drawer.items:
		reparent(office.drawer.items)
	position = home
	_update_textures()


func set_zone(new_zone: Office.Zone) -> void:
	zone = new_zone
	var new_texture: TextureRect = _get_texture_for(new_zone)
	size = new_texture.size
	_set_clip(visitor_texture, NO_CLIP if new_zone == Office.Zone.DRAWER
			else office.get_zone_rect(Office.Zone.VISITOR))
	_set_clip(desk_texture, office.get_zone_rect(Office.Zone.DESK))
	_update_textures()


func _add_clip_material(view: CanvasItem) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = ZONE_CLIP_SHADER
	view.material = mat
	for child in view.find_children("*", "CanvasItem", true, false):
		child.use_parent_material = true


func _set_clip(view: CanvasItem, rect: Rect2) -> void:
	var mat := view.material as ShaderMaterial
	mat.set_shader_parameter("clip_min", rect.position)
	mat.set_shader_parameter("clip_max", rect.end)


func _build_hit_mask(view: TextureRect) -> void:
	if view.texture == null:
		return
	var image: Image = view.texture.get_image()
	if image == null:
		return
	if image.is_compressed():
		image.decompress()
	var mask := BitMap.new()
	mask.create_from_image_alpha(image, 0.1)
	hit_masks[view] = mask


func _start_drag() -> void:
	if snap_tween:
		snap_tween.kill()
	_stop_falling()
	grab_uv = get_local_mouse_position() / size
	office.remove_from_scale(self)
	desk_shadow_texture.position = -DESK_LIFT_OFFSET
	is_dragging = true
	z_index = RAISED_Z_INDEX
	move_to_front()
	desk_shadow_texture.visible = true
	_drag_to(get_global_mouse_position())


func _drag_to(point: Vector2) -> void:
	var new_zone: Office.Zone = office.zone_at(point)
	if new_zone != zone:
		set_zone(new_zone)
	global_position = point - grab_uv * size
	_update_textures()


func _end_drag() -> void:
	is_dragging = false
	z_index = 0
	_update_textures()
	
	if office.try_place_on_scale(self):
		return
	_update_parent()
	
	if zone == Office.Zone.VISITOR and not (can_be_handed_over() and office.is_in_hands(self)):
		desk_shadow_texture.visible = false
		var visitor_rect: Rect2 = office.get_zone_rect(Office.Zone.VISITOR)
		global_position.x = clampf(global_position.x, visitor_rect.position.x,
				visitor_rect.end.x - size.x)
		_start_falling()
		return
	
	var area: Rect2 = office.get_hands_rect() if zone == Office.Zone.VISITOR \
			else office.get_zone_rect(zone)
	var target: Vector2 = global_position.clamp(area.position, area.end - size)
	# Items taller than the area hang off the bottom instead of poking above it.
	target.y = maxf(target.y, area.position.y)
	snap_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	snap_tween.tween_property(self, "global_position", target, 0.12)
	
	if zone == Office.Zone.DESK:
		_set_desk_lift(1.0)
		snap_tween.parallel().tween_method(_set_desk_lift, 1.0, 0.0, DESK_DROP_DURATION) \
				.set_ease(Tween.EASE_IN)
		snap_tween.tween_callback(desk_shadow_texture.hide)
	else:
		desk_shadow_texture.visible = false
	
	if zone == Office.Zone.VISITOR:
		returned_to_visitor.emit(self)


func _update_parent() -> void:
	var target: Control = office.drawer.items if zone == Office.Zone.DRAWER else office.intake_items
	if get_parent() != target:
		reparent(target)


func _start_falling() -> void:
	is_falling = true
	velocity = 0.0
	set_process(true)


func _stop_falling() -> void:
	is_falling = false
	velocity = 0.0
	set_process(false)


func _fall_step(delta: float) -> void:
	if zone == Office.Zone.VISITOR:
		velocity += FALL_GRAVITY * delta
		global_position.y += velocity * delta
		if office.try_place_on_scale(self):
			_stop_falling()
		elif can_be_handed_over() and office.is_in_hands(self):
			_stop_falling()
			returned_to_visitor.emit(self)
		elif office.zone_at(get_global_rect().get_center()) != Office.Zone.VISITOR:
			_land_on_desk()
		return
	
	var desk_rect: Rect2 = office.get_zone_rect(Office.Zone.DESK)
	velocity = maxf(velocity - DESK_LANDING_DECEL * delta, 0.0)
	global_position.y += velocity * delta
	if global_position.y + size.y >= desk_rect.end.y or global_position.y < desk_rect.position.y:
		global_position.y = maxf(desk_rect.end.y - size.y, desk_rect.position.y)
		velocity = 0.0
	_set_desk_lift(velocity / landing_speed if landing_speed > 0.0 else 0.0)
	if velocity <= 0.0:
		desk_shadow_texture.hide()
		_stop_falling()


func _land_on_desk() -> void:
	var desk_rect: Rect2 = office.get_zone_rect(Office.Zone.DESK)
	var center_x: float = get_global_rect().get_center().x
	set_zone(Office.Zone.DESK)
	global_position = Vector2(
			clampf(center_x - size.x / 2.0, desk_rect.position.x, desk_rect.end.x - size.x),
			desk_rect.position.y)
	landing_speed = velocity
	desk_shadow_texture.visible = true
	_set_desk_lift(1.0)


func _set_desk_lift(amount: float) -> void:
	desk_texture.position = DESK_LIFT_OFFSET * amount
	desk_shadow_texture.position = -DESK_LIFT_OFFSET * amount


func _update_textures() -> void:
	if zone == Office.Zone.DRAWER:
		visitor_texture.position = Vector2.ZERO
		visitor_texture.visible = true
		desk_texture.visible = false
		desk_shadow_texture.visible = false
		return
	if is_dragging:
		desk_shadow_texture.visible = true
	var other_zone: Office.Zone = Office.Zone.VISITOR if zone == Office.Zone.DESK else Office.Zone.DESK
	var current_texture: TextureRect = _get_texture_for(zone)
	var other_texture: TextureRect = _get_texture_for(other_zone)
	current_texture.position = Vector2.ZERO
	current_texture.visible = true
	other_texture.visible = is_dragging
	if other_texture.visible:
		var other_rect: Rect2 = office.get_zone_rect(other_zone)
		var anchor: Vector2 = get_global_mouse_position().clamp(
				other_rect.position, other_rect.end) - global_position
		other_texture.position = anchor - anchor / size * other_texture.size
	if is_dragging:
		desk_texture.position += DESK_LIFT_OFFSET


func _get_texture_for(office_zone: Office.Zone) -> TextureRect:
	return desk_texture if office_zone == Office.Zone.DESK else visitor_texture


func _apply_data() -> void:
	pass


func _assertions() -> void:
	assert(visitor_texture, "%s is missing a visitor_texture" % name)
	assert(desk_texture, "%s is missing a desk_texture" % name)
	assert(desk_shadow_texture, "%s is missing a desk_shadow_texture" % name)
