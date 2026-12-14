class_name Entrant
extends TextureRect


const PROTOTYPE_TEXTURE: Texture2D = preload("res://icon.svg")
const SILHOUETTE_COLOR: Color = Color.BLACK
const FULL_COLOR: Color = Color.WHITE

var entrant_data: EntrantData


func apply_entrant_data(new_entrant_data: EntrantData) -> void:
	entrant_data = new_entrant_data
	texture = new_entrant_data.texture if new_entrant_data.texture else PROTOTYPE_TEXTURE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = texture.get_size()
	pivot_offset = Vector2(size.x / 2.0, size.y)
	modulate = SILHOUETTE_COLOR


func set_base_position(point: Vector2) -> void:
	position = point - pivot_offset


func get_base_position() -> Vector2:
	return position + pivot_offset
