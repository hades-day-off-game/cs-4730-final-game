@abstract
class_name IntakeItem
extends DraggableItem


signal returned

const DESK_CLIP_SHADER: ShaderMaterial = preload("res://assets/desk_clip_shader.tres")
const GROUP: StringName = &"intake_items"

@export var present_sound: StringName = &"item_present"

var item_data: IntakeItemData
var texture_bit_maps: Dictionary[TextureRect, BitMap] = {}
var return_area: Control

var _is_returning: bool = false

@onready var small_texture: TextureRect = $SmallTexture
@onready var desk_texture: TextureRect = $DeskTexture


func _ready() -> void:
	super()
	add_to_group(GROUP)


func apply_item_data(new_item_data: IntakeItemData) -> void:
	item_data = new_item_data
	_apply_item_data()
	small_texture.size = small_texture.texture.get_size()
	desk_texture.size = desk_texture.texture.get_size()
	_add_clip_material(small_texture, true)
	_add_clip_material(desk_texture, false)
	_add_texture_bit_map(small_texture)
	_add_texture_bit_map(desk_texture)
	_set_on_desk(is_on_desk)
	_update_textures()


func is_over_return_area() -> bool:
	if return_area == null:
		return false
	var area: Rect2 = return_area.get_global_rect()
	var center_x: float = get_global_rect().get_center().x
	return center_x >= area.position.x and center_x <= area.end.x


func _drag_to(point: Vector2) -> void:
	super(point)
	_update_textures()


func _stop_drag() -> void:
	super()
	if not is_on_desk and is_over_return_area():
		_is_returning = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	_update_textures()


func _fall_step(delta: float) -> void:
	if not _is_returning:
		super(delta)
		return
	velocity += FALL_GRAVITY * delta
	global_position.y += velocity * delta
	if global_position.y >= GameManager.desk_y:
		_stop_falling()
		returned.emit()
		queue_free()


func _set_on_desk(on_desk: bool) -> void:
	super(on_desk)
	texture = desk_texture if on_desk else small_texture
	texture_bit_map = texture_bit_maps[texture]
	size = texture.size


func _land_on_desk() -> void:
	super()
	_update_textures()


func _update_textures() -> void:
	var other_texture: TextureRect = small_texture if is_on_desk else desk_texture
	texture.position = Vector2.ZERO
	texture.visible = true
	other_texture.visible = is_dragging
	if not is_dragging:
		return
	var anchor: Vector2 = (get_global_transform().affine_inverse()
			* Vector2(_get_drag_point().x, GameManager.desk_y))
	other_texture.position = anchor - anchor / size * other_texture.size


func _add_clip_material(view: TextureRect, invert: bool) -> void:
	var clip_material: ShaderMaterial = DESK_CLIP_SHADER.duplicate()
	clip_material.set_shader_parameter("desk_y", GameManager.desk_y)
	clip_material.set_shader_parameter("invert", invert)
	view.material = clip_material
	_use_parent_material_recursive(view)


func _use_parent_material_recursive(node: Node) -> void:
	for child: Node in node.get_children():
		if child is CanvasItem:
			(child as CanvasItem).use_parent_material = true
		_use_parent_material_recursive(child)


func _add_texture_bit_map(new_texture: TextureRect) -> void:
	var image: Image = new_texture.texture.get_image()
	var new_bit_map: BitMap = BitMap.new()
	new_bit_map.create_from_image_alpha(image)
	texture_bit_maps[new_texture] = new_bit_map


@abstract
func _apply_item_data() -> void
