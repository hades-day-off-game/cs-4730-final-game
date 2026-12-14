class_name PermitEnterByDateRule
extends EntryGameRule


func _init() -> void:
	description = "Souls must arrive by the enter-by date on their entry permit."
	instruction = "Compare each entry permit's enter-by date with today's date."


func check(_entrant_data: EntrantData, items: Array[IntakeItemData], current_date: Date) -> String:
	for item in items:
		var permit := item as EntryIntakeFormData
		if permit and permit.enter_by_date.is_before(current_date):
			return "Missed enter-by date"
	return ""


func find_discrepancy(
	clue: Clue, other: Clue, _given_items: Array[IntakeItemData], current_date: Date
) -> StringName:
	if clue.field != &"enter_by_date" or clue.source is not EntryIntakeFormData:
		return &""
	if other.field != Clue.CURRENT_DATE and not other.is_rule(self):
		return &""
	return &"missed_enter_by" if (clue.value as Date).is_before(current_date) else &""
