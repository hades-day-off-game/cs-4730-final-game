class_name RulebookListPage
extends TextureRect


const GENERATED_META: StringName = &"rulebook_generated"


func _fill_columns(columns: Array[VBoxContainer], texts: Array[String]) -> Array[Label]:
	for column in columns:
		for child in column.get_children():
			if child.has_meta(GENERATED_META):
				column.remove_child(child)
				child.queue_free()

	var labels: Array[Label] = []
	var column_index: int = 0
	var column: VBoxContainer = columns[column_index]
	var used_height: float = _get_used_height(column)
	for text in texts:
		var height: float = _get_text_height(column, text, column.get_theme_font("font", "Label"),
				column.get_theme_font_size("font_size", "Label"))
		var is_full: bool = used_height > 0.0 and used_height + height > column.size.y
		if is_full and column_index + 1 < columns.size():
			column_index += 1
			column = columns[column_index]
			used_height = _get_used_height(column)
		var label: Label = Label.new()
		label.text = text
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.set_meta(GENERATED_META, true)
		column.add_child(label)
		labels.append(label)
		used_height += height + column.get_theme_constant("separation")
	return labels


func _get_used_height(column: VBoxContainer) -> float:
	var height: float = 0.0
	for child in column.get_children():
		var label: Label = child as Label
		if label:
			height += _get_text_height(column, label.text, label.get_theme_font("font"),
					label.get_theme_font_size("font_size"))
			height += column.get_theme_constant("separation")
	return height


func _get_text_height(column: VBoxContainer, text: String, font: Font, font_size: int) -> float:
	return font.get_multiline_string_size(
			text, HORIZONTAL_ALIGNMENT_LEFT, column.size.x, font_size).y
