class_name DocumentItem
extends DraggableItem

var verdict: Day.Verdict = Day.Verdict.NONE
var seal_sprite: TextureRect


func _apply_data() -> void:
	var document := data as DocumentData
	if document == null:
		return
	($DeskSprite/Label as Label).text = document.holder_name


func has_seal() -> bool:
	return seal_sprite != null


func get_seal_rect() -> Rect2:
	return seal_sprite.get_global_rect() if seal_sprite else Rect2()


## Fixes a seal onto the document's desk view. Re-stamping swaps the texture.
func apply_seal(texture: Texture2D, seal_global_pos: Vector2, seal_size: Vector2, new_verdict: Day.Verdict) -> void:
	if seal_sprite == null:
		seal_sprite = TextureRect.new()
		seal_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
		seal_sprite.use_parent_material = true
		desk_texture.add_child(seal_sprite)
		seal_sprite.global_position = seal_global_pos
		seal_sprite.size = seal_size
	var center: Vector2 = seal_sprite.position + seal_sprite.size / 2.0
	seal_sprite.texture = texture
	seal_sprite.size = texture.get_size()
	seal_sprite.position = (center - seal_sprite.size / 2.0).round()
	verdict = new_verdict
