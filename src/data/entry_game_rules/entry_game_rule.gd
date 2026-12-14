@abstract
class_name EntryGameRule
extends Resource


@export_multiline var description: String = ""
@export_multiline var instruction: String = ""


@abstract
func check(_entrant_data: EntrantData, _items: Array[IntakeItemData], _current_date: Date) -> String


func find_discrepancy(
	_clue: Clue, _other: Clue, _given_items: Array[IntakeItemData], _current_date: Date
) -> StringName:
	return &""
