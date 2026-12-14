class_name AtLeastOneCoinRule
extends EntryGameRule


func _init() -> void:
	description = "Every soul must have at least one coin for passage."
	instruction = "Check that every soul has handed over at least one coin."


func check(_entrant_data: EntrantData, items: Array[IntakeItemData], _current_date: Date) -> String:
	for item in items:
		if item is CoinData:
			return ""
	return "No coin"


func find_discrepancy(
	clue: Clue, other: Clue, given_items: Array[IntakeItemData], _current_date: Date
) -> StringName:
	if not clue.is_rule(self) or other.field not in [Clue.DESK, Clue.ENTRANT]:
		return &""
	return &"missing_coin" if check(null, given_items, null) else &""
