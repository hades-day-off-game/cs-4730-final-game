class_name WaxBlob
extends DraggableItem


signal sealed_item(item: IntakeItem, approved: bool)

enum Seal { NONE, APPROVED, DENIED }

const GROUP: StringName = &"wax_blobs"
const APPROVED_TEXTURE: Texture2D = preload("res://assets/textures/wip_stampedyes.png")
const DENIED_TEXTURE: Texture2D = preload("res://assets/textures/wip_stampedno.png")

var wax_source: Control
var seal: Seal = Seal.NONE

var _loose_parent: Node
var _falling_behind: bool = false

@onready var blob_texture: TextureRect = $Texture


func _ready() -> void:
	super()
	add_to_group(GROUP)
	_loose_parent = get_parent()
	texture = blob_texture
	_update_texture_bit_map()
	size = texture.size


static func find_at(tree: SceneTree, global_point: Vector2) -> WaxBlob:
	var closest: WaxBlob = null
	var closest_distance: float = INF
	for node: Node in tree.get_nodes_in_group(GROUP):
		var blob: WaxBlob = node as WaxBlob
		if not blob or not blob.is_visible_in_tree() or blob.is_dragging or blob._falling_behind:
			continue
		var rect: Rect2 = blob.get_global_rect()
		if not rect.has_point(global_point):
			continue
		var distance: float = rect.get_center().distance_squared_to(global_point)
		if distance < closest_distance:
			closest = blob
			closest_distance = distance
	return closest


func start_drag() -> void:
	global_position = ControllerPointer.global_position(self) - size / 2.0
	_start_drag()


func _input(event: InputEvent) -> void:
	var button_event: InputEventMouseButton = event as InputEventMouseButton
	if is_dragging and button_event and button_event.button_index == MOUSE_BUTTON_LEFT \
			and button_event.is_released():
		_stop_drag()


func apply_seal(approved: bool) -> void:
	seal = Seal.APPROVED if approved else Seal.DENIED
	var center: Vector2 = position + size / 2.0
	blob_texture.texture = APPROVED_TEXTURE if approved else DENIED_TEXTURE
	blob_texture.size = blob_texture.texture.get_size()
	size = blob_texture.size
	position = center - size / 2.0
	_update_texture_bit_map()

	var item: IntakeItem = get_attached_item()
	if item:
		_lock()
		sealed_item.emit(item, approved)


func get_attached_item() -> IntakeItem:
	if get_parent() == _loose_parent:
		return null
	return get_parent().get_parent() as IntakeItem


func _start_drag() -> void:
	if get_parent() != _loose_parent:
		reparent(_loose_parent)
		_set_use_parent_material(false)
	super()


func _stop_drag() -> void:
	if _is_over_wax_source():
		is_dragging = false
		set_process(false)
		queue_free()
		return
	super()
	if not is_on_desk:
		_fall_behind()
		return
	var item: IntakeItem = _find_intake_item_below()
	if item:
		_stick_to(item)


func _fall_step(delta: float) -> void:
	if not _falling_behind:
		super(delta)
		return
	velocity += FALL_GRAVITY * delta
	global_position.y += velocity * delta
	if global_position.y >= GameManager.desk_y:
		_stop_falling()
		queue_free()


func _is_over_wax_source() -> bool:
	if not is_instance_valid(wax_source) or not wax_source.is_visible_in_tree():
		return false
	return wax_source.get_global_rect().has_point(ControllerPointer.global_position(self))


func _find_intake_item_below() -> IntakeItem:
	var center: Vector2 = get_global_rect().get_center()
	var topmost: IntakeItem = null
	for node: Node in get_tree().get_nodes_in_group(IntakeItem.GROUP):
		var item: IntakeItem = node as IntakeItem
		if not item or not item.is_on_desk or item.is_dragging:
			continue
		if not item._has_point(item.get_global_transform().affine_inverse() * center):
			continue
		if topmost == null or item.get_index() > topmost.get_index():
			topmost = item
	return topmost


func _stick_to(item: IntakeItem) -> void:
	reparent(item.desk_texture)
	_set_use_parent_material(true)
	if seal != Seal.NONE:
		_lock()
		sealed_item.emit(item, seal == Seal.APPROVED)


func _lock() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _update_texture_bit_map() -> void:
	texture_bit_map = BitMap.new()
	texture_bit_map.create_from_image_alpha(texture.texture.get_image())


func _fall_behind() -> void:
	_falling_behind = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var clip_material: ShaderMaterial = IntakeItem.DESK_CLIP_SHADER.duplicate()
	clip_material.set_shader_parameter("desk_y", GameManager.desk_y)
	clip_material.set_shader_parameter("invert", true)
	material = clip_material
	for child in find_children("*", "CanvasItem", true, false):
		(child as CanvasItem).use_parent_material = true


func _set_use_parent_material(enabled: bool) -> void:
	use_parent_material = enabled
	for child in find_children("*", "CanvasItem", true, false):
		(child as CanvasItem).use_parent_material = enabled
