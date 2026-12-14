class_name EntrantData
extends Resource


@export var first_name: String = "[Unnamed]"
@export var patronymic: String = ""
@export var place_of_origin: String = ""
@export var intake_items_data: Array[IntakeItemData]
@export var texture: Texture2D

@export_group("Dialogue")
@export var dialogue: DialogueResource = preload("res://assets/resources/dialogue/entrants/default_entrant.dialogue")
@export var greeting_cue: String = "start"


func get_items_for_handoff(handoff: StringName) -> Array[IntakeItemData]:
	var items: Array[IntakeItemData] = []
	for item in intake_items_data:
		if item and item.handoff == handoff:
			items.append(item)
	return items
