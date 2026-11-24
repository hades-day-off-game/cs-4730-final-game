class_name DocumentItem
extends DraggableItem


func _apply_data() -> void:
	var document := data as DocumentData
	if document == null:
		return
	($DeskSprite/Label as Label).text = document.holder_name
