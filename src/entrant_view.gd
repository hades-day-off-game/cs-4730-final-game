class_name EntrantView
extends TextureRect

const SILHOUETTE_COLOR: Color = Color.BLACK
const FULL_COLOR: Color = Color.WHITE
const PIXEL_SCALE: float = 2.0

var data: EntrantData


func setup(entrant: EntrantData, fallback: Texture2D) -> void:
	data = entrant
	texture = entrant.sprite if entrant.sprite else fallback
	assert(texture, "%s has no sprite and no fallback was given" % entrant.display_name)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = texture.get_size() * PIXEL_SCALE
	pivot_offset = Vector2(size.x / 2.0, size.y)
	modulate = SILHOUETTE_COLOR


func position_for_stand_point(point: Vector2) -> Vector2:
	return point - pivot_offset
