class_name Drawer
extends TextureRect

@export var open_x: float = 0.0
@export var slide_duration: float = 0.35

var is_open: bool = false
var closed_x: float
var slide_tween: Tween
var hit_mask: BitMap

@onready var handle: Control = $Handle
@onready var items: Control = $Items
@onready var zone: ReferenceRect = $DrawerZone


func _ready() -> void:
	closed_x = position.x
	handle.gui_input.connect(_on_handle_input)
	_build_hit_mask()


func _has_point(point: Vector2) -> bool:
	if not Rect2(Vector2.ZERO, size).has_point(point):
		return false
	if hit_mask == null:
		return true
	var pixel := Vector2i(point / size * Vector2(hit_mask.get_size()))
	pixel = pixel.clamp(Vector2i.ZERO, hit_mask.get_size() - Vector2i.ONE)
	return hit_mask.get_bitv(pixel)


func get_zone_rect() -> Rect2:
	return zone.get_global_rect()


func toggle() -> void:
	is_open = not is_open
	if slide_tween:
		slide_tween.kill()
	slide_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	slide_tween.tween_property(self, "position:x", open_x if is_open else closed_x, slide_duration)


func _build_hit_mask() -> void:
	if texture == null:
		return
	var image: Image = texture.get_image()
	if image == null:
		return
	if image.is_compressed():
		image.decompress()
	hit_mask = BitMap.new()
	hit_mask.create_from_image_alpha(image, 0.1)


func _on_handle_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click and click.button_index == MOUSE_BUTTON_LEFT and click.pressed:
		toggle()
		handle.accept_event()
